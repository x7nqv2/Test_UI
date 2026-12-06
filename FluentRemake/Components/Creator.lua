-- Components/Creator.lua
-- Instance factory with automatic ThemeTag binding, RichText conversion, and Cleanup scope support.

local Flipper = require(script.Parent.Parent.Core.Flipper)
local Cleanup = require(script.Parent.Parent.Core.Cleanup)
local ThemeRegistry = require(script.Parent.Parent.Themes.ThemeRegistry)
local RichText = require(script.Parent.Parent.Utilities.RichText)

local Creator = {
	RootScope = Cleanup.new(),
	Themes = ThemeRegistry.Themes,
	DefaultProperties = {
		ScreenGui = {
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		},
		Frame = {
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderColor3 = Color3.new(0, 0, 0),
			BorderSizePixel = 0,
		},
		ScrollingFrame = {
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderColor3 = Color3.new(0, 0, 0),
			ScrollBarImageColor3 = Color3.new(0, 0, 0),
		},
		TextLabel = {
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderColor3 = Color3.new(0, 0, 0),
			Font = Enum.Font.SourceSans,
			Text = "",
			TextColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 1,
			TextSize = 14,
		},
		TextButton = {
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderColor3 = Color3.new(0, 0, 0),
			AutoButtonColor = false,
			Font = Enum.Font.SourceSans,
			Text = "",
			TextColor3 = Color3.new(0, 0, 0),
			TextSize = 14,
		},
		TextBox = {
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderColor3 = Color3.new(0, 0, 0),
			ClearTextOnFocus = false,
			Font = Enum.Font.SourceSans,
			Text = "",
			TextColor3 = Color3.new(0, 0, 0),
			TextSize = 14,
		},
		ImageLabel = {
			BackgroundTransparency = 1,
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderColor3 = Color3.new(0, 0, 0),
			BorderSizePixel = 0,
		},
		ImageButton = {
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderColor3 = Color3.new(0, 0, 0),
			AutoButtonColor = false,
		},
		CanvasGroup = {
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderColor3 = Color3.new(0, 0, 0),
			BorderSizePixel = 0,
		},
	},
}

function Creator.AddSignal(signal, callback, scope)
	local targetScope = scope or Creator.RootScope
	return targetScope:AddSignal(signal, callback)
end

function Creator.Disconnect()
	Creator.RootScope:Clean()
end

function Creator.GetThemeProperty(property)
	return ThemeRegistry.GetProperty(property)
end

function Creator.UpdateTheme()
	ThemeRegistry.UpdateAll()
end

function Creator.AddThemeObject(object, properties)
	return ThemeRegistry.RegisterObject(object, properties)
end

function Creator.OverrideTag(object, properties)
	ThemeRegistry.OverrideTag(object, properties)
end

local function applyMiniMessageIfPresent(object, props)
	if not (object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox")) then
		return
	end
	local text = object.Text
	if type(text) == "string" and RichText.HasMiniMessageTags(text) then
		object.Text = RichText.MiniMessageToRichText(text)
		if not (props and props.RichText == false) then
			object.RichText = true
		end
	end
end

function Creator.New(className, properties, children, scope)
	local object = Instance.new(className)

	for propName, defaultVal in pairs(Creator.DefaultProperties[className] or {}) do
		object[propName] = defaultVal
	end

	if properties then
		for propName, propVal in pairs(properties) do
			if propName ~= "ThemeTag" then
				object[propName] = propVal
			end
		end
	end

	applyMiniMessageIfPresent(object, properties)

	if children then
		for _, child in pairs(children) do
			if typeof(child) == "Instance" then
				child.Parent = object
			end
		end
	end

	if properties and properties.ThemeTag then
		ThemeRegistry.RegisterObject(object, properties.ThemeTag)
	end

	if scope then
		scope:Add(object)
	end

	return object
end

function Creator.SpringMotor(initial, instance, prop, ignoreDialogCheck, resetOnThemeChange, libraryRef, scope)
	ignoreDialogCheck = ignoreDialogCheck or false
	resetOnThemeChange = resetOnThemeChange or false

	local motor = Flipper.SingleMotor.new(initial)
	motor:onStep(function(value)
		if instance and instance.Parent ~= nil or typeof(instance) == "Instance" then
			instance[prop] = value
		end
	end)

	if resetOnThemeChange then
		ThemeRegistry.RegisterTransparencyMotor(motor)
	end

	if scope then
		scope:Add(motor)
	elseif typeof(instance) == "Instance" then
		instance.Destroying:Connect(function()
			motor:destroy()
		end)
	end

	local function setValue(value, ignore)
		ignore = ignore or false
		if not ignoreDialogCheck and not ignore then
			if prop == "BackgroundTransparency" and libraryRef and libraryRef.DialogOpen then
				return
			end
		end
		motor:setGoal(Flipper.Spring.new(value, { frequency = 8 }))
	end

	return motor, setValue
end

return Creator
