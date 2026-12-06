-- Services/SaveManager.lua
-- Configuration save/load/autoload manager using Environment FS wrappers.

local HttpService = game:GetService("HttpService")
local Environment = require(script.Parent.Parent.Core.Environment)

local SaveManager = {
	Folder = "FluentSettings",
	Ignore = {},
	Library = nil,
	Options = {},
}

SaveManager.Parser = {
	Toggle = {
		Save = function(idx, object)
			return { type = "Toggle", idx = idx, value = object.Value }
		end,
		Load = function(idx, data)
			if SaveManager.Options[idx] then
				SaveManager.Options[idx]:SetValue(data.value)
			end
		end,
	},
	Slider = {
		Save = function(idx, object)
			return { type = "Slider", idx = idx, value = tostring(object.Value) }
		end,
		Load = function(idx, data)
			if SaveManager.Options[idx] and tonumber(data.value) ~= nil then
				SaveManager.Options[idx]:SetValue(tonumber(data.value))
			end
		end,
	},
	Dropdown = {
		Save = function(idx, object)
			return { type = "Dropdown", idx = idx, value = object.Value, multi = object.Multi }
		end,
		Load = function(idx, data)
			if SaveManager.Options[idx] then
				SaveManager.Options[idx]:SetValue(data.value)
			end
		end,
	},
	Colorpicker = {
		Save = function(idx, object)
			return {
				type = "Colorpicker",
				idx = idx,
				value = object.Value:ToHex(),
				transparency = object.Transparency,
			}
		end,
		Load = function(idx, data)
			if SaveManager.Options[idx] and type(data.value) == "string" then
				local ok, color = pcall(Color3.fromHex, data.value)
				if ok and typeof(color) == "Color3" then
					SaveManager.Options[idx]:SetValueRGB(color, data.transparency)
				end
			end
		end,
	},
	Keybind = {
		Save = function(idx, object)
			return { type = "Keybind", idx = idx, mode = object.Mode, key = object.Value }
		end,
		Load = function(idx, data)
			if SaveManager.Options[idx] then
				SaveManager.Options[idx]:SetValue(data.key, data.mode)
			end
		end,
	},
	Input = {
		Save = function(idx, object)
			return { type = "Input", idx = idx, text = object.Value }
		end,
		Load = function(idx, data)
			if SaveManager.Options[idx] and type(data.text) == "string" then
				SaveManager.Options[idx]:SetValue(data.text)
			end
		end,
	},
}

function SaveManager:SetIgnoreIndexes(list)
	if type(list) ~= "table" then
		return
	end
	for _, key in ipairs(list) do
		self.Ignore[key] = true
	end
end

function SaveManager:SetFolder(folder)
	if type(folder) == "string" and folder ~= "" then
		self.Folder = folder
		self:BuildFolderTree()
	end
end

function SaveManager:SetLibrary(library)
	self.Library = library
	self.Options = library and library.Options or {}
end

function SaveManager:IgnoreThemeSettings()
	self:SetIgnoreIndexes({
		"InterfaceTheme",
		"AcrylicToggle",
		"TransparentToggle",
		"WindowTransparency",
		"MenuKeybind",
	})
end

function SaveManager:BuildFolderTree()
	local paths = {}
	local parts = self.Folder:split("/")
	for idx = 1, #parts do
		table.insert(paths, table.concat(parts, "/", 1, idx))
	end
	table.insert(paths, self.Folder)

	for _, str in ipairs(paths) do
		if str ~= "" and not Environment.IsFolder(str) then
			Environment.MakeFolder(str)
		end
	end
end

function SaveManager:Save(name)
	if type(name) ~= "string" or name:gsub("%s+", "") == "" then
		return false, "no config file is selected"
	end

	self:BuildFolderTree()
	local fullPath = self.Folder .. "/" .. name .. ".json"
	local data = { objects = {} }

	for idx, option in pairs(self.Options) do
		if option and self.Parser[option.Type] and not self.Ignore[idx] then
			table.insert(data.objects, self.Parser[option.Type].Save(idx, option))
		end
	end

	local success, encoded = pcall(HttpService.JSONEncode, HttpService, data)
	if not success then
		return false, "failed to encode data"
	end

	local writeOk, writeErr = Environment.WriteFile(fullPath, encoded)
	if not writeOk then
		return false, writeErr or "failed to write config"
	end
	return true
end

function SaveManager:Load(name)
	if type(name) ~= "string" or name:gsub("%s+", "") == "" then
		return false, "no config file is selected"
	end

	local file = self.Folder .. "/" .. name .. ".json"
	if not Environment.IsFile(file) then
		return false, "config file does not exist"
	end

	local raw, readErr = Environment.ReadFile(file)
	if not raw then
		return false, readErr or "failed to read config"
	end

	local success, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
	if not success or type(decoded) ~= "table" or type(decoded.objects) ~= "table" then
		return false, "decode error"
	end

	for _, option in ipairs(decoded.objects) do
		if type(option) == "table" and self.Parser[option.type] and not self.Ignore[option.idx] then
			task.spawn(function()
				self.Parser[option.type].Load(option.idx, option)
			end)
		end
	end

	if self.Library then
		self.Library.SettingLoaded = true
	end

	return true, decoded
end

function SaveManager:RefreshConfigList()
	local list = Environment.ListFiles(self.Folder .. "/")
	local out = {}
	for _, file in ipairs(list) do
		if type(file) == "string" and file:sub(-5) == ".json" then
			local name = file:match("([^/\\]+)%.json$")
			if name and name ~= "options" then
				table.insert(out, name)
			end
		end
	end
	return out
end

function SaveManager:LoadAutoloadConfig()
	local autoloadPath = self.Folder .. "/autoload.txt"
	if not Environment.IsFile(autoloadPath) then
		return
	end
	local name = Environment.ReadFile(autoloadPath)
	if type(name) ~= "string" or name == "" then
		return
	end
	name = name:gsub("^%s+", ""):gsub("%s+$", "")

	local success, err = self:Load(name)
	if self.Library then
		self.Library:Notify({
			Title = "Interface",
			Content = "Config loader",
			SubContent = success and string.format("Auto loaded config %q", name)
				or ("Failed to load autoload config: " .. tostring(err)),
			Duration = 7,
		})
	end
end

function SaveManager:BuildConfigSection(tab)
	assert(self.Library, "Must set SaveManager.Library")

	local section = tab:AddSection("Configuration", "settings")

	section:AddInput("SaveManager_ConfigName", { Title = "Config name" })
	section:AddDropdown("SaveManager_ConfigList", {
		Title = "Config list",
		Values = self:RefreshConfigList(),
		AllowNull = true,
	})

	local function notify(sub)
		self.Library:Notify({
			Title = "Interface",
			Content = "Config loader",
			SubContent = sub,
			Duration = 7,
		})
	end

	section:AddButton({
		Title = "Create config",
		Callback = function()
			local opt = SaveManager.Options.SaveManager_ConfigName
			local name = opt and tostring(opt.Value or "") or ""
			if name:gsub("%s+", "") == "" then
				return notify("Invalid config name (empty)")
			end

			local success, err = self:Save(name)
			if not success then
				return notify("Failed to save config: " .. tostring(err))
			end
			notify(string.format("Created config %q", name))

			if SaveManager.Options.SaveManager_ConfigList then
				SaveManager.Options.SaveManager_ConfigList:SetValues(self:RefreshConfigList())
				SaveManager.Options.SaveManager_ConfigList:SetValue(nil)
			end
		end,
	})

	section:AddButton({
		Title = "Load config",
		Callback = function()
			local opt = SaveManager.Options.SaveManager_ConfigList
			local name = opt and opt.Value or nil
			local success, err = self:Load(name)
			if not success then
				return notify("Failed to load config: " .. tostring(err))
			end
			notify(string.format("Loaded config %q", name))
		end,
	})

	section:AddButton({
		Title = "Save config",
		Callback = function()
			local opt = SaveManager.Options.SaveManager_ConfigList
			local name = opt and opt.Value or nil
			local success, err = self:Save(name)
			if not success then
				return notify("Failed to overwrite config: " .. tostring(err))
			end
			notify(string.format("Overwrote config %q", name))
		end,
	})

	section:AddButton({
		Title = "Refresh list",
		Callback = function()
			if SaveManager.Options.SaveManager_ConfigList then
				SaveManager.Options.SaveManager_ConfigList:SetValues(self:RefreshConfigList())
				SaveManager.Options.SaveManager_ConfigList:SetValue(nil)
			end
		end,
	})

	local AutoloadButton
	AutoloadButton = section:AddButton({
		Title = "Set as autoload",
		Description = "Current autoload config: none",
		Callback = function()
			local opt = SaveManager.Options.SaveManager_ConfigList
			local name = opt and opt.Value or nil
			if type(name) ~= "string" or name == "" then
				return notify("Please select a config first")
			end
			local ok, err = Environment.WriteFile(self.Folder .. "/autoload.txt", name)
			if not ok then
				return notify("Failed to set autoload: " .. tostring(err))
			end
			AutoloadButton:SetDesc("Current autoload config: " .. name)
			notify(string.format("Set %q to auto load", name))
		end,
	})

	if Environment.IsFile(self.Folder .. "/autoload.txt") then
		local name = Environment.ReadFile(self.Folder .. "/autoload.txt")
		if type(name) == "string" and name ~= "" then
			AutoloadButton:SetDesc("Current autoload config: " .. name)
		end
	end

	self:SetIgnoreIndexes({ "SaveManager_ConfigList", "SaveManager_ConfigName" })
end

function SaveManager:BuildQuickConfigBar(tabOrSection)
	assert(self.Library, "Must set SaveManager.Library")
	local target = tabOrSection
	if tabOrSection and type(tabOrSection.AddSection) == "function" then
		target = tabOrSection:AddSection("Quick Config", "zap")
	end

	local quickList = target:AddDropdown("SaveManager_QuickList", {
		Title = "Quick Config",
		Description = "1-tap select, load, or save config.",
		Values = self:RefreshConfigList(),
		AllowNull = true,
	})

	target:AddButton({
		Title = "Quick Load",
		Callback = function()
			local name = quickList.Value
			if type(name) == "string" and name ~= "" then
				local ok, err = self:Load(name)
				if self.Library and self.Library.Notify then
					self.Library:Notify({
						Title = "Quick Config",
						Content = ok and ("Loaded " .. name) or ("Failed: " .. tostring(err)),
						Duration = 3,
					})
				end
			end
		end,
	})

	target:AddButton({
		Title = "Quick Save",
		Confirm = true,
		ConfirmText = "Tap again to overwrite",
		Callback = function()
			local name = quickList.Value
			if type(name) == "string" and name ~= "" then
				local ok, err = self:Save(name)
				if self.Library and self.Library.Notify then
					self.Library:Notify({
						Title = "Quick Config",
						Content = ok and ("Saved " .. name) or ("Failed: " .. tostring(err)),
						Duration = 3,
					})
				end
			end
		end,
	})

	target:AddButton({
		Title = "Refresh Quick List",
		Callback = function()
			quickList:SetValues(self:RefreshConfigList())
			quickList:SetValue(nil)
		end,
	})

	self:SetIgnoreIndexes({ "SaveManager_QuickList" })
	return quickList
end

if not Environment.IsStudio then
	SaveManager:BuildFolderTree()
end

return SaveManager
