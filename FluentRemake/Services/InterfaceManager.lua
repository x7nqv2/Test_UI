-- Services/InterfaceManager.lua
-- Interface settings manager (Theme, Acrylic, Transparency, MinimizeKeybind).

local HttpService = game:GetService("HttpService")
local Environment = require(script.Parent.Parent.Core.Environment)
local Translator = require(script.Parent.Parent.Localization.Translator)

local InterfaceManager = {
	Folder = "FluentSettings",
	Library = nil,
	Settings = {
		Theme = "Dark",
		Language = "en",
		Acrylic = true,
		Transparency = true,
		MenuKeybind = "LeftControl",
		UIScale = 1,
		ShowWatermark = false,
		AccentColor = nil,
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

	local initialLang = Settings.Language or "en"
	if Library.SetLanguage then
		Library:SetLanguage(initialLang)
	end

	local T = Translator.T
	local section = tab:AddSection(T("Interface"), "monitor")

	local InterfaceLanguage = section:AddDropdown("InterfaceLanguage", {
		Title = T("Language"),
		Description = T("Changes the interface language."),
		Values = Library.GetLanguages and Library:GetLanguages() or { "en", "vi" },
		Default = initialLang,
		Callback = function(Value)
			if Value and Library.SetLanguage then
				Library:SetLanguage(Value)
				Settings.Language = Value
				self:SaveSettings()
			end
		end,
	})
	InterfaceLanguage:SetValue(initialLang)

	local initialTheme = Settings.Theme or Library.Theme or "Dark"
	local InterfaceTheme = section:AddDropdown("InterfaceTheme", {
		Title = T("Theme"),
		Description = T("Changes the interface theme."),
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

	local initialScale = math.clamp(tonumber(Settings.UIScale) or 1, 0.6, 1.4)
	if Library.SetUIScale then
		Library:SetUIScale(initialScale)
	end
	section:AddSlider("InterfaceScale", {
		Title = "UI Scale",
		Description = "Resize the interface for Mobile or PC.",
		Default = initialScale,
		Min = 0.6,
		Max = 1.4,
		Rounding = 2,
		Callback = function(Value)
			if Library.SetUIScale then
				Library:SetUIScale(Value)
			end
			Settings.UIScale = Value
			self:SaveSettings()
		end,
	})

	if type(Settings.AccentColor) == "string" and Settings.AccentColor ~= "" then
		local ok, col = pcall(Color3.fromHex, Settings.AccentColor)
		if ok and typeof(col) == "Color3" and Library.SetAccentColor then
			Library:SetAccentColor(col)
		end
	end

	local initialAccent = Color3.fromRGB(76, 194, 255)
	if type(Settings.AccentColor) == "string" and Settings.AccentColor ~= "" then
		local ok, col = pcall(Color3.fromHex, Settings.AccentColor)
		if ok and typeof(col) == "Color3" then
			initialAccent = col
		end
	end

	local accentPicker = section:AddColorpicker("InterfaceAccent", {
		Title = "Custom Accent",
		Description = "Override the theme accent color.",
		Default = initialAccent,
		Callback = function(Value)
			if Library.SetAccentColor then
				Library:SetAccentColor(Value)
			end
			if typeof(Value) == "Color3" then
				Settings.AccentColor = Value:ToHex()
				self:SaveSettings()
			end
		end,
	})

	section:AddButton({
		Title = "Reset Accent Color",
		Description = "Restore the selected theme's default accent.",
		Callback = function()
			Settings.AccentColor = nil
			if Library.SetAccentColor then
				Library:SetAccentColor(nil)
			end
			self:SaveSettings()
			if accentPicker and accentPicker.SetValueRGB then
				accentPicker:SetValueRGB(Color3.fromRGB(76, 194, 255))
			end
		end,
	})

	if Library.CreateWatermark then
		if Settings.ShowWatermark then
			Library:CreateWatermark({ Visible = true })
		end
		section:AddToggle("InterfaceWatermark", {
			Title = "Floating Status HUD",
			Description = "Show draggable FPS/Ping watermark.",
			Default = Settings.ShowWatermark == true,
			Callback = function(Value)
				Settings.ShowWatermark = Value
				if Library.WatermarkController then
					Library.WatermarkController:SetVisible(Value)
				elseif Value then
					Library:CreateWatermark({ Visible = true })
				end
				self:SaveSettings()
			end,
		})
	end
end

return InterfaceManager
