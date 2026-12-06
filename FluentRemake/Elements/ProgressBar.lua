-- Elements/ProgressBar.lua
-- Animated ProgressBar element with Flipper Spring fill and :SetValue(val, max).

local Creator = require(script.Parent.Parent.Components.Creator)
local ElementBase = require(script.Parent.Parent.Components.ElementBase)
local Flipper = require(script.Parent.Parent.Core.Flipper)

local ProgressBar = {}
ProgressBar.__type = "ProgressBar"

function ProgressBar.new(context, idx, config)
	if type(idx) == "table" and config == nil then
		config = idx
	end
	assert(config and config.Title, "ProgressBar - Missing Title")

	local New = Creator.New
	local base = ElementBase(config.Title, config.Description, context.Container, false, config, context)
	local scope = base.Scope
	base.LabelHolder.Size = UDim2.new(1, -28, 0, 0)

	local minVal = tonumber(config.Min) or 0
	local maxVal = tonumber(config.Max) or 100
	if maxVal <= minVal then
		maxVal = minVal + 1
	end
	local suffix = config.Suffix ~= nil and tostring(config.Suffix) or "%"
	local currentVal = math.clamp(tonumber(config.Value or config.Default) or minVal, minVal, maxVal)

	local valueLabel = New("TextLabel", {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal),
		Text = "",
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 12),
		Size = UDim2.fromOffset(90, 16),
		BackgroundTransparency = 1,
		Parent = base.Frame,
		ThemeTag = { TextColor3 = "SubText" },
	})

	local fillThemeTag = config.Color and nil or { BackgroundColor3 = "Accent" }
	local fill = New("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = config.Color or Color3.fromRGB(76, 194, 255),
		ThemeTag = fillThemeTag,
	}, {
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})

	local track = New("Frame", {
		Size = UDim2.new(1, 0, 0, 6),
		BackgroundTransparency = 0.4,
		LayoutOrder = 10,
		Parent = base.LabelHolder,
		ThemeTag = { BackgroundColor3 = "SliderRail" },
	}, {
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		fill,
	})

	local motor = Flipper.SingleMotor.new((currentVal - minVal) / (maxVal - minVal))
	scope:Add(motor)
	scope:Add(motor:onStep(function(alpha)
		fill.Size = UDim2.fromScale(math.clamp(alpha, 0, 1), 1)
	end))

	local obj = {
		Type = "ProgressBar",
		Min = minVal,
		Max = maxVal,
		Value = currentVal,
		Elements = base,
		Scope = scope,
		Track = track,
	}

	local function updateDisplay(val)
		if suffix == "%" then
			local pct = math.floor((((val - obj.Min) / (obj.Max - obj.Min)) * 100) + 0.5)
			valueLabel.Text = tostring(pct) .. "%"
		else
			valueLabel.Text = tostring(math.floor(val * 10 + 0.5) / 10) .. " / " .. tostring(obj.Max) .. suffix
		end
	end

	function obj:SetValue(val, newMax)
		if type(newMax) == "number" and newMax > obj.Min then
			obj.Max = newMax
		end
		local clamped = math.clamp(tonumber(val) or obj.Min, obj.Min, obj.Max)
		obj.Value = clamped
		local ratio = (clamped - obj.Min) / (obj.Max - obj.Min)
		motor:setGoal(Flipper.Spring.new(ratio, { frequency = 6 }))
		updateDisplay(clamped)
	end

	function obj:SetTitle(text)
		base:SetTitle(text)
	end

	function obj:SetDesc(text)
		base:SetDesc(text)
	end

	function obj:Destroy()
		base:Destroy()
	end

	updateDisplay(currentVal)
	return obj
end

return ProgressBar
