-- Components/Textbox.lua
-- Reusable Textbox with focus indicator and horizontal cursor tracking.

local TextService = game:GetService("TextService")
local Creator = require(script.Parent.Creator)
local Cleanup = require(script.Parent.Parent.Core.Cleanup)

return function(parent, acrylic)
	acrylic = acrylic or false
	local scope = Cleanup.new()
	local New = Creator.New

	local Textbox = {
		Scope = scope,
	}

	Textbox.Input = New("TextBox", {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
		TextColor3 = Color3.fromRGB(200, 200, 200),
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromOffset(10, 0),
		ThemeTag = {
			TextColor3 = "Text",
			PlaceholderColor3 = "SubText",
		},
	})

	Textbox.Container = New("Frame", {
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Position = UDim2.new(0, 6, 0, 0),
		Size = UDim2.new(1, -12, 1, 0),
	}, {
		Textbox.Input,
	})

	Textbox.Indicator = New("Frame", {
		Size = UDim2.new(1, -4, 0, 1),
		Position = UDim2.new(0, 2, 1, 0),
		AnchorPoint = Vector2.new(0, 1),
		BackgroundTransparency = acrylic and 0.5 or 0,
		ThemeTag = {
			BackgroundColor3 = acrylic and "InputIndicator" or "DialogInputLine",
		},
	})

	Textbox.Frame = New("Frame", {
		Size = UDim2.new(0, 0, 0, 30),
		BackgroundTransparency = acrylic and 0.9 or 0,
		Parent = parent,
		ThemeTag = {
			BackgroundColor3 = acrylic and "Input" or "DialogInput",
		},
	}, {
		New("UICorner", { CornerRadius = UDim.new(0, 4) }),
		New("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Transparency = acrylic and 0.5 or 0.65,
			ThemeTag = {
				Color = acrylic and "InElementBorder" or "DialogButtonBorder",
			},
		}),
		Textbox.Indicator,
		Textbox.Container,
	}, scope)

	local function updateScroll()
		local PADDING = 2
		local reveal = Textbox.Container.AbsoluteSize.X

		if not Textbox.Input:IsFocused() or Textbox.Input.TextBounds.X <= reveal - 2 * PADDING then
			Textbox.Input.Position = UDim2.new(0, PADDING, 0, 0)
			return
		end

		local cursor = Textbox.Input.CursorPosition
		if cursor ~= -1 then
			local subtext = string.sub(Textbox.Input.Text, 1, cursor - 1)
			local width = TextService:GetTextSize(
				subtext,
				Textbox.Input.TextSize,
				Textbox.Input.Font,
				Vector2.new(math.huge, math.huge)
			).X

			local currentCursorPos = Textbox.Input.Position.X.Offset + width
			if currentCursorPos < PADDING then
				Textbox.Input.Position = UDim2.fromOffset(PADDING - width, 0)
			elseif currentCursorPos > reveal - PADDING - 1 then
				Textbox.Input.Position = UDim2.fromOffset(reveal - width - PADDING - 1, 0)
			end
		end
	end

	task.spawn(updateScroll)

	scope:AddSignal(Textbox.Input:GetPropertyChangedSignal("Text"), updateScroll)
	scope:AddSignal(Textbox.Input:GetPropertyChangedSignal("CursorPosition"), updateScroll)

	scope:AddSignal(Textbox.Input.Focused, function()
		updateScroll()
		Textbox.Indicator.Size = UDim2.new(1, -2, 0, 2)
		Textbox.Indicator.Position = UDim2.new(0, 1, 1, 0)
		Textbox.Indicator.BackgroundTransparency = 0
		Creator.OverrideTag(Textbox.Frame, { BackgroundColor3 = acrylic and "InputFocused" or "DialogHolder" })
		Creator.OverrideTag(Textbox.Indicator, { BackgroundColor3 = "InputIndicatorFocus" })
	end)

	scope:AddSignal(Textbox.Input.FocusLost, function()
		updateScroll()
		Textbox.Indicator.Size = UDim2.new(1, -4, 0, 1)
		Textbox.Indicator.Position = UDim2.new(0, 2, 1, 0)
		Textbox.Indicator.BackgroundTransparency = 0.5
		Creator.OverrideTag(Textbox.Frame, { BackgroundColor3 = acrylic and "Input" or "DialogInput" })
		Creator.OverrideTag(Textbox.Indicator, { BackgroundColor3 = acrylic and "InputIndicator" or "DialogInputLine" })
	end)

	function Textbox:Destroy()
		scope:Destroy()
	end

	return Textbox
end
