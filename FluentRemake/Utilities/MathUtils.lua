-- Utilities/MathUtils.lua
-- Shared math, rounding, and color parsing helpers.

local MathUtils = {}

function MathUtils.Round(number, factor)
	if factor == nil or factor <= 0 then
		return math.floor(number + 0.5)
	end
	local mult = 10 ^ factor
	return math.floor(number * mult + 0.5) / mult
end

function MathUtils.Map(value, inMin, inMax, outMin, outMax)
	if inMax == inMin then
		return outMin
	end
	return (value - inMin) * (outMax - outMin) / (inMax - inMin) + outMin
end

function MathUtils.ParseColor(value, fallback)
	if typeof(value) == "Color3" then
		return value
	end
	if type(value) == "string" then
		local hex = value:gsub("#", "")
		if #hex == 6 then
			local r = tonumber(hex:sub(1, 2), 16)
			local g = tonumber(hex:sub(3, 4), 16)
			local b = tonumber(hex:sub(5, 6), 16)
			if r and g and b then
				return Color3.fromRGB(r, g, b)
			end
		end
	end
	return fallback or Color3.fromRGB(170, 170, 170)
end

return MathUtils
