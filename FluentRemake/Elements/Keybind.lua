-- Elements/Keybind.lua
-- Keybind element with task.wait, Escape cancel, and clean listener lifecycle.

local UserInputService = game:GetService("UserInputService")
local Creator = require(script.Parent.Parent.Components.Creator)
local ElementBase = require(script.Parent.Parent.Components.ElementBase)

local Keybind = {}
Keybind.__type = "Keybind"

function Keybind.new(context, idx, config)
	assert(config and config.Title, "KeyBind - Missing Title")
	assert(config.Default ~= nil, "KeyBind - Missing default value.")

	local libraryRef = context.Library
	local New = Creator.New

	local obj = {
		Value = config.Default,
		Toggled = false,
		Mode = config.Mode or "Toggle",
		Type = "Keybind",
		Callback = config.Callback or function() end,
		ChangedCallback = config.ChangedCallback or function() end,
		Clicked = nil,
		Changed = nil,
	}

	local picking = false
	local pickConnBegan = nil
	local pickConnEnded = nil

	local keybindFrame = ElementBase(config.Title, config.Description, context.Container, true, config, context)
	local scope = keybindFrame.Scope

	obj.SetTitle = keybindFrame.SetTitle
	obj.SetDesc = keybindFrame.SetDesc
	obj.Visible = keybindFrame.Visible
	obj.Elements = keybindFrame

	local keybindDisplayLabel = New("TextLabel", {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
		Text = tostring(config.Default),
		TextColor3 = Color3.fromRGB(240, 240, 240),
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.new(0, 0, 0, 14),
		Position = UDim2.new(0, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		ThemeTag = { TextColor3 = "Text" },
	})

	local keybindDisplayFrame = New("TextButton", {
		Size = UDim2.fromOffset(0, 30),
		Position = UDim2.new(1, -10, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundTransparency = 0.9,
		Parent = keybindFrame.Frame,
		AutomaticSize = Enum.AutomaticSize.X,
		Text = "",
		ThemeTag = { BackgroundColor3 = "Keybind" },
	}, {
		New("UICorner", { CornerRadius = UDim.new(0, 5) }),
		New("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
		New("UIStroke", {
			Transparency = 0.5,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			ThemeTag = { Color = "InElementBorder" },
		}),
		keybindDisplayLabel,
	})

	local function clearPickListeners()
		if pickConnBegan then
			pickConnBegan:Disconnect()
			pickConnBegan = nil
		end
		if pickConnEnded then
			pickConnEnded:Disconnect()
			pickConnEnded = nil
		end
	end
	scope:AddTask(clearPickListeners)

	function obj:GetState()
		if UserInputService:GetFocusedTextBox() and obj.Mode ~= "Always" then
			return false
		end
		if obj.Mode == "Always" then
			return true
		elseif obj.Mode == "Hold" then
			if obj.Value == "None" then
				return false
			end
			if obj.Value == "MouseLeft" then
				return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
			elseif obj.Value == "MouseRight" then
				return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
			else
				local ok, keyCode = pcall(function()
					return Enum.KeyCode[obj.Value]
				end)
				if ok and keyCode then
					return UserInputService:IsKeyDown(keyCode)
				end
				return false
			end
		else
			return obj.Toggled
		end
	end

	function obj:SetValue(key, mode)
		key = key or obj.Value
		mode = mode or obj.Mode
		obj.Value = key
		obj.Mode = mode
		keybindDisplayLabel.Text = tostring(key)
	end

	function obj:OnClick(callback)
		obj.Clicked = callback
	end

	function obj:OnChanged(callback)
		obj.Changed = callback
		if callback then
			callback(obj.Value)
		end
	end

	function obj:DoClick()
		if libraryRef and libraryRef.SafeCallback then
			libraryRef:SafeCallback(obj.Callback, obj.Toggled)
			libraryRef:SafeCallback(obj.Clicked, obj.Toggled)
		end
	end

	function obj:Destroy()
		clearPickListeners()
		keybindFrame:Destroy()
		if libraryRef and libraryRef.Options and idx ~= nil then
			libraryRef.Options[idx] = nil
		end
	end

	scope:AddSignal(keybindDisplayFrame.InputBegan, function(input)
		if picking then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			picking = true
			keybindDisplayLabel.Text = "..."
			clearPickListeners()

			task.delay(0.15, function()
				if not picking or not keybindFrame.Frame.Parent then
					return
				end

				pickConnBegan = UserInputService.InputBegan:Connect(function(pickInput)
					local key = nil
					if pickInput.UserInputType == Enum.UserInputType.Keyboard then
						if pickInput.KeyCode == Enum.KeyCode.Escape then
							picking = false
							keybindDisplayLabel.Text = tostring(obj.Value)
							clearPickListeners()
							return
						end
						if pickInput.KeyCode ~= Enum.KeyCode.Unknown then
							key = pickInput.KeyCode.Name
						end
					elseif pickInput.UserInputType == Enum.UserInputType.MouseButton1 then
						key = "MouseLeft"
					elseif pickInput.UserInputType == Enum.UserInputType.MouseButton2 then
						key = "MouseRight"
					end

					if not key then
						return
					end

					if pickConnEnded then
						pickConnEnded:Disconnect()
					end
					pickConnEnded = UserInputService.InputEnded:Connect(function(endInput)
						local matched = (endInput.KeyCode.Name == key)
							or (key == "MouseLeft" and endInput.UserInputType == Enum.UserInputType.MouseButton1)
							or (key == "MouseRight" and endInput.UserInputType == Enum.UserInputType.MouseButton2)

						if matched then
							picking = false
							keybindDisplayLabel.Text = key
							obj.Value = key
							clearPickListeners()

							local emitted = (pickInput.KeyCode ~= Enum.KeyCode.Unknown) and pickInput.KeyCode or pickInput.UserInputType
							if libraryRef and libraryRef.SafeCallback then
								libraryRef:SafeCallback(obj.ChangedCallback, emitted)
								libraryRef:SafeCallback(obj.Changed, emitted)
							end
						end
					end)
				end)
			end)
		end
	end)

	scope:AddSignal(UserInputService.InputBegan, function(input, gameProcessed)
		if gameProcessed or picking or UserInputService:GetFocusedTextBox() then
			return
		end
		if obj.Mode == "Toggle" then
			local key = obj.Value
			if key == "MouseLeft" or key == "MouseRight" then
				if (key == "MouseLeft" and input.UserInputType == Enum.UserInputType.MouseButton1)
					or (key == "MouseRight" and input.UserInputType == Enum.UserInputType.MouseButton2)
				then
					obj.Toggled = not obj.Toggled
					obj:DoClick()
				end
			elseif input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode.Name == key then
				obj.Toggled = not obj.Toggled
				obj:DoClick()
			end
		end
	end)

	if libraryRef and libraryRef.Options and idx ~= nil then
		libraryRef.Options[idx] = obj
	end

	return obj
end

return Keybind
