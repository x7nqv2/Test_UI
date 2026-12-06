-- Components/Tab.lua
-- Tab and SubTab manager with smooth Flipper transitions and Cleanup scopes.

local Creator = require(script.Parent.Creator)
local SectionComponent = require(script.Parent.Section)
local Flipper = require(script.Parent.Parent.Core.Flipper)
local Environment = require(script.Parent.Parent.Core.Environment)
local Cleanup = require(script.Parent.Parent.Core.Cleanup)

local Spring = Flipper.Spring.new
local Instant = Flipper.Instant.new

local TabModule = {}
TabModule.__index = TabModule

function TabModule.new(window, libraryRef, elementsMetatable)
	return setmetatable({
		Window = window,
		Library = libraryRef,
		Elements = elementsMetatable,
		Tabs = {},
		Containers = {},
		SelectedTab = 0,
		TabCount = 0,
		AnimationTask = nil,
		CurrentAnimationTab = 0,
	}, TabModule)
end

function TabModule:GetCurrentTabPos()
	local tab = self.Tabs[self.SelectedTab]
	if not tab or not tab.Frame or not self.Window.TabHolder then
		return 0
	end
	return tab.Frame.AbsolutePosition.Y - self.Window.TabHolder.AbsolutePosition.Y
end

function TabModule:New(title, icon, parent)
	local Window = self.Window
	local Library = self.Library
	local Elements = self.Elements
	local New = Creator.New

	self.TabCount = self.TabCount + 1
	local tabIndex = self.TabCount
	local tabScope = Cleanup.new()
	Window.Scope:Add(tabScope)

	if not Environment.IsFisch and Library and Library.GetIcon then
		local resolved = Library:GetIcon(icon)
		if resolved then
			icon = resolved
		elseif icon == "" then
			icon = nil
		end
	elseif icon == "" then
		icon = nil
	end

	local Tab = {
		Selected = false,
		Name = title,
		Type = "Tab",
		Scope = tabScope,
		Library = Library,
		Window = Window,
		SubTabs = {},
		SubTabContainers = {},
		SelectedSubTab = 0,
		SubTabCount = 0,
		SubTabHolder = nil,
		_subTabAnimTask = nil,
	}

	Tab.Frame = New("TextButton", {
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 0.92,
		Parent = parent,
		ZIndex = 10,
		Text = "",
		ThemeTag = { BackgroundColor3 = "Tab" },
	}, {
		New("UICorner", { CornerRadius = UDim.new(0, 6) }),
		New("TextLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = (not Environment.IsFisch and icon) and UDim2.new(0, 30, 0.5, 0) or UDim2.new(0, 12, 0.5, 0),
			Text = title or "",
			RichText = true,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextTransparency = 0,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			Size = UDim2.new(1, -12, 1, 0),
			BackgroundTransparency = 1,
			ZIndex = 11,
			ThemeTag = { TextColor3 = "Text" },
		}),
		icon and New("ImageLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			Size = UDim2.fromOffset(16, 16),
			Position = UDim2.new(0, 8, 0.5, 0),
			BackgroundTransparency = 1,
			Image = icon,
			ZIndex = 11,
			ThemeTag = { ImageColor3 = "Text" },
		}) or nil,
	}, tabScope)

	local containerLayout = New("UIListLayout", {
		Padding = UDim.new(0, 5),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})

	Tab.ContainerAnim = New("CanvasGroup", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		GroupTransparency = 0,
		Parent = Window.ContainerHolder,
		Visible = false,
		Position = UDim2.fromOffset(0, 0),
	}, nil, tabScope)

	Tab.ContainerFrame = New("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = Tab.ContainerAnim,
		Visible = true,
		BottomImage = "rbxassetid://6889812791",
		MidImage = "rbxassetid://6889812721",
		TopImage = "rbxassetid://6276641225",
		ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255),
		ScrollBarImageTransparency = 0.95,
		ScrollBarThickness = 3,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromScale(0, 0),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollingEnabled = true,
	}, {
		containerLayout,
		New("UIPadding", {
			PaddingRight = UDim.new(0, 10),
			PaddingLeft = UDim.new(0, 1),
			PaddingTop = UDim.new(0, 1),
			PaddingBottom = UDim.new(0, 1),
		}),
	})

	if Window.SearchService then
		Window.SearchService:RegisterScrollFrame(Tab.ContainerFrame)
	end

	Tab.ContainerXMotor = Flipper.SingleMotor.new(0)
	Tab.ContainerTransparencyMotor = Flipper.SingleMotor.new(0)
	tabScope:Add(Tab.ContainerXMotor)
	tabScope:Add(Tab.ContainerTransparencyMotor)

	Tab.ContainerXMotor:onStep(function(value)
		if Tab.ContainerAnim and Tab.ContainerAnim.Parent then
			Tab.ContainerAnim.Position = UDim2.fromOffset(value, 0)
		end
	end)

	Tab.ContainerTransparencyMotor:onStep(function(value)
		if Tab.ContainerAnim and Tab.ContainerAnim.Parent then
			Tab.ContainerAnim.GroupTransparency = value
		end
	end)

	tabScope:AddSignal(containerLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		Tab.ContainerFrame.CanvasSize = UDim2.new(0, 0, 0, containerLayout.AbsoluteContentSize.Y + 2)
	end)

	Tab.Motor, Tab.SetTransparency = Creator.SpringMotor(0.92, Tab.Frame, "BackgroundTransparency", false, false, Library, tabScope)

	tabScope:AddSignal(Tab.Frame.MouseEnter, function()
		Tab.SetTransparency(Tab.Selected and 0.85 or 0.87)
	end)
	tabScope:AddSignal(Tab.Frame.MouseLeave, function()
		Tab.SetTransparency(Tab.Selected and 0.89 or 0.92)
	end)
	tabScope:AddSignal(Tab.Frame.MouseButton1Down, function()
		Tab.SetTransparency(0.92)
	end)
	tabScope:AddSignal(Tab.Frame.MouseButton1Up, function()
		Tab.SetTransparency(Tab.Selected and 0.85 or 0.89)
	end)
	tabScope:AddSignal(Tab.Frame.MouseButton1Click, function()
		self:SelectTab(tabIndex)
	end)

	self.Containers[tabIndex] = Tab.ContainerAnim
	self.Tabs[tabIndex] = Tab

	Tab.Container = Tab.ContainerFrame
	Tab.ScrollFrame = Tab.ContainerFrame

	function Tab:AddSubTab(subTitle, subIcon)
		self.SubTabCount = self.SubTabCount + 1
		local subTabIndex = self.SubTabCount

		if not self.SubTabHolder then
			local subTabListLayout = New("UIListLayout", {
				Padding = UDim.new(0, 6),
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			})

			self.SubTabHolder = New("ScrollingFrame", {
				Size = UDim2.new(1, -20, 0, 40),
				Position = UDim2.fromOffset(1, 8),
				BackgroundTransparency = 1,
				Parent = self.ContainerFrame,
				ScrollingDirection = Enum.ScrollingDirection.X,
				ScrollBarThickness = 0,
				ScrollBarImageTransparency = 1,
				CanvasSize = UDim2.fromScale(0, 1),
				BorderSizePixel = 0,
			}, {
				subTabListLayout,
			})

			tabScope:AddSignal(subTabListLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
				self.SubTabHolder.CanvasSize = UDim2.new(0, subTabListLayout.AbsoluteContentSize.X, 0, 40)
			end)

			self.SubTabContainerHolder = New("Frame", {
				Size = UDim2.new(1, -11, 1, -56),
				Position = UDim2.fromOffset(1, 48),
				BackgroundTransparency = 1,
				ClipsDescendants = true,
				Parent = self.ContainerFrame,
			})
		end

		if not Environment.IsFisch and Library and Library.GetIcon then
			local resolved = Library:GetIcon(subIcon)
			if resolved then
				subIcon = resolved
			elseif subIcon == "" then
				subIcon = nil
			end
		elseif subIcon == "" then
			subIcon = nil
		end

		local subTabButton = New("TextButton", {
			Size = UDim2.new(0, 0, 0, 32),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 0.92,
			Parent = self.SubTabHolder,
			Text = "",
			ThemeTag = { BackgroundColor3 = "Tab" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 6) }),
			New("UIStroke", {
				Transparency = 1,
				Thickness = 1,
				ThemeTag = { Color = "Accent" },
			}),
			New("UIListLayout", {
				Padding = UDim.new(0, 6),
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
			}),
			New("UIPadding", {
				PaddingLeft = UDim.new(0, 12),
				PaddingRight = UDim.new(0, 12),
				PaddingTop = UDim.new(0, 6),
				PaddingBottom = UDim.new(0, 6),
			}),
			subIcon and New("ImageLabel", {
				Size = UDim2.fromOffset(16, 16),
				BackgroundTransparency = 1,
				Image = subIcon,
				LayoutOrder = 1,
				ThemeTag = { ImageColor3 = "Text" },
			}) or nil,
			New("TextLabel", {
				Text = subTitle or "",
				RichText = true,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextTransparency = 0,
				FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				Size = UDim2.new(0, 0, 1, 0),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				LayoutOrder = 2,
				ThemeTag = { TextColor3 = "Text" },
			}),
		})

		local subTabContainerAnim = New("CanvasGroup", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			GroupTransparency = 0,
			Parent = self.SubTabContainerHolder,
			Visible = false,
			Position = UDim2.fromOffset(0, 0),
		})

		local subTabLayout = New("UIListLayout", {
			Padding = UDim.new(0, 5),
			SortOrder = Enum.SortOrder.LayoutOrder,
		})

		local subTabContainer = New("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Parent = subTabContainerAnim,
			Visible = true,
			BottomImage = "rbxassetid://6889812791",
			MidImage = "rbxassetid://6889812721",
			TopImage = "rbxassetid://6276641225",
			ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255),
			ScrollBarImageTransparency = 0.95,
			ScrollBarThickness = 3,
			BorderSizePixel = 0,
			CanvasSize = UDim2.fromScale(0, 0),
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ScrollingEnabled = true,
		}, {
			subTabLayout,
			New("UIPadding", {
				PaddingRight = UDim.new(0, 10),
				PaddingLeft = UDim.new(0, 1),
				PaddingTop = UDim.new(0, 1),
				PaddingBottom = UDim.new(0, 1),
			}),
		})

		if Window.SearchService then
			Window.SearchService:RegisterScrollFrame(subTabContainer)
		end

		tabScope:AddSignal(subTabLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
			subTabContainer.CanvasSize = UDim2.new(0, 0, 0, subTabLayout.AbsoluteContentSize.Y + 2)
		end)

		local subXMotor = Flipper.SingleMotor.new(0)
		local subTransMotor = Flipper.SingleMotor.new(0)
		tabScope:Add(subXMotor)
		tabScope:Add(subTransMotor)

		subXMotor:onStep(function(value)
			if subTabContainerAnim and subTabContainerAnim.Parent then
				subTabContainerAnim.Position = UDim2.fromOffset(value, 0)
			end
		end)
		subTransMotor:onStep(function(value)
			if subTabContainerAnim and subTabContainerAnim.Parent then
				subTabContainerAnim.GroupTransparency = value
			end
		end)

		local _, subSetTransparency = Creator.SpringMotor(0.92, subTabButton, "BackgroundTransparency", false, false, Library, tabScope)
		local subStroke = subTabButton:FindFirstChildOfClass("UIStroke")

		local function updateAppearance()
			if self.SelectedSubTab == subTabIndex then
				subSetTransparency(0.75)
				if subStroke then
					subStroke.Transparency = 0
				end
			else
				subSetTransparency(0.92)
				if subStroke then
					subStroke.Transparency = 1
				end
			end
		end

		tabScope:AddSignal(subTabButton.MouseEnter, function()
			if self.SelectedSubTab ~= subTabIndex then
				subSetTransparency(0.87)
			end
		end)
		tabScope:AddSignal(subTabButton.MouseLeave, updateAppearance)
		tabScope:AddSignal(subTabButton.MouseButton1Down, function()
			subSetTransparency(0.92)
		end)
		tabScope:AddSignal(subTabButton.MouseButton1Up, updateAppearance)
		tabScope:AddSignal(subTabButton.MouseButton1Click, function()
			self:SelectSubTab(subTabIndex)
		end)

		local SubTab = {
			Type = "SubTab",
			Name = subTitle,
			Button = subTabButton,
			Container = subTabContainer,
			ScrollFrame = subTabContainer,
			ContainerAnim = subTabContainerAnim,
			XMotor = subXMotor,
			TransparencyMotor = subTransMotor,
			SetTransparency = subSetTransparency,
			Selected = false,
			Library = Library,
			Window = Window,
		}

		self.SubTabs[subTabIndex] = SubTab
		self.SubTabContainers[subTabIndex] = subTabContainerAnim

		if self.SubTabCount == 1 then
			self:SelectSubTab(subTabIndex)
		end

		function SubTab:AddSection(sectionTitle, sectionIcon)
			if not Environment.IsFisch and Library and Library.GetIcon then
				local resolved = Library:GetIcon(sectionIcon)
				if resolved then
					sectionIcon = resolved
				elseif sectionIcon == "" then
					sectionIcon = nil
				end
			elseif sectionIcon == "" then
				sectionIcon = nil
			end

			local secObj = SectionComponent(sectionTitle, SubTab.Container, sectionIcon, Window)
			tabScope:Add(secObj)

			local Section = {
				Type = "Section",
				Container = secObj.Container,
				ScrollFrame = SubTab.Container,
				Library = Library,
				Window = Window,
				Root = secObj.Root,
			}
			setmetatable(Section, Elements)
			return Section
		end

		setmetatable(SubTab, Elements)
		return SubTab
	end

	function Tab:SelectSubTab(subTabIndex)
		if self.SelectedSubTab == subTabIndex then
			return
		end
		if self._subTabAnimTask then
			pcall(task.cancel, self._subTabAnimTask)
			self._subTabAnimTask = nil
		end

		local previousSubTab = self.SelectedSubTab
		local direction = (previousSubTab > 0 and subTabIndex > previousSubTab) and 1 or -1
		if previousSubTab == 0 then
			direction = 0
		end

		local containerSize = self.SubTabContainerHolder and self.SubTabContainerHolder.AbsoluteSize.X or 500
		local slideDistance = math.min(containerSize * 0.15, 60)

		self.SelectedSubTab = subTabIndex

		for idx, subObj in pairs(self.SubTabs) do
			subObj.Selected = (idx == subTabIndex)
			local stroke = subObj.Button:FindFirstChildOfClass("UIStroke")
			if idx == subTabIndex then
				subObj.SetTransparency(0.75)
				if stroke then
					stroke.Transparency = 0
				end
			else
				subObj.SetTransparency(0.92)
				if stroke then
					stroke.Transparency = 1
				end
			end
		end

		if previousSubTab > 0 and previousSubTab ~= subTabIndex and self.SubTabs[previousSubTab] and self.SubTabs[subTabIndex] then
			local oldSub = self.SubTabs[previousSubTab]
			local newSub = self.SubTabs[subTabIndex]

			for idx, container in pairs(self.SubTabContainers) do
				if container and idx ~= previousSubTab and idx ~= subTabIndex then
					container.Visible = false
					container.Position = UDim2.fromOffset(0, 0)
					container.GroupTransparency = 0
					if self.SubTabs[idx] then
						self.SubTabs[idx].XMotor:setGoal(Instant(0))
						self.SubTabs[idx].TransparencyMotor:setGoal(Instant(0))
					end
				end
			end

			oldSub.ContainerAnim.Visible = true
			oldSub.XMotor:setGoal(Instant(0))
			oldSub.TransparencyMotor:setGoal(Instant(0))

			newSub.ContainerAnim.Visible = true
			newSub.ContainerAnim.Position = UDim2.fromOffset(direction * slideDistance, 0)
			newSub.ContainerAnim.GroupTransparency = 1
			newSub.XMotor:setGoal(Instant(direction * slideDistance))
			newSub.TransparencyMotor:setGoal(Instant(1))

			oldSub.XMotor:setGoal(Spring(-direction * slideDistance, { frequency = 4, dampingRatio = 0.7 }))
			oldSub.TransparencyMotor:setGoal(Spring(1, { frequency = 4, dampingRatio = 0.7 }))
			newSub.XMotor:setGoal(Spring(0, { frequency = 4, dampingRatio = 0.7 }))
			newSub.TransparencyMotor:setGoal(Spring(0, { frequency = 4, dampingRatio = 0.7 }))

			self._subTabAnimTask = task.delay(0.5, function()
				if self.SelectedSubTab == subTabIndex and oldSub.ContainerAnim and oldSub.ContainerAnim.Parent then
					oldSub.ContainerAnim.Visible = false
					oldSub.XMotor:setGoal(Instant(0))
					oldSub.TransparencyMotor:setGoal(Instant(0))
				end
				self._subTabAnimTask = nil
			end)
		else
			for idx, container in pairs(self.SubTabContainers) do
				if container then
					container.Visible = (idx == subTabIndex)
					container.Position = UDim2.fromOffset(0, 0)
					container.GroupTransparency = 0
					if self.SubTabs[idx] then
						self.SubTabs[idx].XMotor:setGoal(Instant(0))
						self.SubTabs[idx].TransparencyMotor:setGoal(Instant(0))
					end
				end
			end
		end
	end

	function Tab:AddSection(sectionTitle, sectionIcon)
		if self.SelectedSubTab > 0 and self.SubTabs[self.SelectedSubTab] then
			return self.SubTabs[self.SelectedSubTab]:AddSection(sectionTitle, sectionIcon)
		end

		if not Environment.IsFisch and Library and Library.GetIcon then
			local resolved = Library:GetIcon(sectionIcon)
			if resolved then
				sectionIcon = resolved
			elseif sectionIcon == "" then
				sectionIcon = nil
			end
		elseif sectionIcon == "" then
			sectionIcon = nil
		end

		local secObj = SectionComponent(sectionTitle, Tab.Container, sectionIcon, Window)
		tabScope:Add(secObj)

		local Section = {
			Type = "Section",
			Container = secObj.Container,
			ScrollFrame = Tab.Container,
			Library = Library,
			Window = Window,
			Root = secObj.Root,
		}
		setmetatable(Section, Elements)
		return Section
	end

	setmetatable(Tab, Elements)
	return Tab
end

function TabModule:SelectTab(tab)
	if self.SelectedTab == tab or not self.Tabs[tab] then
		return
	end

	if self.AnimationTask then
		pcall(task.cancel, self.AnimationTask)
		self.AnimationTask = nil
	end

	local Window = self.Window
	local previousTab = self.SelectedTab
	local direction = (previousTab > 0 and tab > previousTab) and 1 or -1
	if previousTab == 0 then
		direction = 0
	end

	local containerSize = Window.ContainerHolder and Window.ContainerHolder.AbsoluteSize.X or 500
	local slideDistance = math.min(containerSize * 0.15, 60)

	self.SelectedTab = tab
	self.CurrentAnimationTab = tab

	for _, tabObj in pairs(self.Tabs) do
		tabObj.SetTransparency(0.92)
		tabObj.Selected = false
	end
	self.Tabs[tab].SetTransparency(0.89)
	self.Tabs[tab].Selected = true

	Window.TabDisplay.Text = self.Tabs[tab].Name or ""
	Window.SelectorPosMotor:setGoal(Spring(self:GetCurrentTabPos(), { frequency = 6 }))

	if previousTab > 0 and previousTab ~= tab and self.Tabs[previousTab] and self.Tabs[tab] then
		local oldTab = self.Tabs[previousTab]
		local newTab = self.Tabs[tab]

		for idx, container in pairs(self.Containers) do
			if container and idx ~= previousTab and idx ~= tab then
				container.Visible = false
				container.Position = UDim2.fromOffset(0, 0)
				container.GroupTransparency = 0
				if self.Tabs[idx] then
					self.Tabs[idx].ContainerXMotor:setGoal(Instant(0))
					self.Tabs[idx].ContainerTransparencyMotor:setGoal(Instant(0))
				end
			end
		end

		oldTab.ContainerAnim.Visible = true
		oldTab.ContainerXMotor:setGoal(Instant(0))
		oldTab.ContainerTransparencyMotor:setGoal(Instant(0))

		newTab.ContainerAnim.Visible = true
		newTab.ContainerAnim.Position = UDim2.fromOffset(direction * slideDistance, 0)
		newTab.ContainerAnim.GroupTransparency = 1
		newTab.ContainerXMotor:setGoal(Instant(direction * slideDistance))
		newTab.ContainerTransparencyMotor:setGoal(Instant(1))

		oldTab.ContainerXMotor:setGoal(Spring(-direction * slideDistance, { frequency = 4, dampingRatio = 0.7 }))
		oldTab.ContainerTransparencyMotor:setGoal(Spring(1, { frequency = 4, dampingRatio = 0.7 }))
		newTab.ContainerXMotor:setGoal(Spring(0, { frequency = 4, dampingRatio = 0.7 }))
		newTab.ContainerTransparencyMotor:setGoal(Spring(0, { frequency = 4, dampingRatio = 0.7 }))

		self.AnimationTask = task.delay(0.5, function()
			if self.CurrentAnimationTab == tab and oldTab.ContainerAnim and oldTab.ContainerAnim.Parent then
				oldTab.ContainerAnim.Visible = false
				oldTab.ContainerXMotor:setGoal(Instant(0))
				oldTab.ContainerTransparencyMotor:setGoal(Instant(0))
			end
			self.AnimationTask = nil
		end)
	else
		for idx, container in pairs(self.Containers) do
			if container then
				container.Visible = (idx == tab)
				container.Position = UDim2.fromOffset(0, 0)
				container.GroupTransparency = 0
				if self.Tabs[idx] then
					self.Tabs[idx].ContainerXMotor:setGoal(Instant(0))
					self.Tabs[idx].ContainerTransparencyMotor:setGoal(Instant(0))
				end
			end
		end
	end
end

return TabModule
