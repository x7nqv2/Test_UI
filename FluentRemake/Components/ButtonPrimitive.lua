-- Components/ButtonPrimitive.lua
-- Reusable dialog/action button with hover motor and Cleanup scope.

local Creator = require(script.Parent.Creator)
local Cleanup = require(script.Parent.Parent.Core.Cleanup)

return function(parent, dialogCheck, libraryRef)
	dialogCheck = dialogCheck or false
	local scope = Cleanup.new()
	local New = Creator.New

	local Button = {
		Scope = scope,
	}

	Button.Title = New("TextLabel", {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
		TextColor3 = Color3.fromRGB(200, 200, 200),
		TextSize = 14,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ThemeTag = { TextColor3 = "Text" },
	})

	Button.HoverFrame = New("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ThemeTag = { BackgroundColor3 = "Hover" },
	}, {
		New("UICorner", { CornerRadius = UDim.new(0, 4) }),
	})

	Button.Frame = New("TextButton", {
		Size = UDim2.new(0, 0, 0, 32),
		Parent = parent,
		ThemeTag = { BackgroundColor3 = "DialogButton" },
	}, {
		New("UICorner", { CornerRadius = UDim.new(0, 4) }),
		New("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Transparency = 0.65,
			ThemeTag = { Color = "DialogButtonBorder" },
		}),
		Button.HoverFrame,
		Button.Title,
	}, scope)

	local _, SetTransparency = Creator.SpringMotor(1, Button.HoverFrame, "BackgroundTransparency", dialogCheck, false, libraryRef, scope)

	scope:AddSignal(Button.Frame.MouseEnter, function()
		SetTransparency(0.97)
	end)
	scope:AddSignal(Button.Frame.MouseLeave, function()
		SetTransparency(1)
	end)
	scope:AddSignal(Button.Frame.MouseButton1Down, function()
		SetTransparency(1)
	end)
	scope:AddSignal(Button.Frame.MouseButton1Up, function()
		SetTransparency(0.97)
	end)

	function Button:Destroy()
		scope:Destroy()
	end

	return Button
end
