-- init.lua
-- FluentRemake entry point: clean modular Library export with zero global pollution.

local Environment = require(script.Core.Environment)
local Logger = require(script.Core.Logger)
local MathUtils = require(script.Utilities.MathUtils)
local RichText = require(script.Utilities.RichText)
local Icons = require(script.Utilities.Icons)
local Localization = require(script.Localization.Translator)
local ThemeRegistry = require(script.Themes.ThemeRegistry)
local Presets = require(script.Themes.Presets)
local Acrylic = require(script.Services.Acrylic)
local SaveManager = require(script.Services.SaveManager)
local InterfaceManager = require(script.Services.InterfaceManager)
local Creator = require(script.Components.Creator)
local Tooltip = require(script.Components.Tooltip)
local NotificationModule = require(script.Components.Notification)
local WindowComponent = require(script.Components.Window)
local MinimizerComponent = require(script.Components.Minimizer)
local WatermarkComponent = require(script.Components.Watermark)

local ElementModules = {
	require(script.Elements.Button),
	require(script.Elements.Toggle),
	require(script.Elements.Dropdown),
	require(script.Elements.Paragraph),
	require(script.Elements.Slider),
	require(script.Elements.Keybind),
	require(script.Elements.Colorpicker),
	require(script.Elements.Input),
	require(script.Elements.Status),
	require(script.Elements.ProgressBar),
	require(script.Elements.Image),
}

local Library = {
	Version = "2.0.0",
	OpenFrames = {},
	Options = {},
	Themes = Presets.Names,
	Theme = "Dark",
	Language = Localization.GetLanguage(),
	Localization = Localization,
	Windows = {},
	ActiveNotifications = {},
	Window = nil,
	Unloaded = false,
	Creator = Creator,
	DialogOpen = false,
	UseAcrylic = false,
	Acrylic = false,
	Transparency = true,
	MinimizeKeybind = nil,
	MinimizeKey = Enum.KeyCode.LeftControl,
	NotificationTransparency = 1,
	MiniMessageToRichText = RichText.MiniMessageToRichText,
}

local GUI = Creator.New("ScreenGui", {
	Name = "FluentRemakeGUI",
	Parent = Environment.GetSafeGuiParent(),
})
Library.GUI = GUI
Environment.ProtectGui(GUI)

NotificationModule:Init(GUI, Library)
Tooltip:Init(GUI)

function Library:SafeCallback(func, ...)
	if type(func) ~= "function" then
		return
	end
	local success, err = pcall(func, ...)
	if not success then
		local errStr = tostring(err)
		local _, i = errStr:find(":%d+: ")
		Library:Notify({
			Title = "Interface",
			Content = "Callback error",
			SubContent = i and errStr:sub(i + 1) or errStr,
			Duration = 5,
		})
		Logger.Warn("Callback error: %s", errStr)
	end
end

function Library:Round(number, factor)
	return MathUtils.Round(number, factor)
end

function Library:GetIcon(name)
	return Icons.Get(name)
end

local Elements = {}
Elements.__index = Elements

for _, ElementModule in ipairs(ElementModules) do
	local typeName = ElementModule.__type
	Elements["Add" .. typeName] = function(self, idx, config)
		local context = {
			Container = self.Container,
			Type = self.Type,
			ScrollFrame = self.ScrollFrame,
			Library = Library,
			Window = self.Window or Library.Window,
		}
		if typeName == "Button" or typeName == "Paragraph" then
			return ElementModule.new(context, idx)
		end
		return ElementModule.new(context, idx, config)
	end
end

Library.Elements = Elements

function Library:CreateWindow(config)
	assert(config and config.Title, "Window - Missing Title")
	if Library.Window then
		Logger.Warn("You cannot create more than one window.")
		return Library.Window
	end

	Library.MinimizeKey = config.MinimizeKey or Enum.KeyCode.LeftControl
	Library.UseAcrylic = config.Acrylic or false
	Library.Acrylic = config.Acrylic or false
	Library.Theme = config.Theme or "Dark"

	if config.BackgroundImage == nil then
		config.BackgroundImage = "rbxassetid://13196113628"
	end
	if config.BackgroundTransparency == nil then
		config.BackgroundTransparency = 0.5
	end

	if Library.UseAcrylic then
		Acrylic.init()
	end

	local icon = config.Icon
	if not Environment.IsFisch then
		local resolved = Library:GetIcon(icon)
		if resolved then
			icon = resolved
		elseif icon == "" then
			icon = nil
		end
	elseif icon == "" then
		icon = nil
	end

	local window = WindowComponent({
		Parent = GUI,
		Size = config.Size,
		Title = config.Title,
		Icon = icon,
		Image = config.Image,
		BackgroundImage = config.BackgroundImage,
		BackgroundTransparency = config.BackgroundTransparency,
		BackgroundImageTransparency = config.BackgroundImageTransparency,
		SubTitle = config.SubTitle,
		TabWidth = config.TabWidth,
		DropdownsOutsideWindow = config.DropdownsOutsideWindow,
		Search = config.Search,
		UserInfoTitle = config.UserInfoTitle,
		UserInfo = config.UserInfo,
		UserInfoTop = config.UserInfoTop,
		UserInfoSubtitle = config.UserInfoSubtitle,
		UserInfoSubtitleColor = config.UserInfoSubtitleColor,
	}, Library, Elements)

	Library.Window = window
	table.insert(Library.Windows, window)
	InterfaceManager:SetTheme(Library.Theme)
	Library:SetTheme(Library.Theme)

	return window
end

function Library:CreateMinimizer(config)
	if self.Minimizer and self.Minimizer.Parent then
		return self.Minimizer
	end
	local controller = MinimizerComponent(config, Library.GUI or GUI, Library)
	self.MinimizerController = controller
	self.Minimizer = controller.Holder
	return controller.Holder
end

function Library:CreateWatermark(config)
	if self.WatermarkController and self.WatermarkController.Frame and self.WatermarkController.Frame.Parent then
		if type(config) == "table" and config.Visible ~= nil then
			self.WatermarkController:SetVisible(config.Visible)
		end
		return self.WatermarkController
	end
	local controller = WatermarkComponent(config, Library.GUI or GUI, Library)
	self.WatermarkController = controller
	self.Watermark = controller.Frame
	return controller
end

function Library:SetUIScale(scale)
	if Library.Window and Library.Window.SetScale then
		return Library.Window:SetScale(scale)
	end
	return scale
end

function Library:SetAccentColor(color)
	return ThemeRegistry.SetAccentOverride(color)
end

function Library:SetLanguage(langCode)
	local ok = Localization.SetLanguage(langCode)
	if ok then
		Library.Language = Localization.GetLanguage()
	end
	return ok
end

function Library:GetLanguage()
	return Localization.GetLanguage()
end

function Library:GetLanguages()
	return Localization.GetLanguages()
end

function Library:AddTranslations(langCode, dictTable, displayName)
	return Localization.AddTranslations(langCode, dictTable, displayName)
end

function Library:Translate(key, ...)
	return Localization.T(key, ...)
end

function Library:SetTheme(value)
	if Presets[value] then
		Library.Theme = value
		ThemeRegistry.SetTheme(value)
		if value == "Glass" then
			Library:SetWindowTransparency(0.9)
		end
	end
end

function Library:ToggleAcrylic(value)
	if Library.Window and Library.UseAcrylic then
		Library.Acrylic = value
		if Library.Window.AcrylicPaint and Library.Window.AcrylicPaint.Model then
			Library.Window.AcrylicPaint.Model.Transparency = value and 0.95 or 1
		end
	end
end

function Library:ToggleTransparency(value)
	if Library.Window and Library.Window.AcrylicPaint and Library.Window.AcrylicPaint.Frame then
		local bg = Library.Window.AcrylicPaint.Frame:FindFirstChild("Background")
		if bg then
			bg.BackgroundTransparency = value and 0.35 or 0
		end
	end
end

function Library:SetWindowTransparency(value)
	if Library.Window and Library.UseAcrylic then
		value = math.clamp(value, 0, 3)
		local paint = Library.Window.AcrylicPaint
		if not (paint and paint.Frame) then
			return
		end
		local bg = paint.Frame:FindFirstChild("Background")

		if Library.Theme == "Glass" then
			local glassTransparency = 0.8 + (value * 0.05)
			if value > 1 then
				glassTransparency = 0.85 + ((value - 1) * 0.04)
			end
			if value > 2 then
				glassTransparency = 0.93 + ((value - 2) * 0.04)
			end
			if paint.Model then
				paint.Model.Transparency = math.min(glassTransparency, 0.99)
			end

			local bgTransparency = 0.7 + (value * 0.08)
			if value > 1 then
				bgTransparency = 0.78 + ((value - 1) * 0.07)
			end
			if value > 2 then
				bgTransparency = 0.85 + ((value - 2) * 0.1)
			end
			if bg then
				bg.BackgroundTransparency = math.min(bgTransparency, 0.99)
			end

			Library.NotificationTransparency = value
			for _, notification in ipairs(Library.ActiveNotifications) do
				if notification and notification.ApplyTransparency then
					notification:ApplyTransparency()
				end
			end
		else
			if paint.Model then
				paint.Model.Transparency = 0.98
			end
			if bg then
				bg.BackgroundTransparency = value * 0.3
			end
		end
	end
end

function Library:Notify(config)
	return NotificationModule:New(config)
end

function Library:Destroy()
	Library.Unloaded = true
	if Library.MinimizerController then
		Library.MinimizerController:Destroy()
		Library.MinimizerController = nil
		Library.Minimizer = nil
	end
	if Library.WatermarkController then
		Library.WatermarkController:Destroy()
		Library.WatermarkController = nil
		Library.Watermark = nil
	end
	Tooltip:Destroy()
	if Library.Window then
		Library.Window:Destroy()
		Library.Window = nil
	end
	for _, notif in ipairs(Library.ActiveNotifications) do
		if notif and notif.Scope then
			notif.Scope:Destroy()
		end
	end
	Library.ActiveNotifications = {}
	Library.OpenFrames = {}
	Library.Options = {}
	Library.Windows = {}
	Acrylic.Destroy()
	Creator.Disconnect()
	if Library.GUI then
		Library.GUI:Destroy()
		Library.GUI = nil
	end
end

if getgenv then
	getgenv().Fluent = Library
end

return Library, SaveManager, InterfaceManager, Environment.Mobile
