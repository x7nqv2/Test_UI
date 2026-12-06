-- Elements/Status.lua
-- Live Status Card element with colored indicator dot and :SetStatus(text, colorOrPreset).

local Creator = require(script.Parent.Parent.Components.Creator)
local ElementBase = require(script.Parent.Parent.Components.ElementBase)

local STATUS_COLORS = {
	success = Color3.fromRGB(60, 210, 110),
	green = Color3.fromRGB(60, 210, 110),
	warning = Color3.fromRGB(245, 190, 65),
	yellow = Color3.fromRGB(245, 190, 65),
	error = Color3.fromRGB(235, 80, 80),
	red = Color3.fromRGB(235, 80, 80),
	info = Color3.fromRGB(80, 175, 255),
	blue = Color3.fromRGB(80, 175, 255),
	idle = Color3.fromRGB(145, 145, 155),
	gray = Color3.fromRGB(145, 145, 155),
}

local function resolveColor(colorOrPreset)
	if typeof(colorOrPreset) == "Color3" then
		return colorOrPreset
	end
	if type(colorOrPreset) == "string" then
		return STATUS_COLORS[colorOrPreset:lower()] or STATUS_COLORS.info
	end
	return STATUS_COLORS.idle
end

local Status = {}
Status.__type = "Status"

function Status.new(context, idx, config)
	if type(idx) == "table" and config == nil then
		config = idx
	end
	assert(config and config.Title, "Status - Missing Title")

	local New = Creator.New
	local base = ElementBase(config.Title, config.Description, context.Container, false, config, context)
	base.DescLabel.Size = UDim2.new(1, -150, 0, 14)

	local dot = New("Frame", {
		Size = UDim2.fromOffset(8, 8),
		BackgroundColor3 = resolveColor(config.Color or config.Preset or "idle"),
		LayoutOrder = 1,
	}, {
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})

	local statusLabel = New("TextLabel", {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal),
		Text = tostring(config.Status or config.Value or "Idle"),
		TextSize = 12,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 20),
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		ThemeTag = { TextColor3 = "Text" },
	})

	New("Frame", {
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 24),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		BackgroundTransparency = 0.88,
		Parent = base.Frame,
		ThemeTag = { BackgroundColor3 = "DropdownFrame" },
	}, {
		New("UICorner", { CornerRadius = UDim.new(0, 6) }),
		New("UIStroke", {
			Transparency = 0.6,
			ThemeTag = { Color = "InElementBorder" },
		}),
		New("UIPadding", {
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 8),
		}),
		New("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		dot,
		statusLabel,
	})

	local obj = {
		Type = "Status",
		Value = statusLabel.Text,
		Elements = base,
		Scope = base.Scope,
	}

	function obj:SetStatus(text, colorOrPreset)
		local str = tostring(text or "")
		obj.Value = str
		statusLabel.Text = str
		if colorOrPreset ~= nil then
			dot.BackgroundColor3 = resolveColor(colorOrPreset)
		end
	end

	function obj:SetColor(colorOrPreset)
		dot.BackgroundColor3 = resolveColor(colorOrPreset)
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

	return obj
end

return Status
