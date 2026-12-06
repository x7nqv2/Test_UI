-- Elements/Toggle.lua
local TweenService = game:GetService("TweenService")
local Creator = require(script.Parent.Parent.Components.Creator)
local ElementBase = require(script.Parent.Parent.Components.ElementBase)

local Toggle = {}
Toggle.__type = "Toggle"

function Toggle.new(context, idx, config)
	assert(config and config.Title, "Toggle - Missing Title")
	local libraryRef = context.Library
	local New = Creator.New

	local obj = {
		Value = config.Default and true or false,
		Callback = config.Callback or function() end,
		Changed = nil,
		Type = "Toggle",
	}

	local toggleFrame = ElementBase(config.Title, config.Description, context.Container, true, config, context)
	local scope = toggleFrame.Scope
	toggleFrame.DescLabel.Size = UDim2.new(1, -54, 0, 14)

	obj.SetTitle = toggleFrame.SetTitle
	obj.SetDesc = toggleFrame.SetDesc
	obj.Visible = toggleFrame.Visible
	obj.Elements = toggleFrame

	local toggleCircle = New("ImageLabel", {
		AnchorPoint = Vector2.new(0, 0.5),
		Size = UDim2.fromOffset(14, 14),
		Position = UDim2.new(0, 2, 0.5, 0),
		Image = "http://www.roblox.com/asset/?id=12266946128",
		ImageTransparency = 0.5,
		ThemeTag = { ImageColor3 = "ToggleSlider" },
	})

	local toggleBorder = New("UIStroke", {
		Transparency = 0.5,
		ThemeTag = { Color = "ToggleSlider" },
	})

	local toggleSlider = New("Frame", {
		Size = UDim2.fromOffset(36, 18),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Parent = toggleFrame.Frame,
		BackgroundTransparency = 1,
		ThemeTag = { BackgroundColor3 = "Accent" },
	}, {
		New("UICorner", { CornerRadius = UDim.new(0, 9) }),
		toggleBorder,
		toggleCircle,
	})

	function obj:OnChanged(func)
		obj.Changed = func
		if func then
			func(obj.Value)
		end
	end

	function obj:SetValue(value)
		value = not not value
		obj.Value = value

		Creator.OverrideTag(toggleBorder, { Color = obj.Value and "Accent" or "ToggleSlider" })
		Creator.OverrideTag(toggleCircle, { ImageColor3 = obj.Value and "ToggleToggled" or "ToggleSlider" })

		TweenService:Create(
			toggleCircle,
			TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
			{ Position = UDim2.new(0, obj.Value and 19 or 2, 0.5, 0) }
		):Play()

		TweenService:Create(
			toggleSlider,
			TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
			{ BackgroundTransparency = obj.Value and 0.45 or 1 }
		):Play()

		toggleCircle.ImageTransparency = obj.Value and 0 or 0.5

		if libraryRef and libraryRef.SafeCallback then
			libraryRef:SafeCallback(obj.Callback, obj.Value)
			libraryRef:SafeCallback(obj.Changed, obj.Value)
		end
	end

	function obj:Destroy()
		toggleFrame:Destroy()
		if libraryRef and libraryRef.Options and idx ~= nil then
			libraryRef.Options[idx] = nil
		end
	end

	scope:AddSignal(toggleFrame.Frame.MouseButton1Click, function()
		obj:SetValue(not obj.Value)
	end)

	obj:SetValue(obj.Value)

	if libraryRef and libraryRef.Options and idx ~= nil then
		libraryRef.Options[idx] = obj
	end

	return obj
end

return Toggle
