-- Components/Window.lua
-- Responsive Window container with Drag, Resize (Mouse + Touch), Search, UserInfo, and Cleanup scope.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Creator = require(script.Parent.Creator)
local Assets = require(script.Parent.Assets)
local TitleBar = require(script.Parent.TitleBar)
local DialogModule = require(script.Parent.Dialog)
local TabModule = require(script.Parent.Tab)
local Acrylic = require(script.Parent.Parent.Services.Acrylic)
local SearchService = require(script.Parent.Parent.Services.SearchService)
local Flipper = require(script.Parent.Parent.Core.Flipper)
local Cleanup = require(script.Parent.Parent.Core.Cleanup)
local Environment = require(script.Parent.Parent.Core.Environment)
local MathUtils = require(script.Parent.Parent.Utilities.MathUtils)
local Translator = require(script.Parent.Parent.Localization.Translator)

local Spring = Flipper.Spring.new
local Instant = Flipper.Instant.new

return function(config, libraryRef, elementsMetatable)
	local scope = Cleanup.new()
	local New = Creator.New

	local requestedSize = config.Size or UDim2.fromOffset(580, 460)
	local Window = {
		Scope = scope,
		Library = libraryRef,
		Minimized = false,
		Maximized = false,
		Size = requestedSize,
		CurrentPos = 0,
		TabWidth = config.TabWidth or 160,
		Position = UDim2.fromOffset(0, 0),
		DropdownsOutsideWindow = config.DropdownsOutsideWindow == true,
		SearchService = SearchService.new(),
		OpenDropdowns = {},
	}
	scope:Add(Window.SearchService)

	local dragging = false
	local dragInput = nil
	local dragMousePos = nil
	local dragStartPos = nil
	local resizing = false
	local resizeStartPos = nil
	local resizeStartSize = nil
	local minimizeNotified = false

	local function getViewportSize()
		local cam = Workspace.CurrentCamera
		return cam and cam.ViewportSize or Vector2.new(1280, 720)
	end

	local function clampWindowSize(sizeX, sizeY)
		local vp = getViewportSize()
		local minW = math.min(470, math.max(300, vp.X - 24))
		local minH = math.min(380, math.max(260, vp.Y - 24))
		local maxW = math.max(minW, vp.X - 12)
		local maxH = math.max(minH, vp.Y - 12)
		return math.clamp(sizeX, minW, maxW), math.clamp(sizeY, minH, maxH)
	end

	do
		local cw, ch = clampWindowSize(Window.Size.X.Offset, Window.Size.Y.Offset)
		Window.Size = UDim2.fromOffset(cw, ch)
	end

	Window.AcrylicPaint = Acrylic.AcrylicPaint(libraryRef and libraryRef.UseAcrylic or false)
	scope:Add(Window.AcrylicPaint)

	local function centerWindow()
		local vp = getViewportSize()
		local x = math.max(0, (vp.X - Window.Size.X.Offset) / 2)
		local y = math.max(0, (vp.Y - Window.Size.Y.Offset) / 2)
		Window.Position = UDim2.fromOffset(math.floor(x), math.floor(y))
		if Window.Root then
			Window.Root.Position = Window.Position
		end
	end

	local Selector = New("Frame", {
		Size = UDim2.fromOffset(4, 0),
		BackgroundColor3 = Color3.fromRGB(76, 194, 255),
		Position = UDim2.fromOffset(0, 45),
		AnchorPoint = Vector2.new(0, 0.5),
		ZIndex = 1,
		ThemeTag = { BackgroundColor3 = "Accent" },
	}, {
		New("UICorner", { CornerRadius = UDim.new(0, 9) }),
	})

	local ResizeStartFrame = New("Frame", {
		Size = UDim2.fromOffset(22, 22),
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -22, 1, -22),
	})

	Window.ShowSearch = (config.Search == nil) and true or (config.Search and true or false)

	local imageAsset = config.Image
	local hasImage = type(imageAsset) == "string" and imageAsset ~= ""
	local imageSize = math.max(32, Window.TabWidth - 24)
	local topOffset = 0

	local ImageFrame = hasImage and New("ImageLabel", {
		Size = UDim2.new(0, imageSize, 0, imageSize),
		Position = UDim2.new(0.5, 0, 0, topOffset),
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 1,
		Image = imageAsset,
		ZIndex = 5,
		Visible = true,
	}, {
		New("UICorner", { CornerRadius = UDim.new(0, 6) }),
	}) or nil

	Window.HasImage = hasImage
	Window.ImageFrame = ImageFrame
	Window.ImageSize = imageSize
	Window.TopOffset = topOffset

	local searchOffset = hasImage and (imageSize + 10 + topOffset) or topOffset
	local searchHeight = 28

	local tabHolderTop
	if hasImage then
		tabHolderTop = Window.ShowSearch and (imageSize + 10 + topOffset + searchHeight + 6) or (imageSize + 10 + topOffset)
	else
		tabHolderTop = Window.ShowSearch and (topOffset + searchHeight + 6) or 45
	end
	Window.TabHolderTop = tabHolderTop

	local tabListLayout = New("UIListLayout", {
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})

	Window.TabHolder = New("ScrollingFrame", {
		Size = UDim2.new(1, 0, 1, -(tabHolderTop + 6)),
		Position = UDim2.new(0, 0, 0, tabHolderTop),
		BackgroundTransparency = 1,
		ScrollBarImageTransparency = 1,
		ScrollBarThickness = 0,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromScale(0, 0),
		ScrollingDirection = Enum.ScrollingDirection.Y,
	}, {
		tabListLayout,
	})

	local SearchFrame = New("Frame", {
		Size = UDim2.new(1, 0, 0, searchHeight),
		Position = UDim2.new(0, 0, 0, searchOffset),
		BackgroundTransparency = 0.7,
		ZIndex = 10,
		Visible = Window.ShowSearch,
		BackgroundColor3 = Color3.fromRGB(20, 20, 20),
		ThemeTag = { BackgroundColor3 = "Element" },
	}, {
		New("UICorner", { CornerRadius = UDim.new(0, 4) }),
	})

	local SearchInput = New("TextBox", {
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
		Parent = SearchFrame,
		ThemeTag = {
			TextColor3 = "Text",
			PlaceholderColor3 = "SubText",
		},
	})
	Translator.BindProperty(SearchInput, "PlaceholderText", "Search...")

	New("ImageLabel", {
		Size = UDim2.fromOffset(16, 16),
		Position = UDim2.new(1, -13, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = Assets.Search,
		Parent = SearchFrame,
		ImageTransparency = 0.3,
		ThemeTag = { ImageColor3 = "SubText" },
	})

	scope:AddSignal(SearchInput:GetPropertyChangedSignal("Text"), function()
		Window.SearchService:Filter(SearchInput.Text or "")
	end)

	scope:AddSignal(UserInputService.InputBegan, function(input, gameProcessed)
		if gameProcessed then
			return
		end
		if input.KeyCode == Enum.KeyCode.Escape and SearchInput:IsFocused() then
			SearchInput.Text = ""
			SearchInput:ReleaseFocus()
		end
	end)

	local TabFrame = New("Frame", {
		Size = UDim2.new(0, Window.TabWidth, 1, Window.ShowSearch and -63 or -31),
		Position = UDim2.new(0, 12, 0, Window.ShowSearch and 54 or 19),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	}, {
		ImageFrame,
		SearchFrame,
		Window.TabHolder,
		Selector,
	})
	Window.TabFrame = TabFrame

	Window.TabDisplay = New("TextLabel", {
		RichText = true,
		Text = "Tab",
		TextTransparency = 0,
		FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
		TextSize = 28,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Size = UDim2.new(1, -16, 0, 28),
		Position = UDim2.fromOffset(Window.TabWidth + 26, 56),
		BackgroundTransparency = 1,
		ThemeTag = { TextColor3 = "Text" },
	})

	Window.ContainerHolder = New("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	})

	Window.ContainerAnim = New("CanvasGroup", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	})

	Window.ContainerCanvas = New("Frame", {
		Name = "ContainerCanvas",
		Size = UDim2.new(1, -Window.TabWidth - 32, 1, -102),
		Position = UDim2.fromOffset(Window.TabWidth + 26, 90),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	}, {
		Window.ContainerAnim,
		Window.ContainerHolder,
	})

	local backgroundTransparency = config.BackgroundTransparency ~= nil and config.BackgroundTransparency or 0.5
	Window.BackgroundTransparency = backgroundTransparency
	local backgroundImageTransparency = config.BackgroundImageTransparency ~= nil and config.BackgroundImageTransparency or backgroundTransparency
	Window.BackgroundImageTransparency = backgroundImageTransparency

	local function applyBackgroundImageAcrylicAdjustment(imgTransparency)
		if not (Window.AcrylicPaint and Window.AcrylicPaint.Frame) then
			return
		end
		if imgTransparency <= 0.1 then
			Window.AcrylicPaint.Frame.BackgroundTransparency = 1
			if Window.AcrylicPaint.Model then
				Window.AcrylicPaint.Model.Transparency = 1
			end
			for _, desc in ipairs(Window.AcrylicPaint.Frame:GetDescendants()) do
				if desc:IsA("Frame") then
					desc.BackgroundTransparency = 1
				elseif desc:IsA("ImageLabel") then
					desc.ImageTransparency = 1
				end
			end
		elseif imgTransparency < 0.3 then
			Window.AcrylicPaint.Frame.BackgroundTransparency = 0.99
			if Window.AcrylicPaint.Model then
				Window.AcrylicPaint.Model.Transparency = 0.99
			end
		else
			Window.AcrylicPaint.Frame.BackgroundTransparency = 0.98
			if Window.AcrylicPaint.Model then
				Window.AcrylicPaint.Model.Transparency = 0.98
			end
		end
	end

	local rootChildren = {}
	if config.BackgroundImage then
		local bgImageFrame = New("ImageLabel", {
			Name = "BackgroundImage",
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			Image = config.BackgroundImage,
			ImageTransparency = math.clamp(backgroundImageTransparency, 0, 1),
			ZIndex = 0,
			ScaleType = Enum.ScaleType.Stretch,
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 8) }),
		})
		Window.BackgroundImage = bgImageFrame
		table.insert(rootChildren, bgImageFrame)
		applyBackgroundImageAcrylicAdjustment(backgroundImageTransparency)
	end

	table.insert(rootChildren, Window.AcrylicPaint.Frame)
	table.insert(rootChildren, Window.TabDisplay)
	table.insert(rootChildren, Window.ContainerCanvas)
	table.insert(rootChildren, TabFrame)
	table.insert(rootChildren, ResizeStartFrame)

	Window.Root = New("Frame", {
		BackgroundTransparency = 1,
		Size = Window.Size,
		Position = Window.Position,
		Parent = config.Parent,
	}, rootChildren, scope)

	Window.ScaleInstance = New("UIScale", {
		Scale = math.clamp(tonumber(config.Scale) or 1, 0.5, 1.5),
		Parent = Window.Root,
	})

	function Window:SetScale(scale)
		local clamped = math.clamp(tonumber(scale) or 1, 0.5, 1.5)
		Window.Scale = clamped
		if Window.ScaleInstance then
			Window.ScaleInstance.Scale = clamped
		end
		return clamped
	end

	centerWindow()
	local function bindViewport()
		local cam = Workspace.CurrentCamera
		if cam then
			scope:AddSignal(cam:GetPropertyChangedSignal("ViewportSize"), function()
				if not Window.Maximized then
					local nw, nh = clampWindowSize(Window.Size.X.Offset, Window.Size.Y.Offset)
					Window.Size = UDim2.fromOffset(nw, nh)
					Window.Root.Size = Window.Size
					centerWindow()
				end
			end)
		end
	end
	bindViewport()

	Window.TitleBar = TitleBar({
		Title = config.Title,
		SubTitle = config.SubTitle,
		Icon = config.Icon,
		Parent = Window.Root,
		Window = Window,
		Library = libraryRef,
	})
	scope:Add(Window.TitleBar)

	if config.UserInfo then
		local userInfoHeight = 56
		Window.UserInfoHeight = userInfoHeight
		Window.UserInfoTop = config.UserInfoTop

		local UserInfoSection = New("Frame", {
			Name = "UserInfoSection",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, userInfoHeight),
			Position = config.UserInfoTop and UDim2.fromOffset(0, 0) or UDim2.new(0, 0, 1, -(userInfoHeight + 2)),
			ZIndex = 15,
			Parent = TabFrame,
		})

		New("Frame", {
			Name = "UserInfoSeparator",
			BackgroundTransparency = 0.5,
			Size = UDim2.new(1, 0, 0, 1),
			Position = config.UserInfoTop and UDim2.fromOffset(0, userInfoHeight + 4) or UDim2.new(0, 0, 1, -(userInfoHeight + 4)),
			ZIndex = 15,
			Parent = TabFrame,
			ThemeTag = { BackgroundColor3 = "TitleBarLine" },
		})

		local avatarSize = 28
		local Avatar = New("ImageLabel", {
			Name = "Avatar",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(avatarSize, avatarSize),
			Position = UDim2.new(0, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			Image = "rbxassetid://0",
			Parent = UserInfoSection,
		}, {
			New("UICorner", { CornerRadius = UDim.new(1, 0) }),
			New("UIStroke", { Transparency = 0.7, Thickness = 1, ThemeTag = { Color = "ElementBorder" } }),
		})

		task.spawn(function()
			local lp = Players.LocalPlayer
			if lp then
				local ok, content, isReady = pcall(
					Players.GetUserThumbnailAsync,
					Players,
					lp.UserId,
					Enum.ThumbnailType.HeadShot,
					Enum.ThumbnailSize.Size100x100
				)
				if ok and isReady and content and Avatar.Parent then
					Avatar.Image = content
				end
			end
		end)

		local lpName = Players.LocalPlayer and Players.LocalPlayer.Name or "User"
		local titleText = tostring((config.UserInfoTitle ~= nil and config.UserInfoTitle) or lpName)
		local subtitleText = config.UserInfoSubtitle ~= nil and tostring(config.UserInfoSubtitle) or ""

		New("TextLabel", {
			Name = "UserName",
			BackgroundTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Bottom,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal),
			TextSize = 13,
			Text = titleText,
			Size = UDim2.new(1, -avatarSize - 12, 0.5, 0),
			Position = UDim2.new(0, avatarSize + 12, 0, -2),
			Parent = UserInfoSection,
			ThemeTag = { TextColor3 = "Text" },
		})

		New("TextLabel", {
			Name = "UserSubtitle",
			BackgroundTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
			TextSize = 12,
			TextTransparency = 0.2,
			Text = subtitleText,
			TextColor3 = MathUtils.ParseColor(config.UserInfoSubtitleColor),
			Size = UDim2.new(1, -avatarSize - 12, 0.5, 0),
			Position = UDim2.new(0, avatarSize + 12, 0.5, 2),
			Parent = UserInfoSection,
		})

		if config.UserInfoTop then
			local imgOffset = hasImage and (imageSize + 10 + topOffset) or topOffset
			TabFrame.Position = UDim2.new(0, 12, 0, 39)
			TabFrame.Size = UDim2.new(0, Window.TabWidth, 1, -(31 + imgOffset + userInfoHeight))
			SearchFrame.Position = UDim2.new(0, 0, 0, userInfoHeight + 6 + imgOffset)
			if ImageFrame then
				ImageFrame.Position = UDim2.new(0.5, 0, 0, userInfoHeight + topOffset)
			end
			local newTabHolderTop = userInfoHeight + 6 + imgOffset + (Window.ShowSearch and (searchHeight + 6) or 0)
			Window.TabHolderTop = newTabHolderTop
			Window.TabHolder.Position = UDim2.new(0, 0, 0, newTabHolderTop)
			Window.TabHolder.Size = UDim2.new(1, 0, 1, -(newTabHolderTop + 6 + userInfoHeight))
		else
			Window.TabHolder.Size = UDim2.new(1, 0, 1, -(tabHolderTop + 6 + userInfoHeight))
		end
	end

	if libraryRef and libraryRef.UseAcrylic and Window.AcrylicPaint.AddParent then
		Window.AcrylicPaint.AddParent(Window.Root)
	end

	local SizeMotor = Flipper.GroupMotor.new({
		X = Window.Size.X.Offset,
		Y = Window.Size.Y.Offset,
	})
	local PosMotor = Flipper.GroupMotor.new({
		X = Window.Position.X.Offset,
		Y = Window.Position.Y.Offset,
	})
	Window.SelectorPosMotor = Flipper.SingleMotor.new(17)
	Window.SelectorSizeMotor = Flipper.SingleMotor.new(0)
	Window.ContainerBackMotor = Flipper.SingleMotor.new(0)
	Window.ContainerPosMotor = Flipper.SingleMotor.new(94)
	Window.ContainerXMotor = Flipper.SingleMotor.new(0)

	scope:Add(SizeMotor)
	scope:Add(PosMotor)
	scope:Add(Window.SelectorPosMotor)
	scope:Add(Window.SelectorSizeMotor)
	scope:Add(Window.ContainerBackMotor)
	scope:Add(Window.ContainerPosMotor)
	scope:Add(Window.ContainerXMotor)

	SizeMotor:onStep(function(values)
		if Window.Root and Window.Root.Parent then
			Window.Root.Size = UDim2.fromOffset(values.X, values.Y)
		end
	end)

	PosMotor:onStep(function(values)
		if Window.Root and Window.Root.Parent then
			Window.Root.Position = UDim2.fromOffset(values.X, values.Y)
		end
	end)

	local lastValue = 0
	local lastTime = os.clock()
	Window.SelectorPosMotor:onStep(function(value)
		local base = Window.TabHolderTop or 45
		local selectorY = base + value + 16

		if Window.HasImage and Window.ImageSize then
			local imageBottom = Window.ImageSize + Window.TopOffset + 10
			if selectorY < imageBottom then
				Selector.Visible = false
				return
			end
		end

		if Window.ShowSearch then
			local sTop = Window.HasImage and (Window.ImageSize + Window.TopOffset + 10) or Window.TopOffset
			if selectorY >= sTop and selectorY <= sTop + 28 then
				Selector.Visible = false
				return
			end
		end

		if Window.UserInfoHeight then
			local tabFrameSize = Window.TabFrame and Window.TabFrame.AbsoluteSize.Y or 0
			local userInfoTop = Window.UserInfoTop and 0 or (tabFrameSize - Window.UserInfoHeight - 2)
			if selectorY >= userInfoTop and selectorY <= userInfoTop + Window.UserInfoHeight then
				Selector.Visible = false
				return
			end
		end

		Selector.Visible = true
		Selector.Position = UDim2.fromOffset(0, selectorY)

		local now = os.clock()
		local dt = math.max(0.001, now - lastTime)
		Window.SelectorSizeMotor:setGoal(Spring((math.abs(value - lastValue) / (dt * 60)) + 16))
		lastValue = value
		lastTime = now
	end)

	Window.SelectorSizeMotor:onStep(function(value)
		Selector.Size = UDim2.fromOffset(4, value)
	end)

	Window.ContainerBackMotor:onStep(function(value)
		Window.ContainerAnim.GroupTransparency = value
	end)

	local containerX = 0
	local containerY = 94
	local function updateContainerPos()
		if Window.ContainerAnim then
			Window.ContainerAnim.Position = UDim2.fromOffset(containerX, containerY)
		end
	end

	Window.ContainerPosMotor:onStep(function(value)
		containerY = value
		updateContainerPos()
	end)

	Window.ContainerXMotor:onStep(function(value)
		containerX = value
		updateContainerPos()
	end)

	local oldSizeX = Window.Size.X.Offset
	local oldSizeY = Window.Size.Y.Offset
	Window.Maximize = function(value, noPos, instant)
		Window.Maximized = value
		Window.TitleBar.MaxButton.Frame.Icon.Image = value and Assets.Restore or Assets.Max

		if value then
			oldSizeX = Window.Size.X.Offset
			oldSizeY = Window.Size.Y.Offset
		end
		local vp = getViewportSize()
		local sizeX = value and vp.X or oldSizeX
		local sizeY = value and vp.Y or oldSizeY

		SizeMotor:setGoal({
			X = (instant and Instant or Spring)(sizeX, { frequency = 6 }),
			Y = (instant and Instant or Spring)(sizeY, { frequency = 6 }),
		})
		Window.Size = UDim2.fromOffset(sizeX, sizeY)

		if not noPos then
			PosMotor:setGoal({
				X = Spring(value and 0 or Window.Position.X.Offset, { frequency = 6 }),
				Y = Spring(value and 0 or Window.Position.Y.Offset, { frequency = 6 }),
			})
		end
	end

	scope:AddSignal(Window.TitleBar.Frame.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragMousePos = input.Position
			dragStartPos = Window.Root.Position

			if Window.Maximized then
				local mouseX = input.Position.X
				local mouseY = input.Position.Y
				dragStartPos = UDim2.fromOffset(
					mouseX - (mouseX * ((oldSizeX - 100) / math.max(1, Window.Root.AbsoluteSize.X))),
					mouseY - (mouseY * (oldSizeY / math.max(1, Window.Root.AbsoluteSize.Y)))
				)
			end
		end
	end)

	scope:AddSignal(Window.TitleBar.Frame.InputChanged, function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	scope:AddSignal(ResizeStartFrame.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			resizing = true
			resizeStartPos = input.Position
			resizeStartSize = Window.Size
		end
	end)

	scope:AddSignal(UserInputService.InputChanged, function(input)
		if dragging and dragMousePos and dragStartPos and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragMousePos
			Window.Position = UDim2.fromOffset(dragStartPos.X.Offset + delta.X, dragStartPos.Y.Offset + delta.Y)
			PosMotor:setGoal({
				X = Instant(Window.Position.X.Offset),
				Y = Instant(Window.Position.Y.Offset),
			})
			if Window.Maximized then
				Window.Maximize(false, true, true)
			end
		end

		if resizing and resizeStartPos and resizeStartSize and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - resizeStartPos
			local targetX = resizeStartSize.X.Offset + delta.X
			local targetY = resizeStartSize.Y.Offset + delta.Y
			local cw, ch = clampWindowSize(targetX, targetY)
			SizeMotor:setGoal({
				X = Instant(cw),
				Y = Instant(ch),
			})
		end
	end)

	scope:AddSignal(UserInputService.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
			if resizing then
				resizing = false
				local val = SizeMotor:getValue()
				Window.Size = UDim2.fromOffset(val.X, val.Y)
			end
		end
	end)

	scope:AddSignal(tabListLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		local contentSize = tabListLayout.AbsoluteContentSize.Y + 12
		Window.TabHolder.CanvasSize = UDim2.fromOffset(0, contentSize)
	end)

	scope:AddSignal(UserInputService.InputBegan, function(input, gameProcessed)
		if gameProcessed or UserInputService:GetFocusedTextBox() then
			return
		end
		if not libraryRef then
			return
		end
		local minBind = libraryRef.MinimizeKeybind
		if type(minBind) == "table" and minBind.Type == "Keybind" then
			if input.KeyCode.Name == minBind.Value then
				Window:Minimize()
			end
		elseif input.KeyCode == libraryRef.MinimizeKey then
			Window:Minimize()
		end
	end)

	function Window:ToggleSearch()
		Window.ShowSearch = not Window.ShowSearch
		SearchFrame.Visible = Window.ShowSearch
		local sOffset = Window.HasImage and (Window.ImageSize + 10 + topOffset) or topOffset
		SearchFrame.Position = UDim2.fromOffset(0, sOffset)
		local imgOffset = Window.HasImage and (Window.ImageSize + 10 + topOffset) or topOffset
		local totalOffset = (Window.ShowSearch and searchHeight or 0) + imgOffset
		TabFrame.Size = UDim2.new(0, Window.TabWidth, 1, -(totalOffset + 31))
	end

	function Window:Minimize()
		Window.Minimized = not Window.Minimized
		Window.Root.Visible = not Window.Minimized

		if libraryRef then
			for _, option in pairs(libraryRef.Options or {}) do
				if option and option.Type == "Dropdown" and option.Opened then
					pcall(function()
						option:Close()
					end)
				end
			end

			if not minimizeNotified then
				minimizeNotified = true
				local key = (libraryRef.MinimizeKeybind and libraryRef.MinimizeKeybind.Value)
					or (libraryRef.MinimizeKey and libraryRef.MinimizeKey.Name)
					or "LeftControl"
				libraryRef:Notify({
					Title = "Interface",
					Content = Environment.Mobile and "Tap the button to toggle the interface."
						or ("Press " .. tostring(key) .. " to toggle the interface."),
					Duration = 6,
				})
			end

			if libraryRef.MinimizerController then
				libraryRef.MinimizerController:SetMinimizedState(Window.Minimized)
			end
		end
	end

	function Window:SetBackgroundImage(imageUrl, imageTransparency)
		if not Window.BackgroundImage then
			local imgTrans = imageTransparency ~= nil and imageTransparency or Window.BackgroundImageTransparency or Window.BackgroundTransparency or 0.5
			Window.BackgroundImage = New("ImageLabel", {
				Name = "BackgroundImage",
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.fromOffset(0, 0),
				BackgroundTransparency = 1,
				Image = imageUrl,
				ImageTransparency = math.clamp(imgTrans, 0, 1),
				ZIndex = 0,
				ScaleType = Enum.ScaleType.Stretch,
				Parent = Window.Root,
			}, {
				New("UICorner", { CornerRadius = UDim.new(0, 8) }),
			})
			Window.BackgroundImageTransparency = imgTrans
		else
			Window.BackgroundImage.Image = imageUrl
			if imageTransparency ~= nil then
				Window.BackgroundImageTransparency = imageTransparency
				Window.BackgroundImage.ImageTransparency = math.clamp(imageTransparency, 0, 1)
			end
		end
	end

	function Window:SetBackgroundTransparency(transparency)
		Window.BackgroundTransparency = transparency or 0.5
	end

	function Window:SetBackgroundImageTransparency(transparency)
		transparency = transparency or 0.5
		Window.BackgroundImageTransparency = transparency
		if Window.BackgroundImage then
			Window.BackgroundImage.ImageTransparency = math.clamp(transparency, 0, 1)
		end
		applyBackgroundImageAcrylicAdjustment(transparency)
	end

	local dialogFactory = DialogModule.new(Window, libraryRef)
	function Window:Dialog(dialogConfig)
		local dialog = dialogFactory:Create()
		dialog.Title.Text = dialogConfig.Title or "Dialog"

		local contentHolder = New("ScrollingFrame", {
			BackgroundTransparency = 1,
			ScrollBarImageTransparency = 0.7,
			ScrollBarThickness = 4,
			BottomImage = "rbxassetid://6889812791",
			MidImage = "rbxassetid://6889812721",
			TopImage = "rbxassetid://6276641225",
			Position = UDim2.fromOffset(20, 60),
			Size = UDim2.new(1, -40, 1, -110),
			CanvasSize = UDim2.fromOffset(0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			Parent = dialog.Root,
		})

		local content = New("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
			Text = dialogConfig.Content or "",
			TextColor3 = Color3.fromRGB(240, 240, 240),
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			AutomaticSize = Enum.AutomaticSize.Y,
			TextWrapped = true,
			Size = UDim2.new(1, -8, 0, 0),
			BackgroundTransparency = 1,
			Parent = contentHolder,
			ThemeTag = { TextColor3 = "Text" },
		})

		New("UISizeConstraint", {
			MinSize = Vector2.new(300, 165),
			MaxSize = Vector2.new(620, math.huge),
			Parent = dialog.Root,
		})

		local maxWidth = math.min(620, Window.Size.X.Offset - 120)
		local baseWidth = math.max(300, math.min(maxWidth, content.TextBounds.X + 40))
		dialog.Root.Size = UDim2.fromOffset(baseWidth, 165)

		task.defer(function()
			if dialog.Root and dialog.Root.Parent then
				local contentHeight = content.TextBounds.Y
				local desired = math.clamp(contentHeight + 110, 165, 420)
				dialog.Root.Size = UDim2.fromOffset(baseWidth, desired)
				contentHolder.CanvasSize = UDim2.fromOffset(0, contentHeight)
			end
		end)

		for _, btn in ipairs(dialogConfig.Buttons or {}) do
			dialog:Button(btn.Title, btn.Callback)
		end

		dialog:Open()
		return dialog
	end

	local tabController = TabModule.new(Window, libraryRef, elementsMetatable)
	Window._tabController = tabController

	function Window:AddTab(tabConfig)
		return tabController:New(tabConfig.Title, tabConfig.Icon, Window.TabHolder)
	end

	function Window:SelectTab(tab)
		tabController:SelectTab(tab)
	end

	scope:AddSignal(Window.TabHolder:GetPropertyChangedSignal("CanvasPosition"), function()
		lastValue = tabController:GetCurrentTabPos() + 16
		lastTime = os.clock()
		Window.SelectorPosMotor:setGoal(Instant(tabController:GetCurrentTabPos()))
	end)

	function Window:Destroy()
		scope:Destroy()
	end

	return Window
end
