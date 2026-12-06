-- Elements/Slider.lua
-- Slider with Mouse + Touch dragging and hover/tap-to-edit value box.

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")

local Creator = require(script.Parent.Parent.Components.Creator)
local ElementBase = require(script.Parent.Parent.Components.ElementBase)
local MathUtils = require(script.Parent.Parent.Utilities.MathUtils)

local Slider = {}
Slider.__type = "Slider"

function Slider.new(context, idx, config)
	assert(config and config.Title, "Slider - Missing Title.")
	assert(config.Default ~= nil, "Slider - Missing default value.")
	assert(config.Min ~= nil, "Slider - Missing minimum value.")
	assert(config.Max ~= nil, "Slider - Missing maximum value.")
	assert(config.Rounding ~= nil, "Slider - Missing rounding value.")

	local libraryRef = context.Library
	local New = Creator.New

	local obj = {
		Value = config.Default,
		Min = config.Min,
		Max = config.Max,
		Rounding = config.Rounding,
		Callback = config.Callback or function() end,
		Changed = nil,
		Type = "Slider",
	}

	local dragging = false
	local sliderFrame = ElementBase(config.Title, config.Description, context.Container, false, config, context)
	local scope = sliderFrame.Scope
	sliderFrame.DescLabel.Size = UDim2.new(1, -170, 0, 14)

	obj.Elements = sliderFrame
	obj.SetTitle = sliderFrame.SetTitle
	obj.SetDesc = sliderFrame.SetDesc
	obj.Visible = sliderFrame.Visible

	local sliderDot = New("ImageLabel", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, -7, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		Image = "http://www.roblox.com/asset/?id=12266946128",
		ThemeTag = { ImageColor3 = "Accent" },
	})

	local sliderRail = New("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(7, 0),
		Size = UDim2.new(1, -14, 1, 0),
	}, {
		sliderDot,
	})

	local sliderFill = New("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		ThemeTag = { BackgroundColor3 = "Accent" },
	}, {
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})

	local sliderDisplay = New("TextLabel", {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
		Text = "Value",
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Right,
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 100, 0, 14),
		Position = UDim2.new(0, -4, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		ThemeTag = { TextColor3 = "SubText" },
	})

	local sliderInput = New("TextBox", {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
		Text = "",
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		Size = UDim2.new(0, 28, 0, 14),
		Position = UDim2.new(0, -4, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		PlaceholderText = "Value",
		ClearTextOnFocus = false,
		Visible = true,
		TextWrapped = false,
		TextTransparency = 1,
		BackgroundTransparency = 1,
		ThemeTag = {
			TextColor3 = "SubText",
			BackgroundColor3 = "Element",
		},
	}, {
		New("UICorner", { CornerRadius = UDim.new(0, 3) }),
		New("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(0, 0, 0),
			Transparency = 1,
			Thickness = 1,
		}),
	})

	New("Frame", {
		Size = UDim2.new(1, 0, 0, 4),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		BackgroundTransparency = 0.4,
		Parent = sliderFrame.Frame,
		ThemeTag = { BackgroundColor3 = "SliderRail" },
	}, {
		New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		New("UISizeConstraint", { MaxSize = Vector2.new(150, math.huge) }),
		sliderDisplay,
		sliderInput,
		sliderFill,
		sliderRail,
	})

	local isHovering = false
	local inputVisible = false
	local currentWidthTween = nil

	local function calculateInputWidth(text)
		local textSize = TextService:GetTextSize(
			text or "0",
			12,
			Enum.Font.SourceSans,
			Vector2.new(1000, 14)
		)
		return math.clamp(textSize.X + 8, 25, 80)
	end

	local function updateInputWidth(text, animate)
		if currentWidthTween then
			currentWidthTween:Cancel()
			currentWidthTween = nil
		end
		local targetWidth = calculateInputWidth(text)
		if animate and math.abs(targetWidth - sliderInput.Size.X.Offset) > 0.5 then
			currentWidthTween = TweenService:Create(
				sliderInput,
				TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
				{ Size = UDim2.new(0, targetWidth, 0, 14) }
			)
			currentWidthTween:Play()
		else
			sliderInput.Size = UDim2.new(0, targetWidth, 0, 14)
		end
	end

	local function showInputBox()
		sliderDisplay.Visible = false
		sliderInput.Text = tostring(obj.Value)
		updateInputWidth(sliderInput.Text, false)
		inputVisible = true

		local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		TweenService:Create(sliderInput, tweenInfo, { TextTransparency = 0, BackgroundTransparency = 0.8 }):Play()
		local stroke = sliderInput:FindFirstChildOfClass("UIStroke")
		if stroke then
			TweenService:Create(stroke, tweenInfo, { Transparency = 0.7 }):Play()
		end
	end

	local function hideInputBox()
		local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
		TweenService:Create(sliderInput, tweenInfo, { TextTransparency = 1, BackgroundTransparency = 1 }):Play()
		local stroke = sliderInput:FindFirstChildOfClass("UIStroke")
		if stroke then
			TweenService:Create(stroke, tweenInfo, { Transparency = 1 }):Play()
		end
		task.delay(0.2, function()
			if not isHovering and not sliderInput:IsFocused() and sliderDisplay.Parent then
				sliderDisplay.Visible = true
				inputVisible = false
			end
		end)
	end

	scope:AddSignal(sliderFrame.Frame.MouseEnter, function()
		isHovering = true
		if not sliderInput:IsFocused() then
			showInputBox()
		end
	end)

	scope:AddSignal(sliderFrame.Frame.MouseLeave, function()
		isHovering = false
		if not sliderInput:IsFocused() and inputVisible then
			hideInputBox()
		end
	end)

	scope:AddSignal(sliderInput:GetPropertyChangedSignal("Text"), function()
		local text = sliderInput.Text
		local cleanText = text:gsub("[^%d%.%-]", "")
		if cleanText:find("%-") and cleanText:find("%-") ~= 1 then
			cleanText = cleanText:gsub("%-", "")
		end
		local dotCount = 0
		cleanText = cleanText:gsub("%.", function()
			dotCount = dotCount + 1
			return dotCount == 1 and "." or ""
		end)
		if cleanText ~= text then
			sliderInput.Text = cleanText
			return
		end
		if inputVisible or sliderInput:IsFocused() then
			updateInputWidth(cleanText, true)
		end
	end)

	scope:AddSignal(sliderInput.Focused, function()
		showInputBox()
	end)

	scope:AddSignal(sliderInput.FocusLost, function()
		local inputValue = tonumber(sliderInput.Text)
		if inputValue ~= nil then
			obj:SetValue(inputValue)
		else
			sliderInput.Text = tostring(obj.Value)
			updateInputWidth(sliderInput.Text, true)
		end
		if not isHovering then
			hideInputBox()
		end
	end)

	local function updateFromX(posX)
		local width = math.max(1, sliderRail.AbsoluteSize.X)
		local scale = math.clamp((posX - sliderRail.AbsolutePosition.X) / width, 0, 1)
		obj:SetValue(obj.Min + ((obj.Max - obj.Min) * scale))
	end

	scope:AddSignal(sliderDot.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
		end
	end)

	scope:AddSignal(sliderRail.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			updateFromX(input.Position.X)
		end
	end)

	scope:AddSignal(UserInputService.InputChanged, function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromX(input.Position.X)
		end
	end)

	scope:AddSignal(UserInputService.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	function obj:OnChanged(func)
		obj.Changed = func
		if func then
			func(obj.Value)
		end
	end

	function obj:SetValue(value)
		local range = obj.Max - obj.Min
		local clamped = math.clamp(value, obj.Min, obj.Max)
		obj.Value = MathUtils.Round(clamped, obj.Rounding)

		local alpha = range ~= 0 and ((obj.Value - obj.Min) / range) or 0
		sliderDot.Position = UDim2.new(alpha, -7, 0.5, 0)
		sliderFill.Size = UDim2.fromScale(alpha, 1)
		sliderDisplay.Text = tostring(obj.Value)

		if inputVisible or sliderInput:IsFocused() then
			sliderInput.Text = tostring(obj.Value)
			updateInputWidth(sliderInput.Text, not sliderInput:IsFocused())
		else
			sliderInput.Text = tostring(obj.Value)
		end

		if libraryRef and libraryRef.SafeCallback then
			libraryRef:SafeCallback(obj.Callback, obj.Value)
			libraryRef:SafeCallback(obj.Changed, obj.Value)
		end
	end

	function obj:Destroy()
		sliderFrame:Destroy()
		if libraryRef and libraryRef.Options and idx ~= nil then
			libraryRef.Options[idx] = nil
		end
	end

	obj:SetValue(config.Default)

	if libraryRef and libraryRef.Options and idx ~= nil then
		libraryRef.Options[idx] = obj
	end

	return obj
end

return Slider
