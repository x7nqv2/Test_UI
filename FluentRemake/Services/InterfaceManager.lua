-- Services/InterfaceManager.lua
-- Interface settings manager (Theme, Acrylic, Transparency, MinimizeKeybind).

local HttpService = game:GetService("HttpService")
local Environment = require(script.Parent.Parent.Core.Environment)

local InterfaceManager = {
	Folder = "FluentSettings",
	Library = nil,
	Settings = {
		Theme = "Dark",
		Acrylic = true,
		Transparency = true,
		MenuKeybind = "LeftControl",
	},
}

function InterfaceManager:SetTheme(name)
	if type(name) == "string" and name ~= "" then
		self.Settings.Theme = name
	end
end

function InterfaceManager:SetFolder(folder)
	if type(folder) == "string" and folder ~= "" then
		self.Folder = folder
		self:BuildFolderTree()
	end
end

function InterfaceManager:SetLibrary(library)
	self.Library = library
end

function InterfaceManager:BuildFolderTree()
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

function InterfaceManager:SaveSettings()
	self:BuildFolderTree()
	local ok, encoded = pcall(HttpService.JSONEncode, HttpService, self.Settings)
	if ok and encoded then
		Environment.WriteFile(self.Folder .. "/options.json", encoded)
	end
end

function InterfaceManager:LoadSettings()
	local path = self.Folder .. "/options.json"
	if not Environment.IsFile(path) then
		return
	end
	local data = Environment.ReadFile(path)
	if type(data) ~= "string" or data == "" then
		return
	end

	local success, decoded = pcall(HttpService.JSONDecode, HttpService, data)
	if success and type(decoded) == "table" then
		for k, v in pairs(decoded) do
			self.Settings[k] = v
		end
	end
end

function InterfaceManager:BuildInterfaceSection(tab)
	assert(self.Library, "Must set InterfaceManager.Library")
	local Library = self.Library
	local Settings = self.Settings

	self:LoadSettings()

	local section = tab:AddSection("Interface", "monitor")

	local initialTheme = Settings.Theme or Library.Theme or "Dark"
	local InterfaceTheme = section:AddDropdown("InterfaceTheme", {
		Title = "Theme",
		Description = "Changes the interface theme.",
		Values = Library.Themes,
		Default = initialTheme,
		Callback = function(Value)
			if Value then
				Library:SetTheme(Value)
				Settings.Theme = Value
				self:SaveSettings()
			end
		end,
	})

	InterfaceTheme:SetValue(initialTheme)

	if Library.UseAcrylic and not Environment.Mobile then
		section:AddToggle("AcrylicToggle", {
			Title = "Acrylic",
			Description = "The blurred background requires graphic quality 8+",
			Default = Settings.Acrylic ~= false,
			Callback = function(Value)
				Library:ToggleAcrylic(Value)
				Settings.Acrylic = Value
				self:SaveSettings()
			end,
		})
	elseif Environment.Mobile then
		Settings.Acrylic = false
	end

	section:AddSlider("WindowTransparency", {
		Title = "Window Transparency",
		Description = "Adjusts the window transparency.",
		Default = 1,
		Min = 0,
		Max = 3,
		Rounding = 1,
		Callback = function(Value)
			Library:SetWindowTransparency(Value)
		end,
	})

	local defaultKey = Settings.MenuKeybind or (Library.MinimizeKey and Library.MinimizeKey.Name) or "LeftControl"
	local MenuKeybind = section:AddKeybind("MenuKeybind", {
		Title = "Minimize Bind",
		Default = defaultKey,
	})
	MenuKeybind:OnChanged(function()
		Settings.MenuKeybind = MenuKeybind.Value
		self:SaveSettings()
	end)
	Library.MinimizeKeybind = MenuKeybind
end

return InterfaceManager
