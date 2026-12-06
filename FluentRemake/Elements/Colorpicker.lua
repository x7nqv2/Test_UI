-- Elements/Colorpicker.lua
-- Colorpicker with Mouse + Touch dragging via UserInputService (no RenderStepped busy loop).

local UserInputService = game:GetService("UserInputService")
local Creator = require(script.Parent.Parent.Components.Creator)
local ElementBase = require(script.Parent.Parent.Components.ElementBase)
local DialogModule = require(script.Parent.Parent.Components.Dialog)
local Textbox = require(script.Parent.Parent.Components.Textbox)
local MathUtils = require(script.Parent.Parent.Utilities.MathUtils)

local Colorpicker = {}
Colorpicker.__type = "Colorpicker"

function Colorpicker.new(context, idx, config)
	assert(config and config.Title, "Colorpicker - Missing Title")
	assert(config.Default ~= nil, "AddColorPicker: Missing default value.")

	local libraryRef = context.Library
	local windowRef = context.Window or (libraryRef and libraryRef.Window)
	local New = Creator.New

	local obj = {
		Value = config.Default,
		Transparency = config.Transparency or 0,
		Type = "Colorpicker",
		Title = type(config.Title) == "string" and config.Title or "Colorpicker",
		Callback = config.Callback or function() end,
		Changed = nil,
		Hue = 0,
		Sat = 0,
		Vib = 1,
	}

	function obj:SetHSVFromRGB(color)
		local h, s, v = Color3.toHSV(color)
		obj.Hue = h
		obj.Sat = s
		obj.Vib = v
	end

	obj:SetHSVFromRGB(obj.Value)

	local colorpickerFrame = ElementBase(config.Title, config.Description, context.Container, true, config, context)
	local scope = colorpickerFrame.Scope

	obj.SetTitle = colorpickerFrame.SetTitle
	obj.SetDesc = colorpickerFrame.SetDesc
	obj.Visible = colorpickerFrame.Visible
	obj.Elements = colorpickerFrame

	local displayFrameColor = New("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = obj.Value,
	}, {
		New("UICorner", { CornerRadius = UDim.new(0, 4) }),
	})

	New("ImageLabel", {
		Size = UDim2.fromOffset(26, 26),
		Position = UDim2.new(1, -10, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Parent = colorpickerFrame.Frame,
		Image = "http://www.roblox.com/asset/?id=14204231522",
		ImageTransparency = 0.45,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(40, 40),
	}, {
		New("UICorner", { CornerRadius = UDim.new(0, 4) }),
		displayFrameColor,
	})

	local function createColorDialog()
		if not windowRef then
			return
		end
		local dialog = DialogModule.new(windowRef, libraryRef):Create()
		local dScope = dialog.Scope
		dialog.Title.Text = obj.Title
		dialog.Root.Size = UDim2.fromOffset(430, 330)

		local hue, sat, vib = obj.Hue, obj.Sat, obj.Vib
		local transparency = obj.Transparency

		local function createInput()
			local box = Textbox(dialog.Root, false)
			dScope:Add(box)
			box.Frame.Size = UDim2.new(0, 90, 0, 32)
			return box
		end

		local function createInputLabel(text, pos)
			return New("TextLabel", {
				FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal),
				Text = text,
				TextColor3 = Color3.fromRGB(240, 240, 240),
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				Size = UDim2.new(1, 0, 0, 32),
				Position = pos,
				BackgroundTransparency = 1,
				Parent = dialog.Root,
				ThemeTag = { TextColor3 = "Text" },
			})
		end

		local function getRGB()
			local val = Color3.fromHSV(hue, sat, vib)
			return {
				R = math.floor(val.R * 255),
				G = math.floor(val.G * 255),
				B = math.floor(val.B * 255),
			}
		end

		local satCursor = New("ImageLabel", {
			Size = UDim2.new(0, 18, 0, 18),
			ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = "http://www.roblox.com/asset/?id=4805639000",
		})

		local satVibMap = New("ImageLabel", {
			Size = UDim2.fromOffset(180, 160),
			Position = UDim2.fromOffset(20, 55),
			Image = "rbxassetid://4155801252",
			BackgroundColor3 = obj.Value,
			BackgroundTransparency = 0,
			Parent = dialog.Root,
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 4) }),
			satCursor,
		})

		local oldColorFrame = New("Frame", {
			BackgroundColor3 = obj.Value,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = obj.Transparency,
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 4) }),
		})

		New("ImageLabel", {
			Image = "http://www.roblox.com/asset/?id=14204231522",
			ImageTransparency = 0.45,
			ScaleType = Enum.ScaleType.Tile,
			TileSize = UDim2.fromOffset(40, 40),
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(112, 220),
			Size = UDim2.fromOffset(88, 24),
			Parent = dialog.Root,
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 4) }),
			New("UIStroke", { Thickness = 2, Transparency = 0.75 }),
			oldColorFrame,
		})

		local dialogDisplayFrame = New("Frame", {
			BackgroundColor3 = obj.Value,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 0,
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 4) }),
		})

		New("ImageLabel", {
			Image = "http://www.roblox.com/asset/?id=14204231522",
			ImageTransparency = 0.45,
			ScaleType = Enum.ScaleType.Tile,
			TileSize = UDim2.fromOffset(40, 40),
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(20, 220),
			Size = UDim2.fromOffset(88, 24),
			Parent = dialog.Root,
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 4) }),
			New("UIStroke", { Thickness = 2, Transparency = 0.75 }),
			dialogDisplayFrame,
		})

		local sequenceTable = {}
		for c = 0, 1, 0.1 do
			table.insert(sequenceTable, ColorSequenceKeypoint.new(c, Color3.fromHSV(c, 1, 1)))
		end

		local hueDragHolder = New("Frame", {
			Size = UDim2.new(1, 0, 1, -10),
			Position = UDim2.fromOffset(0, 5),
			BackgroundTransparency = 1,
		})

		local hueDrag = New("ImageLabel", {
			Size = UDim2.fromOffset(14, 14),
			Image = "http://www.roblox.com/asset/?id=12266946128",
			Parent = hueDragHolder,
			ThemeTag = { ImageColor3 = "DialogInput" },
		})

		local hueSlider = New("Frame", {
			Size = UDim2.fromOffset(12, 190),
			Position = UDim2.fromOffset(210, 55),
			Parent = dialog.Root,
		}, {
			New("UICorner", { CornerRadius = UDim.new(1, 0) }),
			New("UIGradient", { Color = ColorSequence.new(sequenceTable), Rotation = 90 }),
			hueDragHolder,
		})

		local xCol = config.Transparency and 260 or 240
		local xLabel = config.Transparency and 360 or 340

		local hexInput = createInput()
		hexInput.Frame.Position = UDim2.fromOffset(xCol, 55)
		createInputLabel("Hex", UDim2.fromOffset(xLabel, 55))

		local redInput = createInput()
		redInput.Frame.Position = UDim2.fromOffset(xCol, 95)
		createInputLabel("Red", UDim2.fromOffset(xLabel, 95))

		local greenInput = createInput()
		greenInput.Frame.Position = UDim2.fromOffset(xCol, 135)
		createInputLabel("Green", UDim2.fromOffset(xLabel, 135))

		local blueInput = createInput()
		blueInput.Frame.Position = UDim2.fromOffset(xCol, 175)
		createInputLabel("Blue", UDim2.fromOffset(xLabel, 175))

		local alphaInput, transparencySlider, transparencyDrag, transparencyColor
		if config.Transparency then
			alphaInput = createInput()
			alphaInput.Frame.Position = UDim2.fromOffset(260, 215)
			createInputLabel("Alpha", UDim2.fromOffset(360, 215))

			local tDragHolder = New("Frame", {
				Size = UDim2.new(1, 0, 1, -10),
				Position = UDim2.fromOffset(0, 5),
				BackgroundTransparency = 1,
			})
			transparencyDrag = New("ImageLabel", {
				Size = UDim2.fromOffset(14, 14),
				Image = "http://www.roblox.com/asset/?id=12266946128",
				Parent = tDragHolder,
				ThemeTag = { ImageColor3 = "DialogInput" },
			})
			transparencyColor = New("Frame", {
				Size = UDim2.fromScale(1, 1),
			}, {
				New("UIGradient", {
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(1, 1),
					}),
					Rotation = 270,
				}),
				New("UICorner", { CornerRadius = UDim.new(1, 0) }),
			})
			transparencySlider = New("Frame", {
				Size = UDim2.fromOffset(12, 190),
				Position = UDim2.fromOffset(230, 55),
				Parent = dialog.Root,
				BackgroundTransparency = 1,
			}, {
				New("UICorner", { CornerRadius = UDim.new(1, 0) }),
				New("ImageLabel", {
					Image = "http://www.roblox.com/asset/?id=14204231522",
					ImageTransparency = 0.45,
					ScaleType = Enum.ScaleType.Tile,
					TileSize = UDim2.fromOffset(40, 40),
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
				}, {
					New("UICorner", { CornerRadius = UDim.new(1, 0) }),
				}),
				transparencyColor,
				tDragHolder,
			})
		end

		local function display()
			satVibMap.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
			hueDrag.Position = UDim2.new(0, -1, hue, -6)
			satCursor.Position = UDim2.new(sat, 0, 1 - vib, 0)
			dialogDisplayFrame.BackgroundColor3 = Color3.fromHSV(hue, sat, vib)

			local rgb = getRGB()
			hexInput.Input.Text = "#" .. Color3.fromHSV(hue, sat, vib):ToHex()
			redInput.Input.Text = tostring(rgb.R)
			greenInput.Input.Text = tostring(rgb.G)
			blueInput.Input.Text = tostring(rgb.B)

			if config.Transparency and transparencyColor and transparencyDrag and alphaInput then
				transparencyColor.BackgroundColor3 = Color3.fromHSV(hue, sat, vib)
				dialogDisplayFrame.BackgroundTransparency = transparency
				transparencyDrag.Position = UDim2.new(0, -1, 1 - transparency, -6)
				alphaInput.Input.Text = tostring(MathUtils.Round((1 - transparency) * 100, 0)) .. "%"
			end
		end

		dScope:AddSignal(hexInput.Input.FocusLost, function(enter)
			if enter then
				local ok, result = pcall(Color3.fromHex, hexInput.Input.Text)
				if ok and typeof(result) == "Color3" then
					hue, sat, vib = Color3.toHSV(result)
				end
			end
			display()
		end)

		local function bindRGBInput(inputObj, channel)
			dScope:AddSignal(inputObj.Input.FocusLost, function(enter)
				if enter then
					local num = tonumber(inputObj.Input.Text)
					if num and num >= 0 and num <= 255 then
						local rgb = getRGB()
						rgb[channel] = math.floor(num)
						hue, sat, vib = Color3.toHSV(Color3.fromRGB(rgb.R, rgb.G, rgb.B))
					end
				end
				display()
			end)
		end

		bindRGBInput(redInput, "R")
		bindRGBInput(greenInput, "G")
		bindRGBInput(blueInput, "B")

		if config.Transparency and alphaInput then
			dScope:AddSignal(alphaInput.Input.FocusLost, function(enter)
				if enter then
					local num = tonumber((alphaInput.Input.Text:gsub("%%", "")))
					if num and num >= 0 and num <= 100 then
						transparency = 1 - num * 0.01
					end
				end
				display()
			end)
		end

		local activePicker = nil

		local function updatePickerAt(pos)
			if activePicker == "SatVib" then
				local minX = satVibMap.AbsolutePosition.X
				local w = math.max(1, satVibMap.AbsoluteSize.X)
				local minY = satVibMap.AbsolutePosition.Y
				local h = math.max(1, satVibMap.AbsoluteSize.Y)
				sat = math.clamp((pos.X - minX) / w, 0, 1)
				vib = 1 - math.clamp((pos.Y - minY) / h, 0, 1)
				display()
			elseif activePicker == "Hue" then
				local minY = hueSlider.AbsolutePosition.Y
				local h = math.max(1, hueSlider.AbsoluteSize.Y)
				hue = math.clamp((pos.Y - minY) / h, 0, 1)
				display()
			elseif activePicker == "Alpha" and transparencySlider then
				local minY = transparencySlider.AbsolutePosition.Y
				local h = math.max(1, transparencySlider.AbsoluteSize.Y)
				transparency = 1 - math.clamp((pos.Y - minY) / h, 0, 1)
				display()
			end
		end

		dScope:AddSignal(satVibMap.InputBegan, function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				activePicker = "SatVib"
				updatePickerAt(input.Position)
			end
		end)

		dScope:AddSignal(hueSlider.InputBegan, function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				activePicker = "Hue"
				updatePickerAt(input.Position)
			end
		end)

		if config.Transparency and transparencySlider then
			dScope:AddSignal(transparencySlider.InputBegan, function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					activePicker = "Alpha"
					updatePickerAt(input.Position)
				end
			end)
		end

		dScope:AddSignal(UserInputService.InputChanged, function(input)
			if activePicker and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				updatePickerAt(input.Position)
			end
		end)

		dScope:AddSignal(UserInputService.InputEnded, function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				activePicker = nil
			end
		end)

		display()

		dialog:Button("Done", function()
			obj:SetValue({ hue, sat, vib }, transparency)
		end)
		dialog:Button("Cancel")
		dialog:Open()
	end

	function obj:Display()
		obj.Value = Color3.fromHSV(obj.Hue, obj.Sat, obj.Vib)
		displayFrameColor.BackgroundColor3 = obj.Value
		displayFrameColor.BackgroundTransparency = obj.Transparency

		if libraryRef and libraryRef.SafeCallback then
			libraryRef:SafeCallback(obj.Callback, obj.Value)
			libraryRef:SafeCallback(obj.Changed, obj.Value)
		end
	end

	function obj:SetValue(hsv, transparency)
		local color = Color3.fromHSV(hsv[1], hsv[2], hsv[3])
		obj.Transparency = transparency or 0
		obj:SetHSVFromRGB(color)
		obj:Display()
	end

	function obj:SetValueRGB(color, transparency)
		obj.Transparency = transparency or 0
		obj:SetHSVFromRGB(color)
		obj:Display()
	end

	function obj:OnChanged(func)
		obj.Changed = func
		if func then
			func(obj.Value)
		end
	end

	function obj:Destroy()
		colorpickerFrame:Destroy()
		if libraryRef and libraryRef.Options and idx ~= nil then
			libraryRef.Options[idx] = nil
		end
	end

	scope:AddSignal(colorpickerFrame.Frame.MouseButton1Click, function()
		createColorDialog()
	end)

	obj:Display()

	if libraryRef and libraryRef.Options and idx ~= nil then
		libraryRef.Options[idx] = obj
	end

	return obj
end

return Colorpicker
