-- Themes/ThemeRegistry.lua
-- Weak-keyed theme registry with O(1) per-object registration and batch theme updates.

local Flipper = require(script.Parent.Parent.Core.Flipper)
local Presets = require(script.Parent.Presets)

local ThemeRegistry = {
	Themes = Presets,
	CurrentTheme = "Dark",
	AccentOverride = nil,
	Registry = setmetatable({}, { __mode = "k" }),
	TransparencyMotors = setmetatable({}, { __mode = "k" }),
}

function ThemeRegistry.SetTheme(themeName)
	if type(themeName) == "string" and ThemeRegistry.Themes[themeName] then
		ThemeRegistry.CurrentTheme = themeName
		ThemeRegistry.UpdateAll()
		return true
	end
	return false
end

function ThemeRegistry.SetAccentOverride(color)
	if color == nil or typeof(color) == "Color3" then
		ThemeRegistry.AccentOverride = color
		ThemeRegistry.UpdateAll()
		return true
	end
	return false
end

function ThemeRegistry.GetAccentOverride()
	return ThemeRegistry.AccentOverride
end

function ThemeRegistry.GetTheme()
	return ThemeRegistry.Themes[ThemeRegistry.CurrentTheme] or ThemeRegistry.Themes.Dark
end

function ThemeRegistry.GetProperty(property)
	if property == "Accent" and ThemeRegistry.AccentOverride ~= nil then
		return ThemeRegistry.AccentOverride
	end
	local theme = ThemeRegistry.GetTheme()
	if theme[property] ~= nil then
		return theme[property]
	end
	return ThemeRegistry.Themes.Dark[property]
end

function ThemeRegistry.ApplyToObject(object, properties)
	if not object or type(properties) ~= "table" then
		return
	end
	for prop, themeKey in pairs(properties) do
		local val = ThemeRegistry.GetProperty(themeKey)
		if val ~= nil then
			pcall(function()
				object[prop] = val
			end)
		end
	end
end

function ThemeRegistry.RegisterObject(object, properties)
	if not object or type(properties) ~= "table" then
		return object
	end
	ThemeRegistry.Registry[object] = properties
	ThemeRegistry.ApplyToObject(object, properties)

	if typeof(object) == "Instance" then
		object.Destroying:Connect(function()
			ThemeRegistry.Registry[object] = nil
		end)
	end

	return object
end

function ThemeRegistry.OverrideTag(object, properties)
	if not object or type(properties) ~= "table" then
		return
	end
	ThemeRegistry.Registry[object] = properties
	ThemeRegistry.ApplyToObject(object, properties)
end

function ThemeRegistry.RegisterTransparencyMotor(motor)
	if motor then
		ThemeRegistry.TransparencyMotors[motor] = true
	end
end

function ThemeRegistry.UpdateAll()
	if not ThemeRegistry.Themes[ThemeRegistry.CurrentTheme] then
		ThemeRegistry.CurrentTheme = "Dark"
	end

	for object, properties in pairs(ThemeRegistry.Registry) do
		if typeof(object) == "Instance" and object.Parent ~= nil or typeof(object) == "Instance" then
			ThemeRegistry.ApplyToObject(object, properties)
		else
			ThemeRegistry.Registry[object] = nil
		end
	end

	local transparency = ThemeRegistry.GetProperty("ElementTransparency")
	if transparency ~= nil then
		for motor in pairs(ThemeRegistry.TransparencyMotors) do
			if motor._destroyed then
				ThemeRegistry.TransparencyMotors[motor] = nil
			else
				motor:setGoal(Flipper.Instant.new(transparency))
			end
		end
	end
end

return ThemeRegistry
