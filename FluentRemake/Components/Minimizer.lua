-- Components/Minimizer.lua
-- Floating PC/Mobile minimizer button with unified Mouse+Touch drag and click-vs-drag threshold.

local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Creator = require(script.Parent.Creator)
local Assets = require(script.Parent.Assets)
local Acrylic = require(script.Parent.Parent.Services.Acrylic)
local Environment = require(script.Parent.Parent.Core.Environment)
local Cleanup = require(script.Parent.Parent.Core.Cleanup)

return function(config, parentGui, libraryRef)
	config = config or {}
	local scope = Cleanup.new()
	local New = Creator.New
	local isMobile = Environment.Mobile

	if parentGui then
		parentGui.DisplayOrder = math.max(parentGui.DisplayOrder or 0, 1000)
	end

	local iconAsset = Assets.MinimizerClose
	if type(config.Icon) == "string" and config.Icon ~= "" then
		local resolved = libraryRef and libraryRef:GetIcon(config.Icon)
		if resolved then
			iconAsset = resolved
		elseif config.Icon:match("^rbxassetid://%d+$") then
			iconAsset = config.Icon
		end
	end

	local useAcrylic = (config.Acrylic == true)
	local cornerRadius = tonumber(config.Corner)
	local backgroundTransparency = type(config.Transparency) == "number" and math.clamp(config.Transparency, 0, 1) or 0
	local draggable = (config.Draggable ~= false)

	local defaultPos = isMobile and UDim2.new(0.45, 0, 0.025, 0) or UDim2.new(0, 300, 0, 20)
	local holder = New("Frame", {
		Name = "FluentMinimizer",
		Parent = parentGui,
		Size = config.Size or UDim2.fromOffset(36, 36),
		Position = config.Position or defaultPos,
		BackgroundTransparency = 1,
		ZIndex = 999999999,
		Visible = (config.Visible ~= false),
	}, nil, scope)

	if useAcrylic then
		local miniAcrylic = Acrylic.AcrylicPaint(true)
		scope:Add(miniAcrylic)
		miniAcrylic.Frame.Parent = holder
		miniAcrylic.Frame.Size = UDim2.fromScale(1, 1)
		if miniAcrylic.AddParent then
			miniAcrylic.AddParent(holder)
		end

		local desiredCorner = UDim.new(0, cornerRadius or 0)
		for _, descendant in ipairs(miniAcrylic.Frame:GetDescendants()) do
			if descendant:IsA("UICorner") then
				descendant.CornerRadius = desiredCorner
			elseif descendant:IsA("ImageLabel") then
				descendant.Size = UDim2.fromScale(1, 1)
				descendant.Position = UDim2.new(0.5, 0, 0.5, 0)
				descendant.AnchorPoint = Vector2.new(0.5, 0.5)
			end
		end
	end

	local iconLabel = New("ImageLabel", {
		Name = "Icon",
		Image = iconAsset,
		Size = UDim2.new(0.8, 0, 0.8, 0),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		ThemeTag = { ImageColor3 = "Text" },
	}, {
		New("UIAspectRatioConstraint", {
			AspectRatio = 1,
			AspectType = Enum.AspectType.FitWithinMaxSize,
		}),
	})

	local button = New("TextButton", {
		Name = "MinimizeButton",
		Parent = holder,
		Size = UDim2.fromScale(1, 1),
		BorderSizePixel = 0,
		BackgroundTransparency = backgroundTransparency,
		AutoButtonColor = true,
		ZIndex = holder.ZIndex + 1,
		ThemeTag = { BackgroundColor3 = "Element" },
	}, {
		New("UICorner", { CornerRadius = UDim.new(0, cornerRadius or (isMobile and 12 or 14)) }),
		New("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Transparency = isMobile and 0.7 or 0.6,
			Thickness = isMobile and 1.5 or 2,
			ThemeTag = { Color = "ElementBorder" },
		}),
		iconLabel,
	})

	local dragging = false
	local movedEnough = false
	local dragStart = nil
	local startPos = nil

	if draggable then
		scope:AddSignal(button.InputBegan, function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				movedEnough = false
				dragStart = input.Position
				startPos = holder.Position
			end
		end)

		scope:AddSignal(UserInputService.InputChanged, function(input)
			if not dragging or not dragStart or not startPos then
				return
			end
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				local delta = input.Position - dragStart
				if delta.Magnitude > 5 then
					movedEnough = true
				end
				local cam = Workspace.CurrentCamera
				local viewport = cam and cam.ViewportSize or Vector2.new(1920, 1080)
				local size = holder.AbsoluteSize
				local newX = math.clamp(startPos.X.Offset + delta.X, 0, math.max(0, viewport.X - size.X))
				local newY = math.clamp(startPos.Y.Offset + delta.Y, 0, math.max(0, viewport.Y - size.Y))
				holder.Position = UDim2.fromOffset(newX, newY)
			end
		end)

		scope:AddSignal(UserInputService.InputEnded, function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = false
			end
		end)
	end

	scope:AddSignal(button.MouseButton1Click, function()
		if movedEnough then
			movedEnough = false
			return
		end
		if libraryRef and libraryRef.Window then
			libraryRef.Window:Minimize()
		end
	end)

	local controller = {
		Holder = holder,
		Button = button,
		Icon = iconLabel,
		Scope = scope,
	}

	function controller:SetMinimizedState(minimized)
		iconLabel.Image = minimized and Assets.MinimizerOpen or Assets.MinimizerClose
	end

	function controller:Destroy()
		scope:Destroy()
	end

	return controller
end
