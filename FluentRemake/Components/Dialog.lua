-- Components/Dialog.lua
-- Modal dialog component with Cleanup scope.

local Creator = require(script.Parent.Creator)
local ButtonPrimitive = require(script.Parent.ButtonPrimitive)
local Cleanup = require(script.Parent.Parent.Core.Cleanup)

local Dialog = {}
Dialog.__index = Dialog

function Dialog.new(window, libraryRef)
	return setmetatable({
		Window = window,
		Library = libraryRef,
	}, Dialog)
end

function Dialog:Create()
	local scope = Cleanup.new()
	local New = Creator.New
	local libraryRef = self.Library

	local newDialog = {
		Buttons = 0,
		Scope = scope,
		_closed = false,
	}

	newDialog.TintFrame = New("TextButton", {
		Text = "",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 1,
		Parent = self.Window.Root,
		ZIndex = 50,
	}, {
		New("UICorner", { CornerRadius = UDim.new(0, 8) }),
	}, scope)

	local _, TintTransparency = Creator.SpringMotor(1, newDialog.TintFrame, "BackgroundTransparency", true, false, libraryRef, scope)

	newDialog.ButtonHolder = New("Frame", {
		Size = UDim2.new(1, -40, 1, -40),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1,
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, 10),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	newDialog.ButtonHolderFrame = New("Frame", {
		Size = UDim2.new(1, 0, 0, 70),
		Position = UDim2.new(0, 0, 1, -70),
		ThemeTag = { BackgroundColor3 = "DialogHolder" },
	}, {
		New("Frame", {
			Size = UDim2.new(1, 0, 0, 1),
			ThemeTag = { BackgroundColor3 = "DialogHolderLine" },
		}),
		newDialog.ButtonHolder,
	})

	newDialog.Title = New("TextLabel", {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
		Text = "Dialog",
		TextColor3 = Color3.fromRGB(240, 240, 240),
		TextSize = 22,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, -40, 0, 22),
		Position = UDim2.fromOffset(20, 25),
		BackgroundTransparency = 1,
		ThemeTag = { TextColor3 = "Text" },
	})

	newDialog.Scale = New("UIScale", { Scale = 1 })
	local _, Scale = Creator.SpringMotor(1.1, newDialog.Scale, "Scale", true, false, libraryRef, scope)

	newDialog.Root = New("CanvasGroup", {
		Size = UDim2.fromOffset(300, 165),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		GroupTransparency = 1,
		Parent = newDialog.TintFrame,
		ThemeTag = { BackgroundColor3 = "Dialog" },
	}, {
		New("UICorner", { CornerRadius = UDim.new(0, 8) }),
		New("UIStroke", {
			Transparency = 0.5,
			ThemeTag = { Color = "DialogBorder" },
		}),
		newDialog.Scale,
		newDialog.Title,
		newDialog.ButtonHolderFrame,
	})

	local _, RootTransparency = Creator.SpringMotor(1, newDialog.Root, "GroupTransparency", true, false, libraryRef, scope)

	function newDialog:Open()
		if libraryRef then
			libraryRef.DialogOpen = true
		end
		newDialog.Scale.Scale = 1.1
		TintTransparency(0.75)
		RootTransparency(0)
		Scale(1)
	end

	function newDialog:Close()
		if newDialog._closed then
			return
		end
		newDialog._closed = true
		if libraryRef then
			libraryRef.DialogOpen = false
		end
		TintTransparency(1)
		RootTransparency(1)
		Scale(1.1)
		local stroke = newDialog.Root:FindFirstChildOfClass("UIStroke")
		if stroke then
			stroke:Destroy()
		end
		task.delay(0.16, function()
			scope:Destroy()
		end)
	end

	function newDialog:Button(title, callback)
		newDialog.Buttons = newDialog.Buttons + 1
		title = title or "Button"
		callback = callback or function() end

		local button = ButtonPrimitive(newDialog.ButtonHolder, true, libraryRef)
		scope:Add(button)
		button.Title.Text = title

		for _, btn in ipairs(newDialog.ButtonHolder:GetChildren()) do
			if btn:IsA("TextButton") then
				btn.Size = UDim2.new(1 / newDialog.Buttons, -(((newDialog.Buttons - 1) * 10) / newDialog.Buttons), 0, 32)
			end
		end

		scope:AddSignal(button.Frame.MouseButton1Click, function()
			if libraryRef and libraryRef.SafeCallback then
				libraryRef:SafeCallback(callback)
			else
				pcall(callback)
			end
			pcall(function()
				newDialog:Close()
			end)
		end)

		return button
	end

	return newDialog
end

return Dialog
