-- Elements/Button.lua
local Creator = require(script.Parent.Parent.Components.Creator)
local ElementBase = require(script.Parent.Parent.Components.ElementBase)

local Button = {}
Button.__type = "Button"

function Button.new(context, config)
	assert(config and config.Title, "Button - Missing Title")
	config.Callback = config.Callback or function() end

	local libraryRef = context.Library
	local buttonFrame = ElementBase(config.Title, config.Description, context.Container, true, config, context)
	local scope = buttonFrame.Scope

	Creator.New("ImageLabel", {
		Image = "rbxassetid://10709791437",
		Size = UDim2.fromOffset(16, 16),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		BackgroundTransparency = 1,
		Parent = buttonFrame.Frame,
		ThemeTag = { ImageColor3 = "Text" },
	})

	scope:AddSignal(buttonFrame.Frame.MouseButton1Click, function()
		if libraryRef and libraryRef.SafeCallback then
			libraryRef:SafeCallback(config.Callback)
		else
			pcall(config.Callback)
		end
	end)

	return buttonFrame
end

return Button
