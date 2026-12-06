-- Elements/Dropdown.lua
-- Dropdown with Single/Multi select, Search, OpenToRight, outside-click close, and Cleanup scope.

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Creator = require(script.Parent.Parent.Components.Creator)
local Assets = require(script.Parent.Parent.Components.Assets)
local ElementBase = require(script.Parent.Parent.Components.ElementBase)
local Flipper = require(script.Parent.Parent.Core.Flipper)
local Translator = require(script.Parent.Parent.Localization.Translator)

local Dropdown = {}
Dropdown.__type = "Dropdown"

function Dropdown.new(context, idx, config)
	assert(config and config.Title, "Dropdown - Missing Title")
	local libraryRef = context.Library
	local windowRef = context.Window or (libraryRef and libraryRef.Window)
	local New = Creator.New

	local windowDropdownsOutside = windowRef and windowRef.DropdownsOutsideWindow == true or false

	local obj = {
		Values = config.Values or {},
		Value = config.Default,
		Multi = config.Multi,
		Buttons = {},
		Opened = false,
		Type = "Dropdown",
		Callback = config.Callback or function() end,
		Changed = nil,
		Search = (config.Search == nil) and true or (config.Search and true or false),
		KeepSearch = config.KeepSearch == true,
		OpenToRight = windowDropdownsOutside,
		SavedY = nil,
	}

	if obj.Multi and config.AllowNull then
		obj.Value = {}
	elseif obj.Multi and type(obj.Value) ~= "table" then
		obj.Value = {}
	end

	local dropdownFrame = ElementBase(config.Title, config.Description, context.Container, false, config, context)
	local scope = dropdownFrame.Scope
	dropdownFrame.DescLabel.Size = UDim2.new(1, -170, 0, 14)

	obj.SetTitle = dropdownFrame.SetTitle
	obj.SetDesc = dropdownFrame.SetDesc
	obj.Visible = dropdownFrame.Visible
	obj.Elements = dropdownFrame

	local dropdownDisplay = New("TextLabel", {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
		Text = "",
		TextColor3 = Color3.fromRGB(240, 240, 240),
		TextSize = 14,
		AutomaticSize = Enum.AutomaticSize.Y,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, -40, 0.5, 0),
		Position = UDim2.new(0, 8, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ThemeTag = { TextColor3 = "Text" },
	})

	local initialRotation = 180
	local openRotation = windowDropdownsOutside and -90 or 0
	local closeRotation = 180

	local dropdownIco = New("ImageLabel", {
		Image = "rbxassetid://10709790948",
		Size = UDim2.fromOffset(16, 16),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		BackgroundTransparency = 1,
		Rotation = initialRotation,
		ThemeTag = { ImageColor3 = "SubText" },
	})

	local dropdownInner = New("TextButton", {
		Size = UDim2.fromOffset(160, 30),
		Position = UDim2.new(1, -10, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundTransparency = 0.9,
		Parent = dropdownFrame.Frame,
		Text = "",
		ThemeTag = { BackgroundColor3 = "DropdownFrame" },
	}, {
		New("UICorner", { CornerRadius = UDim.new(0, 5) }),
		New("UIStroke", {
			Transparency = 0.5,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			ThemeTag = { Color = "InElementBorder" },
		}),
		dropdownIco,
		dropdownDisplay,
	})

	local dropdownListLayout = New("UIListLayout", {
		Padding = UDim.new(0, 3),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})

	local dropdownScrollFrame = New("ScrollingFrame", {
		Size = UDim2.new(1, -5, 1, -10),
		Position = UDim2.fromOffset(5, 5),
		BackgroundTransparency = 1,
		BottomImage = "rbxassetid://6889812791",
		MidImage = "rbxassetid://6889812721",
		TopImage = "rbxassetid://6276641225",
		ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255),
		ScrollBarImageTransparency = 0.75,
		ScrollBarThickness = 5,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromScale(0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
	}, {
		dropdownListLayout,
	})

	local searchBar, searchBox
	if obj.Search then
		searchBar = New("Frame", {
			Size = UDim2.new(1, -10, 0, 28),
			Position = UDim2.fromOffset(5, 5),
			BackgroundTransparency = 0.7,
			BackgroundColor3 = Color3.fromRGB(20, 20, 20),
			ThemeTag = { BackgroundColor3 = "Element" },
			ZIndex = 24,
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 4) }),
		})

		searchBox = New("TextBox", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
			TextColor3 = Color3.fromRGB(200, 200, 200),
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -36, 1, 0),
			Position = UDim2.new(0, 8, 0, 0),
			PlaceholderText = "Search...",
			PlaceholderColor3 = Color3.fromRGB(120, 120, 120),
			ClearTextOnFocus = false,
			Text = "",
			Parent = searchBar,
			ThemeTag = { TextColor3 = "Text", PlaceholderColor3 = "SubText" },
			ZIndex = 24,
		})
		Translator.BindProperty(searchBox, "PlaceholderText", "Search...")

		New("ImageLabel", {
			Size = UDim2.fromOffset(16, 16),
			Position = UDim2.new(1, -13, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = Assets.Search,
			Parent = searchBar,
			ImageTransparency = 0.3,
			ZIndex = 25,
			ThemeTag = { ImageColor3 = "SubText" },
		})

		dropdownScrollFrame.Position = UDim2.fromOffset(5, 38)
		dropdownScrollFrame.Size = UDim2.new(1, -5, 1, -43)
	end

	local showControls = obj.Multi and config.ShowControls ~= false
	local multiBar
	if showControls then
		local topY = obj.Search and 37 or 5
		multiBar = New("Frame", {
			Size = UDim2.new(1, -10, 0, 24),
			Position = UDim2.fromOffset(5, topY),
			BackgroundTransparency = 1,
			ZIndex = 24,
		}, {
			New("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, 6),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
		})

		local selectAllBtn = New("TextButton", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal),
			Text = "Select All",
			TextSize = 11,
			Size = UDim2.new(0.5, -3, 1, 0),
			BackgroundTransparency = 0.7,
			LayoutOrder = 1,
			Parent = multiBar,
			ZIndex = 24,
			ThemeTag = {
				BackgroundColor3 = "Element",
				TextColor3 = "Text",
			},
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 4) }),
		})
		Translator.BindProperty(selectAllBtn, "Text", "Select All")

		local clearAllBtn = New("TextButton", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal),
			Text = "Clear",
			TextSize = 11,
			Size = UDim2.new(0.5, -3, 1, 0),
			BackgroundTransparency = 0.7,
			LayoutOrder = 2,
			Parent = multiBar,
			ZIndex = 24,
			ThemeTag = {
				BackgroundColor3 = "Element",
				TextColor3 = "SubText",
			},
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 4) }),
		})
		Translator.BindProperty(clearAllBtn, "Text", "Clear")

		scope:AddSignal(selectAllBtn.MouseButton1Click, function()
			local nextVal = {}
			for _, v in ipairs(obj.Values) do
				nextVal[v] = true
			end
			obj:SetActiveValues(nextVal)
		end)

		scope:AddSignal(clearAllBtn.MouseButton1Click, function()
			obj:SetActiveValues({})
		end)

		local scrollTop = topY + 28
		dropdownScrollFrame.Position = UDim2.fromOffset(5, scrollTop)
		dropdownScrollFrame.Size = UDim2.new(1, -5, 1, -(scrollTop + 5))
	end

	local dropdownHolderFrame = New("Frame", {
		Size = UDim2.fromScale(1, 0.6),
		ThemeTag = { BackgroundColor3 = "DropdownHolder" },
	}, {
		searchBar,
		multiBar,
		dropdownScrollFrame,
		New("UICorner", { CornerRadius = UDim.new(0, 7) }),
		New("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			ThemeTag = { Color = "DropdownBorder" },
		}),
		New("ImageLabel", {
			BackgroundTransparency = 1,
			Image = "http://www.roblox.com/asset/?id=5554236805",
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(23, 23, 277, 277),
			Size = UDim2.fromScale(1, 1) + UDim2.fromOffset(30, 30),
			Position = UDim2.fromOffset(-15, -15),
			ImageColor3 = Color3.fromRGB(0, 0, 0),
			ImageTransparency = 0.1,
		}),
	})

	local dropdownHolderCanvas = New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(170, 300),
		Parent = libraryRef and libraryRef.GUI or nil,
		Visible = false,
		ZIndex = 25,
	}, {
		dropdownHolderFrame,
		New("UISizeConstraint", { MinSize = Vector2.new(170, 0) }),
	}, scope)

	if libraryRef and libraryRef.OpenFrames then
		table.insert(libraryRef.OpenFrames, dropdownHolderCanvas)
		scope:AddTask(function()
			for i, f in ipairs(libraryRef.OpenFrames) do
				if f == dropdownHolderCanvas then
					table.remove(libraryRef.OpenFrames, i)
					break
				end
			end
		end)
	end

	local listSizeX = 0

	local function recalculateCanvasSize()
		dropdownScrollFrame.CanvasSize = UDim2.fromOffset(0, dropdownListLayout.AbsoluteContentSize.Y)
	end

	local function recalculateListSize()
		if not dropdownHolderCanvas or not dropdownHolderFrame then
			return
		end
		local visibleCount = 0
		for _, element in ipairs(dropdownScrollFrame:GetChildren()) do
			if not element:IsA("UIListLayout") and element.Visible then
				visibleCount = visibleCount + 1
			end
		end
		local itemHeight = 32
		local padding = 3
		local searchHeight = obj.Search and 38 or 0
		local controlsHeight = showControls and 28 or 0
		local innerMargins = 10
		local estimated = (visibleCount > 0) and (visibleCount * itemHeight + (visibleCount - 1) * padding + innerMargins + searchHeight + controlsHeight) or (innerMargins + searchHeight + controlsHeight)
		local targetHeight = math.min(estimated, 392)
		local canvasWidth = math.max(170, listSizeX > 0 and (listSizeX + 20) or 170)
		dropdownHolderCanvas.Size = UDim2.fromOffset(canvasWidth, targetHeight)
		dropdownHolderFrame.Size = UDim2.fromScale(1, 1)
	end

	local function recalculateListPosition()
		if not dropdownHolderCanvas or not dropdownInner then
			return
		end
		local cam = Workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local dropdownX = dropdownInner.AbsolutePosition.X
		local dropdownY = dropdownInner.AbsolutePosition.Y
		local dropdownHeight = dropdownInner.AbsoluteSize.Y
		local canvasWidth = dropdownHolderCanvas.AbsoluteSize.X
		local canvasHeight = dropdownHolderCanvas.AbsoluteSize.Y

		local windowRoot = windowRef and windowRef.Root
		local targetX = dropdownX - 1
		local useFixedY = false

		if windowRoot then
			local windowX = windowRoot.AbsolutePosition.X
			local windowRight = windowX + windowRoot.AbsoluteSize.X
			if obj.OpenToRight then
				targetX = windowRight + 5
				if obj.SavedY == nil then
					obj.SavedY = dropdownY
				end
				useFixedY = true
			elseif dropdownX + canvasWidth - 1 > windowRight then
				targetX = math.max(windowX + 5, windowRight - canvasWidth - 5)
				obj.SavedY = nil
			end
		elseif dropdownX + canvasWidth - 1 > vp.X then
			targetX = math.max(5, vp.X - canvasWidth - 5)
		end

		targetX = math.clamp(targetX, 5, math.max(5, vp.X - canvasWidth - 5))

		local targetY
		if useFixedY and windowRoot then
			local windowY = windowRoot.AbsolutePosition.Y
			local windowHeight = windowRoot.AbsoluteSize.Y
			targetY = (windowY + windowHeight / 2) - canvasHeight / 2
			targetY = math.clamp(targetY, math.max(5, windowY + 5), math.max(5, math.min(vp.Y, windowY + windowHeight) - canvasHeight - 5))
		else
			local spaceBelow = vp.Y - (dropdownY + dropdownHeight)
			local spaceAbove = dropdownY
			if canvasHeight <= spaceBelow or spaceBelow >= spaceAbove then
				targetY = math.min(vp.Y - canvasHeight - 5, dropdownY + dropdownHeight + 5)
			else
				targetY = math.max(5, dropdownY - canvasHeight - 5)
			end
		end

		dropdownHolderCanvas.Position = UDim2.fromOffset(targetX, targetY)
	end

	if obj.Search and searchBox then
		local filterToken = 0
		scope:AddSignal(searchBox:GetPropertyChangedSignal("Text"), function()
			filterToken = filterToken + 1
			local myToken = filterToken
			task.delay(0.02, function()
				if myToken ~= filterToken or not dropdownScrollFrame.Parent then
					return
				end
				local text = (searchBox.Text or ""):lower()
				for _, element in ipairs(dropdownScrollFrame:GetChildren()) do
					if not element:IsA("UIListLayout") then
						local lbl = element:FindFirstChild("ButtonLabel")
						local value = lbl and lbl.Text or ""
						element.Visible = (text == "") or (value:lower():find(text, 1, true) ~= nil)
					end
				end
				recalculateCanvasSize()
				recalculateListSize()
				recalculateListPosition()
			end)
		end)
	end

	recalculateListPosition()
	recalculateListSize()
	recalculateCanvasSize()

	if windowRef and windowRef.Root then
		scope:AddSignal(windowRef.Root:GetPropertyChangedSignal("AbsolutePosition"), function()
			if obj.Opened then
				obj.SavedY = nil
				recalculateListPosition()
			end
		end)
		scope:AddSignal(windowRef.Root:GetPropertyChangedSignal("AbsoluteSize"), function()
			if obj.Opened then
				recalculateListPosition()
			end
		end)
	end
	if not obj.OpenToRight then
		scope:AddSignal(dropdownInner:GetPropertyChangedSignal("AbsolutePosition"), recalculateListPosition)
	end

	scope:AddSignal(dropdownListLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		recalculateCanvasSize()
		recalculateListSize()
		recalculateListPosition()
	end)

	scope:AddSignal(dropdownInner.MouseButton1Click, function()
		if obj.Opened then
			obj:Close()
		else
			obj:Open()
		end
	end)

	scope:AddSignal(UserInputService.InputBegan, function(input)
		if not obj.Opened then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			local pos = input.Position
			local hPos, hSize = dropdownHolderFrame.AbsolutePosition, dropdownHolderFrame.AbsoluteSize
			local iPos, iSize = dropdownInner.AbsolutePosition, dropdownInner.AbsoluteSize

			local inHolder = pos.X >= hPos.X and pos.X <= hPos.X + hSize.X and pos.Y >= hPos.Y and pos.Y <= hPos.Y + hSize.Y
			local inInner = pos.X >= iPos.X and pos.X <= iPos.X + iSize.X and pos.Y >= iPos.Y and pos.Y <= iPos.Y + iSize.Y
			if not inHolder and not inInner then
				obj:Close()
			end
		end
	end)

	function obj:Open()
		if obj.Opened then
			return
		end
		obj.Opened = true
		if obj.OpenToRight then
			obj.SavedY = nil
		end
		if libraryRef and libraryRef.OpenFrames then
			for _, frame in ipairs(libraryRef.OpenFrames) do
				if frame ~= dropdownHolderCanvas and frame.Visible then
					frame.Visible = false
				end
			end
		end
		if searchBox and not obj.KeepSearch then
			searchBox.Text = ""
		end
		dropdownHolderCanvas.Visible = true
		recalculateListPosition()
		recalculateListSize()
		recalculateCanvasSize()

		dropdownHolderFrame.Size = UDim2.fromScale(1, 0.85)
		TweenService:Create(
			dropdownHolderFrame,
			TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			{ Size = UDim2.fromScale(1, 1) }
		):Play()
		TweenService:Create(
			dropdownIco,
			TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			{ Rotation = openRotation }
		):Play()
	end

	function obj:Close()
		if not obj.Opened then
			return
		end
		obj.Opened = false
		obj.SavedY = nil
		dropdownHolderFrame.Size = UDim2.fromScale(1, 1)
		dropdownHolderCanvas.Visible = false
		TweenService:Create(
			dropdownIco,
			TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			{ Rotation = closeRotation }
		):Play()
		obj:Display()
		for _, element in ipairs(dropdownScrollFrame:GetChildren()) do
			if not element:IsA("UIListLayout") then
				element.Visible = true
			end
		end
	end

	function obj:Display()
		local str = ""
		if config.Multi then
			for _, value in ipairs(obj.Values) do
				if obj.Value[value] then
					str = str .. tostring(value) .. ", "
				end
			end
			str = str:sub(1, math.max(0, #str - 2))
		else
			str = obj.Value ~= nil and tostring(obj.Value) or ""
		end
		dropdownDisplay.Text = (str == "" and "--" or str)
	end

	function obj:GetActiveValues()
		if config.Multi then
			local t = {}
			for value, bool in pairs(obj.Value) do
				if bool then
					table.insert(t, value)
				end
			end
			return t
		end
		return obj.Value and 1 or 0
	end

	function obj:SetActiveValues(value)
		obj.Value = value
		if libraryRef and libraryRef.SafeCallback then
			libraryRef:SafeCallback(obj.Callback, obj.Value)
			libraryRef:SafeCallback(obj.Changed, obj.Value)
		end
		obj:BuildDropdownList()
	end

	function obj:BuildDropdownList()
		local buttons = {}
		for _, element in ipairs(dropdownScrollFrame:GetChildren()) do
			if not element:IsA("UIListLayout") then
				element:Destroy()
			end
		end

		for _, value in ipairs(obj.Values) do
			local itemTable = {}
			local buttonSelector = New("Frame", {
				Size = UDim2.fromOffset(4, 14),
				BackgroundColor3 = Color3.fromRGB(76, 194, 255),
				Position = UDim2.fromOffset(-1, 16),
				AnchorPoint = Vector2.new(0, 0.5),
				ThemeTag = { BackgroundColor3 = "Accent" },
			}, {
				New("UICorner", { CornerRadius = UDim.new(0, 2) }),
			})

			local buttonLabel = New("TextLabel", {
				FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
				Text = tostring(value),
				TextColor3 = Color3.fromRGB(200, 200, 200),
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.fromOffset(10, 0),
				Name = "ButtonLabel",
				ThemeTag = { TextColor3 = "Text" },
			})

			local button = New("TextButton", {
				Size = UDim2.new(1, -5, 0, 32),
				BackgroundTransparency = 1,
				ZIndex = 23,
				Text = "",
				Parent = dropdownScrollFrame,
				ThemeTag = { BackgroundColor3 = "DropdownOption" },
			}, {
				buttonSelector,
				buttonLabel,
				New("UICorner", { CornerRadius = UDim.new(0, 6) }),
			})

			local selected = config.Multi and (obj.Value[value] == true) or (obj.Value == value)
			local _, setBackTransparency = Creator.SpringMotor(1, button, "BackgroundTransparency", false, false, libraryRef)
			local _, setSelTransparency = Creator.SpringMotor(1, buttonSelector, "BackgroundTransparency", false, false, libraryRef)
			local selectorSizeMotor = Flipper.SingleMotor.new(6)

			selectorSizeMotor:onStep(function(val)
				if buttonSelector and buttonSelector.Parent then
					buttonSelector.Size = UDim2.fromOffset(4, val)
				end
			end)
			button.Destroying:Connect(function()
				selectorSizeMotor:destroy()
			end)

			button.MouseEnter:Connect(function()
				setBackTransparency(selected and 0.85 or 0.89)
			end)
			button.MouseLeave:Connect(function()
				setBackTransparency(selected and 0.89 or 1)
			end)
			button.MouseButton1Down:Connect(function()
				setBackTransparency(0.92)
			end)
			button.MouseButton1Up:Connect(function()
				setBackTransparency(selected and 0.85 or 0.89)
			end)

			function itemTable:UpdateButton()
				if config.Multi then
					selected = obj.Value[value] == true
					setBackTransparency(selected and 0.89 or 1)
				else
					selected = obj.Value == value
					setBackTransparency(selected and 0.89 or 1)
				end
				selectorSizeMotor:setGoal(Flipper.Spring.new(selected and 14 or 6, { frequency = 6 }))
				setSelTransparency(selected and 0 or 1)
			end

			button.Activated:Connect(function()
				local trySelect = not selected
				if not config.Multi and obj:GetActiveValues() == 1 and not trySelect and not config.AllowNull then
					return
				end

				if config.Multi then
					selected = trySelect
					obj.Value[value] = selected and true or nil
				else
					selected = trySelect
					obj.Value = selected and value or nil
					for _, other in pairs(buttons) do
						other:UpdateButton()
					end
				end

				itemTable:UpdateButton()
				obj:Display()

				if libraryRef and libraryRef.SafeCallback then
					libraryRef:SafeCallback(obj.Callback, obj.Value)
					libraryRef:SafeCallback(obj.Changed, obj.Value)
				end
			end)

			itemTable:UpdateButton()
			buttons[button] = itemTable
		end

		listSizeX = 0
		for button in pairs(buttons) do
			local lbl = button:FindFirstChild("ButtonLabel")
			if lbl and lbl.TextBounds.X > listSizeX then
				listSizeX = lbl.TextBounds.X
			end
		end
		listSizeX = math.max(150, listSizeX + 40)

		obj:Display()
		recalculateCanvasSize()
		recalculateListSize()
	end

	function obj:SetValues(newValues)
		if newValues then
			obj.Values = newValues
		end
		obj:BuildDropdownList()
	end

	function obj:OnChanged(func)
		obj.Changed = func
		if func then
			func(obj.Value)
		end
	end

	function obj:SetValue(val)
		if obj.Multi then
			local nTable = {}
			if type(val) == "table" then
				for value, bool in pairs(val) do
					if bool and table.find(obj.Values, value) then
						nTable[value] = true
					end
				end
			end
			obj.Value = nTable
		else
			if val == nil then
				obj.Value = nil
			elseif table.find(obj.Values, val) then
				obj.Value = val
			end
		end

		obj:BuildDropdownList()
		if libraryRef and libraryRef.SafeCallback then
			libraryRef:SafeCallback(obj.Callback, obj.Value)
			libraryRef:SafeCallback(obj.Changed, obj.Value)
		end
	end

	function obj:Destroy()
		dropdownFrame:Destroy()
		if libraryRef and libraryRef.Options and idx ~= nil then
			libraryRef.Options[idx] = nil
		end
	end

	local defaults = {}
	if type(config.Default) == "string" then
		local found = table.find(obj.Values, config.Default)
		if found then
			table.insert(defaults, found)
		end
	elseif type(config.Default) == "table" then
		for _, value in ipairs(config.Default) do
			local found = table.find(obj.Values, value)
			if found then
				table.insert(defaults, found)
			end
		end
	elseif type(config.Default) == "number" and obj.Values[config.Default] ~= nil then
		table.insert(defaults, config.Default)
	end

	if #defaults > 0 then
		for _, index in ipairs(defaults) do
			if config.Multi then
				obj.Value[obj.Values[index]] = true
			else
				obj.Value = obj.Values[index]
				break
			end
		end
	end

	obj:BuildDropdownList()
	obj:Display()

	if libraryRef and libraryRef.Options and idx ~= nil then
		libraryRef.Options[idx] = obj
	end

	return obj
end

return Dropdown
