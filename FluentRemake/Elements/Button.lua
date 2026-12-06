-- Elements/Button.lua
-- Button element with optional inline Safe Confirm mode (Confirm = true).

local Creator = require(script.Parent.Parent.Components.Creator)
local ElementBase = require(script.Parent.Parent.Components.ElementBase)
local Translator = require(script.Parent.Parent.Localization.Translator)

local Button = {}
Button.__type = "Button"

function Button.new(context, config)
	assert(config and config.Title, "Button - Missing Title")
	config.Callback = config.Callback or function() end

	local libraryRef = context.Library
	local buttonFrame = ElementBase(config.Title, config.Description, context.Container, true, config, context)
	local scope = buttonFrame.Scope

	local arrowIcon = Creator.New("ImageLabel", {
		Image = "rbxassetid://10709791437",
		Size = UDim2.fromOffset(16, 16),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		BackgroundTransparency = 1,
		Parent = buttonFrame.Frame,
		ThemeTag = { ImageColor3 = "Text" },
	})

	local function invokeCallback()
		if libraryRef and libraryRef.SafeCallback then
			libraryRef:SafeCallback(config.Callback)
		else
			pcall(config.Callback)
		end
	end

	local confirmMode = config.Confirm == true
	local customConfirmText = config.ConfirmText
	local confirmTimeout = tonumber(config.ConfirmTimeout) or 3
	local pendingConfirm = false
	local resetThread = nil
	local baseTitle = config.Title

	local function cancelConfirm()
		pendingConfirm = false
		if resetThread then
			pcall(task.cancel, resetThread)
			resetThread = nil
		end
		buttonFrame:SetTitle(baseTitle)
		arrowIcon.ImageColor3 = Color3.fromRGB(255, 255, 255)
	end

	if confirmMode then
		scope:Add(function()
			if resetThread then
				pcall(task.cancel, resetThread)
				resetThread = nil
			end
		end)
	end

	scope:AddSignal(buttonFrame.Frame.MouseButton1Click, function()
		if not confirmMode then
			invokeCallback()
			return
		end

		if not pendingConfirm then
			pendingConfirm = true
			buttonFrame:SetTitle(customConfirmText or Translator.T("Tap again to confirm"))
			arrowIcon.ImageColor3 = Color3.fromRGB(255, 190, 60)
			resetThread = task.delay(confirmTimeout, function()
				resetThread = nil
				if pendingConfirm then
					cancelConfirm()
				end
			end)
		else
			cancelConfirm()
			invokeCallback()
		end
	end)

	return buttonFrame
end

return Button
