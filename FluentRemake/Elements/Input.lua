-- Elements/Input.lua
local ElementBase = require(script.Parent.Parent.Components.ElementBase)
local Textbox = require(script.Parent.Parent.Components.Textbox)

local Input = {}
Input.__type = "Input"

function Input.new(context, idx, config)
	assert(config and config.Title, "Input - Missing Title")
	local libraryRef = context.Library

	local obj = {
		Value = config.Default or "",
		Numeric = config.Numeric or false,
		Finished = config.Finished or false,
		Callback = config.Callback or function() end,
		Changed = nil,
		Type = "Input",
	}

	local inputFrame = ElementBase(config.Title, config.Description, context.Container, false, config, context)
	local scope = inputFrame.Scope

	obj.SetTitle = inputFrame.SetTitle
	obj.SetDesc = inputFrame.SetDesc
	obj.Visible = inputFrame.Visible
	obj.Elements = inputFrame

	local textbox = Textbox(inputFrame.Frame, true)
	scope:Add(textbox)
	textbox.Frame.Position = UDim2.new(1, -10, 0.5, 0)
	textbox.Frame.AnchorPoint = Vector2.new(1, 0.5)
	textbox.Frame.Size = UDim2.fromOffset(160, 30)
	textbox.Input.Text = config.Default or ""
	textbox.Input.PlaceholderText = config.Placeholder or ""

	local box = textbox.Input

	function obj:SetValue(text)
		text = tostring(text or "")
		if config.MaxLength and #text > config.MaxLength then
			text = text:sub(1, config.MaxLength)
		end

		if obj.Numeric and #text > 0 and not tonumber(text) then
			text = obj.Value
		end

		obj.Value = text
		if box.Text ~= text then
			box.Text = text
		end

		if libraryRef and libraryRef.SafeCallback then
			libraryRef:SafeCallback(obj.Callback, obj.Value)
			libraryRef:SafeCallback(obj.Changed, obj.Value)
		end
	end

	if obj.Finished then
		scope:AddSignal(box.FocusLost, function(enter)
			if enter then
				obj:SetValue(box.Text)
			end
		end)
	else
		scope:AddSignal(box:GetPropertyChangedSignal("Text"), function()
			obj:SetValue(box.Text)
		end)
	end

	function obj:OnChanged(func)
		obj.Changed = func
		if func then
			func(obj.Value)
		end
	end

	function obj:Destroy()
		inputFrame:Destroy()
		if libraryRef and libraryRef.Options and idx ~= nil then
			libraryRef.Options[idx] = nil
		end
	end

	if libraryRef and libraryRef.Options and idx ~= nil then
		libraryRef.Options[idx] = obj
	end

	return obj
end

return Input
