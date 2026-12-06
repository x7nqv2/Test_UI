--[[
    FluentRemake v2.0.0 (Bundled Single-File Build)
    Modular Roblox Luau UI Framework
]]

local __modules = {}
local __cache = {}

local function __require(id)
	if __cache[id] ~= nil then
		return __cache[id]
	end
	local loader = __modules[id]
	if not loader then
		error("[FluentRemake] Missing bundled module: " .. tostring(id))
	end
	local res = loader()
	__cache[id] = res
	return res
end

__modules["Components/Assets"] = function()
	-- Components/Assets.lua
	-- Shared UI asset IDs.

	return {
		Close = "rbxassetid://9886659671",
		Min = "rbxassetid://9886659276",
		Max = "rbxassetid://9886659406",
		Restore = "rbxassetid://9886659001",
		Search = "rbxassetid://10734943674",
		MinimizerOpen = "rbxassetid://10734896384",
		MinimizerClose = "rbxassetid://10734897102",
	}
end

__modules["Components/ButtonPrimitive"] = function()
	-- Components/ButtonPrimitive.lua
	-- Reusable dialog/action button with hover motor and Cleanup scope.

	local Creator = __require("Components/Creator")
	local Cleanup = __require("Core/Cleanup")

	return function(parent, dialogCheck, libraryRef)
		dialogCheck = dialogCheck or false
		local scope = Cleanup.new()
		local New = Creator.New

		local Button = {
			Scope = scope,
		}

		Button.Title = New("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
			TextColor3 = Color3.fromRGB(200, 200, 200),
			TextSize = 14,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ThemeTag = { TextColor3 = "Text" },
		})

		Button.HoverFrame = New("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ThemeTag = { BackgroundColor3 = "Hover" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 4) }),
		})

		Button.Frame = New("TextButton", {
			Size = UDim2.new(0, 0, 0, 32),
			Parent = parent,
			ThemeTag = { BackgroundColor3 = "DialogButton" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 4) }),
			New("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Transparency = 0.65,
				ThemeTag = { Color = "DialogButtonBorder" },
			}),
			Button.HoverFrame,
			Button.Title,
		}, scope)

		local _, SetTransparency = Creator.SpringMotor(1, Button.HoverFrame, "BackgroundTransparency", dialogCheck, false, libraryRef, scope)

		scope:AddSignal(Button.Frame.MouseEnter, function()
			SetTransparency(0.97)
		end)
		scope:AddSignal(Button.Frame.MouseLeave, function()
			SetTransparency(1)
		end)
		scope:AddSignal(Button.Frame.MouseButton1Down, function()
			SetTransparency(1)
		end)
		scope:AddSignal(Button.Frame.MouseButton1Up, function()
			SetTransparency(0.97)
		end)

		function Button:Destroy()
			scope:Destroy()
		end

		return Button
	end
end

__modules["Components/Creator"] = function()
	-- Components/Creator.lua
	-- Instance factory with automatic ThemeTag binding, RichText conversion, and Cleanup scope support.

	local Flipper = __require("Core/Flipper")
	local Cleanup = __require("Core/Cleanup")
	local ThemeRegistry = __require("Themes/ThemeRegistry")
	local RichText = __require("Utilities/RichText")

	local Creator = {
		RootScope = Cleanup.new(),
		Themes = ThemeRegistry.Themes,
		DefaultProperties = {
			ScreenGui = {
				ResetOnSpawn = false,
				ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			},
			Frame = {
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderColor3 = Color3.new(0, 0, 0),
				BorderSizePixel = 0,
			},
			ScrollingFrame = {
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderColor3 = Color3.new(0, 0, 0),
				ScrollBarImageColor3 = Color3.new(0, 0, 0),
			},
			TextLabel = {
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderColor3 = Color3.new(0, 0, 0),
				Font = Enum.Font.SourceSans,
				Text = "",
				TextColor3 = Color3.new(0, 0, 0),
				BackgroundTransparency = 1,
				TextSize = 14,
			},
			TextButton = {
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderColor3 = Color3.new(0, 0, 0),
				AutoButtonColor = false,
				Font = Enum.Font.SourceSans,
				Text = "",
				TextColor3 = Color3.new(0, 0, 0),
				TextSize = 14,
			},
			TextBox = {
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderColor3 = Color3.new(0, 0, 0),
				ClearTextOnFocus = false,
				Font = Enum.Font.SourceSans,
				Text = "",
				TextColor3 = Color3.new(0, 0, 0),
				TextSize = 14,
			},
			ImageLabel = {
				BackgroundTransparency = 1,
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderColor3 = Color3.new(0, 0, 0),
				BorderSizePixel = 0,
			},
			ImageButton = {
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderColor3 = Color3.new(0, 0, 0),
				AutoButtonColor = false,
			},
			CanvasGroup = {
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderColor3 = Color3.new(0, 0, 0),
				BorderSizePixel = 0,
			},
		},
	}

	function Creator.AddSignal(signal, callback, scope)
		local targetScope = scope or Creator.RootScope
		return targetScope:AddSignal(signal, callback)
	end

	function Creator.Disconnect()
		Creator.RootScope:Clean()
	end

	function Creator.GetThemeProperty(property)
		return ThemeRegistry.GetProperty(property)
	end

	function Creator.UpdateTheme()
		ThemeRegistry.UpdateAll()
	end

	function Creator.AddThemeObject(object, properties)
		return ThemeRegistry.RegisterObject(object, properties)
	end

	function Creator.OverrideTag(object, properties)
		ThemeRegistry.OverrideTag(object, properties)
	end

	local function applyMiniMessageIfPresent(object, props)
		if not (object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox")) then
			return
		end
		local text = object.Text
		if type(text) == "string" and RichText.HasMiniMessageTags(text) then
			object.Text = RichText.MiniMessageToRichText(text)
			if not (props and props.RichText == false) then
				object.RichText = true
			end
		end
	end

	function Creator.New(className, properties, children, scope)
		local object = Instance.new(className)

		for propName, defaultVal in pairs(Creator.DefaultProperties[className] or {}) do
			object[propName] = defaultVal
		end

		if properties then
			for propName, propVal in pairs(properties) do
				if propName ~= "ThemeTag" then
					object[propName] = propVal
				end
			end
		end

		applyMiniMessageIfPresent(object, properties)

		if children then
			for _, child in pairs(children) do
				if typeof(child) == "Instance" then
					child.Parent = object
				end
			end
		end

		if properties and properties.ThemeTag then
			ThemeRegistry.RegisterObject(object, properties.ThemeTag)
		end

		if scope then
			scope:Add(object)
		end

		return object
	end

	function Creator.SpringMotor(initial, instance, prop, ignoreDialogCheck, resetOnThemeChange, libraryRef, scope)
		ignoreDialogCheck = ignoreDialogCheck or false
		resetOnThemeChange = resetOnThemeChange or false

		local motor = Flipper.SingleMotor.new(initial)
		motor:onStep(function(value)
			if instance and instance.Parent ~= nil or typeof(instance) == "Instance" then
				instance[prop] = value
			end
		end)

		if resetOnThemeChange then
			ThemeRegistry.RegisterTransparencyMotor(motor)
		end

		if scope then
			scope:Add(motor)
		elseif typeof(instance) == "Instance" then
			instance.Destroying:Connect(function()
				motor:destroy()
			end)
		end

		local function setValue(value, ignore)
			ignore = ignore or false
			if not ignoreDialogCheck and not ignore then
				if prop == "BackgroundTransparency" and libraryRef and libraryRef.DialogOpen then
					return
				end
			end
			motor:setGoal(Flipper.Spring.new(value, { frequency = 8 }))
		end

		return motor, setValue
	end

	return Creator
end

__modules["Components/Dialog"] = function()
	-- Components/Dialog.lua
	-- Modal dialog component with Cleanup scope.

	local Creator = __require("Components/Creator")
	local ButtonPrimitive = __require("Components/ButtonPrimitive")
	local Cleanup = __require("Core/Cleanup")

	local Dialog = {}
	Dialog.__index = Dialog

	function Dialog.new(window, libraryRef)
		return setmetatable({
			Window = window,
			Library = libraryRef,
		}, Dialog)
	end

	function Dialog:Create()
		local scope = Cleanup.new()
		local New = Creator.New
		local libraryRef = self.Library

		local newDialog = {
			Buttons = 0,
			Scope = scope,
			_closed = false,
		}

		newDialog.TintFrame = New("TextButton", {
			Text = "",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 1,
			Parent = self.Window.Root,
			ZIndex = 50,
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 8) }),
		}, scope)

		local _, TintTransparency = Creator.SpringMotor(1, newDialog.TintFrame, "BackgroundTransparency", true, false, libraryRef, scope)

		newDialog.ButtonHolder = New("Frame", {
			Size = UDim2.new(1, -40, 1, -40),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundTransparency = 1,
		}, {
			New("UIListLayout", {
				Padding = UDim.new(0, 10),
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
		})

		newDialog.ButtonHolderFrame = New("Frame", {
			Size = UDim2.new(1, 0, 0, 70),
			Position = UDim2.new(0, 0, 1, -70),
			ThemeTag = { BackgroundColor3 = "DialogHolder" },
		}, {
			New("Frame", {
				Size = UDim2.new(1, 0, 0, 1),
				ThemeTag = { BackgroundColor3 = "DialogHolderLine" },
			}),
			newDialog.ButtonHolder,
		})

		newDialog.Title = New("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
			Text = "Dialog",
			TextColor3 = Color3.fromRGB(240, 240, 240),
			TextSize = 22,
			TextXAlignment = Enum.TextXAlignment.Left,
			Size = UDim2.new(1, -40, 0, 22),
			Position = UDim2.fromOffset(20, 25),
			BackgroundTransparency = 1,
			ThemeTag = { TextColor3 = "Text" },
		})

		newDialog.Scale = New("UIScale", { Scale = 1 })
		local _, Scale = Creator.SpringMotor(1.1, newDialog.Scale, "Scale", true, false, libraryRef, scope)

		newDialog.Root = New("CanvasGroup", {
			Size = UDim2.fromOffset(300, 165),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			GroupTransparency = 1,
			Parent = newDialog.TintFrame,
			ThemeTag = { BackgroundColor3 = "Dialog" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 8) }),
			New("UIStroke", {
				Transparency = 0.5,
				ThemeTag = { Color = "DialogBorder" },
			}),
			newDialog.Scale,
			newDialog.Title,
			newDialog.ButtonHolderFrame,
		})

		local _, RootTransparency = Creator.SpringMotor(1, newDialog.Root, "GroupTransparency", true, false, libraryRef, scope)

		function newDialog:Open()
			if libraryRef then
				libraryRef.DialogOpen = true
			end
			newDialog.Scale.Scale = 1.1
			TintTransparency(0.75)
			RootTransparency(0)
			Scale(1)
		end

		function newDialog:Close()
			if newDialog._closed then
				return
			end
			newDialog._closed = true
			if libraryRef then
				libraryRef.DialogOpen = false
			end
			TintTransparency(1)
			RootTransparency(1)
			Scale(1.1)
			local stroke = newDialog.Root:FindFirstChildOfClass("UIStroke")
			if stroke then
				stroke:Destroy()
			end
			task.delay(0.16, function()
				scope:Destroy()
			end)
		end

		function newDialog:Button(title, callback)
			newDialog.Buttons = newDialog.Buttons + 1
			title = title or "Button"
			callback = callback or function() end

			local button = ButtonPrimitive(newDialog.ButtonHolder, true, libraryRef)
			scope:Add(button)
			button.Title.Text = title

			for _, btn in ipairs(newDialog.ButtonHolder:GetChildren()) do
				if btn:IsA("TextButton") then
					btn.Size = UDim2.new(1 / newDialog.Buttons, -(((newDialog.Buttons - 1) * 10) / newDialog.Buttons), 0, 32)
				end
			end

			scope:AddSignal(button.Frame.MouseButton1Click, function()
				if libraryRef and libraryRef.SafeCallback then
					libraryRef:SafeCallback(callback)
				else
					pcall(callback)
				end
				pcall(function()
					newDialog:Close()
				end)
			end)

			return button
		end

		return newDialog
	end

	return Dialog
end

__modules["Components/ElementBase"] = function()
	-- Components/ElementBase.lua
	-- Base UI element card with Title, Description, Icon, Hover motor, Search registration, and Cleanup scope.

	local Creator = __require("Components/Creator")
	local Tooltip = __require("Components/Tooltip")
	local Cleanup = __require("Core/Cleanup")
	local RichText = __require("Utilities/RichText")

	return function(title, desc, parent, hover, options, context)
		options = options or {}
		context = context or {}
		local scope = Cleanup.new()
		local New = Creator.New
		local libraryRef = context.Library
		local windowRef = context.Window or (libraryRef and libraryRef.Window)

		local Element = {
			Scope = scope,
		}

		Element.TitleLabel = New("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal),
			Text = title or "",
			TextColor3 = Color3.fromRGB(240, 240, 240),
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			Size = UDim2.new(1, 0, 0, 14),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			ThemeTag = { TextColor3 = "Text" },
		})

		Element.Header = New("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 14),
		}, {
			New("UIListLayout", {
				Padding = UDim.new(0, 5),
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),
		})

		if options.Icon then
			local iconImage = options.Icon
			if libraryRef and libraryRef.GetIcon then
				local resolved = libraryRef:GetIcon(options.Icon)
				if resolved then
					iconImage = resolved
				end
			end
			Element.IconImage = New("ImageLabel", {
				Image = iconImage,
				Size = UDim2.fromOffset(16, 16),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
				ThemeTag = { ImageColor3 = "Text" },
			})
			Element.IconImage.Parent = Element.Header
		end

		Element.TitleLabel.Parent = Element.Header

		if type(options.Tooltip) == "string" and options.Tooltip ~= "" then
			Element.TitleLabel.AutomaticSize = Enum.AutomaticSize.X
			Element.TitleLabel.Size = UDim2.fromOffset(0, 14)
			Element.TooltipButton = New("TextButton", {
				FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
				Text = "?",
				TextSize = 10,
				Size = UDim2.fromOffset(15, 15),
				BackgroundTransparency = 0.75,
				LayoutOrder = 3,
				Parent = Element.Header,
				ThemeTag = {
					BackgroundColor3 = "DropdownFrame",
					TextColor3 = "SubText",
				},
			}, {
				New("UICorner", { CornerRadius = UDim.new(1, 0) }),
			})
		end

		Element.DescLabel = New("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
			Text = desc or "",
			TextColor3 = Color3.fromRGB(200, 200, 200),
			TextSize = 12,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 14),
			ThemeTag = { TextColor3 = "SubText" },
		})

		Element.LabelHolder = New("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(10, 0),
			Size = UDim2.new(1, -28, 0, 0),
		}, {
			New("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),
			New("UIPadding", {
				PaddingBottom = UDim.new(0, 13),
				PaddingTop = UDim.new(0, 13),
			}),
			Element.Header,
			Element.DescLabel,
		})

		Element.Border = New("UIStroke", {
			Transparency = 0.5,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(0, 0, 0),
			ThemeTag = { Color = "ElementBorder" },
		})

		local isVisible = true
		if options.Visible ~= nil then
			isVisible = options.Visible and true or false
		end

		Element.Frame = New("TextButton", {
			Visible = isVisible,
			Size = UDim2.new(1, 0, 0, 0),
			BackgroundTransparency = 0.89,
			BackgroundColor3 = Color3.fromRGB(130, 130, 130),
			Parent = parent,
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = "",
			LayoutOrder = 7,
			ThemeTag = {
				BackgroundColor3 = "Element",
				BackgroundTransparency = "ElementTransparency",
			},
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 4) }),
			Element.Border,
			Element.LabelHolder,
		}, scope)

		if Element.TooltipButton and type(options.Tooltip) == "string" and options.Tooltip ~= "" then
			Tooltip:Attach(Element.TooltipButton, Element.Frame, options.Tooltip, scope)
		end

		function Element:SetTitle(set)
			local text = set ~= nil and tostring(set) or ""
			if RichText.HasMiniMessageTags(text) then
				Element.TitleLabel.RichText = true
				Element.TitleLabel.Text = RichText.MiniMessageToRichText(text)
			else
				Element.TitleLabel.Text = text
			end

			local hasTitle = text ~= ""
			Element.Header.Visible = hasTitle

			if not hasTitle and Element.IconImage then
				if not Element.DescRow then
					Element.DescRow = New("Frame", {
						AutomaticSize = Enum.AutomaticSize.Y,
						BackgroundTransparency = 1,
						Size = UDim2.new(1, 0, 0, 14),
						LayoutOrder = 2,
					}, {
						New("UIListLayout", {
							Padding = UDim.new(0, 5),
							FillDirection = Enum.FillDirection.Horizontal,
							SortOrder = Enum.SortOrder.LayoutOrder,
							VerticalAlignment = Enum.VerticalAlignment.Center,
						}),
					})
					Element.DescRow.Parent = Element.LabelHolder
				end
				if not Element.DescIconImage then
					Element.DescIconImage = New("ImageLabel", {
						Image = Element.IconImage.Image,
						Size = UDim2.fromOffset(16, 16),
						BackgroundTransparency = 1,
						LayoutOrder = 1,
						ThemeTag = { ImageColor3 = "Text" },
					})
					Element.DescIconImage.Parent = Element.DescRow
				else
					Element.DescIconImage.Image = Element.IconImage.Image
				end
				Element.DescLabel.Parent = Element.DescRow
				Element.DescLabel.LayoutOrder = 2
				Element.DescLabel.Size = UDim2.new(1, -24, 0, 14)
			else
				if Element.DescRow then
					Element.DescRow:Destroy()
					Element.DescRow = nil
					Element.DescIconImage = nil
				end
				Element.DescLabel.Parent = Element.LabelHolder
				Element.DescLabel.LayoutOrder = 2
				Element.DescLabel.Size = UDim2.new(1, 0, 0, 14)
			end

			if windowRef and windowRef.SearchService then
				windowRef.SearchService:UpdateElement(Element.Frame, { Title = text })
			end
		end

		function Element:SetDesc(set)
			local text = set ~= nil and tostring(set) or ""
			Element.DescLabel.Visible = (text ~= "")
			if RichText.HasMiniMessageTags(text) then
				Element.DescLabel.RichText = true
				Element.DescLabel.Text = RichText.MiniMessageToRichText(text)
			else
				Element.DescLabel.Text = text
			end

			if windowRef and windowRef.SearchService then
				windowRef.SearchService:UpdateElement(Element.Frame, { Description = text })
			end
		end

		function Element:Visible(bool)
			Element.Frame.Visible = bool and true or false
		end

		function Element:GetTitle()
			return Element.TitleLabel.Text
		end

		function Element:GetDesc()
			return Element.DescLabel.Text
		end

		function Element:Destroy()
			scope:Destroy()
		end

		Element:SetTitle(title or "")
		Element:SetDesc(desc or "")

		if windowRef and windowRef.SearchService then
			windowRef.SearchService:RegisterElement(Element.Frame, title, "Element", desc)
		end

		if hover then
			local _, SetTransparency = Creator.SpringMotor(
				Creator.GetThemeProperty("ElementTransparency"),
				Element.Frame,
				"BackgroundTransparency",
				false,
				true,
				libraryRef,
				scope
			)

			scope:AddSignal(Element.Frame.MouseEnter, function()
				SetTransparency(Creator.GetThemeProperty("ElementTransparency") - Creator.GetThemeProperty("HoverChange"))
			end)
			scope:AddSignal(Element.Frame.MouseLeave, function()
				SetTransparency(Creator.GetThemeProperty("ElementTransparency"))
			end)
			scope:AddSignal(Element.Frame.MouseButton1Down, function()
				SetTransparency(Creator.GetThemeProperty("ElementTransparency") + Creator.GetThemeProperty("HoverChange"))
			end)
			scope:AddSignal(Element.Frame.MouseButton1Up, function()
				SetTransparency(Creator.GetThemeProperty("ElementTransparency") - Creator.GetThemeProperty("HoverChange"))
			end)
		end

		return Element
	end
end

__modules["Components/Minimizer"] = function()
	-- Components/Minimizer.lua
	-- Floating PC/Mobile minimizer button with unified Mouse+Touch drag and click-vs-drag threshold.

	local UserInputService = game:GetService("UserInputService")
	local Workspace = game:GetService("Workspace")

	local Creator = __require("Components/Creator")
	local Assets = __require("Components/Assets")
	local Acrylic = __require("Services/Acrylic")
	local Environment = __require("Core/Environment")
	local Cleanup = __require("Core/Cleanup")

	return function(config, parentGui, libraryRef)
		config = config or {}
		local scope = Cleanup.new()
		local New = Creator.New
		local isMobile = Environment.Mobile

		if parentGui then
			parentGui.DisplayOrder = math.max(parentGui.DisplayOrder or 0, 1000)
		end

		local iconAsset = Assets.MinimizerClose
		if type(config.Icon) == "string" and config.Icon ~= "" then
			local resolved = libraryRef and libraryRef:GetIcon(config.Icon)
			if resolved then
				iconAsset = resolved
			elseif config.Icon:match("^rbxassetid://%d+$") then
				iconAsset = config.Icon
			end
		end

		local useAcrylic = (config.Acrylic == true)
		local cornerRadius = tonumber(config.Corner)
		local backgroundTransparency = type(config.Transparency) == "number" and math.clamp(config.Transparency, 0, 1) or 0
		local draggable = (config.Draggable ~= false)

		local defaultPos = isMobile and UDim2.new(0.45, 0, 0.025, 0) or UDim2.new(0, 300, 0, 20)
		local holder = New("Frame", {
			Name = "FluentMinimizer",
			Parent = parentGui,
			Size = config.Size or UDim2.fromOffset(36, 36),
			Position = config.Position or defaultPos,
			BackgroundTransparency = 1,
			ZIndex = 999999999,
			Visible = (config.Visible ~= false),
		}, nil, scope)

		if useAcrylic then
			local miniAcrylic = Acrylic.AcrylicPaint(true)
			scope:Add(miniAcrylic)
			miniAcrylic.Frame.Parent = holder
			miniAcrylic.Frame.Size = UDim2.fromScale(1, 1)
			if miniAcrylic.AddParent then
				miniAcrylic.AddParent(holder)
			end

			local desiredCorner = UDim.new(0, cornerRadius or 0)
			for _, descendant in ipairs(miniAcrylic.Frame:GetDescendants()) do
				if descendant:IsA("UICorner") then
					descendant.CornerRadius = desiredCorner
				elseif descendant:IsA("ImageLabel") then
					descendant.Size = UDim2.fromScale(1, 1)
					descendant.Position = UDim2.new(0.5, 0, 0.5, 0)
					descendant.AnchorPoint = Vector2.new(0.5, 0.5)
				end
			end
		end

		local iconLabel = New("ImageLabel", {
			Name = "Icon",
			Image = iconAsset,
			Size = UDim2.new(0.8, 0, 0.8, 0),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			ThemeTag = { ImageColor3 = "Text" },
		}, {
			New("UIAspectRatioConstraint", {
				AspectRatio = 1,
				AspectType = Enum.AspectType.FitWithinMaxSize,
			}),
		})

		local button = New("TextButton", {
			Name = "MinimizeButton",
			Parent = holder,
			Size = UDim2.fromScale(1, 1),
			BorderSizePixel = 0,
			BackgroundTransparency = backgroundTransparency,
			AutoButtonColor = true,
			ZIndex = holder.ZIndex + 1,
			ThemeTag = { BackgroundColor3 = "Element" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, cornerRadius or (isMobile and 12 or 14)) }),
			New("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Transparency = isMobile and 0.7 or 0.6,
				Thickness = isMobile and 1.5 or 2,
				ThemeTag = { Color = "ElementBorder" },
			}),
			iconLabel,
		})

		local dragging = false
		local movedEnough = false
		local dragStart = nil
		local startPos = nil

		if draggable then
			scope:AddSignal(button.InputBegan, function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragging = true
					movedEnough = false
					dragStart = input.Position
					startPos = holder.Position
				end
			end)

			scope:AddSignal(UserInputService.InputChanged, function(input)
				if not dragging or not dragStart or not startPos then
					return
				end
				if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
					local delta = input.Position - dragStart
					if delta.Magnitude > 5 then
						movedEnough = true
					end
					local cam = Workspace.CurrentCamera
					local viewport = cam and cam.ViewportSize or Vector2.new(1920, 1080)
					local size = holder.AbsoluteSize
					local newX = math.clamp(startPos.X.Offset + delta.X, 0, math.max(0, viewport.X - size.X))
					local newY = math.clamp(startPos.Y.Offset + delta.Y, 0, math.max(0, viewport.Y - size.Y))
					holder.Position = UDim2.fromOffset(newX, newY)
				end
			end)

			scope:AddSignal(UserInputService.InputEnded, function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragging = false
				end
			end)
		end

		scope:AddSignal(button.MouseButton1Click, function()
			if movedEnough then
				movedEnough = false
				return
			end
			if libraryRef and libraryRef.Window then
				libraryRef.Window:Minimize()
			end
		end)

		local controller = {
			Holder = holder,
			Button = button,
			Icon = iconLabel,
			Scope = scope,
		}

		function controller:SetMinimizedState(minimized)
			iconLabel.Image = minimized and Assets.MinimizerOpen or Assets.MinimizerClose
		end

		function controller:Destroy()
			scope:Destroy()
		end

		return controller
	end
end

__modules["Components/Notification"] = function()
	-- Components/Notification.lua
	-- Toast notification stack with fixed Assets.Close icon, Glass transparency, and Cleanup scope.

	local Creator = __require("Components/Creator")
	local Assets = __require("Components/Assets")
	local Acrylic = __require("Services/Acrylic")
	local Flipper = __require("Core/Flipper")
	local Cleanup = __require("Core/Cleanup")

	local Notification = {
		Holder = nil,
		Library = nil,
	}

	function Notification:Init(gui, libraryRef)
		self.Library = libraryRef
		if libraryRef then
			libraryRef.ActiveNotifications = libraryRef.ActiveNotifications or {}
		end

		self.Holder = Creator.New("Frame", {
			Position = UDim2.new(1, -30, 1, -30),
			Size = UDim2.new(0, 310, 1, -30),
			AnchorPoint = Vector2.new(1, 1),
			BackgroundTransparency = 1,
			Parent = gui,
		}, {
			Creator.New("UIListLayout", {
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Bottom,
				Padding = UDim.new(0, 20),
			}),
		})
	end

	function Notification:New(config)
		config = config or {}
		config.Title = config.Title or "Title"
		config.Content = config.Content or "Content"
		config.SubContent = config.SubContent or ""

		if not self.Holder or not self.Holder.Parent then
			return nil
		end

		local scope = Cleanup.new()
		local New = Creator.New
		local libraryRef = self.Library
		local useAcrylic = libraryRef and libraryRef.UseAcrylic or false

		local notif = {
			Closed = false,
			Scope = scope,
		}

		notif.AcrylicPaint = Acrylic.AcrylicPaint(useAcrylic)
		scope:Add(notif.AcrylicPaint)

		notif.Title = New("TextLabel", {
			Position = UDim2.new(0, 14, 0, 17),
			Text = config.Title,
			RichText = true,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextTransparency = 0,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			Size = UDim2.new(1, -38, 0, 12),
			TextWrapped = true,
			BackgroundTransparency = 1,
			ThemeTag = { TextColor3 = "Text" },
		})

		notif.ContentLabel = New("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
			Text = config.Content,
			TextColor3 = Color3.fromRGB(240, 240, 240),
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(1, 0, 0, 14),
			BackgroundTransparency = 1,
			TextWrapped = true,
			Visible = config.Content ~= "",
			ThemeTag = { TextColor3 = "Text" },
		})

		notif.SubContentLabel = New("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
			Text = config.SubContent,
			TextColor3 = Color3.fromRGB(240, 240, 240),
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(1, 0, 0, 14),
			BackgroundTransparency = 1,
			TextWrapped = true,
			Visible = config.SubContent ~= "",
			ThemeTag = { TextColor3 = "SubText" },
		})

		notif.LabelHolder = New("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(14, 40),
			Size = UDim2.new(1, -28, 0, 0),
		}, {
			New("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 3),
			}),
			notif.ContentLabel,
			notif.SubContentLabel,
		})

		notif.CloseButton = New("TextButton", {
			Text = "",
			Position = UDim2.new(1, -14, 0, 13),
			Size = UDim2.fromOffset(20, 20),
			AnchorPoint = Vector2.new(1, 0),
			BackgroundTransparency = 1,
		}, {
			New("ImageLabel", {
				Image = Assets.Close,
				Size = UDim2.fromOffset(16, 16),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				ThemeTag = { ImageColor3 = "Text" },
			}),
		})

		notif.Root = New("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.fromScale(1, 0),
		}, {
			notif.AcrylicPaint.Frame,
			notif.Title,
			notif.CloseButton,
			notif.LabelHolder,
		})

		notif.Holder = New("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 200),
			Parent = self.Holder,
		}, {
			notif.Root,
		}, scope)

		local rootMotor = Flipper.GroupMotor.new({
			Scale = 1,
			Offset = 60,
		})
		scope:Add(rootMotor)

		rootMotor:onStep(function(values)
			if notif.Root and notif.Root.Parent then
				notif.Root.Position = UDim2.new(values.Scale, values.Offset, 0, 0)
			end
		end)

		scope:AddSignal(notif.CloseButton.MouseButton1Click, function()
			notif:Close()
		end)

		function notif:ApplyTransparency()
			if libraryRef and libraryRef.Theme == "Glass" and libraryRef.UseAcrylic then
				local value = libraryRef.NotificationTransparency or 1
				local notifTransparency = 0.85 + (value * 0.08)
				if value > 1 then
					notifTransparency = 0.93 + ((value - 1) * 0.04)
				end
				local notifBgTransparency = 0.8 + (value * 0.1)
				if value > 1 then
					notifBgTransparency = 0.9 + ((value - 1) * 0.05)
				end

				if notif.AcrylicPaint and notif.AcrylicPaint.Model then
					notif.AcrylicPaint.Model.Transparency = math.min(notifTransparency, 0.97)
				end
				if notif.AcrylicPaint and notif.AcrylicPaint.Frame then
					local bg = notif.AcrylicPaint.Frame:FindFirstChild("Background")
					if bg then
						bg.BackgroundTransparency = math.min(notifBgTransparency, 0.95)
					end
				end
			end
		end

		function notif:Open()
			local contentSize = notif.LabelHolder.AbsoluteSize.Y
			notif.Holder.Size = UDim2.new(1, 0, 0, 58 + contentSize)
			rootMotor:setGoal({
				Scale = Flipper.Spring.new(0, { frequency = 5 }),
				Offset = Flipper.Spring.new(0, { frequency = 5 }),
			})
			task.delay(0.1, function()
				if not notif.Closed then
					notif:ApplyTransparency()
				end
			end)
		end

		function notif:Close()
			if notif.Closed then
				return
			end
			notif.Closed = true

			if libraryRef and libraryRef.ActiveNotifications then
				for i, item in ipairs(libraryRef.ActiveNotifications) do
					if item == notif then
						table.remove(libraryRef.ActiveNotifications, i)
						break
					end
				end
			end

			rootMotor:setGoal({
				Scale = Flipper.Spring.new(1, { frequency = 5 }),
				Offset = Flipper.Spring.new(60, { frequency = 5 }),
			})
			task.delay(0.4, function()
				scope:Destroy()
			end)
		end

		if libraryRef and libraryRef.ActiveNotifications then
			table.insert(libraryRef.ActiveNotifications, notif)
		end

		notif:Open()

		if config.Duration then
			task.delay(config.Duration, function()
				notif:Close()
			end)
		end

		return notif
	end

	return Notification
end

__modules["Components/Section"] = function()
	-- Components/Section.lua
	-- Section container with SearchService registration and Cleanup scope.

	local Creator = __require("Components/Creator")
	local Cleanup = __require("Core/Cleanup")

	return function(title, parent, icon, windowRef)
		local scope = Cleanup.new()
		local New = Creator.New

		local Section = {
			Scope = scope,
		}

		Section.Layout = New("UIListLayout", {
			Padding = UDim.new(0, 5),
			SortOrder = Enum.SortOrder.LayoutOrder,
		})

		Section.Container = New("Frame", {
			Name = "Container",
			Size = UDim2.new(1, 0, 0, 26),
			Position = UDim2.fromOffset(0, 24),
			BackgroundTransparency = 1,
		}, {
			Section.Layout,
		})

		local sectionHeader = New("Frame", {
			Size = UDim2.new(1, -16, 0, 18),
			Position = UDim2.fromOffset(0, 2),
			BackgroundTransparency = 1,
		}, {
			New("UIListLayout", {
				Padding = UDim.new(0, 5),
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),
			icon and New("ImageLabel", {
				Image = icon,
				Size = UDim2.fromOffset(16, 16),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
				ThemeTag = { ImageColor3 = "Text" },
			}) or nil,
			New("TextLabel", {
				RichText = true,
				Text = title or "",
				TextTransparency = 0,
				FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
				TextSize = 18,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				Size = UDim2.fromScale(0, 1),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				LayoutOrder = 2,
				ThemeTag = { TextColor3 = "Text" },
			}),
		})

		Section.Root = New("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 26),
			LayoutOrder = 7,
			Parent = parent,
		}, {
			sectionHeader,
			Section.Container,
		}, scope)

		scope:AddSignal(Section.Layout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
			local contentY = Section.Layout.AbsoluteContentSize.Y
			Section.Container.Size = UDim2.new(1, 0, 0, contentY)
			Section.Root.Size = UDim2.new(1, 0, 0, contentY + 25)
		end)

		if windowRef and windowRef.SearchService then
			windowRef.SearchService:RegisterSection(Section.Root, Section.Container, title, parent)
		end

		function Section:Destroy()
			scope:Destroy()
		end

		return Section
	end
end

__modules["Components/Tab"] = function()
	-- Components/Tab.lua
	-- Tab and SubTab manager with smooth Flipper transitions and Cleanup scopes.

	local Creator = __require("Components/Creator")
	local SectionComponent = __require("Components/Section")
	local Flipper = __require("Core/Flipper")
	local Environment = __require("Core/Environment")
	local Cleanup = __require("Core/Cleanup")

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
end

__modules["Components/Textbox"] = function()
	-- Components/Textbox.lua
	-- Reusable Textbox with focus indicator and horizontal cursor tracking.

	local TextService = game:GetService("TextService")
	local Creator = __require("Components/Creator")
	local Cleanup = __require("Core/Cleanup")

	return function(parent, acrylic)
		acrylic = acrylic or false
		local scope = Cleanup.new()
		local New = Creator.New

		local Textbox = {
			Scope = scope,
		}

		Textbox.Input = New("TextBox", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
			TextColor3 = Color3.fromRGB(200, 200, 200),
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromOffset(10, 0),
			ThemeTag = {
				TextColor3 = "Text",
				PlaceholderColor3 = "SubText",
			},
		})

		Textbox.Container = New("Frame", {
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			Position = UDim2.new(0, 6, 0, 0),
			Size = UDim2.new(1, -12, 1, 0),
		}, {
			Textbox.Input,
		})

		Textbox.Indicator = New("Frame", {
			Size = UDim2.new(1, -4, 0, 1),
			Position = UDim2.new(0, 2, 1, 0),
			AnchorPoint = Vector2.new(0, 1),
			BackgroundTransparency = acrylic and 0.5 or 0,
			ThemeTag = {
				BackgroundColor3 = acrylic and "InputIndicator" or "DialogInputLine",
			},
		})

		Textbox.Frame = New("Frame", {
			Size = UDim2.new(0, 0, 0, 30),
			BackgroundTransparency = acrylic and 0.9 or 0,
			Parent = parent,
			ThemeTag = {
				BackgroundColor3 = acrylic and "Input" or "DialogInput",
			},
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 4) }),
			New("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Transparency = acrylic and 0.5 or 0.65,
				ThemeTag = {
					Color = acrylic and "InElementBorder" or "DialogButtonBorder",
				},
			}),
			Textbox.Indicator,
			Textbox.Container,
		}, scope)

		local function updateScroll()
			local PADDING = 2
			local reveal = Textbox.Container.AbsoluteSize.X

			if not Textbox.Input:IsFocused() or Textbox.Input.TextBounds.X <= reveal - 2 * PADDING then
				Textbox.Input.Position = UDim2.new(0, PADDING, 0, 0)
				return
			end

			local cursor = Textbox.Input.CursorPosition
			if cursor ~= -1 then
				local subtext = string.sub(Textbox.Input.Text, 1, cursor - 1)
				local width = TextService:GetTextSize(
					subtext,
					Textbox.Input.TextSize,
					Textbox.Input.Font,
					Vector2.new(math.huge, math.huge)
				).X

				local currentCursorPos = Textbox.Input.Position.X.Offset + width
				if currentCursorPos < PADDING then
					Textbox.Input.Position = UDim2.fromOffset(PADDING - width, 0)
				elseif currentCursorPos > reveal - PADDING - 1 then
					Textbox.Input.Position = UDim2.fromOffset(reveal - width - PADDING - 1, 0)
				end
			end
		end

		task.spawn(updateScroll)

		scope:AddSignal(Textbox.Input:GetPropertyChangedSignal("Text"), updateScroll)
		scope:AddSignal(Textbox.Input:GetPropertyChangedSignal("CursorPosition"), updateScroll)

		scope:AddSignal(Textbox.Input.Focused, function()
			updateScroll()
			Textbox.Indicator.Size = UDim2.new(1, -2, 0, 2)
			Textbox.Indicator.Position = UDim2.new(0, 1, 1, 0)
			Textbox.Indicator.BackgroundTransparency = 0
			Creator.OverrideTag(Textbox.Frame, { BackgroundColor3 = acrylic and "InputFocused" or "DialogHolder" })
			Creator.OverrideTag(Textbox.Indicator, { BackgroundColor3 = "InputIndicatorFocus" })
		end)

		scope:AddSignal(Textbox.Input.FocusLost, function()
			updateScroll()
			Textbox.Indicator.Size = UDim2.new(1, -4, 0, 1)
			Textbox.Indicator.Position = UDim2.new(0, 2, 1, 0)
			Textbox.Indicator.BackgroundTransparency = 0.5
			Creator.OverrideTag(Textbox.Frame, { BackgroundColor3 = acrylic and "Input" or "DialogInput" })
			Creator.OverrideTag(Textbox.Indicator, { BackgroundColor3 = acrylic and "InputIndicator" or "DialogInputLine" })
		end)

		function Textbox:Destroy()
			scope:Destroy()
		end

		return Textbox
	end
end

__modules["Components/TitleBar"] = function()
	-- Components/TitleBar.lua
	-- Window title bar with Icon, Title, SubTitle, and Min/Max/Close controls.

	local Creator = __require("Components/Creator")
	local Assets = __require("Components/Assets")
	local Cleanup = __require("Core/Cleanup")

	return function(config)
		local scope = Cleanup.new()
		local New = Creator.New
		local libraryRef = config.Library
		local windowRef = config.Window

		local TitleBar = {
			Scope = scope,
		}

		local function barButton(icon, pos, parent, callback)
			local btn = {
				Callback = callback or function() end,
			}

			btn.Frame = New("TextButton", {
				Size = UDim2.new(0, 34, 1, -8),
				AnchorPoint = Vector2.new(1, 0),
				BackgroundTransparency = 1,
				Parent = parent,
				Position = pos,
				Text = "",
				ThemeTag = { BackgroundColor3 = "Text" },
			}, {
				New("UICorner", { CornerRadius = UDim.new(0, 7) }),
				New("ImageLabel", {
					Image = icon,
					Size = UDim2.fromOffset(16, 16),
					Position = UDim2.fromScale(0.5, 0.5),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Name = "Icon",
					ThemeTag = { ImageColor3 = "Text" },
				}),
			}, scope)

			local _, SetTransparency = Creator.SpringMotor(1, btn.Frame, "BackgroundTransparency", false, false, libraryRef, scope)

			scope:AddSignal(btn.Frame.MouseEnter, function()
				SetTransparency(0.94)
			end)
			scope:AddSignal(btn.Frame.MouseLeave, function()
				SetTransparency(1, true)
			end)
			scope:AddSignal(btn.Frame.MouseButton1Down, function()
				SetTransparency(0.96)
			end)
			scope:AddSignal(btn.Frame.MouseButton1Up, function()
				SetTransparency(0.94)
			end)
			scope:AddSignal(btn.Frame.MouseButton1Click, function()
				btn.Callback()
			end)

			btn.SetCallback = function(func)
				btn.Callback = func or function() end
			end

			return btn
		end

		TitleBar.Frame = New("Frame", {
			Size = UDim2.new(1, 0, 0, 42),
			BackgroundTransparency = 1,
			Parent = config.Parent,
		}, {
			New("Frame", {
				Size = UDim2.new(1, -16, 1, 0),
				Position = UDim2.new(0, 12, 0, 0),
				BackgroundTransparency = 1,
			}, {
				New("UIListLayout", {
					Padding = UDim.new(0, 5),
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),
				config.Icon and New("ImageLabel", {
					Image = config.Icon,
					Size = UDim2.fromOffset(20, 20),
					BackgroundTransparency = 1,
					LayoutOrder = 1,
					ThemeTag = { ImageColor3 = "Text" },
				}) or nil,
				New("TextLabel", {
					RichText = true,
					Text = config.Title or "",
					FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center,
					Size = UDim2.fromScale(0, 1),
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundTransparency = 1,
					LayoutOrder = config.Icon and 2 or 1,
					ThemeTag = { TextColor3 = "Text" },
				}),
				config.SubTitle and New("TextLabel", {
					RichText = true,
					Text = config.SubTitle,
					TextTransparency = 0.4,
					FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center,
					Size = UDim2.fromScale(0, 1),
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundTransparency = 1,
					LayoutOrder = config.Icon and 3 or 2,
					ThemeTag = { TextColor3 = "Text" },
				}) or nil,
			}),
			New("Frame", {
				BackgroundTransparency = 0.5,
				Size = UDim2.new(1, 0, 0, 1),
				Position = UDim2.new(0, 0, 1, 0),
				ThemeTag = { BackgroundColor3 = "TitleBarLine" },
			}),
		}, scope)

		TitleBar.CloseButton = barButton(Assets.Close, UDim2.new(1, -4, 0, 4), TitleBar.Frame, function()
			if windowRef and windowRef.Dialog then
				windowRef:Dialog({
					Title = "Close",
					Content = "Are you sure you want to unload the interface?",
					Buttons = {
						{
							Title = "Yes",
							Callback = function()
								if libraryRef and libraryRef.Destroy then
									libraryRef:Destroy()
								end
							end,
						},
						{
							Title = "No",
						},
					},
				})
			end
		end)

		TitleBar.MaxButton = barButton(Assets.Max, UDim2.new(1, -40, 0, 4), TitleBar.Frame, function()
			if windowRef and windowRef.Maximize then
				windowRef.Maximize(not windowRef.Maximized)
			end
		end)

		TitleBar.MinButton = barButton(Assets.Min, UDim2.new(1, -80, 0, 4), TitleBar.Frame, function()
			if windowRef and windowRef.Minimize then
				windowRef:Minimize()
			end
		end)

		function TitleBar:Destroy()
			scope:Destroy()
		end

		return TitleBar
	end
end

__modules["Components/Tooltip"] = function()
	-- Components/Tooltip.lua
	-- Shared single-instance floating tooltip for PC hover and Mobile tap.

	local TextService = game:GetService("TextService")
	local UserInputService = game:GetService("UserInputService")
	local Workspace = game:GetService("Workspace")

	local Creator = __require("Components/Creator")
	local Cleanup = __require("Core/Cleanup")

	local Tooltip = {
		_initialized = false,
		_scope = nil,
		_frame = nil,
		_label = nil,
		_activeTarget = nil,
	}

	function Tooltip:Init(gui)
		if self._initialized then
			return
		end
		self._initialized = true
		self._scope = Cleanup.new()
		local New = Creator.New

		self._label = New("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
			Text = "",
			TextSize = 12,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -16, 1, -12),
			Position = UDim2.fromOffset(8, 6),
			ThemeTag = { TextColor3 = "Text" },
		})

		self._frame = New("Frame", {
			Name = "FluentTooltip",
			Size = UDim2.fromOffset(200, 32),
			Position = UDim2.fromOffset(0, 0),
			Visible = false,
			ZIndex = 100,
			Parent = gui,
			ThemeTag = { BackgroundColor3 = "Dialog" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 6) }),
			New("UIStroke", {
				Transparency = 0.35,
				ThemeTag = { Color = "DialogBorder" },
			}),
			self._label,
		})

		self._scope:Add(self._frame)
		self._scope:AddSignal(UserInputService.InputBegan, function(input)
			if not self._frame or not self._frame.Visible then
				return
			end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				local pos = input.Position
				local absPos = self._frame.AbsolutePosition
				local absSize = self._frame.AbsoluteSize
				local insideTooltip = pos.X >= absPos.X and pos.X <= absPos.X + absSize.X and pos.Y >= absPos.Y and pos.Y <= absPos.Y + absSize.Y
				if not insideTooltip and self._activeTarget then
					local tPos = self._activeTarget.AbsolutePosition
					local tSize = self._activeTarget.AbsoluteSize
					local insideTarget = pos.X >= tPos.X and pos.X <= tPos.X + tSize.X and pos.Y >= tPos.Y and pos.Y <= tPos.Y + tSize.Y
					if not insideTarget then
						self:Hide()
					end
				end
			end
		end)
	end

	function Tooltip:Show(targetFrame, text)
		if not self._frame or not targetFrame or type(text) ~= "string" or text == "" then
			return
		end

		local maxWidth = 240
		local bounds = TextService:GetTextSize(text, 12, Enum.Font.Gotham, Vector2.new(maxWidth - 16, 1000))
		local width = math.clamp(bounds.X + 18, 80, maxWidth)
		local height = math.max(28, bounds.Y + 14)

		self._label.Text = text
		self._frame.Size = UDim2.fromOffset(width, height)

		local cam = Workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local absPos = targetFrame.AbsolutePosition
		local absSize = targetFrame.AbsoluteSize

		local x = absPos.X + absSize.X - width
		if x < 8 then
			x = absPos.X
		end
		if x + width > vp.X - 8 then
			x = math.max(8, vp.X - width - 8)
		end

		local y = absPos.Y - height - 6
		if y < 8 then
			y = absPos.Y + absSize.Y + 6
		end
		if y + height > vp.Y - 8 then
			y = math.max(8, vp.Y - height - 8)
		end

		self._frame.Position = UDim2.fromOffset(math.floor(x), math.floor(y))
		self._frame.Visible = true
		self._activeTarget = targetFrame
	end

	function Tooltip:Hide()
		if self._frame then
			self._frame.Visible = false
		end
		self._activeTarget = nil
	end

	function Tooltip:Attach(triggerObj, targetFrame, text, scope)
		if not triggerObj or type(text) ~= "string" or text == "" then
			return
		end
		local anchor = targetFrame or triggerObj

		local function addConn(sig, fn)
			if scope and scope.AddSignal then
				scope:AddSignal(sig, fn)
			else
				sig:Connect(fn)
			end
		end

		if triggerObj:IsA("GuiButton") then
			addConn(triggerObj.MouseButton1Click, function()
				if self._frame and self._frame.Visible and self._activeTarget == anchor then
					self:Hide()
				else
					self:Show(anchor, text)
				end
			end)
		end

		addConn(triggerObj.MouseEnter, function()
			self:Show(anchor, text)
		end)

		addConn(triggerObj.MouseLeave, function()
			if self._activeTarget == anchor then
				self:Hide()
			end
		end)
	end

	function Tooltip:Destroy()
		if self._scope then
			self._scope:Destroy()
			self._scope = nil
		end
		self._frame = nil
		self._label = nil
		self._activeTarget = nil
		self._initialized = false
	end

	return Tooltip
end

__modules["Components/Watermark"] = function()
	-- Components/Watermark.lua
	-- Draggable floating HUD / Watermark with throttled FPS + Ping and custom status text.

	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local Stats = game:GetService("Stats")
	local UserInputService = game:GetService("UserInputService")
	local Workspace = game:GetService("Workspace")

	local Creator = __require("Components/Creator")
	local Cleanup = __require("Core/Cleanup")

	local function clampPosition(x, y, size)
		local cam = Workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local maxX = math.max(8, vp.X - size.X - 8)
		local maxY = math.max(8, vp.Y - size.Y - 8)
		return math.clamp(x, 8, maxX), math.clamp(y, 8, maxY)
	end

	return function(config, parentGui, libraryRef)
		config = type(config) == "table" and config or {}
		local scope = Cleanup.new()
		local New = Creator.New

		local showFPS = config.ShowFPS ~= false
		local showPing = config.ShowPing ~= false
		local baseTitle = config.Title or "FluentRemake"
		local customStatus = config.Status or ""

		local controller = {
			Scope = scope,
			Visible = config.Visible ~= false,
			Title = baseTitle,
			Status = customStatus,
		}

		local statusDot = New("Frame", {
			Size = UDim2.fromOffset(8, 8),
			BackgroundColor3 = config.StatusColor or Color3.fromRGB(60, 210, 110),
			LayoutOrder = 1,
		}, {
			New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})

		local infoLabel = New("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal),
			Text = baseTitle,
			TextSize = 12,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 20),
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			ThemeTag = { TextColor3 = "Text" },
		})

		local root = New("Frame", {
			Name = "FluentWatermark",
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 28),
			Position = config.Position or UDim2.fromOffset(16, 16),
			BackgroundTransparency = 0.15,
			Visible = controller.Visible,
			ZIndex = 90,
			Parent = parentGui,
			ThemeTag = { BackgroundColor3 = "Dialog" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 8) }),
			New("UIStroke", {
				Transparency = 0.4,
				ThemeTag = { Color = "DialogBorder" },
			}),
			New("UIPadding", {
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
			}),
			New("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 8),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			statusDot,
			infoLabel,
		})
		scope:Add(root)
		controller.Frame = root

		local lastFps = 60
		local lastPing = 0

		local function refreshText()
			local parts = { controller.Title }
			if controller.Status ~= "" then
				table.insert(parts, controller.Status)
			end
			if showFPS then
				table.insert(parts, string.format("%d FPS", lastFps))
			end
			if showPing then
				table.insert(parts, string.format("%d ms", lastPing))
			end
			infoLabel.Text = table.concat(parts, "  |  ")
		end

		local function readPingMs()
			local ok, val = pcall(function()
				local net = Stats and Stats:FindFirstChild("Network")
				local serverStats = net and net:FindFirstChild("ServerStatsItem")
				local dataPing = serverStats and serverStats:FindFirstChild("Data Ping")
				if dataPing then
					return math.floor(dataPing:GetValue())
				end
				local lp = Players.LocalPlayer
				if lp and lp.GetNetworkPing then
					return math.floor(lp:GetNetworkPing() * 1000)
				end
				return 0
			end)
			return (ok and type(val) == "number") and math.max(0, val) or 0
		end

		-- Throttled 0.5s telemetry update
		local elapsed = 0
		local frames = 0
		scope:AddSignal(RunService.Heartbeat, function(dt)
			if not controller.Visible then
				return
			end
			elapsed = elapsed + dt
			frames = frames + 1
			if elapsed >= 0.5 then
				lastFps = math.max(1, math.floor((frames / elapsed) + 0.5))
				if showPing then
					lastPing = readPingMs()
				end
				elapsed = 0
				frames = 0
				refreshText()
			end
		end)

		-- Draggable (Mouse + Touch)
		local dragging = false
		local dragInput = nil
		local dragStart = nil
		local startPos = nil

		scope:AddSignal(root.InputBegan, function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragInput = input
				dragStart = input.Position
				startPos = root.AbsolutePosition
				local stateConn
				stateConn = input:GetPropertyChangedSignal("UserInputState"):Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
						dragInput = nil
						if stateConn then
							stateConn:Disconnect()
						end
					end
				end)
			end
		end)

		scope:AddSignal(UserInputService.InputChanged, function(input)
			if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				local delta = input.Position - dragStart
				local nx, ny = clampPosition(startPos.X + delta.X, startPos.Y + delta.Y, root.AbsoluteSize)
				root.Position = UDim2.fromOffset(math.floor(nx), math.floor(ny))
			end
		end)

		function controller:SetText(text)
			controller.Title = tostring(text or "")
			refreshText()
		end

		function controller:SetStatus(text, color)
			controller.Status = tostring(text or "")
			if typeof(color) == "Color3" then
				statusDot.BackgroundColor3 = color
			end
			refreshText()
		end

		function controller:SetVisible(visible)
			controller.Visible = visible == true
			root.Visible = controller.Visible
			if controller.Visible then
				refreshText()
			end
		end

		function controller:Destroy()
			scope:Destroy()
			if libraryRef and libraryRef.WatermarkController == controller then
				libraryRef.WatermarkController = nil
				libraryRef.Watermark = nil
			end
		end

		refreshText()
		return controller
	end
end

__modules["Components/Window"] = function()
	-- Components/Window.lua
	-- Responsive Window container with Drag, Resize (Mouse + Touch), Search, UserInfo, and Cleanup scope.

	local Players = game:GetService("Players")
	local UserInputService = game:GetService("UserInputService")
	local Workspace = game:GetService("Workspace")

	local Creator = __require("Components/Creator")
	local Assets = __require("Components/Assets")
	local TitleBar = __require("Components/TitleBar")
	local DialogModule = __require("Components/Dialog")
	local TabModule = __require("Components/Tab")
	local Acrylic = __require("Services/Acrylic")
	local SearchService = __require("Services/SearchService")
	local Flipper = __require("Core/Flipper")
	local Cleanup = __require("Core/Cleanup")
	local Environment = __require("Core/Environment")
	local MathUtils = __require("Utilities/MathUtils")
	local Translator = __require("Localization/Translator")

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
end

__modules["Core/Cleanup"] = function()
	-- Core/Cleanup.lua
	-- Deterministic Scope/Maid for RBXScriptConnections, custom Signals, Flipper motors, threads, and Instances.

	local Cleanup = {}
	Cleanup.__index = Cleanup

	function Cleanup.new()
		return setmetatable({
			_tasks = {},
			_destroyed = false,
		}, Cleanup)
	end

	function Cleanup:Add(item, methodName)
		if item == nil then
			return nil
		end
		if self._destroyed then
			Cleanup._dispose(item, methodName)
			return item
		end
		table.insert(self._tasks, { item = item, method = methodName })
		return item
	end

	function Cleanup:AddSignal(rbxSignal, callback)
		if not rbxSignal or type(callback) ~= "function" then
			return nil
		end
		local conn = rbxSignal:Connect(callback)
		return self:Add(conn)
	end

	function Cleanup:AddTask(fn)
		if type(fn) ~= "function" then
			return nil
		end
		return self:Add(fn)
	end

	function Cleanup._dispose(item, methodName)
		local itemType = typeof(item)
		if itemType == "RBXScriptConnection" then
			if item.Connected then
				pcall(function()
					item:Disconnect()
				end)
			end
		elseif itemType == "Instance" then
			pcall(function()
				item:Destroy()
			end)
		elseif itemType == "thread" then
			pcall(function()
				task.cancel(item)
			end)
		elseif type(item) == "function" then
			pcall(item)
		elseif type(item) == "table" then
			if methodName and type(item[methodName]) == "function" then
				pcall(item[methodName], item)
			elseif type(item.Destroy) == "function" then
				pcall(item.Destroy, item)
			elseif type(item.destroy) == "function" then
				pcall(item.destroy, item)
			elseif type(item.Disconnect) == "function" then
				pcall(item.Disconnect, item)
			elseif type(item.disconnect) == "function" then
				pcall(item.disconnect, item)
			elseif type(item.Clean) == "function" then
				pcall(item.Clean, item)
			end
		end
	end

	function Cleanup:Clean()
		for i = #self._tasks, 1, -1 do
			local entry = self._tasks[i]
			self._tasks[i] = nil
			Cleanup._dispose(entry.item, entry.method)
		end
	end

	function Cleanup:Destroy()
		if self._destroyed then
			return
		end
		self._destroyed = true
		self:Clean()
	end

	return Cleanup
end

__modules["Core/Environment"] = function()
	-- Core/Environment.lua
	-- Safe platform, Studio/Executor detection, GUI parenting, and FileSystem wrappers.

	local RunService = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")
	local Players = game:GetService("Players")

	local Environment = {}

	Environment.IsStudio = RunService:IsStudio()
	Environment.LocalPlayer = Players.LocalPlayer
	Environment.Mobile = not Environment.IsStudio
		and table.find({ Enum.Platform.IOS, Enum.Platform.Android }, UserInputService:GetPlatform()) ~= nil
	Environment.IsFisch = (game.GameId == 5750914919)

	local memoryFS = {
		folders = {},
		files = {},
	}

	local function getGlobal(name)
		local env = (getgenv and getgenv()) or _G
		if type(env) == "table" and env[name] ~= nil then
			return env[name]
		end
		return rawget(_G, name)
	end

	function Environment.GetSafeGuiParent()
		if not Environment.IsStudio then
			local gethuiFn = gethui or getGlobal("gethui")
			if type(gethuiFn) == "function" then
				local ok, result = pcall(gethuiFn)
				if ok and typeof(result) == "Instance" then
					return result
				end
			end
		end

		local localPlayer = Environment.LocalPlayer or Players.LocalPlayer
		if localPlayer then
			local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui") or localPlayer:WaitForChild("PlayerGui", 5)
			if playerGui then
				return playerGui
			end
		end

		local ok, coreGui = pcall(function()
			return game:GetService("CoreGui")
		end)
		if ok and coreGui then
			return coreGui
		end

		return nil
	end

	function Environment.ProtectGui(gui)
		if not gui or Environment.IsStudio then
			return
		end
		local protectFn = protectgui or getGlobal("protectgui") or (syn and syn.protect_gui)
		if type(protectFn) == "function" then
			pcall(protectFn, gui)
		end
	end

	function Environment.IsFolder(path)
		if type(path) ~= "string" or path == "" then
			return false
		end
		if Environment.IsStudio then
			return memoryFS.folders[path] == true
		end
		local fn = isfolder or getGlobal("isfolder")
		if type(fn) ~= "function" then
			return memoryFS.folders[path] == true
		end
		local ok, res = pcall(fn, path)
		return ok and res == true
	end

	function Environment.MakeFolder(path)
		if type(path) ~= "string" or path == "" then
			return false
		end
		if Environment.IsStudio then
			memoryFS.folders[path] = true
			return true
		end
		local fn = makefolder or getGlobal("makefolder")
		if type(fn) ~= "function" then
			memoryFS.folders[path] = true
			return true
		end
		local ok = pcall(fn, path)
		return ok
	end

	function Environment.IsFile(path)
		if type(path) ~= "string" or path == "" then
			return false
		end
		if Environment.IsStudio then
			return memoryFS.files[path] ~= nil
		end
		local fn = isfile or getGlobal("isfile")
		if type(fn) ~= "function" then
			return memoryFS.files[path] ~= nil
		end
		local ok, res = pcall(fn, path)
		return ok and res == true
	end

	function Environment.ReadFile(path)
		if type(path) ~= "string" or path == "" then
			return nil, "invalid path"
		end
		if Environment.IsStudio then
			if memoryFS.files[path] ~= nil then
				return memoryFS.files[path], nil
			end
			return nil, "file not found"
		end
		local fn = readfile or getGlobal("readfile")
		if type(fn) ~= "function" then
			if memoryFS.files[path] ~= nil then
				return memoryFS.files[path], nil
			end
			return nil, "readfile unavailable"
		end
		local ok, res = pcall(fn, path)
		if ok then
			return res, nil
		end
		return nil, tostring(res)
	end

	function Environment.WriteFile(path, content)
		if type(path) ~= "string" or path == "" then
			return false, "invalid path"
		end
		if Environment.IsStudio then
			memoryFS.files[path] = tostring(content or "")
			return true, nil
		end
		local fn = writefile or getGlobal("writefile")
		if type(fn) ~= "function" then
			memoryFS.files[path] = tostring(content or "")
			return true, nil
		end
		local ok, err = pcall(fn, path, tostring(content or ""))
		if ok then
			return true, nil
		end
		return false, tostring(err)
	end

	function Environment.ListFiles(path)
		if type(path) ~= "string" or path == "" then
			return {}
		end
		if Environment.IsStudio then
			local out = {}
			for filePath in pairs(memoryFS.files) do
				if filePath:sub(1, #path) == path then
					table.insert(out, filePath)
				end
			end
			return out
		end
		local fn = listfiles or getGlobal("listfiles")
		if type(fn) ~= "function" then
			return {}
		end
		local ok, res = pcall(fn, path)
		if ok and type(res) == "table" then
			return res
		end
		return {}
	end

	return Environment
end

__modules["Core/Flipper"] = function()
	-- Core/Flipper.lua
	-- Frame-driven spring/linear/instant animation motors without RenderStepped yields.

	local RunService = game:GetService("RunService")
	local Signal = __require("Core/Signal").Signal

	local VELOCITY_THRESHOLD = 0.001
	local POSITION_THRESHOLD = 0.001
	local EPS = 0.0001

	local function isMotor(value)
		local motorType = tostring(value):match("^Motor%((.+)%)$")
		if motorType then
			return true, motorType
		end
		return false
	end

	local Linear = {}
	Linear.__index = Linear

	function Linear.new(targetValue, options)
		assert(targetValue ~= nil, "Missing argument #1: targetValue")
		options = options or {}
		return setmetatable({
			_targetValue = targetValue,
			_velocity = options.velocity or 1,
		}, Linear)
	end

	function Linear:step(state, dt)
		local position = state.value
		local velocity = self._velocity
		local goal = self._targetValue
		local dPos = dt * velocity

		local complete = dPos >= math.abs(goal - position)
		position = position + dPos * (goal > position and 1 or -1)
		if complete then
			position = self._targetValue
			velocity = 0
		end

		return {
			complete = complete,
			value = position,
			velocity = velocity,
		}
	end

	local Instant = {}
	Instant.__index = Instant

	function Instant.new(targetValue)
		return setmetatable({
			_targetValue = targetValue,
		}, Instant)
	end

	function Instant:step()
		return {
			complete = true,
			value = self._targetValue,
		}
	end

	local Spring = {}
	Spring.__index = Spring

	function Spring.new(targetValue, options)
		assert(targetValue ~= nil, "Missing argument #1: targetValue")
		options = options or {}
		return setmetatable({
			_targetValue = targetValue,
			_frequency = options.frequency or 4,
			_dampingRatio = options.dampingRatio or 1,
		}, Spring)
	end

	function Spring:step(state, dt)
		local d = self._dampingRatio
		local f = self._frequency * 2 * math.pi
		local g = self._targetValue
		local p0 = state.value
		local v0 = state.velocity or 0

		local offset = p0 - g
		local decay = math.exp(-d * f * dt)
		local p1, v1

		if d == 1 then
			p1 = (offset * (1 + f * dt) + v0 * dt) * decay + g
			v1 = (v0 * (1 - f * dt) - offset * (f * f * dt)) * decay
		elseif d < 1 then
			local c = math.sqrt(1 - d * d)
			local i = math.cos(f * c * dt)
			local j = math.sin(f * c * dt)

			local z
			if c > EPS then
				z = j / c
			else
				local a = dt * f
				z = a + ((a * a) * (c * c) * (c * c) / 20 - c * c) * (a * a * a) / 6
			end

			local y
			if f * c > EPS then
				y = j / (f * c)
			else
				local b = f * c
				y = dt + ((dt * dt) * (b * b) * (b * b) / 20 - b * b) * (dt * dt * dt) / 6
			end

			p1 = (offset * (i + d * z) + v0 * y) * decay + g
			v1 = (v0 * (i - z * d) - offset * (z * f)) * decay
		else
			local c = math.sqrt(d * d - 1)
			local r1 = -f * (d - c)
			local r2 = -f * (d + c)
			local co2 = (v0 - offset * r1) / (2 * f * c)
			local co1 = offset - co2
			local e1 = co1 * math.exp(r1 * dt)
			local e2 = co2 * math.exp(r2 * dt)
			p1 = e1 + e2 + g
			v1 = e1 * r1 + e2 * r2
		end

		local complete = math.abs(v1) < VELOCITY_THRESHOLD and math.abs(p1 - g) < POSITION_THRESHOLD
		return {
			complete = complete,
			value = complete and g or p1,
			velocity = v1,
		}
	end

	local function noop() end

	local BaseMotor = {}
	BaseMotor.__index = BaseMotor

	function BaseMotor.new()
		return setmetatable({
			_onStep = Signal.new(),
			_onStart = Signal.new(),
			_onComplete = Signal.new(),
			_destroyed = false,
		}, BaseMotor)
	end

	function BaseMotor:onStep(handler)
		return self._onStep:Connect(handler)
	end

	function BaseMotor:onStart(handler)
		return self._onStart:Connect(handler)
	end

	function BaseMotor:onComplete(handler)
		return self._onComplete:Connect(handler)
	end

	function BaseMotor:start()
		if self._destroyed then
			return
		end
		if not self._connection then
			self._connection = RunService.RenderStepped:Connect(function(deltaTime)
				if self._destroyed then
					self:stop()
					return
				end
				self:step(deltaTime)
			end)
		end
	end

	function BaseMotor:stop()
		if self._connection then
			self._connection:Disconnect()
			self._connection = nil
		end
	end

	function BaseMotor:destroy()
		self._destroyed = true
		self:stop()
		self._onStep:Destroy()
		self._onStart:Destroy()
		self._onComplete:Destroy()
	end

	BaseMotor.Destroy = BaseMotor.destroy
	BaseMotor.step = noop
	BaseMotor.getValue = noop
	BaseMotor.setGoal = noop

	function BaseMotor:__tostring()
		return "Motor"
	end

	local SingleMotor = setmetatable({}, BaseMotor)
	SingleMotor.__index = SingleMotor

	function SingleMotor.new(initialValue, useImplicitConnections)
		assert(initialValue ~= nil, "Missing argument #1: initialValue")
		assert(type(initialValue) == "number", "initialValue must be a number!")

		local self = setmetatable(BaseMotor.new(), SingleMotor)
		self._useImplicitConnections = useImplicitConnections == nil and true or useImplicitConnections
		self._goal = nil
		self._state = {
			complete = true,
			value = initialValue,
		}
		return self
	end

	function SingleMotor:step(deltaTime)
		if self._state.complete or not self._goal then
			return true
		end

		local newState = self._goal:step(self._state, deltaTime)
		self._state = newState
		self._onStep:Fire(newState.value)

		if newState.complete then
			if self._useImplicitConnections then
				self:stop()
			end
			self._onComplete:Fire()
		end

		return newState.complete
	end

	function SingleMotor:getValue()
		return self._state.value
	end

	function SingleMotor:setGoal(goal)
		if self._destroyed then
			return
		end
		self._state.complete = false
		self._goal = goal
		self._onStart:Fire()

		if self._useImplicitConnections then
			self:start()
		end
	end

	function SingleMotor:__tostring()
		return "Motor(Single)"
	end

	local GroupMotor = setmetatable({}, BaseMotor)
	GroupMotor.__index = GroupMotor

	local function toMotor(value)
		if isMotor(value) then
			return value
		end
		local valueType = typeof(value)
		if valueType == "number" then
			return SingleMotor.new(value, false)
		elseif valueType == "table" then
			return GroupMotor.new(value, false)
		end
		error(("Unable to convert %q to motor; type %s is unsupported"):format(tostring(value), valueType), 2)
	end

	function GroupMotor.new(initialValues, useImplicitConnections)
		assert(initialValues ~= nil, "Missing argument #1: initialValues")
		assert(type(initialValues) == "table", "initialValues must be a table!")
		assert(not initialValues.step, 'initialValues contains disallowed property "step"')

		local self = setmetatable(BaseMotor.new(), GroupMotor)
		self._useImplicitConnections = useImplicitConnections == nil and true or useImplicitConnections
		self._complete = true
		self._motors = {}

		for key, value in pairs(initialValues) do
			self._motors[key] = toMotor(value)
		end

		return self
	end

	function GroupMotor:step(deltaTime)
		if self._complete then
			return true
		end

		local allMotorsComplete = true
		for _, motor in pairs(self._motors) do
			local complete = motor:step(deltaTime)
			if not complete then
				allMotorsComplete = false
			end
		end

		self._onStep:Fire(self:getValue())

		if allMotorsComplete then
			if self._useImplicitConnections then
				self:stop()
			end
			self._complete = true
			self._onComplete:Fire()
		end

		return allMotorsComplete
	end

	function GroupMotor:setGoal(goals)
		if self._destroyed then
			return
		end
		assert(not goals.step, 'goals contains disallowed property "step"')

		self._complete = false
		self._onStart:Fire()

		for key, goal in pairs(goals) do
			local motor = assert(self._motors[key], ("Unknown motor for key %s"):format(tostring(key)))
			motor:setGoal(goal)
		end

		if self._useImplicitConnections then
			self:start()
		end
	end

	function GroupMotor:getValue()
		local values = {}
		for key, motor in pairs(self._motors) do
			values[key] = motor:getValue()
		end
		return values
	end

	function GroupMotor:destroy()
		for _, motor in pairs(self._motors) do
			motor:destroy()
		end
		BaseMotor.destroy(self)
	end

	GroupMotor.Destroy = GroupMotor.destroy

	function GroupMotor:__tostring()
		return "Motor(Group)"
	end

	return {
		SingleMotor = SingleMotor,
		GroupMotor = GroupMotor,
		Instant = Instant,
		Linear = Linear,
		Spring = Spring,
		isMotor = isMotor,
	}
end

__modules["Core/Logger"] = function()
	-- Core/Logger.lua
	-- Structured logging with optional callback/notification hook.

	local Logger = {
		Prefix = "[FluentRemake]",
		Enabled = true,
		DebugEnabled = false,
	}

	function Logger.Info(msg, ...)
		if not Logger.Enabled then
			return
		end
		local formatted = select("#", ...) > 0 and string.format(tostring(msg), ...) or tostring(msg)
		print(Logger.Prefix .. " " .. formatted)
	end

	function Logger.Debug(msg, ...)
		if not (Logger.Enabled and Logger.DebugEnabled) then
			return
		end
		local formatted = select("#", ...) > 0 and string.format(tostring(msg), ...) or tostring(msg)
		print(Logger.Prefix .. " [DEBUG] " .. formatted)
	end

	function Logger.Warn(msg, ...)
		if not Logger.Enabled then
			return
		end
		local formatted = select("#", ...) > 0 and string.format(tostring(msg), ...) or tostring(msg)
		warn(Logger.Prefix .. " [WARN] " .. formatted)
	end

	function Logger.Error(msg, ...)
		local formatted = select("#", ...) > 0 and string.format(tostring(msg), ...) or tostring(msg)
		warn(Logger.Prefix .. " [ERROR] " .. formatted)
	end

	return Logger
end

__modules["Core/Signal"] = function()
	-- Core/Signal.lua
	-- Lightweight Signal and Connection implementation.

	local Connection = {}
	Connection.__index = Connection

	function Connection.new(signal, handler)
		return setmetatable({
			signal = signal,
			connected = true,
			_handler = handler,
		}, Connection)
	end

	function Connection:Disconnect()
		if not self.connected then
			return
		end
		self.connected = false
		if self.signal and self.signal._connections then
			for index, conn in ipairs(self.signal._connections) do
				if conn == self then
					table.remove(self.signal._connections, index)
					break
				end
			end
		end
		self._handler = nil
		self.signal = nil
	end

	Connection.disconnect = Connection.Disconnect

	local Signal = {}
	Signal.__index = Signal

	function Signal.new()
		return setmetatable({
			_connections = {},
			_threads = {},
		}, Signal)
	end

	function Signal:Connect(handler)
		assert(type(handler) == "function", "Signal:Connect expects a function")
		local connection = Connection.new(self, handler)
		table.insert(self._connections, connection)
		return connection
	end

	Signal.connect = Signal.Connect

	function Signal:Fire(...)
		local snapshot = {}
		for i, conn in ipairs(self._connections) do
			snapshot[i] = conn
		end
		for _, conn in ipairs(snapshot) do
			if conn.connected and conn._handler then
				conn._handler(...)
			end
		end

		local threads = self._threads
		if #threads > 0 then
			self._threads = {}
			for _, thread in ipairs(threads) do
				if coroutine.status(thread) == "suspended" then
					task.spawn(thread, ...)
				end
			end
		end
	end

	Signal.fire = Signal.Fire

	function Signal:Wait()
		table.insert(self._threads, coroutine.running())
		return coroutine.yield()
	end

	Signal.wait = Signal.Wait

	function Signal:Destroy()
		for i = #self._connections, 1, -1 do
			local conn = self._connections[i]
			conn.connected = false
			conn._handler = nil
			conn.signal = nil
			self._connections[i] = nil
		end
		self._threads = {}
	end

	return {
		Signal = Signal,
		Connection = Connection,
	}
end

__modules["Elements/Button"] = function()
	-- Elements/Button.lua
	-- Button element with optional inline Safe Confirm mode (Confirm = true).

	local Creator = __require("Components/Creator")
	local ElementBase = __require("Components/ElementBase")
	local Translator = __require("Localization/Translator")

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
end

__modules["Elements/Colorpicker"] = function()
	-- Elements/Colorpicker.lua
	-- Colorpicker with Mouse + Touch dragging via UserInputService (no RenderStepped busy loop).

	local UserInputService = game:GetService("UserInputService")
	local Creator = __require("Components/Creator")
	local ElementBase = __require("Components/ElementBase")
	local DialogModule = __require("Components/Dialog")
	local Textbox = __require("Components/Textbox")
	local MathUtils = __require("Utilities/MathUtils")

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
end

__modules["Elements/Dropdown"] = function()
	-- Elements/Dropdown.lua
	-- Dropdown with Single/Multi select, Search, OpenToRight, outside-click close, and Cleanup scope.

	local UserInputService = game:GetService("UserInputService")
	local TweenService = game:GetService("TweenService")
	local Workspace = game:GetService("Workspace")

	local Creator = __require("Components/Creator")
	local Assets = __require("Components/Assets")
	local ElementBase = __require("Components/ElementBase")
	local Flipper = __require("Core/Flipper")
	local Translator = __require("Localization/Translator")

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
end

__modules["Elements/Image"] = function()
	-- Elements/Image.lua
	-- Image / Avatar Preview element with optional async UserId thumbnail resolution.

	local Players = game:GetService("Players")

	local Creator = __require("Components/Creator")
	local ElementBase = __require("Components/ElementBase")

	local Image = {}
	Image.__type = "Image"

	function Image.new(context, idx, config)
		if type(idx) == "table" and config == nil then
			config = idx
		end
		assert(config and config.Title, "Image - Missing Title")

		local New = Creator.New
		local imgSize = tonumber(config.ImageSize) or 48
		local base = ElementBase(config.Title, config.Description, context.Container, false, config, context)
		base.LabelHolder.Position = UDim2.fromOffset(imgSize + 20, 0)
		base.LabelHolder.Size = UDim2.new(1, -(imgSize + 32), 0, 0)

		local imgLabel = New("ImageLabel", {
			Image = type(config.Image) == "string" and config.Image or "",
			Size = UDim2.fromOffset(imgSize, imgSize),
			Position = UDim2.new(0, 10, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundTransparency = 0.85,
			ScaleType = Enum.ScaleType.Crop,
			Parent = base.Frame,
			ThemeTag = { BackgroundColor3 = "DropdownFrame" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, tonumber(config.CornerRadius) or 8) }),
			New("UIStroke", {
				Transparency = 0.6,
				ThemeTag = { Color = "InElementBorder" },
			}),
		})

		if type(config.UserId) == "number" then
			task.spawn(function()
				local ok, thumb = pcall(function()
					return Players:GetUserThumbnailAsync(config.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
				end)
				if ok and type(thumb) == "string" and imgLabel.Parent then
					imgLabel.Image = thumb
				end
			end)
		end

		local obj = {
			Type = "Image",
			ImageLabel = imgLabel,
			Elements = base,
			Scope = base.Scope,
		}

		function obj:SetImage(assetId)
			imgLabel.Image = tostring(assetId or "")
		end

		function obj:SetTitle(text)
			base:SetTitle(text)
		end

		function obj:SetDesc(text)
			base:SetDesc(text)
		end

		function obj:Destroy()
			base:Destroy()
		end

		return obj
	end

	return Image
end

__modules["Elements/Input"] = function()
	-- Elements/Input.lua
	local ElementBase = __require("Components/ElementBase")
	local Textbox = __require("Components/Textbox")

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
end

__modules["Elements/Keybind"] = function()
	-- Elements/Keybind.lua
	-- Keybind element with task.wait, Escape cancel, and clean listener lifecycle.

	local UserInputService = game:GetService("UserInputService")
	local Creator = __require("Components/Creator")
	local ElementBase = __require("Components/ElementBase")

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
end

__modules["Elements/Paragraph"] = function()
	-- Elements/Paragraph.lua
	local ElementBase = __require("Components/ElementBase")

	local Paragraph = {}
	Paragraph.__type = "Paragraph"

	function Paragraph.new(context, config)
		config = config or {}
		config.Content = config.Content or ""

		local paragraph = ElementBase(config.Title, config.Content, context.Container, false, config, context)
		paragraph.Frame.BackgroundTransparency = 0.92
		paragraph.Border.Transparency = 0.6
		paragraph.Elements = paragraph

		return paragraph
	end

	return Paragraph
end

__modules["Elements/ProgressBar"] = function()
	-- Elements/ProgressBar.lua
	-- Animated ProgressBar element with Flipper Spring fill and :SetValue(val, max).

	local Creator = __require("Components/Creator")
	local ElementBase = __require("Components/ElementBase")
	local Flipper = __require("Core/Flipper")

	local ProgressBar = {}
	ProgressBar.__type = "ProgressBar"

	function ProgressBar.new(context, idx, config)
		if type(idx) == "table" and config == nil then
			config = idx
		end
		assert(config and config.Title, "ProgressBar - Missing Title")

		local New = Creator.New
		local base = ElementBase(config.Title, config.Description, context.Container, false, config, context)
		local scope = base.Scope
		base.LabelHolder.Size = UDim2.new(1, -28, 0, 0)

		local minVal = tonumber(config.Min) or 0
		local maxVal = tonumber(config.Max) or 100
		if maxVal <= minVal then
			maxVal = minVal + 1
		end
		local suffix = config.Suffix ~= nil and tostring(config.Suffix) or "%"
		local currentVal = math.clamp(tonumber(config.Value or config.Default) or minVal, minVal, maxVal)

		local valueLabel = New("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal),
			Text = "",
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Right,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -12, 0, 12),
			Size = UDim2.fromOffset(90, 16),
			BackgroundTransparency = 1,
			Parent = base.Frame,
			ThemeTag = { TextColor3 = "SubText" },
		})

		local fillThemeTag = config.Color and nil or { BackgroundColor3 = "Accent" }
		local fill = New("Frame", {
			Size = UDim2.fromScale(0, 1),
			BackgroundColor3 = config.Color or Color3.fromRGB(76, 194, 255),
			ThemeTag = fillThemeTag,
		}, {
			New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})

		local track = New("Frame", {
			Size = UDim2.new(1, 0, 0, 6),
			BackgroundTransparency = 0.4,
			LayoutOrder = 10,
			Parent = base.LabelHolder,
			ThemeTag = { BackgroundColor3 = "SliderRail" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(1, 0) }),
			fill,
		})

		local motor = Flipper.SingleMotor.new((currentVal - minVal) / (maxVal - minVal))
		scope:Add(motor)
		scope:Add(motor:onStep(function(alpha)
			fill.Size = UDim2.fromScale(math.clamp(alpha, 0, 1), 1)
		end))

		local obj = {
			Type = "ProgressBar",
			Min = minVal,
			Max = maxVal,
			Value = currentVal,
			Elements = base,
			Scope = scope,
			Track = track,
		}

		local function updateDisplay(val)
			if suffix == "%" then
				local pct = math.floor((((val - obj.Min) / (obj.Max - obj.Min)) * 100) + 0.5)
				valueLabel.Text = tostring(pct) .. "%"
			else
				valueLabel.Text = tostring(math.floor(val * 10 + 0.5) / 10) .. " / " .. tostring(obj.Max) .. suffix
			end
		end

		function obj:SetValue(val, newMax)
			if type(newMax) == "number" and newMax > obj.Min then
				obj.Max = newMax
			end
			local clamped = math.clamp(tonumber(val) or obj.Min, obj.Min, obj.Max)
			obj.Value = clamped
			local ratio = (clamped - obj.Min) / (obj.Max - obj.Min)
			motor:setGoal(Flipper.Spring.new(ratio, { frequency = 6 }))
			updateDisplay(clamped)
		end

		function obj:SetTitle(text)
			base:SetTitle(text)
		end

		function obj:SetDesc(text)
			base:SetDesc(text)
		end

		function obj:Destroy()
			base:Destroy()
		end

		updateDisplay(currentVal)
		return obj
	end

	return ProgressBar
end

__modules["Elements/Slider"] = function()
	-- Elements/Slider.lua
	-- Slider with Mouse + Touch dragging and hover/tap-to-edit value box.

	local UserInputService = game:GetService("UserInputService")
	local TweenService = game:GetService("TweenService")
	local TextService = game:GetService("TextService")

	local Creator = __require("Components/Creator")
	local ElementBase = __require("Components/ElementBase")
	local MathUtils = __require("Utilities/MathUtils")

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
end

__modules["Elements/Status"] = function()
	-- Elements/Status.lua
	-- Live Status Card element with colored indicator dot and :SetStatus(text, colorOrPreset).

	local Creator = __require("Components/Creator")
	local ElementBase = __require("Components/ElementBase")

	local STATUS_COLORS = {
		success = Color3.fromRGB(60, 210, 110),
		green = Color3.fromRGB(60, 210, 110),
		warning = Color3.fromRGB(245, 190, 65),
		yellow = Color3.fromRGB(245, 190, 65),
		error = Color3.fromRGB(235, 80, 80),
		red = Color3.fromRGB(235, 80, 80),
		info = Color3.fromRGB(80, 175, 255),
		blue = Color3.fromRGB(80, 175, 255),
		idle = Color3.fromRGB(145, 145, 155),
		gray = Color3.fromRGB(145, 145, 155),
	}

	local function resolveColor(colorOrPreset)
		if typeof(colorOrPreset) == "Color3" then
			return colorOrPreset
		end
		if type(colorOrPreset) == "string" then
			return STATUS_COLORS[colorOrPreset:lower()] or STATUS_COLORS.info
		end
		return STATUS_COLORS.idle
	end

	local Status = {}
	Status.__type = "Status"

	function Status.new(context, idx, config)
		if type(idx) == "table" and config == nil then
			config = idx
		end
		assert(config and config.Title, "Status - Missing Title")

		local New = Creator.New
		local base = ElementBase(config.Title, config.Description, context.Container, false, config, context)
		base.DescLabel.Size = UDim2.new(1, -150, 0, 14)

		local dot = New("Frame", {
			Size = UDim2.fromOffset(8, 8),
			BackgroundColor3 = resolveColor(config.Color or config.Preset or "idle"),
			LayoutOrder = 1,
		}, {
			New("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})

		local statusLabel = New("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal),
			Text = tostring(config.Status or config.Value or "Idle"),
			TextSize = 12,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 20),
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			ThemeTag = { TextColor3 = "Text" },
		})

		New("Frame", {
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 24),
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -10, 0.5, 0),
			BackgroundTransparency = 0.88,
			Parent = base.Frame,
			ThemeTag = { BackgroundColor3 = "DropdownFrame" },
		}, {
			New("UICorner", { CornerRadius = UDim.new(0, 6) }),
			New("UIStroke", {
				Transparency = 0.6,
				ThemeTag = { Color = "InElementBorder" },
			}),
			New("UIPadding", {
				PaddingLeft = UDim.new(0, 8),
				PaddingRight = UDim.new(0, 8),
			}),
			New("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 6),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			dot,
			statusLabel,
		})

		local obj = {
			Type = "Status",
			Value = statusLabel.Text,
			Elements = base,
			Scope = base.Scope,
		}

		function obj:SetStatus(text, colorOrPreset)
			local str = tostring(text or "")
			obj.Value = str
			statusLabel.Text = str
			if colorOrPreset ~= nil then
				dot.BackgroundColor3 = resolveColor(colorOrPreset)
			end
		end

		function obj:SetColor(colorOrPreset)
			dot.BackgroundColor3 = resolveColor(colorOrPreset)
		end

		function obj:SetTitle(text)
			base:SetTitle(text)
		end

		function obj:SetDesc(text)
			base:SetDesc(text)
		end

		function obj:Destroy()
			base:Destroy()
		end

		return obj
	end

	return Status
end

__modules["Elements/Toggle"] = function()
	-- Elements/Toggle.lua
	local TweenService = game:GetService("TweenService")
	local Creator = __require("Components/Creator")
	local ElementBase = __require("Components/ElementBase")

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
end

__modules["Localization/Translator"] = function()
	-- Localization/Translator.lua
	-- Extensible multi-language translator with English ("en") as default and live UI bindings.

	local SignalModule = __require("Core/Signal")

	local Translator = {
		CurrentLanguage = "en",
		OnLanguageChanged = SignalModule.Signal.new(),
		_bindings = setmetatable({}, { __mode = "k" }),
		_languages = {
			en = "English",
			vi = "Tiếng Việt",
		},
		_dictionaries = {
			en = {
				["Search..."] = "Search...",
				["Select All"] = "Select All",
				["Clear"] = "Clear",
				["Tap again to confirm"] = "Tap again to confirm",
				["Tap again to overwrite"] = "Tap again to overwrite",
				["Interface"] = "Interface",
				["Theme"] = "Theme",
				["Changes the interface theme."] = "Changes the interface theme.",
				["Acrylic"] = "Acrylic",
				["The blurred background requires graphic quality 8+"] = "The blurred background requires graphic quality 8+",
				["Window Transparency"] = "Window Transparency",
				["Adjusts the window transparency."] = "Adjusts the window transparency.",
				["Minimize Bind"] = "Minimize Bind",
				["UI Scale"] = "UI Scale",
				["Resize the interface for Mobile or PC."] = "Resize the interface for Mobile or PC.",
				["Custom Accent"] = "Custom Accent",
				["Override the theme accent color."] = "Override the theme accent color.",
				["Reset Accent Color"] = "Reset Accent Color",
				["Restore the selected theme's default accent."] = "Restore the selected theme's default accent.",
				["Floating Status HUD"] = "Floating Status HUD",
				["Show draggable FPS/Ping watermark."] = "Show draggable FPS/Ping watermark.",
				["Language"] = "Language",
				["Changes the interface language."] = "Changes the interface language.",
				["Quick Config"] = "Quick Config",
				["1-tap select, load, or save config."] = "1-tap select, load, or save config.",
				["Quick Load"] = "Quick Load",
				["Quick Save"] = "Quick Save",
				["Refresh Quick List"] = "Refresh Quick List",
				["Configuration"] = "Configuration",
				["Config name"] = "Config name",
				["Config list"] = "Config list",
				["Create config"] = "Create config",
				["Load config"] = "Load config",
				["Overwrite config"] = "Overwrite config",
				["Delete config"] = "Delete config",
				["Refresh list"] = "Refresh list",
				["Set as autoload"] = "Set as autoload",
			},
			vi = {
				["Search..."] = "Tìm kiếm...",
				["Select All"] = "Chọn tất cả",
				["Clear"] = "Bỏ chọn",
				["Tap again to confirm"] = "Chạm lại để xác nhận",
				["Tap again to overwrite"] = "Chạm lại để ghi đè",
				["Interface"] = "Giao diện",
				["Theme"] = "Chủ đề (Theme)",
				["Changes the interface theme."] = "Thay đổi màu sắc giao diện.",
				["Acrylic"] = "Hiệu ứng mờ (Acrylic)",
				["The blurred background requires graphic quality 8+"] = "Nền mờ yêu cầu đồ họa mức 8+",
				["Window Transparency"] = "Độ trong suốt cửa sổ",
				["Adjusts the window transparency."] = "Điều chỉnh độ trong suốt của cửa sổ.",
				["Minimize Bind"] = "Phím thu gọn",
				["UI Scale"] = "Tỷ lệ giao diện",
				["Resize the interface for Mobile or PC."] = "Phóng to/thu nhỏ UI cho Mobile hoặc PC.",
				["Custom Accent"] = "Màu nhấn tùy chỉnh",
				["Override the theme accent color."] = "Tự chọn màu nhấn cho giao diện.",
				["Reset Accent Color"] = "Đặt lại màu nhấn",
				["Restore the selected theme's default accent."] = "Khôi phục màu nhấn mặc định của theme.",
				["Floating Status HUD"] = "Thanh trạng thái nổi",
				["Show draggable FPS/Ping watermark."] = "Hiện thanh FPS/Ping kéo thả được.",
				["Language"] = "Ngôn ngữ",
				["Changes the interface language."] = "Thay đổi ngôn ngữ giao diện.",
				["Quick Config"] = "Cấu hình nhanh",
				["1-tap select, load, or save config."] = "Chọn, tải hoặc lưu nhanh chỉ 1 chạm.",
				["Quick Load"] = "Tải nhanh",
				["Quick Save"] = "Lưu nhanh",
				["Refresh Quick List"] = "Làm mới danh sách",
				["Configuration"] = "Quản lý cấu hình",
				["Config name"] = "Tên cấu hình",
				["Config list"] = "Danh sách cấu hình",
				["Create config"] = "Tạo cấu hình",
				["Load config"] = "Tải cấu hình",
				["Overwrite config"] = "Ghi đè cấu hình",
				["Delete config"] = "Xóa cấu hình",
				["Refresh list"] = "Làm mới danh sách",
				["Set as autoload"] = "Đặt tự động tải",
			},
		},
	}

	function Translator.AddTranslations(langCode, dictTable, displayName)
		if type(langCode) ~= "string" or langCode == "" or type(dictTable) ~= "table" then
			return false
		end
		local code = langCode:lower()
		if not Translator._dictionaries[code] then
			Translator._dictionaries[code] = {}
		end
		if type(displayName) == "string" and displayName ~= "" then
			Translator._languages[code] = displayName
		elseif not Translator._languages[code] then
			Translator._languages[code] = code:upper()
		end
		for k, v in pairs(dictTable) do
			if type(k) == "string" and type(v) == "string" then
				Translator._dictionaries[code][k] = v
			end
		end
		if code == Translator.CurrentLanguage then
			Translator.RefreshBindings()
		end
		return true
	end

	function Translator.GetLanguages()
		local list = {}
		for code in pairs(Translator._dictionaries) do
			table.insert(list, code)
		end
		table.sort(list, function(a, b)
			if a == "en" then
				return true
			end
			if b == "en" then
				return false
			end
			return a < b
		end)
		return list
	end

	function Translator.GetLanguage()
		return Translator.CurrentLanguage
	end

	function Translator.SetLanguage(langCode)
		if type(langCode) ~= "string" or langCode == "" then
			return false
		end
		local code = langCode:lower()
		if not Translator._dictionaries[code] then
			return false
		end
		if Translator.CurrentLanguage ~= code then
			Translator.CurrentLanguage = code
			Translator.RefreshBindings()
			Translator.OnLanguageChanged:Fire(code)
		end
		return true
	end

	function Translator.T(key, ...)
		if type(key) ~= "string" then
			return tostring(key or "")
		end
		local dict = Translator._dictionaries[Translator.CurrentLanguage]
		local fallback = Translator._dictionaries.en
		local text = (dict and dict[key]) or (fallback and fallback[key]) or key
		if select("#", ...) > 0 then
			local ok, formatted = pcall(string.format, text, ...)
			if ok then
				return formatted
			end
		end
		return text
	end

	function Translator.BindProperty(instance, propName, key)
		if not instance or type(propName) ~= "string" or type(key) ~= "string" then
			return
		end
		local entry = Translator._bindings[instance]
		if not entry then
			entry = {}
			Translator._bindings[instance] = entry
			if typeof(instance) == "Instance" then
				instance.Destroying:Connect(function()
					Translator._bindings[instance] = nil
				end)
			end
		end
		entry[propName] = key
		pcall(function()
			instance[propName] = Translator.T(key)
		end)
	end

	function Translator.RefreshBindings()
		for instance, props in pairs(Translator._bindings) do
			if typeof(instance) == "Instance" then
				for propName, key in pairs(props) do
					pcall(function()
						instance[propName] = Translator.T(key)
					end)
				end
			else
				Translator._bindings[instance] = nil
			end
		end
	end

	return Translator
end

__modules["Services/Acrylic"] = function()
	-- Services/Acrylic.lua
	-- Safe AcrylicBlur, AcrylicPaint, and DepthOfFieldEffect lifecycle manager.

	local Workspace = game:GetService("Workspace")
	local Lighting = game:GetService("Lighting")

	local Creator = __require("Components/Creator")
	local Cleanup = __require("Core/Cleanup")
	local MathUtils = __require("Utilities/MathUtils")

	local Acrylic = {
		_initialized = false,
		_baseEffect = nil,
		_depthOfFieldDefaults = {},
		_blurFolder = nil,
		_folderScope = Cleanup.new(),
	}

	local function getBlurFolder()
		if Acrylic._blurFolder and Acrylic._blurFolder.Parent then
			return Acrylic._blurFolder
		end

		local folder = Instance.new("Folder")
		folder.Name = "FluentBlur"

		local function attach()
			local cam = Workspace.CurrentCamera
			if cam and folder.Parent ~= cam then
				folder.Parent = cam
			end
		end

		attach()
		Acrylic._folderScope:Clean()
		Acrylic._folderScope:AddSignal(Workspace:GetPropertyChangedSignal("CurrentCamera"), attach)
		Acrylic._blurFolder = folder
		return folder
	end

	local function viewportPointToWorld(location, distance)
		local cam = Workspace.CurrentCamera
		if not cam then
			return Vector3.new(0, 0, 0)
		end
		local unitRay = cam:ScreenPointToRay(location.X, location.Y)
		return unitRay.Origin + unitRay.Direction * distance
	end

	local function getOffset()
		local cam = Workspace.CurrentCamera
		local viewportSizeY = cam and cam.ViewportSize.Y or 1080
		return MathUtils.Map(viewportSizeY, 0, 2560, 8, 56)
	end

	local function createAcrylicPart()
		return Creator.New("Part", {
			Name = "Body",
			Color = Color3.new(0, 0, 0),
			Material = Enum.Material.Glass,
			Size = Vector3.new(1, 1, 0),
			Anchored = true,
			CanCollide = false,
			Locked = true,
			CastShadow = false,
			Transparency = 0.98,
		}, {
			Creator.New("SpecialMesh", {
				Name = "Mesh",
				MeshType = Enum.MeshType.Brick,
				Offset = Vector3.new(0, 0, -0.000001),
			}),
		})
	end

	function Acrylic.AcrylicBlur(distance)
		distance = distance or 0.001
		local blurScope = Cleanup.new()
		local positions = {
			topLeft = Vector2.new(),
			topRight = Vector2.new(),
			bottomRight = Vector2.new(),
		}

		local model = createAcrylicPart()
		model.Parent = getBlurFolder()
		blurScope:Add(model)

		local function render()
			local cam = Workspace.CurrentCamera
			if not cam or not model.Parent then
				return
			end
			local cf = cam.CFrame
			local topLeft3D = viewportPointToWorld(positions.topLeft, distance)
			local topRight3D = viewportPointToWorld(positions.topRight, distance)
			local bottomRight3D = viewportPointToWorld(positions.bottomRight, distance)

			local width = (topRight3D - topLeft3D).Magnitude
			local height = (topRight3D - bottomRight3D).Magnitude

			model.CFrame = CFrame.fromMatrix((topLeft3D + bottomRight3D) / 2, cf.XVector, cf.YVector, cf.ZVector)
			local mesh = model:FindFirstChild("Mesh")
			if mesh then
				mesh.Scale = Vector3.new(width, height, 0)
			end
		end

		local function updateFromFrame(rbx)
			local offset = getOffset()
			local size = rbx.AbsoluteSize - Vector2.new(offset, offset)
			local pos = rbx.AbsolutePosition + Vector2.new(offset / 2, offset / 2)
			positions.topLeft = pos
			positions.topRight = pos + Vector2.new(size.X, 0)
			positions.bottomRight = pos + size
			task.spawn(render)
		end

		local function bindCamera()
			local cam = Workspace.CurrentCamera
			if not cam then
				return
			end
			blurScope:AddSignal(cam:GetPropertyChangedSignal("CFrame"), render)
			blurScope:AddSignal(cam:GetPropertyChangedSignal("ViewportSize"), render)
			blurScope:AddSignal(cam:GetPropertyChangedSignal("FieldOfView"), render)
			task.spawn(render)
		end

		bindCamera()
		blurScope:AddSignal(Workspace:GetPropertyChangedSignal("CurrentCamera"), bindCamera)

		local comp = Creator.New("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		})

		blurScope:AddSignal(comp:GetPropertyChangedSignal("AbsolutePosition"), function()
			updateFromFrame(comp)
		end)
		blurScope:AddSignal(comp:GetPropertyChangedSignal("AbsoluteSize"), function()
			updateFromFrame(comp)
		end)

		local Blur = {
			Frame = comp,
			Model = model,
			Scope = blurScope,
		}

		function Blur.AddParent(parent)
			if not parent then
				return
			end
			blurScope:AddSignal(parent:GetPropertyChangedSignal("Visible"), function()
				Blur.SetVisibility(parent.Visible)
			end)
			blurScope:AddSignal(parent.Destroying, function()
				Blur.Destroy()
			end)
		end

		function Blur.SetVisibility(value)
			if model and model.Parent then
				model.Transparency = value and 0.98 or 1
			end
		end

		function Blur.Destroy()
			blurScope:Destroy()
		end

		return Blur
	end

	function Acrylic.AcrylicPaint(useAcrylic)
		local New = Creator.New
		local paint = {}

		paint.Frame = New("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 0.9,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BorderSizePixel = 0,
		}, {
			New("ImageLabel", {
				Image = "rbxassetid://8992230677",
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(Vector2.new(99, 99), Vector2.new(99, 99)),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.new(1, 120, 1, 116),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				BackgroundTransparency = 1,
				ImageColor3 = Color3.fromRGB(0, 0, 0),
				ImageTransparency = 0.7,
			}),
			New("UICorner", { CornerRadius = UDim.new(0, 8) }),
			New("Frame", {
				BackgroundTransparency = 0.45,
				Size = UDim2.fromScale(1, 1),
				Name = "Background",
				ThemeTag = { BackgroundColor3 = "AcrylicMain" },
			}, {
				New("UICorner", { CornerRadius = UDim.new(0, 8) }),
			}),
			New("Frame", {
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 0.4,
				Size = UDim2.fromScale(1, 1),
			}, {
				New("UICorner", { CornerRadius = UDim.new(0, 8) }),
				New("UIGradient", {
					Rotation = 90,
					ThemeTag = { Color = "AcrylicGradient" },
				}),
			}),
			New("ImageLabel", {
				Image = "rbxassetid://9968344105",
				ImageTransparency = 0.98,
				ScaleType = Enum.ScaleType.Tile,
				TileSize = UDim2.new(0, 128, 0, 128),
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
			}, {
				New("UICorner", { CornerRadius = UDim.new(0, 8) }),
			}),
			New("ImageLabel", {
				Image = "rbxassetid://9968344227",
				ImageTransparency = 0.9,
				ScaleType = Enum.ScaleType.Tile,
				TileSize = UDim2.new(0, 128, 0, 128),
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ThemeTag = { ImageTransparency = "AcrylicNoise" },
			}, {
				New("UICorner", { CornerRadius = UDim.new(0, 8) }),
			}),
			New("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 2,
			}, {
				New("UICorner", { CornerRadius = UDim.new(0, 8) }),
				New("UIStroke", {
					Transparency = 0.5,
					Thickness = 1,
					ThemeTag = { Color = "AcrylicBorder" },
				}),
			}),
		})

		if useAcrylic then
			local blur = Acrylic.AcrylicBlur()
			blur.Frame.Parent = paint.Frame
			paint.Model = blur.Model
			paint.AddParent = blur.AddParent
			paint.SetVisibility = blur.SetVisibility
			paint.Destroy = blur.Destroy
		else
			paint.Destroy = function() end
		end

		return paint
	end

	function Acrylic.init()
		if Acrylic._initialized then
			Acrylic.Enable()
			return
		end
		Acrylic._initialized = true

		local baseEffect = Instance.new("DepthOfFieldEffect")
		baseEffect.Name = "FluentAcrylicDOF"
		baseEffect.FarIntensity = 0
		baseEffect.InFocusRadius = 0.1
		baseEffect.NearIntensity = 1
		Acrylic._baseEffect = baseEffect
		Acrylic._depthOfFieldDefaults = {}

		local function register(object)
			if object:IsA("DepthOfFieldEffect") and object ~= baseEffect then
				Acrylic._depthOfFieldDefaults[object] = { enabled = object.Enabled }
			end
		end

		for _, child in ipairs(Lighting:GetChildren()) do
			register(child)
		end
		if Workspace.CurrentCamera then
			for _, child in ipairs(Workspace.CurrentCamera:GetChildren()) do
				register(child)
			end
		end

		Acrylic.Enable()
	end

	function Acrylic.Enable()
		if not Acrylic._baseEffect then
			return
		end
		for effect in pairs(Acrylic._depthOfFieldDefaults) do
			if effect and effect.Parent then
				effect.Enabled = false
			end
		end
		Acrylic._baseEffect.Parent = Lighting
	end

	function Acrylic.Disable()
		for effect, data in pairs(Acrylic._depthOfFieldDefaults) do
			if effect and effect.Parent then
				effect.Enabled = data.enabled
			end
		end
		if Acrylic._baseEffect then
			Acrylic._baseEffect.Parent = nil
		end
	end

	function Acrylic.Destroy()
		Acrylic.Disable()
		if Acrylic._baseEffect then
			Acrylic._baseEffect:Destroy()
			Acrylic._baseEffect = nil
		end
		Acrylic._folderScope:Clean()
		if Acrylic._blurFolder then
			Acrylic._blurFolder:Destroy()
			Acrylic._blurFolder = nil
		end
		Acrylic._initialized = false
		Acrylic._depthOfFieldDefaults = {}
	end

	return Acrylic
end

__modules["Services/InterfaceManager"] = function()
	-- Services/InterfaceManager.lua
	-- Interface settings manager (Theme, Acrylic, Transparency, MinimizeKeybind).

	local HttpService = game:GetService("HttpService")
	local Environment = __require("Core/Environment")
	local Translator = __require("Localization/Translator")

	local InterfaceManager = {
		Folder = "FluentSettings",
		Library = nil,
		Settings = {
			Theme = "Dark",
			Language = "en",
			Acrylic = true,
			Transparency = true,
			MenuKeybind = "LeftControl",
			UIScale = 1,
			ShowWatermark = false,
			AccentColor = nil,
		},
	}

	function InterfaceManager:SetTheme(name)
		if type(name) == "string" and name ~= "" then
			self.Settings.Theme = name
		end
	end

	function InterfaceManager:SetFolder(folder)
		if type(folder) == "string" and folder ~= "" then
			self.Folder = folder
			self:BuildFolderTree()
		end
	end

	function InterfaceManager:SetLibrary(library)
		self.Library = library
	end

	function InterfaceManager:BuildFolderTree()
		local paths = {}
		local parts = self.Folder:split("/")
		for idx = 1, #parts do
			table.insert(paths, table.concat(parts, "/", 1, idx))
		end
		table.insert(paths, self.Folder)

		for _, str in ipairs(paths) do
			if str ~= "" and not Environment.IsFolder(str) then
				Environment.MakeFolder(str)
			end
		end
	end

	function InterfaceManager:SaveSettings()
		self:BuildFolderTree()
		local ok, encoded = pcall(HttpService.JSONEncode, HttpService, self.Settings)
		if ok and encoded then
			Environment.WriteFile(self.Folder .. "/options.json", encoded)
		end
	end

	function InterfaceManager:LoadSettings()
		local path = self.Folder .. "/options.json"
		if not Environment.IsFile(path) then
			return
		end
		local data = Environment.ReadFile(path)
		if type(data) ~= "string" or data == "" then
			return
		end

		local success, decoded = pcall(HttpService.JSONDecode, HttpService, data)
		if success and type(decoded) == "table" then
			for k, v in pairs(decoded) do
				self.Settings[k] = v
			end
		end
	end

	function InterfaceManager:BuildInterfaceSection(tab)
		assert(self.Library, "Must set InterfaceManager.Library")
		local Library = self.Library
		local Settings = self.Settings

		self:LoadSettings()

		local initialLang = Settings.Language or "en"
		if Library.SetLanguage then
			Library:SetLanguage(initialLang)
		end

		local T = Translator.T
		local section = tab:AddSection(T("Interface"), "monitor")

		local InterfaceLanguage = section:AddDropdown("InterfaceLanguage", {
			Title = T("Language"),
			Description = T("Changes the interface language."),
			Values = Library.GetLanguages and Library:GetLanguages() or { "en", "vi" },
			Default = initialLang,
			Callback = function(Value)
				if Value and Library.SetLanguage then
					Library:SetLanguage(Value)
					Settings.Language = Value
					self:SaveSettings()
				end
			end,
		})
		InterfaceLanguage:SetValue(initialLang)

		local initialTheme = Settings.Theme or Library.Theme or "Dark"
		local InterfaceTheme = section:AddDropdown("InterfaceTheme", {
			Title = T("Theme"),
			Description = T("Changes the interface theme."),
			Values = Library.Themes,
			Default = initialTheme,
			Callback = function(Value)
				if Value then
					Library:SetTheme(Value)
					Settings.Theme = Value
					self:SaveSettings()
				end
			end,
		})

		InterfaceTheme:SetValue(initialTheme)

		if Library.UseAcrylic and not Environment.Mobile then
			section:AddToggle("AcrylicToggle", {
				Title = "Acrylic",
				Description = "The blurred background requires graphic quality 8+",
				Default = Settings.Acrylic ~= false,
				Callback = function(Value)
					Library:ToggleAcrylic(Value)
					Settings.Acrylic = Value
					self:SaveSettings()
				end,
			})
		elseif Environment.Mobile then
			Settings.Acrylic = false
		end

		section:AddSlider("WindowTransparency", {
			Title = "Window Transparency",
			Description = "Adjusts the window transparency.",
			Default = 1,
			Min = 0,
			Max = 3,
			Rounding = 1,
			Callback = function(Value)
				Library:SetWindowTransparency(Value)
			end,
		})

		local defaultKey = Settings.MenuKeybind or (Library.MinimizeKey and Library.MinimizeKey.Name) or "LeftControl"
		local MenuKeybind = section:AddKeybind("MenuKeybind", {
			Title = "Minimize Bind",
			Default = defaultKey,
		})
		MenuKeybind:OnChanged(function()
			Settings.MenuKeybind = MenuKeybind.Value
			self:SaveSettings()
		end)
		Library.MinimizeKeybind = MenuKeybind

		local initialScale = math.clamp(tonumber(Settings.UIScale) or 1, 0.6, 1.4)
		if Library.SetUIScale then
			Library:SetUIScale(initialScale)
		end
		section:AddSlider("InterfaceScale", {
			Title = "UI Scale",
			Description = "Resize the interface for Mobile or PC.",
			Default = initialScale,
			Min = 0.6,
			Max = 1.4,
			Rounding = 2,
			Callback = function(Value)
				if Library.SetUIScale then
					Library:SetUIScale(Value)
				end
				Settings.UIScale = Value
				self:SaveSettings()
			end,
		})

		if type(Settings.AccentColor) == "string" and Settings.AccentColor ~= "" then
			local ok, col = pcall(Color3.fromHex, Settings.AccentColor)
			if ok and typeof(col) == "Color3" and Library.SetAccentColor then
				Library:SetAccentColor(col)
			end
		end

		local initialAccent = Color3.fromRGB(76, 194, 255)
		if type(Settings.AccentColor) == "string" and Settings.AccentColor ~= "" then
			local ok, col = pcall(Color3.fromHex, Settings.AccentColor)
			if ok and typeof(col) == "Color3" then
				initialAccent = col
			end
		end

		local accentPicker = section:AddColorpicker("InterfaceAccent", {
			Title = "Custom Accent",
			Description = "Override the theme accent color.",
			Default = initialAccent,
			Callback = function(Value)
				if Library.SetAccentColor then
					Library:SetAccentColor(Value)
				end
				if typeof(Value) == "Color3" then
					Settings.AccentColor = Value:ToHex()
					self:SaveSettings()
				end
			end,
		})

		section:AddButton({
			Title = "Reset Accent Color",
			Description = "Restore the selected theme's default accent.",
			Callback = function()
				Settings.AccentColor = nil
				if Library.SetAccentColor then
					Library:SetAccentColor(nil)
				end
				self:SaveSettings()
				if accentPicker and accentPicker.SetValueRGB then
					accentPicker:SetValueRGB(Color3.fromRGB(76, 194, 255))
				end
			end,
		})

		if Library.CreateWatermark then
			if Settings.ShowWatermark then
				Library:CreateWatermark({ Visible = true })
			end
			section:AddToggle("InterfaceWatermark", {
				Title = "Floating Status HUD",
				Description = "Show draggable FPS/Ping watermark.",
				Default = Settings.ShowWatermark == true,
				Callback = function(Value)
					Settings.ShowWatermark = Value
					if Library.WatermarkController then
						Library.WatermarkController:SetVisible(Value)
					elseif Value then
						Library:CreateWatermark({ Visible = true })
					end
					self:SaveSettings()
				end,
			})
		end
	end

	return InterfaceManager
end

__modules["Services/SaveManager"] = function()
	-- Services/SaveManager.lua
	-- Configuration save/load/autoload manager using Environment FS wrappers.

	local HttpService = game:GetService("HttpService")
	local Environment = __require("Core/Environment")

	local SaveManager = {
		Folder = "FluentSettings",
		Ignore = {},
		Library = nil,
		Options = {},
	}

	SaveManager.Parser = {
		Toggle = {
			Save = function(idx, object)
				return { type = "Toggle", idx = idx, value = object.Value }
			end,
			Load = function(idx, data)
				if SaveManager.Options[idx] then
					SaveManager.Options[idx]:SetValue(data.value)
				end
			end,
		},
		Slider = {
			Save = function(idx, object)
				return { type = "Slider", idx = idx, value = tostring(object.Value) }
			end,
			Load = function(idx, data)
				if SaveManager.Options[idx] and tonumber(data.value) ~= nil then
					SaveManager.Options[idx]:SetValue(tonumber(data.value))
				end
			end,
		},
		Dropdown = {
			Save = function(idx, object)
				return { type = "Dropdown", idx = idx, value = object.Value, multi = object.Multi }
			end,
			Load = function(idx, data)
				if SaveManager.Options[idx] then
					SaveManager.Options[idx]:SetValue(data.value)
				end
			end,
		},
		Colorpicker = {
			Save = function(idx, object)
				return {
					type = "Colorpicker",
					idx = idx,
					value = object.Value:ToHex(),
					transparency = object.Transparency,
				}
			end,
			Load = function(idx, data)
				if SaveManager.Options[idx] and type(data.value) == "string" then
					local ok, color = pcall(Color3.fromHex, data.value)
					if ok and typeof(color) == "Color3" then
						SaveManager.Options[idx]:SetValueRGB(color, data.transparency)
					end
				end
			end,
		},
		Keybind = {
			Save = function(idx, object)
				return { type = "Keybind", idx = idx, mode = object.Mode, key = object.Value }
			end,
			Load = function(idx, data)
				if SaveManager.Options[idx] then
					SaveManager.Options[idx]:SetValue(data.key, data.mode)
				end
			end,
		},
		Input = {
			Save = function(idx, object)
				return { type = "Input", idx = idx, text = object.Value }
			end,
			Load = function(idx, data)
				if SaveManager.Options[idx] and type(data.text) == "string" then
					SaveManager.Options[idx]:SetValue(data.text)
				end
			end,
		},
	}

	function SaveManager:SetIgnoreIndexes(list)
		if type(list) ~= "table" then
			return
		end
		for _, key in ipairs(list) do
			self.Ignore[key] = true
		end
	end

	function SaveManager:SetFolder(folder)
		if type(folder) == "string" and folder ~= "" then
			self.Folder = folder
			self:BuildFolderTree()
		end
	end

	function SaveManager:SetLibrary(library)
		self.Library = library
		self.Options = library and library.Options or {}
	end

	function SaveManager:IgnoreThemeSettings()
		self:SetIgnoreIndexes({
			"InterfaceTheme",
			"AcrylicToggle",
			"TransparentToggle",
			"WindowTransparency",
			"MenuKeybind",
		})
	end

	function SaveManager:BuildFolderTree()
		local paths = {}
		local parts = self.Folder:split("/")
		for idx = 1, #parts do
			table.insert(paths, table.concat(parts, "/", 1, idx))
		end
		table.insert(paths, self.Folder)

		for _, str in ipairs(paths) do
			if str ~= "" and not Environment.IsFolder(str) then
				Environment.MakeFolder(str)
			end
		end
	end

	function SaveManager:Save(name)
		if type(name) ~= "string" or name:gsub("%s+", "") == "" then
			return false, "no config file is selected"
		end

		self:BuildFolderTree()
		local fullPath = self.Folder .. "/" .. name .. ".json"
		local data = { objects = {} }

		for idx, option in pairs(self.Options) do
			if option and self.Parser[option.Type] and not self.Ignore[idx] then
				table.insert(data.objects, self.Parser[option.Type].Save(idx, option))
			end
		end

		local success, encoded = pcall(HttpService.JSONEncode, HttpService, data)
		if not success then
			return false, "failed to encode data"
		end

		local writeOk, writeErr = Environment.WriteFile(fullPath, encoded)
		if not writeOk then
			return false, writeErr or "failed to write config"
		end
		return true
	end

	function SaveManager:Load(name)
		if type(name) ~= "string" or name:gsub("%s+", "") == "" then
			return false, "no config file is selected"
		end

		local file = self.Folder .. "/" .. name .. ".json"
		if not Environment.IsFile(file) then
			return false, "config file does not exist"
		end

		local raw, readErr = Environment.ReadFile(file)
		if not raw then
			return false, readErr or "failed to read config"
		end

		local success, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
		if not success or type(decoded) ~= "table" or type(decoded.objects) ~= "table" then
			return false, "decode error"
		end

		for _, option in ipairs(decoded.objects) do
			if type(option) == "table" and self.Parser[option.type] and not self.Ignore[option.idx] then
				task.spawn(function()
					self.Parser[option.type].Load(option.idx, option)
				end)
			end
		end

		if self.Library then
			self.Library.SettingLoaded = true
		end

		return true, decoded
	end

	function SaveManager:RefreshConfigList()
		local list = Environment.ListFiles(self.Folder .. "/")
		local out = {}
		for _, file in ipairs(list) do
			if type(file) == "string" and file:sub(-5) == ".json" then
				local name = file:match("([^/\\]+)%.json$")
				if name and name ~= "options" then
					table.insert(out, name)
				end
			end
		end
		return out
	end

	function SaveManager:LoadAutoloadConfig()
		local autoloadPath = self.Folder .. "/autoload.txt"
		if not Environment.IsFile(autoloadPath) then
			return
		end
		local name = Environment.ReadFile(autoloadPath)
		if type(name) ~= "string" or name == "" then
			return
		end
		name = name:gsub("^%s+", ""):gsub("%s+$", "")

		local success, err = self:Load(name)
		if self.Library then
			self.Library:Notify({
				Title = "Interface",
				Content = "Config loader",
				SubContent = success and string.format("Auto loaded config %q", name)
					or ("Failed to load autoload config: " .. tostring(err)),
				Duration = 7,
			})
		end
	end

	function SaveManager:BuildConfigSection(tab)
		assert(self.Library, "Must set SaveManager.Library")

		local section = tab:AddSection("Configuration", "settings")

		section:AddInput("SaveManager_ConfigName", { Title = "Config name" })
		section:AddDropdown("SaveManager_ConfigList", {
			Title = "Config list",
			Values = self:RefreshConfigList(),
			AllowNull = true,
		})

		local function notify(sub)
			self.Library:Notify({
				Title = "Interface",
				Content = "Config loader",
				SubContent = sub,
				Duration = 7,
			})
		end

		section:AddButton({
			Title = "Create config",
			Callback = function()
				local opt = SaveManager.Options.SaveManager_ConfigName
				local name = opt and tostring(opt.Value or "") or ""
				if name:gsub("%s+", "") == "" then
					return notify("Invalid config name (empty)")
				end

				local success, err = self:Save(name)
				if not success then
					return notify("Failed to save config: " .. tostring(err))
				end
				notify(string.format("Created config %q", name))

				if SaveManager.Options.SaveManager_ConfigList then
					SaveManager.Options.SaveManager_ConfigList:SetValues(self:RefreshConfigList())
					SaveManager.Options.SaveManager_ConfigList:SetValue(nil)
				end
			end,
		})

		section:AddButton({
			Title = "Load config",
			Callback = function()
				local opt = SaveManager.Options.SaveManager_ConfigList
				local name = opt and opt.Value or nil
				local success, err = self:Load(name)
				if not success then
					return notify("Failed to load config: " .. tostring(err))
				end
				notify(string.format("Loaded config %q", name))
			end,
		})

		section:AddButton({
			Title = "Save config",
			Callback = function()
				local opt = SaveManager.Options.SaveManager_ConfigList
				local name = opt and opt.Value or nil
				local success, err = self:Save(name)
				if not success then
					return notify("Failed to overwrite config: " .. tostring(err))
				end
				notify(string.format("Overwrote config %q", name))
			end,
		})

		section:AddButton({
			Title = "Refresh list",
			Callback = function()
				if SaveManager.Options.SaveManager_ConfigList then
					SaveManager.Options.SaveManager_ConfigList:SetValues(self:RefreshConfigList())
					SaveManager.Options.SaveManager_ConfigList:SetValue(nil)
				end
			end,
		})

		local AutoloadButton
		AutoloadButton = section:AddButton({
			Title = "Set as autoload",
			Description = "Current autoload config: none",
			Callback = function()
				local opt = SaveManager.Options.SaveManager_ConfigList
				local name = opt and opt.Value or nil
				if type(name) ~= "string" or name == "" then
					return notify("Please select a config first")
				end
				local ok, err = Environment.WriteFile(self.Folder .. "/autoload.txt", name)
				if not ok then
					return notify("Failed to set autoload: " .. tostring(err))
				end
				AutoloadButton:SetDesc("Current autoload config: " .. name)
				notify(string.format("Set %q to auto load", name))
			end,
		})

		if Environment.IsFile(self.Folder .. "/autoload.txt") then
			local name = Environment.ReadFile(self.Folder .. "/autoload.txt")
			if type(name) == "string" and name ~= "" then
				AutoloadButton:SetDesc("Current autoload config: " .. name)
			end
		end

		self:SetIgnoreIndexes({ "SaveManager_ConfigList", "SaveManager_ConfigName" })
	end

	function SaveManager:BuildQuickConfigBar(tabOrSection)
		assert(self.Library, "Must set SaveManager.Library")
		local target = tabOrSection
		if tabOrSection and type(tabOrSection.AddSection) == "function" then
			target = tabOrSection:AddSection("Quick Config", "zap")
		end

		local quickList = target:AddDropdown("SaveManager_QuickList", {
			Title = "Quick Config",
			Description = "1-tap select, load, or save config.",
			Values = self:RefreshConfigList(),
			AllowNull = true,
		})

		target:AddButton({
			Title = "Quick Load",
			Callback = function()
				local name = quickList.Value
				if type(name) == "string" and name ~= "" then
					local ok, err = self:Load(name)
					if self.Library and self.Library.Notify then
						self.Library:Notify({
							Title = "Quick Config",
							Content = ok and ("Loaded " .. name) or ("Failed: " .. tostring(err)),
							Duration = 3,
						})
					end
				end
			end,
		})

		target:AddButton({
			Title = "Quick Save",
			Confirm = true,
			ConfirmText = "Tap again to overwrite",
			Callback = function()
				local name = quickList.Value
				if type(name) == "string" and name ~= "" then
					local ok, err = self:Save(name)
					if self.Library and self.Library.Notify then
						self.Library:Notify({
							Title = "Quick Config",
							Content = ok and ("Saved " .. name) or ("Failed: " .. tostring(err)),
							Duration = 3,
						})
					end
				end
			end,
		})

		target:AddButton({
			Title = "Refresh Quick List",
			Callback = function()
				quickList:SetValues(self:RefreshConfigList())
				quickList:SetValue(nil)
			end,
		})

		self:SetIgnoreIndexes({ "SaveManager_QuickList" })
		return quickList
	end

	if not Environment.IsStudio then
		SaveManager:BuildFolderTree()
	end

	return SaveManager
end

__modules["Services/SearchService"] = function()
	-- Services/SearchService.lua
	-- Structured search indexing and filtering across Tabs, SubTabs, Sections, and Elements.

	local SearchService = {}
	SearchService.__index = SearchService

	function SearchService.new()
		return setmetatable({
			Elements = {},
			Sections = {},
			ScrollFrames = {},
		}, SearchService)
	end

	local function normalizeText(text)
		if text == nil then
			return ""
		end
		local s = tostring(text)
		s = s:gsub("<[^>]+>", "")
		s = s:gsub("^%s+", ""):gsub("%s+$", ""):gsub("%s+", " ")
		return s:lower()
	end

	local function checkMatch(text, query)
		if query == "" then
			return true
		end
		local norm = normalizeText(text)
		if norm == "" then
			return false
		end
		if query:find("%s", 1) then
			for word in query:gmatch("%S+") do
				if not norm:find(word, 1, true) then
					return false
				end
			end
			return true
		end
		return norm:find(query, 1, true) ~= nil
	end

	local function collectDescendantText(root)
		local texts = {}
		local function walk(obj)
			if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
				if obj.Text and obj.Text ~= "" then
					table.insert(texts, obj.Text)
				end
			end
			for _, child in ipairs(obj:GetChildren()) do
				walk(child)
			end
		end
		walk(root)
		return texts
	end

	function SearchService:RegisterScrollFrame(scrollFrame)
		if scrollFrame then
			self.ScrollFrames[scrollFrame] = true
		end
	end

	function SearchService:RegisterSection(sectionRoot, sectionContainer, title, scrollFrame)
		if not sectionRoot then
			return nil
		end
		local entry = {
			Root = sectionRoot,
			Container = sectionContainer,
			Title = tostring(title or ""),
			ScrollFrame = scrollFrame,
		}
		self.Sections[sectionRoot] = entry
		if scrollFrame then
			self.ScrollFrames[scrollFrame] = true
		end
		return entry
	end

	function SearchService:RegisterElement(elementFrame, title, elementType, description)
		if not elementFrame then
			return
		end
		local sectionEntry = nil
		local parent = elementFrame.Parent
		while parent do
			if self.Sections[parent] then
				sectionEntry = self.Sections[parent]
				break
			end
			parent = parent.Parent
		end

		self.Elements[elementFrame] = {
			Frame = elementFrame,
			Title = tostring(title or ""),
			Type = elementType or "Element",
			Description = tostring(description or ""),
			Section = sectionEntry,
		}
	end

	function SearchService:UpdateElement(elementFrame, fields)
		local entry = self.Elements[elementFrame]
		if not entry then
			return
		end
		if fields.Title ~= nil then
			entry.Title = tostring(fields.Title)
		end
		if fields.Description ~= nil then
			entry.Description = tostring(fields.Description)
		end
	end

	function SearchService:Filter(searchTerm)
		local query = normalizeText(searchTerm)

		local matchedSections = {}
		if query ~= "" then
			for sectionRoot, secData in pairs(self.Sections) do
				if sectionRoot and sectionRoot.Parent and checkMatch(secData.Title, query) then
					matchedSections[sectionRoot] = true
				end
			end
		end

		for frame, data in pairs(self.Elements) do
			if not frame or not frame.Parent then
				self.Elements[frame] = nil
			elseif data.Type ~= "Section" then
				if query == "" then
					frame.Visible = true
				else
					local matched = checkMatch(data.Title, query) or checkMatch(data.Description, query)
					if not matched and data.Section and matchedSections[data.Section.Root] then
						matched = true
					end
					if not matched then
						for _, txt in ipairs(collectDescendantText(frame)) do
							if checkMatch(txt, query) then
								matched = true
								break
							end
						end
					end
					frame.Visible = matched
				end
			end
		end

		for sectionRoot, secData in pairs(self.Sections) do
			if not sectionRoot or not sectionRoot.Parent then
				self.Sections[sectionRoot] = nil
			else
				local container = secData.Container
				local hasVisibleChild = false
				if container then
					for _, child in ipairs(container:GetChildren()) do
						if child:IsA("GuiObject") and child.Visible then
							hasVisibleChild = true
							break
						end
					end
				end

				local showSection = (query == "") or hasVisibleChild or (matchedSections[sectionRoot] == true)
				sectionRoot.Visible = showSection

				if container then
					local layout = container:FindFirstChildOfClass("UIListLayout")
					if layout then
						local contentY = showSection and layout.AbsoluteContentSize.Y or 0
						container.Size = UDim2.new(1, 0, 0, contentY)
						sectionRoot.Size = UDim2.new(1, 0, 0, showSection and (contentY + 25) or 0)
					end
				end
			end
		end

		for scrollFrame in pairs(self.ScrollFrames) do
			if not scrollFrame or not scrollFrame.Parent then
				self.ScrollFrames[scrollFrame] = nil
			else
				local layout = scrollFrame:FindFirstChildOfClass("UIListLayout")
				if layout then
					local padding = scrollFrame:FindFirstChildOfClass("UIPadding")
					local pTop = padding and padding.PaddingTop.Offset or 1
					local pBottom = padding and padding.PaddingBottom.Offset or 1
					scrollFrame.CanvasSize = UDim2.new(0, 0, 0, math.max(0, layout.AbsoluteContentSize.Y + pTop + pBottom))
				end
			end
		end
	end

	function SearchService:Destroy()
		self.Elements = {}
		self.Sections = {}
		self.ScrollFrames = {}
	end

	return SearchService
end

__modules["Themes/Presets"] = function()
	-- Themes/Presets.lua
	-- Normalized theme definitions (19 original themes + Glass).

	local Themes = {
		Names = {
			"Dark",
			"Darker", 
			"AMOLED",
			"Light",
			"Balloon",
			"SoftCream",
			"Aqua", 
			"Amethyst",
			"Rose",
			"Midnight",
			"Forest",
			"Sunset", 
			"Ocean",
			"Emerald",
			"Sapphire",
			"Cloud",
			"Grape",
			"Bloody",
			"Arctic",
			"Glass",
		},
		Dark = {
			Name = "Dark",
			Accent = Color3.fromRGB(96, 205, 255),
			AcrylicMain = Color3.fromRGB(60, 60, 60),
			AcrylicBorder = Color3.fromRGB(90, 90, 90),
			AcrylicGradient = ColorSequence.new(Color3.fromRGB(40, 40, 40), Color3.fromRGB(40, 40, 40)),
			AcrylicNoise = 0.9,
			TitleBarLine = Color3.fromRGB(75, 75, 75),
			Tab = Color3.fromRGB(120, 120, 120),
			Element = Color3.fromRGB(120, 120, 120),
			ElementBorder = Color3.fromRGB(35, 35, 35),
			InElementBorder = Color3.fromRGB(90, 90, 90),
			ElementTransparency = 0.87,
			ToggleSlider = Color3.fromRGB(120, 120, 120),
			ToggleToggled = Color3.fromRGB(42, 42, 42),
			SliderRail = Color3.fromRGB(120, 120, 120),
			DropdownFrame = Color3.fromRGB(160, 160, 160),
			DropdownHolder = Color3.fromRGB(45, 45, 45),
			DropdownBorder = Color3.fromRGB(35, 35, 35),
			DropdownOption = Color3.fromRGB(120, 120, 120),
			Keybind = Color3.fromRGB(120, 120, 120),
			Input = Color3.fromRGB(160, 160, 160),
			InputFocused = Color3.fromRGB(10, 10, 10),
			InputIndicator = Color3.fromRGB(150, 150, 150),
			Dialog = Color3.fromRGB(45, 45, 45),
			DialogHolder = Color3.fromRGB(35, 35, 35),
			DialogHolderLine = Color3.fromRGB(30, 30, 30),
			DialogButton = Color3.fromRGB(45, 45, 45),
			DialogButtonBorder = Color3.fromRGB(80, 80, 80),
			DialogBorder = Color3.fromRGB(70, 70, 70),
			DialogInput = Color3.fromRGB(55, 55, 55),
			DialogInputLine = Color3.fromRGB(160, 160, 160),
			Text = Color3.fromRGB(240, 240, 240),
			SubText = Color3.fromRGB(170, 170, 170),
			Hover = Color3.fromRGB(120, 120, 120),
			HoverChange = 0.07,
		},
		Darker = {
			Name = "Darker",
			Accent = Color3.fromRGB(56, 109, 223),
			AcrylicMain = Color3.fromRGB(30, 30, 30),
			AcrylicBorder = Color3.fromRGB(60, 60, 60),
			AcrylicGradient = ColorSequence.new(Color3.fromRGB(17, 17, 17), Color3.fromRGB(18, 18, 18)),
			AcrylicNoise = 0.94,
			TitleBarLine = Color3.fromRGB(65, 65, 65),
			Tab = Color3.fromRGB(100, 100, 100),
			Element = Color3.fromRGB(70, 70, 70),
			ElementBorder = Color3.fromRGB(25, 25, 25),
			InElementBorder = Color3.fromRGB(55, 55, 55),
			ElementTransparency = 0.82,
			DropdownFrame = Color3.fromRGB(120, 120, 120),
			DropdownHolder = Color3.fromRGB(35, 35, 35),
			DropdownBorder = Color3.fromRGB(25, 25, 25),
			Dialog = Color3.fromRGB(35, 35, 35),
			DialogHolder = Color3.fromRGB(25, 25, 25),
			DialogHolderLine = Color3.fromRGB(20, 20, 20),
			DialogButton = Color3.fromRGB(35, 35, 35),
			DialogButtonBorder = Color3.fromRGB(55, 55, 55),
			DialogBorder = Color3.fromRGB(50, 50, 50),
			DialogInput = Color3.fromRGB(45, 45, 45),
			DialogInputLine = Color3.fromRGB(120, 120, 120),
		},
		AMOLED = {
			Name = "AMOLED",
			Accent = Color3.fromRGB(255, 255, 255),
			AcrylicMain = Color3.fromRGB(0, 0, 0),
			AcrylicBorder = Color3.fromRGB(20, 20, 20),
			AcrylicGradient = ColorSequence.new(Color3.fromRGB(0, 0, 0), Color3.fromRGB(0, 0, 0)),
			AcrylicNoise = 1,
			TitleBarLine = Color3.fromRGB(25, 25, 25),
			Tab = Color3.fromRGB(40, 40, 40),
			Element = Color3.fromRGB(15, 15, 15),
			ElementBorder = Color3.fromRGB(0, 0, 0),
			InElementBorder = Color3.fromRGB(40, 40, 40),
			ElementTransparency = 0.95,
			ToggleSlider = Color3.fromRGB(40, 40, 40),
			ToggleToggled = Color3.fromRGB(255, 255, 255),
			SliderRail = Color3.fromRGB(40, 40, 40),
			DropdownFrame = Color3.fromRGB(20, 20, 20),
			DropdownHolder = Color3.fromRGB(0, 0, 0),
			DropdownBorder = Color3.fromRGB(0, 0, 0),
			DropdownOption = Color3.fromRGB(40, 40, 40),
			Keybind = Color3.fromRGB(40, 40, 40),
			Input = Color3.fromRGB(40, 40, 40),
			InputFocused = Color3.fromRGB(0, 0, 0),
			InputIndicator = Color3.fromRGB(60, 60, 60),
			InputIndicatorFocus = Color3.fromRGB(255, 255, 255),
			Dialog = Color3.fromRGB(0, 0, 0),
			DialogHolder = Color3.fromRGB(0, 0, 0),
			DialogHolderLine = Color3.fromRGB(20, 20, 20),
			DialogButton = Color3.fromRGB(15, 15, 15),
			DialogButtonBorder = Color3.fromRGB(30, 30, 30),
			DialogBorder = Color3.fromRGB(27, 27, 27),
			DialogInput = Color3.fromRGB(15, 15, 15),
			DialogInputLine = Color3.fromRGB(60, 60, 60),
			Text = Color3.fromRGB(255, 255, 255),
			SubText = Color3.fromRGB(170, 170, 170),
			Hover = Color3.fromRGB(40, 40, 40),
			HoverChange = 0.04
		},
		Light = {
			Name = "Light",
			Accent = Color3.fromRGB(0, 103, 192),
			AcrylicMain = Color3.fromRGB(200, 200, 200),
			AcrylicBorder = Color3.fromRGB(120, 120, 120),
			AcrylicGradient = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 255)),
			AcrylicNoise = 0.96,
			TitleBarLine = Color3.fromRGB(160, 160, 160),
			Tab = Color3.fromRGB(90, 90, 90),
			Element = Color3.fromRGB(255, 255, 255),
			ElementBorder = Color3.fromRGB(180, 180, 180),
			InElementBorder = Color3.fromRGB(150, 150, 150),
			ElementTransparency = 0.65,
			ToggleSlider = Color3.fromRGB(40, 40, 40),
			ToggleToggled = Color3.fromRGB(255, 255, 255),
			SliderRail = Color3.fromRGB(40, 40, 40),
			DropdownFrame = Color3.fromRGB(200, 200, 200),
			DropdownHolder = Color3.fromRGB(240, 240, 240),
			DropdownBorder = Color3.fromRGB(200, 200, 200),
			DropdownOption = Color3.fromRGB(150, 150, 150),
			Keybind = Color3.fromRGB(120, 120, 120),
			Input = Color3.fromRGB(200, 200, 200),
			InputFocused = Color3.fromRGB(100, 100, 100),
			InputIndicator = Color3.fromRGB(80, 80, 80),
			InputIndicatorFocus = Color3.fromRGB(0, 103, 192),
			Dialog = Color3.fromRGB(255, 255, 255),
			DialogHolder = Color3.fromRGB(240, 240, 240),
			DialogHolderLine = Color3.fromRGB(228, 228, 228),
			DialogButton = Color3.fromRGB(255, 255, 255),
			DialogButtonBorder = Color3.fromRGB(190, 190, 190),
			DialogBorder = Color3.fromRGB(140, 140, 140),
			DialogInput = Color3.fromRGB(250, 250, 250),
			DialogInputLine = Color3.fromRGB(160, 160, 160),
			Text = Color3.fromRGB(0, 0, 0),
			SubText = Color3.fromRGB(40, 40, 40),
			Hover = Color3.fromRGB(50, 50, 50),
			HoverChange = 0.16,
		},
		Balloon = {
			Name = "Balloon",
			Accent = Color3.fromRGB(100, 170, 255),
			AcrylicMain = Color3.fromRGB(189, 224, 255),
			AcrylicBorder = Color3.fromRGB(160, 227, 255),
			AcrylicGradient = ColorSequence.new(Color3.fromRGB(240, 250, 255), Color3.fromRGB(210, 235, 250)),
			AcrylicNoise = 1,
			TitleBarLine = Color3.fromRGB(150, 200, 255),
			Tab = Color3.fromRGB(153, 185, 255),
			Element = Color3.fromRGB(160, 200, 255),
			ElementBorder = Color3.fromRGB(130, 170, 230),
			InElementBorder = Color3.fromRGB(120, 174, 240),
			ElementTransparency = 0.80,
			ToggleSlider = Color3.fromRGB(93, 163, 255),
			ToggleToggled = Color3.fromRGB(60, 112, 180),
			SliderRail = Color3.fromRGB(170, 220, 255),
			DropdownFrame = Color3.fromRGB(175, 235, 255),
			DropdownHolder = Color3.fromRGB(200, 220, 240),
			DropdownBorder = Color3.fromRGB(130, 170, 230),
			DropdownOption = Color3.fromRGB(146, 202, 255),
			Keybind = Color3.fromRGB(170, 220, 255),
			Input = Color3.fromRGB(170, 220, 255),
			InputFocused = Color3.fromRGB(75, 95, 140),
			InputIndicator = Color3.fromRGB(190, 250, 255),
			InputIndicatorFocus = Color3.fromRGB(100, 170, 255),
			Dialog = Color3.fromRGB(189, 230, 255),
			DialogHolder = Color3.fromRGB(201, 239, 255),
			DialogHolderLine = Color3.fromRGB(197, 236, 250),
			DialogButton = Color3.fromRGB(219, 252, 255),
			DialogButtonBorder = Color3.fromRGB(160, 200, 255),
			DialogBorder = Color3.fromRGB(175, 220, 255),
			DialogInput = Color3.fromRGB(160, 200, 255),
			DialogInputLine = Color3.fromRGB(185, 230, 255),
			Text = Color3.fromRGB(30, 30, 30),
			SubText = Color3.fromRGB(90, 90, 90),
			Hover = Color3.fromRGB(170, 220, 255),
			HoverChange = 0.03
		},
		SoftCream = {
			Name = "SoftCream",
			Accent = Color3.fromRGB(206, 163, 90),
			AcrylicMain = Color3.fromRGB(255, 245, 220),
			AcrylicBorder = Color3.fromRGB(255, 230, 200),
			AcrylicGradient = ColorSequence.new(Color3.fromRGB(255, 245, 220), Color3.fromRGB(255, 235, 210)),
			AcrylicNoise = 0.93,
			TitleBarLine = Color3.fromRGB(255, 220, 190),
			Tab = Color3.fromRGB(199, 165, 112),
			Element = Color3.fromRGB(255, 216, 161),
			ElementBorder = Color3.fromRGB(234, 193, 111),
			InElementBorder = Color3.fromRGB(255, 212, 143),
			ElementTransparency = 0.80,
			ToggleSlider = Color3.fromRGB(214, 175, 97),
			ToggleToggled = Color3.fromRGB(200, 160, 100),
			SliderRail = Color3.fromRGB(255, 220, 190),
			DropdownFrame = Color3.fromRGB(255, 228, 164),
			DropdownHolder = Color3.fromRGB(250, 240, 225),
			DropdownBorder = Color3.fromRGB(255, 210, 180),
			DropdownOption = Color3.fromRGB(255, 190, 115),
			Keybind = Color3.fromRGB(255, 220, 190),
			Input = Color3.fromRGB(255, 220, 190),
			InputFocused = Color3.fromRGB(180, 140, 80),
			InputIndicator = Color3.fromRGB(255, 250, 205),
			InputIndicatorFocus = Color3.fromRGB(255, 236, 158),
			Dialog = Color3.fromRGB(255, 255, 240),
			DialogHolder = Color3.fromRGB(255, 245, 220),
			DialogHolderLine = Color3.fromRGB(255, 240, 210),
			DialogButton = Color3.fromRGB(255, 255, 240),
			DialogButtonBorder = Color3.fromRGB(255, 210, 180),
			DialogBorder = Color3.fromRGB(255, 220, 190),
			DialogInput = Color3.fromRGB(255, 210, 180),
			DialogInputLine = Color3.fromRGB(255, 225, 205),
			Text = Color3.fromRGB(30, 30, 30),
			SubText = Color3.fromRGB(90, 90, 90),
			Hover = Color3.fromRGB(255, 220, 190),
			HoverChange = 0.03
		},
		Aqua = {
			Name = "Aqua",
			Accent = Color3.fromRGB(38, 166, 178),
			AcrylicMain = Color3.fromRGB(18, 54, 61),
			AcrylicBorder = Color3.fromRGB(80, 118, 130),
			AcrylicGradient = ColorSequence.new(Color3.fromRGB(41, 101, 139), Color3.fromRGB(11, 132, 128)),
			AcrylicNoise = 0.92,
			TitleBarLine = Color3.fromRGB(68, 135, 136),
			Tab = Color3.fromRGB(126, 175, 180),
			Element = Color3.fromRGB(66, 130, 160),
			ElementBorder = Color3.fromRGB(40, 100, 122),
			InElementBorder = Color3.fromRGB(75, 109, 110),
			ElementTransparency = 0.87,
			ToggleSlider = Color3.fromRGB(100, 152, 160),
			ToggleToggled = Color3.fromRGB(25, 70, 95),
			SliderRail = Color3.fromRGB(115, 150, 160),
			DropdownFrame = Color3.fromRGB(158, 194, 200),
			DropdownHolder = Color3.fromRGB(39, 99, 116),
			DropdownBorder = Color3.fromRGB(33, 119, 120),
			DropdownOption = Color3.fromRGB(121, 152, 160),
			Keybind = Color3.fromRGB(108, 153, 160),
			Input = Color3.fromRGB(112, 156, 160),
			InputFocused = Color3.fromRGB(14, 35, 40),
			InputIndicator = Color3.fromRGB(137, 181, 190),
			Dialog = Color3.fromRGB(27, 113, 130),
			DialogHolder = Color3.fromRGB(33, 99, 109),
			DialogHolderLine = Color3.fromRGB(34, 81, 86),
			DialogButton = Color3.fromRGB(27, 128, 130),
			DialogButtonBorder = Color3.fromRGB(62, 100, 110),
			DialogBorder = Color3.fromRGB(26, 86, 100),
			DialogInput = Color3.fromRGB(36, 107, 105),
			DialogInputLine = Color3.fromRGB(70, 120, 130),
			Text = Color3.fromRGB(240, 240, 240),
			SubText = Color3.fromRGB(170, 170, 170),
			Hover = Color3.fromRGB(112, 155, 160),
			HoverChange = 0.04,
		},
		Amethyst = {
			Name = "Amethyst",
			Accent = Color3.fromRGB(126, 44, 182),
			AcrylicMain = Color3.fromRGB(40, 12, 71),
			AcrylicBorder = Color3.fromRGB(85, 45, 120),
			AcrylicGradient = ColorSequence.new(Color3.fromRGB(34, 19, 49), Color3.fromRGB(41, 24, 57)),
			AcrylicNoise = 0.92,
			TitleBarLine = Color3.fromRGB(95, 55, 130),
			Tab = Color3.fromRGB(135, 75, 170),
			Element = Color3.fromRGB(115, 55, 150),
			ElementBorder = Color3.fromRGB(60, 35, 85),
			InElementBorder = Color3.fromRGB(85, 45, 110),
			ElementTransparency = 0.87,
			ToggleSlider = Color3.fromRGB(135, 65, 160),
			ToggleToggled = Color3.fromRGB(59, 30, 79),
			SliderRail = Color3.fromRGB(135, 65, 160),
			DropdownFrame = Color3.fromRGB(145, 85, 170),
			DropdownHolder = Color3.fromRGB(50, 30, 70),
			DropdownBorder = Color3.fromRGB(60, 35, 85),
			DropdownOption = Color3.fromRGB(135, 65, 160),
			Keybind = Color3.fromRGB(135, 65, 160),
			Input = Color3.fromRGB(135, 65, 160),
			InputFocused = Color3.fromRGB(25, 15, 35),
			InputIndicator = Color3.fromRGB(155, 85, 180),
			InputIndicatorFocus = Color3.fromRGB(126, 44, 182),
			Dialog = Color3.fromRGB(50, 30, 70),
			DialogHolder = Color3.fromRGB(40, 25, 60),
			DialogHolderLine = Color3.fromRGB(35, 20, 55),
			DialogButton = Color3.fromRGB(50, 30, 70),
			DialogButtonBorder = Color3.fromRGB(90, 50, 120),
			DialogBorder = Color3.fromRGB(80, 45, 110),
			DialogInput = Color3.fromRGB(60, 35, 80),
			DialogInputLine = Color3.fromRGB(145, 75, 170),
			Text = Color3.fromRGB(240, 240, 240),
			SubText = Color3.fromRGB(170, 170, 170),
			Hover = Color3.fromRGB(135, 65, 160),
			HoverChange = 0.04
		},
		Rose = {
			Name = "Rose",
			Accent = Color3.fromRGB(219, 48, 123),
			AcrylicMain = Color3.fromRGB(35, 25, 30),
			AcrylicBorder = Color3.fromRGB(145, 35, 75),
			AcrylicGradient = ColorSequence.new(Color3.fromRGB(65, 25, 45), Color3.fromRGB(75, 30, 50)),
			AcrylicNoise = 0.92,
			TitleBarLine = Color3.fromRGB(150, 65, 95),
			Tab = Color3.fromRGB(190, 85, 115),
			Element = Color3.fromRGB(170, 60, 90),
			ElementBorder = Color3.fromRGB(95, 35, 55),
			InElementBorder = Color3.fromRGB(120, 50, 70),
			ElementTransparency = 0.87,
			ToggleSlider = Color3.fromRGB(190, 75, 105),
			ToggleToggled = Color3.fromRGB(45, 15, 25),
			SliderRail = Color3.fromRGB(190, 75, 105),
			DropdownFrame = Color3.fromRGB(200, 95, 125),
			DropdownHolder = Color3.fromRGB(75, 30, 45),
			DropdownBorder = Color3.fromRGB(95, 35, 55),
			DropdownOption = Color3.fromRGB(190, 75, 105),
			Keybind = Color3.fromRGB(190, 75, 105),
			Input = Color3.fromRGB(190, 75, 105),
			InputFocused = Color3.fromRGB(35, 15, 20),
			InputIndicator = Color3.fromRGB(210, 95, 125),
			InputIndicatorFocus = Color3.fromRGB(219, 48, 123),
			Dialog = Color3.fromRGB(75, 30, 45),
			DialogHolder = Color3.fromRGB(65, 25, 40),
			DialogHolderLine = Color3.fromRGB(60, 20, 35),
			DialogButton = Color3.fromRGB(75, 30, 45),
			DialogButtonBorder = Color3.fromRGB(115, 45, 65),
			DialogBorder = Color3.fromRGB(105, 40, 60),
			DialogInput = Color3.fromRGB(85, 35, 50),
			DialogInputLine = Color3.fromRGB(200, 85, 115),
			Text = Color3.fromRGB(240, 240, 240),
			SubText = Color3.fromRGB(170, 170, 170),
			Hover = Color3.fromRGB(190, 75, 105),
			HoverChange = 0.04
		},
		Midnight = {
			Name = "Midnight",
			Accent = Color3.fromRGB(52, 50, 178),
			AcrylicMain = Color3.fromRGB(20, 20, 20),
			AcrylicBorder = Color3.fromRGB(83, 83, 130),
			AcrylicGradient = ColorSequence.new(Color3.fromRGB(1, 1, 39), Color3.fromRGB(6, 6, 54)),
			AcrylicNoise = 0.96,
			TitleBarLine = Color3.fromRGB(77, 75, 126),
			Tab = Color3.fromRGB(126, 127, 180),
			Element = Color3.fromRGB(111, 108, 160),
			ElementBorder = Color3.fromRGB(32, 32, 59),
			InElementBorder = Color3.fromRGB(85, 83, 110),
			ElementTransparency = 0.87,
			ToggleSlider = Color3.fromRGB(120, 117, 160),
			ToggleToggled = Color3.fromRGB(30, 12, 68),
			SliderRail = Color3.fromRGB(117, 117, 160),
			DropdownFrame = Color3.fromRGB(161, 161, 200),
			DropdownHolder = Color3.fromRGB(35, 36, 80),
			DropdownBorder = Color3.fromRGB(32, 30, 65),
			DropdownOption = Color3.fromRGB(116, 116, 160),
			Keybind = Color3.fromRGB(110, 123, 160),
			Input = Color3.fromRGB(116, 112, 160),
			InputFocused = Color3.fromRGB(20, 10, 30),
			InputIndicator = Color3.fromRGB(136, 140, 190),
			Dialog = Color3.fromRGB(37, 37, 80),
			DialogHolder = Color3.fromRGB(24, 24, 65),
			DialogHolderLine = Color3.fromRGB(25, 26, 60),
			DialogButton = Color3.fromRGB(46, 44, 80),
			DialogButtonBorder = Color3.fromRGB(71, 72, 110),
			DialogBorder = Color3.fromRGB(72, 70, 100),
			DialogInput = Color3.fromRGB(55, 55, 85),
			DialogInputLine = Color3.fromRGB(133, 131, 190),
			Text = Color3.fromRGB(240, 240, 240),
			SubText = Color3.fromRGB(170, 170, 170),
			Hover = Color3.fromRGB(119, 121, 160),
			HoverChange = 0.04,
		},
		Forest = {
			Name = "Forest",
			Accent = Color3.fromRGB(46, 141, 70),
			AcrylicMain = Color3.fromRGB(20, 35, 25),
			AcrylicBorder = Color3.fromRGB(50, 90, 60),
			AcrylicGradient = ColorSequence.new(Color3.fromRGB(15, 35, 20), Color3.fromRGB(20, 40, 25)),
			AcrylicNoise = 0.92,
			TitleBarLine = Color3.fromRGB(60, 100, 70),
			Tab = Color3.fromRGB(80, 140, 90),
			Element = Color3.fromRGB(70, 120, 80),
			ElementBorder = Color3.fromRGB(30, 50, 35),
			InElementBorder = Color3.fromRGB(60, 90, 70),
			ElementTransparency = 0.87,
			ToggleSlider = Color3.fromRGB(90, 150, 100),
			ToggleToggled = Color3.fromRGB(19, 57, 21),
			SliderRail = Color3.fromRGB(90, 150, 100),
			DropdownFrame = Color3.fromRGB(100, 160, 110),
			DropdownHolder = Color3.fromRGB(35, 60, 40),
			DropdownBorder = Color3.fromRGB(30, 50, 35),
			DropdownOption = Color3.fromRGB(90, 150, 100),
			Keybind = Color3.fromRGB(90, 150, 100),
			Input = Color3.fromRGB(90, 150, 100),
			InputFocused = Color3.fromRGB(15, 25, 18),
			InputIndicator = Color3.fromRGB(110, 170, 120),
			InputIndicatorFocus = Color3.fromRGB(46, 141, 70),
			Dialog = Color3.fromRGB(35, 60, 40),
			DialogHolder = Color3.fromRGB(30, 50, 35),
			DialogHolderLine = Color3.fromRGB(25, 45, 30),
			DialogButton = Color3.fromRGB(35, 60, 40),
			DialogButtonBorder = Color3.fromRGB(70, 110, 80),
			DialogBorder = Color3.fromRGB(60, 100, 70),
			DialogInput = Color3.fromRGB(45, 70, 50),
			DialogInputLine = Color3.fromRGB(100, 160, 110),
			Text = Color3.fromRGB(240, 240, 240),
			SubText = Color3.fromRGB(170, 170, 170),
			Hover = Color3.fromRGB(90, 150, 100),
			HoverChange = 0.04
		},
		Sunset = {
			Name = "Sunset",
			Accent = Color3.fromRGB(255, 128, 0),
			AcrylicMain = Color3.fromRGB(40, 25, 25),
			AcrylicBorder = Color3.fromRGB(130, 80, 60),
			AcrylicGradient = ColorSequence.new(Color3.fromRGB(70, 35, 20), Color3.fromRGB(60, 30, 20)),
			AcrylicNoise = 0.92,
			TitleBarLine = Color3.fromRGB(140, 90, 70),
			Tab = Color3.fromRGB(180, 120, 90),
			Element = Color3.fromRGB(160, 100, 70),
			ElementBorder = Color3.fromRGB(70, 40, 30),
			InElementBorder = Color3.fromRGB(110, 70, 50),
			ElementTransparency = 0.87,
			ToggleSlider = Color3.fromRGB(180, 110, 80),
			ToggleToggled = Color3.fromRGB(62, 34, 21),
			SliderRail = Color3.fromRGB(180, 110, 80),
			DropdownFrame = Color3.fromRGB(190, 130, 100),
			DropdownHolder = Color3.fromRGB(60, 35, 25),
			DropdownBorder = Color3.fromRGB(70, 40, 30),
			DropdownOption = Color3.fromRGB(180, 110, 80),
			Keybind = Color3.fromRGB(180, 110, 80),
			Input = Color3.fromRGB(180, 110, 80),
			InputFocused = Color3.fromRGB(30, 20, 15),
			InputIndicator = Color3.fromRGB(200, 130, 100),
			InputIndicatorFocus = Color3.fromRGB(255, 128, 0),
			Dialog = Color3.fromRGB(60, 35, 25),
			DialogHolder = Color3.fromRGB(50, 30, 20),
			DialogHolderLine = Color3.fromRGB(45, 25, 15),
			DialogButton = Color3.fromRGB(60, 35, 25),
			DialogButtonBorder = Color3.fromRGB(100, 65, 45),
			DialogBorder = Color3.fromRGB(90, 55, 40),
			DialogInput = Color3.fromRGB(70, 45, 35),
			DialogInputLine = Color3.fromRGB(190, 120, 90),
			Text = Color3.fromRGB(240, 240, 240),
			SubText = Color3.fromRGB(170, 170, 170),
			Hover = Color3.fromRGB(180, 110, 80),
			HoverChange = 0.04
		},
		Ocean = {
			Name = "Ocean",
			Accent = Color3.fromRGB(0, 141, 255),
			AcrylicMain = Color3.fromRGB(20, 25, 40),
			AcrylicBorder = Color3.fromRGB(40, 60, 100),
			AcrylicGradient = ColorSequence.new(Color3.fromRGB(15, 25, 45), Color3.fromRGB(20, 30, 50)),
			AcrylicNoise = 0.92,
			TitleBarLine = Color3.fromRGB(50, 70, 120),
			Tab = Color3.fromRGB(70, 90, 160),
			Element = Color3.fromRGB(60, 80, 140),
			ElementBorder = Color3.fromRGB(30, 40, 70),
			InElementBorder = Color3.fromRGB(50, 60, 100),
			ElementTransparency = 0.87,
			ToggleSlider = Color3.fromRGB(80, 100, 170),
			ToggleToggled = Color3.fromRGB(11, 35, 67),
			SliderRail = Color3.fromRGB(80, 100, 170),
			DropdownFrame = Color3.fromRGB(90, 110, 180),
			DropdownHolder = Color3.fromRGB(25, 35, 60),
			DropdownBorder = Color3.fromRGB(30, 40, 70),
			DropdownOption = Color3.fromRGB(80, 100, 170),
			Keybind = Color3.fromRGB(80, 100, 170),
			Input = Color3.fromRGB(80, 100, 170),
			InputFocused = Color3.fromRGB(15, 20, 35),
			InputIndicator = Color3.fromRGB(100, 120, 190),
			InputIndicatorFocus = Color3.fromRGB(0, 141, 255),
			Dialog = Color3.fromRGB(25, 35, 60),
			DialogHolder = Color3.fromRGB(20, 30, 55),
			DialogHolderLine = Color3.fromRGB(15, 25, 50),
			DialogButton = Color3.fromRGB(25, 35, 60),
			DialogButtonBorder = Color3.fromRGB(45, 65, 110),
			DialogBorder = Color3.fromRGB(40, 60, 100),
			DialogInput = Color3.fromRGB(35, 45, 70),
			DialogInputLine = Color3.fromRGB(90, 110, 180),
			Text = Color3.fromRGB(240, 240, 240),
			SubText = Color3.fromRGB(170, 170, 170),
			Hover = Color3.fromRGB(80, 100, 170),
			HoverChange = 0.04
		},
		Emerald = {
			Name = "Emerald",
			Accent = Color3.fromRGB(0, 168, 107),
			AcrylicMain = Color3.fromRGB(20, 35, 30),
			AcrylicBorder = Color3.fromRGB(30, 100, 80),
			AcrylicGradient = ColorSequence.new(Color3.fromRGB(20, 55, 45), Color3.fromRGB(25, 60, 50)),
			AcrylicNoise = 0.92,
			TitleBarLine = Color3.fromRGB(40, 110, 90),
			Tab = Color3.fromRGB(50, 130, 100),
			Element = Color3.fromRGB(40, 120, 95),
			ElementBorder = Color3.fromRGB(25, 75, 60),
			InElementBorder = Color3.fromRGB(35, 85, 70),
			ElementTransparency = 0.87,
			ToggleSlider = Color3.fromRGB(45, 130, 100),
			ToggleToggled = Color3.fromRGB(15, 40, 30),
			SliderRail = Color3.fromRGB(45, 130, 100),
			DropdownFrame = Color3.fromRGB(55, 140, 110),
			DropdownHolder = Color3.fromRGB(20, 70, 55),
			DropdownBorder = Color3.fromRGB(25, 75, 60),
			DropdownOption = Color3.fromRGB(45, 130, 100),
			Keybind = Color3.fromRGB(45, 130, 100),
			Input = Color3.fromRGB(45, 130, 100),
			InputFocused = Color3.fromRGB(10, 35, 25),
			InputIndicator = Color3.fromRGB(55, 150, 120),
			InputIndicatorFocus = Color3.fromRGB(0, 168, 107),
			Dialog = Color3.fromRGB(20, 70, 55),
			DialogHolder = Color3.fromRGB(15, 65, 50),
			DialogHolderLine = Color3.fromRGB(15, 60, 45),
			DialogButton = Color3.fromRGB(20, 70, 55),
			DialogButtonBorder = Color3.fromRGB(30, 90, 70),
			DialogBorder = Color3.fromRGB(25, 85, 65),
			DialogInput = Color3.fromRGB(25, 75, 60),
			DialogInputLine = Color3.fromRGB(50, 140, 110),
			Text = Color3.fromRGB(240, 240, 240),
			SubText = Color3.fromRGB(170, 170, 170),
			Hover = Color3.fromRGB(45, 130, 100),
			HoverChange = 0.04
		},
		Sapphire = {
			Name = "Sapphire",
			Accent = Color3.fromRGB(0, 105, 255),
			AcrylicMain = Color3.fromRGB(24, 30, 85),
			AcrylicBorder = Color3.fromRGB(25, 80, 150),
			AcrylicGradient = ColorSequence.new(Color3.fromRGB(13, 33, 94), Color3.fromRGB(21, 44, 127)),
			AcrylicNoise = 0.88,
			TitleBarLine = Color3.fromRGB(50, 120, 200),
			Tab = Color3.fromRGB(60, 140, 220),
			Element = Color3.fromRGB(42, 98, 176),
			ElementBorder = Color3.fromRGB(23, 66, 113),
			InElementBorder = Color3.fromRGB(27, 65, 126),
			ElementTransparency = 0.85,
			ToggleSlider = Color3.fromRGB(50, 140, 210),
			ToggleToggled = Color3.fromRGB(20, 50, 80),
			SliderRail = Color3.fromRGB(50, 140, 210),
			DropdownFrame = Color3.fromRGB(60, 150, 230),
			DropdownHolder = Color3.fromRGB(15, 60, 100),
			DropdownBorder = Color3.fromRGB(30, 90, 140),
			DropdownOption = Color3.fromRGB(50, 140, 210),
			Keybind = Color3.fromRGB(50, 140, 210),
			Input = Color3.fromRGB(50, 140, 210),
			InputFocused = Color3.fromRGB(15, 40, 60),
			InputIndicator = Color3.fromRGB(60, 160, 240),
			InputIndicatorFocus = Color3.fromRGB(0, 105, 255),
			Dialog = Color3.fromRGB(10, 60, 100),
			DialogHolder = Color3.fromRGB(15, 50, 90),
			DialogHolderLine = Color3.fromRGB(15, 45, 80),
			DialogButton = Color3.fromRGB(10, 60, 100),
			DialogButtonBorder = Color3.fromRGB(30, 100, 160),
			DialogBorder = Color3.fromRGB(20, 80, 130),
			DialogInput = Color3.fromRGB(30, 90, 140),
			DialogInputLine = Color3.fromRGB(55, 150, 230),
			Text = Color3.fromRGB(240, 240, 240),
			SubText = Color3.fromRGB(170, 170, 170),
			Hover = Color3.fromRGB(50, 140, 210),
			HoverChange = 0.05
		},
		Cloud = {
			Name = "Cloud",
			Accent = Color3.fromRGB(27, 114, 138),
			AcrylicMain = Color3.fromRGB(13, 62, 77),
			AcrylicBorder = Color3.fromRGB(80, 118, 130),
			AcrylicGradient = ColorSequence.new(Color3.fromRGB(51, 74, 83), Color3.fromRGB(4, 47, 66)),
			AcrylicNoise = 0.94,
			TitleBarLine = Color3.fromRGB(97, 97, 97),
			Tab = Color3.fromRGB(126, 175, 180),
			Element = Color3.fromRGB(66, 130, 160),
			ElementBorder = Color3.fromRGB(40, 100, 122),
			InElementBorder = Color3.fromRGB(75, 109, 110),
			ElementTransparency = 0.87,
			ToggleSlider = Color3.fromRGB(100, 152, 160),
			ToggleToggled = Color3.fromRGB(26, 59, 80),
			SliderRail = Color3.fromRGB(115, 150, 160),
			DropdownFrame = Color3.fromRGB(158, 194, 200),
			DropdownHolder = Color3.fromRGB(39, 99, 116),
			DropdownBorder = Color3.fromRGB(33, 119, 120),
			DropdownOption = Color3.fromRGB(121, 152, 160),
			Keybind = Color3.fromRGB(108, 153, 160),
			Input = Color3.fromRGB(112, 156, 160),
			InputFocused = Color3.fromRGB(14, 35, 40),
			InputIndicator = Color3.fromRGB(137, 181, 190),
			Dialog = Color3.fromRGB(11, 75, 88),
			DialogHolder = Color3.fromRGB(18, 77, 93),
			DialogHolderLine = Color3.fromRGB(33, 76, 86),
			DialogButton = Color3.fromRGB(43, 72, 80),
			DialogButtonBorder = Color3.fromRGB(62, 100, 110),
			DialogBorder = Color3.fromRGB(26, 86, 100),
			DialogInput = Color3.fromRGB(4, 97, 107),
			DialogInputLine = Color3.fromRGB(70, 120, 130),
			Text = Color3.fromRGB(209, 240, 233),
			SubText = Color3.fromRGB(170, 170, 170),
			Hover = Color3.fromRGB(112, 155, 160),
			HoverChange = 0.04,
		},
		Grape = {
			Name = "Grape",
			Accent = Color3.fromRGB(183, 176, 223),
			AcrylicMain = Color3.fromRGB(0, 0, 0),
			AcrylicBorder = Color3.fromRGB(20, 20, 20),
			AcrylicGradient = ColorSequence.new(Color3.fromRGB(6, 0, 16), Color3.fromRGB(6, 0, 16)),
			AcrylicNoise = 1,
			TitleBarLine = Color3.fromRGB(25, 25, 25),
			Tab = Color3.fromRGB(40, 40, 40),
			Element = Color3.fromRGB(15, 15, 15),
			ElementBorder = Color3.fromRGB(6, 0, 16),
			InElementBorder = Color3.fromRGB(40, 40, 40),
			ElementTransparency = 1,
			ToggleSlider = Color3.fromRGB(255, 255, 255),
			ToggleToggled = Color3.fromRGB(19, 16, 36),
			SliderRail = Color3.fromRGB(40, 40, 40),
			DropdownFrame = Color3.fromRGB(20, 20, 20),
			DropdownHolder = Color3.fromRGB(12, 0, 34),
			DropdownBorder = Color3.fromRGB(6, 0, 16),
			DropdownOption = Color3.fromRGB(40, 40, 40),
			Keybind = Color3.fromRGB(40, 40, 40),
			Input = Color3.fromRGB(40, 40, 40),
			InputFocused = Color3.fromRGB(6, 0, 16),
			InputIndicator = Color3.fromRGB(60, 60, 60),
			InputIndicatorFocus = Color3.fromRGB(255, 255, 255),
			Dialog = Color3.fromRGB(7, 0, 18),
			DialogHolder = Color3.fromRGB(7, 0, 18),
			DialogHolderLine = Color3.fromRGB(7, 0, 18),
			DialogButton = Color3.fromRGB(13, 0, 33),
			DialogButtonBorder = Color3.fromRGB(30, 30, 30),
			DialogBorder = Color3.fromRGB(27, 27, 27),
			DialogInput = Color3.fromRGB(7, 0, 18),
			DialogInputLine = Color3.fromRGB(60, 60, 60),
			Text = Color3.fromRGB(255, 255, 255),
			SubText = Color3.fromRGB(123, 144, 170),
			Hover = Color3.fromRGB(40, 40, 40),
			HoverChange = 0.04
		},
		Bloody = {
			Name = "Bloody",
			Accent = Color3.fromRGB(144, 0, 0),
			AcrylicMain = Color3.fromRGB(61, 0, 0),
			AcrylicBorder = Color3.fromRGB(86, 0, 0),
			AcrylicGradient = ColorSequence.new(Color3.fromRGB(90, 0, 0), Color3.fromRGB(100, 0, 0)),
			AcrylicNoise = 0.92,
			TitleBarLine = Color3.fromRGB(126, 0, 0),
			Tab = Color3.fromRGB(134, 0, 0),
			Element = Color3.fromRGB(156, 0, 0),
			ElementBorder = Color3.fromRGB(91, 0, 0),
			InElementBorder = Color3.fromRGB(106, 0, 0),
			ElementTransparency = 0.86,
			ToggleSlider = Color3.fromRGB(130, 5, 5),
			ToggleToggled = Color3.fromRGB(66, 0, 0),
			SliderRail = Color3.fromRGB(150, 30, 30),
			DropdownFrame = Color3.fromRGB(150, 30, 30),
			DropdownHolder = Color3.fromRGB(79, 0, 0),
			DropdownBorder = Color3.fromRGB(116, 0, 0),
			DropdownOption = Color3.fromRGB(150, 30, 30),
			Keybind = Color3.fromRGB(150, 30, 30),
			Input = Color3.fromRGB(150, 30, 30),
			InputFocused = Color3.fromRGB(40, 10, 10),
			InputIndicator = Color3.fromRGB(113, 1, 1),
			Dialog = Color3.fromRGB(85, 0, 1),
			DialogHolder = Color3.fromRGB(77, 0, 8),
			DialogHolderLine = Color3.fromRGB(88, 4, 4),
			DialogButton = Color3.fromRGB(115, 14, 21),
			DialogButtonBorder = Color3.fromRGB(83, 0, 1),
			DialogBorder = Color3.fromRGB(43, 4, 5),
			DialogInput = Color3.fromRGB(108, 20, 21),
			DialogInputLine = Color3.fromRGB(91, 1, 1),
			Text = Color3.fromRGB(240, 240, 240),
			SubText = Color3.fromRGB(131, 131, 131),
			Hover = Color3.fromRGB(181, 0, 0),
			HoverChange = 0.04
		},
		Arctic = {
			Name = "Arctic",
			Accent = Color3.fromRGB(64, 224, 255),
			AcrylicMain = Color3.fromRGB(10, 18, 25),
			AcrylicBorder = Color3.fromRGB(35, 55, 70),
			AcrylicGradient = ColorSequence.new(Color3.fromRGB(15, 25, 35), Color3.fromRGB(18, 30, 40)),
			AcrylicNoise = 0.94,
			TitleBarLine = Color3.fromRGB(45, 70, 90),
			Tab = Color3.fromRGB(70, 110, 140),
			Element = Color3.fromRGB(60, 95, 120),
			ElementBorder = Color3.fromRGB(60, 95, 120),
			InElementBorder = Color3.fromRGB(70, 110, 140),
			ElementTransparency = 0.88,
			ToggleSlider = Color3.fromRGB(90, 140, 180),
			ToggleToggled = Color3.fromRGB(15, 25, 35),
			SliderRail = Color3.fromRGB(90, 140, 180),
			DropdownFrame = Color3.fromRGB(110, 170, 220),
			DropdownHolder = Color3.fromRGB(30, 45, 60),
			DropdownBorder = Color3.fromRGB(60, 95, 120),
			DropdownOption = Color3.fromRGB(90, 140, 180),
			Keybind = Color3.fromRGB(90, 140, 180),
			Input = Color3.fromRGB(90, 140, 180),
			InputFocused = Color3.fromRGB(10, 18, 25),
			InputIndicator = Color3.fromRGB(130, 200, 255),
			InputIndicatorFocus = Color3.fromRGB(64, 224, 255),
			Dialog = Color3.fromRGB(30, 45, 60),
			DialogHolder = Color3.fromRGB(18, 30, 40),
			DialogHolderLine = Color3.fromRGB(15, 25, 35),
			DialogButton = Color3.fromRGB(30, 45, 60),
			DialogButtonBorder = Color3.fromRGB(45, 70, 90),
			DialogBorder = Color3.fromRGB(40, 60, 80),
			DialogInput = Color3.fromRGB(35, 55, 70),
			DialogInputLine = Color3.fromRGB(110, 170, 220),
			Text = Color3.fromRGB(240, 250, 255),
			SubText = Color3.fromRGB(180, 200, 220),
			Hover = Color3.fromRGB(90, 140, 180),
			HoverChange = 0.04
		},

		Glass = {
			Name = "Glass",
			Accent = Color3.fromRGB(115, 200, 255),
			AcrylicMain = Color3.fromRGB(28, 32, 42),
			AcrylicBorder = Color3.fromRGB(130, 145, 175),
			AcrylicGradient = ColorSequence.new(Color3.fromRGB(25, 30, 40), Color3.fromRGB(18, 22, 32)),
			AcrylicNoise = 0.96,
			TitleBarLine = Color3.fromRGB(100, 115, 140),
			Tab = Color3.fromRGB(145, 160, 185),
			Element = Color3.fromRGB(120, 135, 165),
			ElementBorder = Color3.fromRGB(70, 82, 105),
			InElementBorder = Color3.fromRGB(110, 125, 155),
			ElementTransparency = 0.88,
			ToggleSlider = Color3.fromRGB(150, 165, 190),
			ToggleToggled = Color3.fromRGB(30, 35, 45),
			SliderRail = Color3.fromRGB(140, 155, 180),
			DropdownFrame = Color3.fromRGB(150, 165, 190),
			DropdownHolder = Color3.fromRGB(30, 35, 46),
			DropdownBorder = Color3.fromRGB(80, 95, 120),
			DropdownOption = Color3.fromRGB(130, 145, 170),
			Keybind = Color3.fromRGB(130, 145, 170),
			Input = Color3.fromRGB(140, 155, 180),
			InputFocused = Color3.fromRGB(18, 22, 30),
			InputIndicator = Color3.fromRGB(150, 165, 190),
			InputIndicatorFocus = Color3.fromRGB(115, 200, 255),
			Dialog = Color3.fromRGB(32, 37, 48),
			DialogHolder = Color3.fromRGB(26, 30, 40),
			DialogHolderLine = Color3.fromRGB(55, 65, 85),
			DialogButton = Color3.fromRGB(40, 46, 60),
			DialogButtonBorder = Color3.fromRGB(95, 110, 140),
			DialogBorder = Color3.fromRGB(95, 110, 140),
			DialogInput = Color3.fromRGB(42, 48, 62),
			DialogInputLine = Color3.fromRGB(150, 165, 190),
			Text = Color3.fromRGB(245, 248, 255),
			SubText = Color3.fromRGB(180, 190, 210),
			Hover = Color3.fromRGB(140, 155, 180),
			HoverChange = 0.06,
		},
	}

	local LightThemes = {
		Light = true,
		Balloon = true,
		SoftCream = true,
	}

	local function normalizeThemes()
		local darkBase = Themes.Dark
		local lightBase = Themes.Light

		for _, themeName in ipairs(Themes.Names) do
			local theme = Themes[themeName]
			if type(theme) == "table" then
				local fallback = LightThemes[themeName] and lightBase or darkBase
				for key, value in pairs(fallback) do
					if theme[key] == nil then
						theme[key] = value
					end
				end
				if theme.InputIndicatorFocus == nil then
					theme.InputIndicatorFocus = theme.Accent
				end
			end
		end
	end

	normalizeThemes()

	return Themes
end

__modules["Themes/ThemeRegistry"] = function()
	-- Themes/ThemeRegistry.lua
	-- Weak-keyed theme registry with O(1) per-object registration and batch theme updates.

	local Flipper = __require("Core/Flipper")
	local Presets = __require("Themes/Presets")

	local ThemeRegistry = {
		Themes = Presets,
		CurrentTheme = "Dark",
		AccentOverride = nil,
		Registry = setmetatable({}, { __mode = "k" }),
		TransparencyMotors = setmetatable({}, { __mode = "k" }),
	}

	function ThemeRegistry.SetTheme(themeName)
		if type(themeName) == "string" and ThemeRegistry.Themes[themeName] then
			ThemeRegistry.CurrentTheme = themeName
			ThemeRegistry.UpdateAll()
			return true
		end
		return false
	end

	function ThemeRegistry.SetAccentOverride(color)
		if color == nil or typeof(color) == "Color3" then
			ThemeRegistry.AccentOverride = color
			ThemeRegistry.UpdateAll()
			return true
		end
		return false
	end

	function ThemeRegistry.GetAccentOverride()
		return ThemeRegistry.AccentOverride
	end

	function ThemeRegistry.GetTheme()
		return ThemeRegistry.Themes[ThemeRegistry.CurrentTheme] or ThemeRegistry.Themes.Dark
	end

	function ThemeRegistry.GetProperty(property)
		if property == "Accent" and ThemeRegistry.AccentOverride ~= nil then
			return ThemeRegistry.AccentOverride
		end
		local theme = ThemeRegistry.GetTheme()
		if theme[property] ~= nil then
			return theme[property]
		end
		return ThemeRegistry.Themes.Dark[property]
	end

	function ThemeRegistry.ApplyToObject(object, properties)
		if not object or type(properties) ~= "table" then
			return
		end
		for prop, themeKey in pairs(properties) do
			local val = ThemeRegistry.GetProperty(themeKey)
			if val ~= nil then
				pcall(function()
					object[prop] = val
				end)
			end
		end
	end

	function ThemeRegistry.RegisterObject(object, properties)
		if not object or type(properties) ~= "table" then
			return object
		end
		ThemeRegistry.Registry[object] = properties
		ThemeRegistry.ApplyToObject(object, properties)

		if typeof(object) == "Instance" then
			object.Destroying:Connect(function()
				ThemeRegistry.Registry[object] = nil
			end)
		end

		return object
	end

	function ThemeRegistry.OverrideTag(object, properties)
		if not object or type(properties) ~= "table" then
			return
		end
		ThemeRegistry.Registry[object] = properties
		ThemeRegistry.ApplyToObject(object, properties)
	end

	function ThemeRegistry.RegisterTransparencyMotor(motor)
		if motor then
			ThemeRegistry.TransparencyMotors[motor] = true
		end
	end

	function ThemeRegistry.UpdateAll()
		if not ThemeRegistry.Themes[ThemeRegistry.CurrentTheme] then
			ThemeRegistry.CurrentTheme = "Dark"
		end

		for object, properties in pairs(ThemeRegistry.Registry) do
			if typeof(object) == "Instance" and object.Parent ~= nil or typeof(object) == "Instance" then
				ThemeRegistry.ApplyToObject(object, properties)
			else
				ThemeRegistry.Registry[object] = nil
			end
		end

		local transparency = ThemeRegistry.GetProperty("ElementTransparency")
		if transparency ~= nil then
			for motor in pairs(ThemeRegistry.TransparencyMotors) do
				if motor._destroyed then
					ThemeRegistry.TransparencyMotors[motor] = nil
				else
					motor:setGoal(Flipper.Instant.new(transparency))
				end
			end
		end
	end

	return ThemeRegistry
end

__modules["Utilities/Icons"] = function()
	-- Utilities/Icons.lua
	-- Lucide icon asset table and resolver.

	local Icons = {
		["lucide-accessibility"] = "rbxassetid://10709751939",
		["lucide-activity"] = "rbxassetid://10709752035",
		["lucide-air-vent"] = "rbxassetid://10709752131",
		["lucide-airplay"] = "rbxassetid://10709752254",
		["lucide-alarm-check"] = "rbxassetid://10709752405",
		["lucide-alarm-clock"] = "rbxassetid://10709752630",
		["lucide-alarm-clock-off"] = "rbxassetid://10709752508",
		["lucide-alarm-minus"] = "rbxassetid://10709752732",
		["lucide-alarm-plus"] = "rbxassetid://10709752825",
		["lucide-album"] = "rbxassetid://10709752906",
		["lucide-alert-circle"] = "rbxassetid://10709752996",
		["lucide-alert-octagon"] = "rbxassetid://10709753064",
		["lucide-alert-triangle"] = "rbxassetid://10709753149",
		["lucide-align-center"] = "rbxassetid://10709753570",
		["lucide-align-center-horizontal"] = "rbxassetid://10709753272",
		["lucide-align-center-vertical"] = "rbxassetid://10709753421",
		["lucide-align-end-horizontal"] = "rbxassetid://10709753692",
		["lucide-align-end-vertical"] = "rbxassetid://10709753808",
		["lucide-align-horizontal-distribute-center"] = "rbxassetid://10747779791",
		["lucide-align-horizontal-distribute-end"] = "rbxassetid://10747784534",
		["lucide-align-horizontal-distribute-start"] = "rbxassetid://10709754118",
		["lucide-align-horizontal-justify-center"] = "rbxassetid://10709754204",
		["lucide-align-horizontal-justify-end"] = "rbxassetid://10709754317",
		["lucide-align-horizontal-justify-start"] = "rbxassetid://10709754436",
		["lucide-align-horizontal-space-around"] = "rbxassetid://10709754590",
		["lucide-align-horizontal-space-between"] = "rbxassetid://10709754749",
		["lucide-align-justify"] = "rbxassetid://10709759610",
		["lucide-align-left"] = "rbxassetid://10709759764",
		["lucide-align-right"] = "rbxassetid://10709759895",
		["lucide-align-start-horizontal"] = "rbxassetid://10709760051",
		["lucide-align-start-vertical"] = "rbxassetid://10709760244",
		["lucide-align-vertical-distribute-center"] = "rbxassetid://10709760351",
		["lucide-align-vertical-distribute-end"] = "rbxassetid://10709760434",
		["lucide-align-vertical-distribute-start"] = "rbxassetid://10709760612",
		["lucide-align-vertical-justify-center"] = "rbxassetid://10709760814",
		["lucide-align-vertical-justify-end"] = "rbxassetid://10709761003",
		["lucide-align-vertical-justify-start"] = "rbxassetid://10709761176",
		["lucide-align-vertical-space-around"] = "rbxassetid://10709761324",
		["lucide-align-vertical-space-between"] = "rbxassetid://10709761434",
		["lucide-anchor"] = "rbxassetid://10709761530",
		["lucide-angry"] = "rbxassetid://10709761629",
		["lucide-annoyed"] = "rbxassetid://10709761722",
		["lucide-aperture"] = "rbxassetid://10709761813",
		["lucide-apple"] = "rbxassetid://10709761889",
		["lucide-archive"] = "rbxassetid://10709762233",
		["lucide-archive-restore"] = "rbxassetid://10709762058",
		["lucide-armchair"] = "rbxassetid://10709762327",
		["lucide-anvil"] = "rbxassetid://77943964625400",
		["lucide-arrow-big-down"] = "rbxassetid://10747796644",
		["lucide-arrow-big-left"] = "rbxassetid://10709762574",
		["lucide-arrow-big-right"] = "rbxassetid://10709762727",
		["lucide-arrow-big-up"] = "rbxassetid://10709762879",
		["lucide-arrow-down"] = "rbxassetid://10709767827",
		["lucide-arrow-down-circle"] = "rbxassetid://10709763034",
		["lucide-arrow-down-left"] = "rbxassetid://10709767656",
		["lucide-arrow-down-right"] = "rbxassetid://10709767750",
		["lucide-arrow-left"] = "rbxassetid://10709768114",
		["lucide-arrow-left-circle"] = "rbxassetid://10709767936",
		["lucide-arrow-left-right"] = "rbxassetid://10709768019",
		["lucide-arrow-right"] = "rbxassetid://10709768347",
		["lucide-arrow-right-circle"] = "rbxassetid://10709768226",
		["lucide-arrow-up"] = "rbxassetid://10709768939",
		["lucide-arrow-up-circle"] = "rbxassetid://10709768432",
		["lucide-arrow-up-down"] = "rbxassetid://10709768538",
		["lucide-arrow-up-left"] = "rbxassetid://10709768661",
		["lucide-arrow-up-right"] = "rbxassetid://10709768787",
		["lucide-asterisk"] = "rbxassetid://10709769095",
		["lucide-at-sign"] = "rbxassetid://10709769286",
		["lucide-award"] = "rbxassetid://10709769406",
		["lucide-axe"] = "rbxassetid://10709769508",
		["lucide-axis-3d"] = "rbxassetid://10709769598",
		["lucide-baby"] = "rbxassetid://10709769732",
		["lucide-backpack"] = "rbxassetid://10709769841",
		["lucide-baggage-claim"] = "rbxassetid://10709769935",
		["lucide-banana"] = "rbxassetid://10709770005",
		["lucide-banknote"] = "rbxassetid://10709770178",
		["lucide-bar-chart"] = "rbxassetid://10709773755",
		["lucide-bar-chart-2"] = "rbxassetid://10709770317",
		["lucide-bar-chart-3"] = "rbxassetid://10709770431",
		["lucide-bar-chart-4"] = "rbxassetid://10709770560",
		["lucide-bar-chart-horizontal"] = "rbxassetid://10709773669",
		["lucide-barcode"] = "rbxassetid://10747360675",
		["lucide-baseline"] = "rbxassetid://10709773863",
		["lucide-bath"] = "rbxassetid://10709773963",
		["lucide-battery"] = "rbxassetid://10709774640",
		["lucide-battery-charging"] = "rbxassetid://10709774068",
		["lucide-battery-full"] = "rbxassetid://10709774206",
		["lucide-battery-low"] = "rbxassetid://10709774370",
		["lucide-battery-medium"] = "rbxassetid://10709774513",
		["lucide-beaker"] = "rbxassetid://10709774756",
		["lucide-bed"] = "rbxassetid://10709775036",
		["lucide-bed-double"] = "rbxassetid://10709774864",
		["lucide-bed-single"] = "rbxassetid://10709774968",
		["lucide-beer"] = "rbxassetid://10709775167",
		["lucide-bell"] = "rbxassetid://10709775704",
		["lucide-bell-minus"] = "rbxassetid://10709775241",
		["lucide-bell-off"] = "rbxassetid://10709775320",
		["lucide-bell-plus"] = "rbxassetid://10709775448",
		["lucide-bell-ring"] = "rbxassetid://10709775560",
		["lucide-bike"] = "rbxassetid://10709775894",
		["lucide-binary"] = "rbxassetid://10709776050",
		["lucide-bitcoin"] = "rbxassetid://10709776126",
		["lucide-bluetooth"] = "rbxassetid://10709776655",
		["lucide-bluetooth-connected"] = "rbxassetid://10709776240",
		["lucide-bluetooth-off"] = "rbxassetid://10709776344",
		["lucide-bluetooth-searching"] = "rbxassetid://10709776501",
		["lucide-bold"] = "rbxassetid://10747813908",
		["lucide-bomb"] = "rbxassetid://10709781460",
		["lucide-bone"] = "rbxassetid://10709781605",
		["lucide-book"] = "rbxassetid://10709781824",
		["lucide-book-open"] = "rbxassetid://10709781717",
		["lucide-bookmark"] = "rbxassetid://10709782154",
		["lucide-bookmark-minus"] = "rbxassetid://10709781919",
		["lucide-bookmark-plus"] = "rbxassetid://10709782044",
		["lucide-bot"] = "rbxassetid://10709782230",
		["lucide-box"] = "rbxassetid://10709782497",
		["lucide-box-select"] = "rbxassetid://10709782342",
		["lucide-boxes"] = "rbxassetid://10709782582",
		["lucide-briefcase"] = "rbxassetid://10709782662",
		["lucide-brush"] = "rbxassetid://10709782758",
		["lucide-bug"] = "rbxassetid://10709782845",
		["lucide-building"] = "rbxassetid://10709783051",
		["lucide-building-2"] = "rbxassetid://10709782939",
		["lucide-bus"] = "rbxassetid://10709783137",
		["lucide-cake"] = "rbxassetid://10709783217",
		["lucide-calculator"] = "rbxassetid://10709783311",
		["lucide-calendar"] = "rbxassetid://10709789505",
		["lucide-calendar-check"] = "rbxassetid://10709783474",
		["lucide-calendar-check-2"] = "rbxassetid://10709783392",
		["lucide-calendar-clock"] = "rbxassetid://10709783577",
		["lucide-calendar-days"] = "rbxassetid://10709783673",
		["lucide-calendar-heart"] = "rbxassetid://10709783835",
		["lucide-calendar-minus"] = "rbxassetid://10709783959",
		["lucide-calendar-off"] = "rbxassetid://10709788784",
		["lucide-calendar-plus"] = "rbxassetid://10709788937",
		["lucide-calendar-range"] = "rbxassetid://10709789053",
		["lucide-calendar-search"] = "rbxassetid://10709789200",
		["lucide-calendar-x"] = "rbxassetid://10709789407",
		["lucide-calendar-x-2"] = "rbxassetid://10709789329",
		["lucide-camera"] = "rbxassetid://10709789686",
		["lucide-camera-off"] = "rbxassetid://10747822677",
		["lucide-car"] = "rbxassetid://10709789810",
		["lucide-carrot"] = "rbxassetid://10709789960",
		["lucide-cast"] = "rbxassetid://10709790097",
		["lucide-charge"] = "rbxassetid://10709790202",
		["lucide-check"] = "rbxassetid://10709790644",
		["lucide-check-circle"] = "rbxassetid://10709790387",
		["lucide-check-circle-2"] = "rbxassetid://10709790298",
		["lucide-check-square"] = "rbxassetid://10709790537",
		["lucide-chef-hat"] = "rbxassetid://10709790757",
		["lucide-cherry"] = "rbxassetid://10709790875",
		["lucide-chevron-down"] = "rbxassetid://10709790948",
		["lucide-chevron-first"] = "rbxassetid://10709791015",
		["lucide-chevron-last"] = "rbxassetid://10709791130",
		["lucide-chevron-left"] = "rbxassetid://10709791281",
		["lucide-chevron-right"] = "rbxassetid://10709791437",
		["lucide-chevron-up"] = "rbxassetid://10709791523",
		["lucide-chevrons-down"] = "rbxassetid://10709796864",
		["lucide-chevrons-down-up"] = "rbxassetid://10709791632",
		["lucide-chevrons-left"] = "rbxassetid://10709797151",
		["lucide-chevrons-left-right"] = "rbxassetid://10709797006",
		["lucide-chevrons-right"] = "rbxassetid://10709797382",
		["lucide-chevrons-right-left"] = "rbxassetid://10709797274",
		["lucide-chevrons-up"] = "rbxassetid://10709797622",
		["lucide-chevrons-up-down"] = "rbxassetid://10709797508",
		["lucide-chrome"] = "rbxassetid://10709797725",
		["lucide-circle"] = "rbxassetid://10709798174",
		["lucide-circle-dot"] = "rbxassetid://10709797837",
		["lucide-circle-ellipsis"] = "rbxassetid://10709797985",
		["lucide-circle-slashed"] = "rbxassetid://10709798100",
		["lucide-citrus"] = "rbxassetid://10709798276",
		["lucide-clapperboard"] = "rbxassetid://10709798350",
		["lucide-clipboard"] = "rbxassetid://10709799288",
		["lucide-clipboard-check"] = "rbxassetid://10709798443",
		["lucide-clipboard-copy"] = "rbxassetid://10709798574",
		["lucide-clipboard-edit"] = "rbxassetid://10709798682",
		["lucide-clipboard-list"] = "rbxassetid://10709798792",
		["lucide-clipboard-signature"] = "rbxassetid://10709798890",
		["lucide-clipboard-type"] = "rbxassetid://10709798999",
		["lucide-clipboard-x"] = "rbxassetid://10709799124",
		["lucide-clock"] = "rbxassetid://10709805144",
		["lucide-clock-1"] = "rbxassetid://10709799535",
		["lucide-clock-10"] = "rbxassetid://10709799718",
		["lucide-clock-11"] = "rbxassetid://10709799818",
		["lucide-clock-12"] = "rbxassetid://10709799962",
		["lucide-clock-2"] = "rbxassetid://10709803876",
		["lucide-clock-3"] = "rbxassetid://10709803989",
		["lucide-clock-4"] = "rbxassetid://10709804164",
		["lucide-clock-5"] = "rbxassetid://10709804291",
		["lucide-clock-6"] = "rbxassetid://10709804435",
		["lucide-clock-7"] = "rbxassetid://10709804599",
		["lucide-clock-8"] = "rbxassetid://10709804784",
		["lucide-clock-9"] = "rbxassetid://10709804996",
		["lucide-cloud"] = "rbxassetid://10709806740",
		["lucide-cloud-cog"] = "rbxassetid://10709805262",
		["lucide-cloud-drizzle"] = "rbxassetid://10709805371",
		["lucide-cloud-fog"] = "rbxassetid://10709805477",
		["lucide-cloud-hail"] = "rbxassetid://10709805596",
		["lucide-cloud-lightning"] = "rbxassetid://10709805727",
		["lucide-cloud-moon"] = "rbxassetid://10709805942",
		["lucide-cloud-moon-rain"] = "rbxassetid://10709805838",
		["lucide-cloud-off"] = "rbxassetid://10709806060",
		["lucide-cloud-rain"] = "rbxassetid://10709806277",
		["lucide-cloud-rain-wind"] = "rbxassetid://10709806166",
		["lucide-cloud-snow"] = "rbxassetid://10709806374",
		["lucide-cloud-sun"] = "rbxassetid://10709806631",
		["lucide-cloud-sun-rain"] = "rbxassetid://10709806475",
		["lucide-cloudy"] = "rbxassetid://10709806859",
		["lucide-clover"] = "rbxassetid://10709806995",
		["lucide-code"] = "rbxassetid://10709810463",
		["lucide-code-2"] = "rbxassetid://10709807111",
		["lucide-codepen"] = "rbxassetid://10709810534",
		["lucide-codesandbox"] = "rbxassetid://10709810676",
		["lucide-coffee"] = "rbxassetid://10709810814",
		["lucide-cog"] = "rbxassetid://10709810948",
		["lucide-coins"] = "rbxassetid://10709811110",
		["lucide-columns"] = "rbxassetid://10709811261",
		["lucide-command"] = "rbxassetid://10709811365",
		["lucide-compass"] = "rbxassetid://10709811445",
		["lucide-component"] = "rbxassetid://10709811595",
		["lucide-concierge-bell"] = "rbxassetid://10709811706",
		["lucide-connection"] = "rbxassetid://10747361219",
		["lucide-contact"] = "rbxassetid://10709811834",
		["lucide-contrast"] = "rbxassetid://10709811939",
		["lucide-cookie"] = "rbxassetid://10709812067",
		["lucide-copy"] = "rbxassetid://10709812159",
		["lucide-copyleft"] = "rbxassetid://10709812251",
		["lucide-copyright"] = "rbxassetid://10709812311",
		["lucide-corner-down-left"] = "rbxassetid://10709812396",
		["lucide-corner-down-right"] = "rbxassetid://10709812485",
		["lucide-corner-left-down"] = "rbxassetid://10709812632",
		["lucide-corner-left-up"] = "rbxassetid://10709812784",
		["lucide-corner-right-down"] = "rbxassetid://10709812939",
		["lucide-corner-right-up"] = "rbxassetid://10709813094",
		["lucide-corner-up-left"] = "rbxassetid://10709813185",
		["lucide-corner-up-right"] = "rbxassetid://10709813281",
		["lucide-cpu"] = "rbxassetid://10709813383",
		["lucide-croissant"] = "rbxassetid://10709818125",
		["lucide-crop"] = "rbxassetid://10709818245",
		["lucide-cross"] = "rbxassetid://10709818399",
		["lucide-crosshair"] = "rbxassetid://10709818534",
		["lucide-crown"] = "rbxassetid://10709818626",
		["lucide-cup-soda"] = "rbxassetid://10709818763",
		["lucide-curly-braces"] = "rbxassetid://10709818847",
		["lucide-currency"] = "rbxassetid://10709818931",
		["lucide-container"] = "rbxassetid://17466205552",
		["lucide-database"] = "rbxassetid://10709818996",
		["lucide-delete"] = "rbxassetid://10709819059",
		["lucide-diamond"] = "rbxassetid://10709819149",
		["lucide-dice-1"] = "rbxassetid://10709819266",
		["lucide-dice-2"] = "rbxassetid://10709819361",
		["lucide-dice-3"] = "rbxassetid://10709819508",
		["lucide-dice-4"] = "rbxassetid://10709819670",
		["lucide-dice-5"] = "rbxassetid://10709819801",
		["lucide-dice-6"] = "rbxassetid://10709819896",
		["lucide-dices"] = "rbxassetid://10723343321",
		["lucide-diff"] = "rbxassetid://10723343416",
		["lucide-disc"] = "rbxassetid://10723343537",
		["lucide-divide"] = "rbxassetid://10723343805",
		["lucide-divide-circle"] = "rbxassetid://10723343636",
		["lucide-divide-square"] = "rbxassetid://10723343737",
		["lucide-dollar-sign"] = "rbxassetid://10723343958",
		["lucide-download"] = "rbxassetid://10723344270",
		["lucide-download-cloud"] = "rbxassetid://10723344088",
		["lucide-door-open"] = "rbxassetid://124179241653522",
		["lucide-droplet"] = "rbxassetid://10723344432",
		["lucide-droplets"] = "rbxassetid://10734883356",
		["lucide-drumstick"] = "rbxassetid://10723344737",
		["lucide-edit"] = "rbxassetid://10734883598",
		["lucide-edit-2"] = "rbxassetid://10723344885",
		["lucide-edit-3"] = "rbxassetid://10723345088",
		["lucide-egg"] = "rbxassetid://10723345518",
		["lucide-egg-fried"] = "rbxassetid://10723345347",
		["lucide-electricity"] = "rbxassetid://10723345749",
		["lucide-electricity-off"] = "rbxassetid://10723345643",
		["lucide-equal"] = "rbxassetid://10723345990",
		["lucide-equal-not"] = "rbxassetid://10723345866",
		["lucide-eraser"] = "rbxassetid://10723346158",
		["lucide-euro"] = "rbxassetid://10723346372",
		["lucide-expand"] = "rbxassetid://10723346553",
		["lucide-external-link"] = "rbxassetid://10723346684",
		["lucide-eye"] = "rbxassetid://10723346959",
		["lucide-eye-off"] = "rbxassetid://10723346871",
		["lucide-factory"] = "rbxassetid://10723347051",
		["lucide-fan"] = "rbxassetid://10723354359",
		["lucide-fast-forward"] = "rbxassetid://10723354521",
		["lucide-feather"] = "rbxassetid://10723354671",
		["lucide-figma"] = "rbxassetid://10723354801",
		["lucide-file"] = "rbxassetid://10723374641",
		["lucide-file-archive"] = "rbxassetid://10723354921",
		["lucide-file-audio"] = "rbxassetid://10723355148",
		["lucide-file-audio-2"] = "rbxassetid://10723355026",
		["lucide-file-axis-3d"] = "rbxassetid://10723355272",
		["lucide-file-badge"] = "rbxassetid://10723355622",
		["lucide-file-badge-2"] = "rbxassetid://10723355451",
		["lucide-file-bar-chart"] = "rbxassetid://10723355887",
		["lucide-file-bar-chart-2"] = "rbxassetid://10723355746",
		["lucide-file-box"] = "rbxassetid://10723355989",
		["lucide-file-check"] = "rbxassetid://10723356210",
		["lucide-file-check-2"] = "rbxassetid://10723356100",
		["lucide-file-clock"] = "rbxassetid://10723356329",
		["lucide-file-code"] = "rbxassetid://10723356507",
		["lucide-file-cog"] = "rbxassetid://10723356830",
		["lucide-file-cog-2"] = "rbxassetid://10723356676",
		["lucide-file-diff"] = "rbxassetid://10723357039",
		["lucide-file-digit"] = "rbxassetid://10723357151",
		["lucide-file-down"] = "rbxassetid://10723357322",
		["lucide-file-edit"] = "rbxassetid://10723357495",
		["lucide-file-heart"] = "rbxassetid://10723357637",
		["lucide-file-image"] = "rbxassetid://10723357790",
		["lucide-file-input"] = "rbxassetid://10723357933",
		["lucide-file-json"] = "rbxassetid://10723364435",
		["lucide-file-json-2"] = "rbxassetid://10723364361",
		["lucide-file-key"] = "rbxassetid://10723364605",
		["lucide-file-key-2"] = "rbxassetid://10723364515",
		["lucide-file-line-chart"] = "rbxassetid://10723364725",
		["lucide-file-lock"] = "rbxassetid://10723364957",
		["lucide-file-lock-2"] = "rbxassetid://10723364861",
		["lucide-file-minus"] = "rbxassetid://10723365254",
		["lucide-file-minus-2"] = "rbxassetid://10723365086",
		["lucide-file-output"] = "rbxassetid://10723365457",
		["lucide-file-pie-chart"] = "rbxassetid://10723365598",
		["lucide-file-plus"] = "rbxassetid://10723365877",
		["lucide-file-plus-2"] = "rbxassetid://10723365766",
		["lucide-file-question"] = "rbxassetid://10723365987",
		["lucide-file-scan"] = "rbxassetid://10723366167",
		["lucide-file-search"] = "rbxassetid://10723366550",
		["lucide-file-search-2"] = "rbxassetid://10723366340",
		["lucide-file-signature"] = "rbxassetid://10723366741",
		["lucide-file-spreadsheet"] = "rbxassetid://10723366962",
		["lucide-file-symlink"] = "rbxassetid://10723367098",
		["lucide-file-terminal"] = "rbxassetid://10723367244",
		["lucide-file-text"] = "rbxassetid://10723367380",
		["lucide-file-type"] = "rbxassetid://10723367606",
		["lucide-file-type-2"] = "rbxassetid://10723367509",
		["lucide-file-up"] = "rbxassetid://10723367734",
		["lucide-file-video"] = "rbxassetid://10723373884",
		["lucide-file-video-2"] = "rbxassetid://10723367834",
		["lucide-file-volume"] = "rbxassetid://10723374172",
		["lucide-file-volume-2"] = "rbxassetid://10723374030",
		["lucide-file-warning"] = "rbxassetid://10723374276",
		["lucide-file-x"] = "rbxassetid://10723374544",
		["lucide-file-x-2"] = "rbxassetid://10723374378",
		["lucide-files"] = "rbxassetid://10723374759",
		["lucide-film"] = "rbxassetid://10723374981",
		["lucide-filter"] = "rbxassetid://10723375128",
		["lucide-fingerprint"] = "rbxassetid://10723375250",
		["lucide-flag"] = "rbxassetid://10723375890",
		["lucide-flag-off"] = "rbxassetid://10723375443",
		["lucide-flag-triangle-left"] = "rbxassetid://10723375608",
		["lucide-flag-triangle-right"] = "rbxassetid://10723375727",
		["lucide-flame"] = "rbxassetid://10723376114",
		["lucide-flashlight"] = "rbxassetid://10723376471",
		["lucide-flashlight-off"] = "rbxassetid://10723376365",
		["lucide-flask-conical"] = "rbxassetid://10734883986",
		["lucide-flask-round"] = "rbxassetid://10723376614",
		["lucide-flip-horizontal"] = "rbxassetid://10723376884",
		["lucide-flip-horizontal-2"] = "rbxassetid://10723376745",
		["lucide-flip-vertical"] = "rbxassetid://10723377138",
		["lucide-flip-vertical-2"] = "rbxassetid://10723377026",
		["lucide-flower"] = "rbxassetid://10747830374",
		["lucide-flower-2"] = "rbxassetid://10723377305",
		["lucide-focus"] = "rbxassetid://10723377537",
		["lucide-folder"] = "rbxassetid://10723387563",
		["lucide-folder-archive"] = "rbxassetid://10723384478",
		["lucide-folder-check"] = "rbxassetid://10723384605",
		["lucide-folder-clock"] = "rbxassetid://10723384731",
		["lucide-folder-closed"] = "rbxassetid://10723384893",
		["lucide-folder-cog"] = "rbxassetid://10723385213",
		["lucide-folder-cog-2"] = "rbxassetid://10723385036",
		["lucide-folder-down"] = "rbxassetid://10723385338",
		["lucide-folder-edit"] = "rbxassetid://10723385445",
		["lucide-folder-heart"] = "rbxassetid://10723385545",
		["lucide-folder-input"] = "rbxassetid://10723385721",
		["lucide-folder-key"] = "rbxassetid://10723385848",
		["lucide-folder-lock"] = "rbxassetid://10723386005",
		["lucide-folder-minus"] = "rbxassetid://10723386127",
		["lucide-folder-open"] = "rbxassetid://10723386277",
		["lucide-folder-output"] = "rbxassetid://10723386386",
		["lucide-folder-plus"] = "rbxassetid://10723386531",
		["lucide-folder-search"] = "rbxassetid://10723386787",
		["lucide-folder-search-2"] = "rbxassetid://10723386674",
		["lucide-folder-symlink"] = "rbxassetid://10723386930",
		["lucide-folder-tree"] = "rbxassetid://10723387085",
		["lucide-folder-up"] = "rbxassetid://10723387265",
		["lucide-folder-x"] = "rbxassetid://10723387448",
		["lucide-folders"] = "rbxassetid://10723387721",
		["lucide-form-input"] = "rbxassetid://10723387841",
		["lucide-forward"] = "rbxassetid://10723388016",
		["lucide-frame"] = "rbxassetid://10723394389",
		["lucide-framer"] = "rbxassetid://10723394565",
		["lucide-frown"] = "rbxassetid://10723394681",
		["lucide-fuel"] = "rbxassetid://10723394846",
		["lucide-function-square"] = "rbxassetid://10723395041",
		["lucide-gamepad"] = "rbxassetid://10723395457",
		["lucide-gamepad-2"] = "rbxassetid://10723395215",
		["lucide-gauge"] = "rbxassetid://10723395708",
		["lucide-gavel"] = "rbxassetid://10723395896",
		["lucide-gem"] = "rbxassetid://10723396000",
		["lucide-ghost"] = "rbxassetid://10723396107",
		["lucide-gift"] = "rbxassetid://10723396402",
		["lucide-gift-card"] = "rbxassetid://10723396225",
		["lucide-git-branch"] = "rbxassetid://10723396676",
		["lucide-git-branch-plus"] = "rbxassetid://10723396542",
		["lucide-git-commit"] = "rbxassetid://10723396812",
		["lucide-git-compare"] = "rbxassetid://10723396954",
		["lucide-git-fork"] = "rbxassetid://10723397049",
		["lucide-git-merge"] = "rbxassetid://10723397165",
		["lucide-git-pull-request"] = "rbxassetid://10723397431",
		["lucide-git-pull-request-closed"] = "rbxassetid://10723397268",
		["lucide-git-pull-request-draft"] = "rbxassetid://10734884302",
		["lucide-glass"] = "rbxassetid://10723397788",
		["lucide-glass-2"] = "rbxassetid://10723397529",
		["lucide-glass-water"] = "rbxassetid://10723397678",
		["lucide-glasses"] = "rbxassetid://10723397895",
		["lucide-globe"] = "rbxassetid://10723404337",
		["lucide-globe-2"] = "rbxassetid://10723398002",
		["lucide-grab"] = "rbxassetid://10723404472",
		["lucide-graduation-cap"] = "rbxassetid://10723404691",
		["lucide-grape"] = "rbxassetid://10723404822",
		["lucide-grid"] = "rbxassetid://10723404936",
		["lucide-grip-horizontal"] = "rbxassetid://10723405089",
		["lucide-grip-vertical"] = "rbxassetid://10723405236",
		["lucide-hammer"] = "rbxassetid://10723405360",
		["lucide-hand"] = "rbxassetid://10723405649",
		["lucide-hand-metal"] = "rbxassetid://10723405508",
		["lucide-hard-drive"] = "rbxassetid://10723405749",
		["lucide-hard-hat"] = "rbxassetid://10723405859",
		["lucide-hash"] = "rbxassetid://10723405975",
		["lucide-haze"] = "rbxassetid://10723406078",
		["lucide-headphones"] = "rbxassetid://10723406165",
		["lucide-heart"] = "rbxassetid://10723406885",
		["lucide-heart-crack"] = "rbxassetid://10723406299",
		["lucide-heart-handshake"] = "rbxassetid://10723406480",
		["lucide-heart-off"] = "rbxassetid://10723406662",
		["lucide-heart-pulse"] = "rbxassetid://10723406795",
		["lucide-help-circle"] = "rbxassetid://10723406988",
		["lucide-hexagon"] = "rbxassetid://10723407092",
		["lucide-highlighter"] = "rbxassetid://10723407192",
		["lucide-history"] = "rbxassetid://10723407335",
		["lucide-home"] = "rbxassetid://10723407389",
		["lucide-hourglass"] = "rbxassetid://10723407498",
		["lucide-ice-cream"] = "rbxassetid://10723414308",
		["lucide-image"] = "rbxassetid://10723415040",
		["lucide-image-minus"] = "rbxassetid://10723414487",
		["lucide-image-off"] = "rbxassetid://10723414677",
		["lucide-image-plus"] = "rbxassetid://10723414827",
		["lucide-import"] = "rbxassetid://10723415205",
		["lucide-inbox"] = "rbxassetid://10723415335",
		["lucide-indent"] = "rbxassetid://10723415494",
		["lucide-indian-rupee"] = "rbxassetid://10723415642",
		["lucide-infinity"] = "rbxassetid://10723415766",
		["lucide-info"] = "rbxassetid://10723415903",
		["lucide-inspect"] = "rbxassetid://10723416057",
		["lucide-italic"] = "rbxassetid://10723416195",
		["lucide-japanese-yen"] = "rbxassetid://10723416363",
		["lucide-joystick"] = "rbxassetid://10723416527",
		["lucide-key"] = "rbxassetid://10723416652",
		["lucide-keyboard"] = "rbxassetid://10723416765",
		["lucide-lamp"] = "rbxassetid://10723417513",
		["lucide-lamp-ceiling"] = "rbxassetid://10723416922",
		["lucide-lamp-desk"] = "rbxassetid://10723417016",
		["lucide-lamp-floor"] = "rbxassetid://10723417131",
		["lucide-lamp-wall-down"] = "rbxassetid://10723417240",
		["lucide-lamp-wall-up"] = "rbxassetid://10723417356",
		["lucide-landmark"] = "rbxassetid://10723417608",
		["lucide-languages"] = "rbxassetid://10723417703",
		["lucide-laptop"] = "rbxassetid://10723423881",
		["lucide-laptop-2"] = "rbxassetid://10723417797",
		["lucide-lasso"] = "rbxassetid://10723424235",
		["lucide-lasso-select"] = "rbxassetid://10723424058",
		["lucide-laugh"] = "rbxassetid://10723424372",
		["lucide-layers"] = "rbxassetid://10723424505",
		["lucide-layout"] = "rbxassetid://10723425376",
		["lucide-layout-dashboard"] = "rbxassetid://10723424646",
		["lucide-layout-grid"] = "rbxassetid://10723424838",
		["lucide-layout-list"] = "rbxassetid://10723424963",
		["lucide-layout-template"] = "rbxassetid://10723425187",
		["lucide-leaf"] = "rbxassetid://10723425539",
		["lucide-library"] = "rbxassetid://10723425615",
		["lucide-life-buoy"] = "rbxassetid://10723425685",
		["lucide-lightbulb"] = "rbxassetid://10723425852",
		["lucide-lightbulb-off"] = "rbxassetid://10723425762",
		["lucide-line-chart"] = "rbxassetid://10723426393",
		["lucide-link"] = "rbxassetid://10723426722",
		["lucide-link-2"] = "rbxassetid://10723426595",
		["lucide-link-2-off"] = "rbxassetid://10723426513",
		["lucide-list"] = "rbxassetid://10723433811",
		["lucide-list-checks"] = "rbxassetid://10734884548",
		["lucide-list-end"] = "rbxassetid://10723426886",
		["lucide-list-minus"] = "rbxassetid://10723426986",
		["lucide-list-music"] = "rbxassetid://10723427081",
		["lucide-list-ordered"] = "rbxassetid://10723427199",
		["lucide-list-plus"] = "rbxassetid://10723427334",
		["lucide-list-start"] = "rbxassetid://10723427494",
		["lucide-list-video"] = "rbxassetid://10723427619",
		["lucide-list-todo"] = "rbxassetid://17376008003",
		["lucide-list-x"] = "rbxassetid://10723433655",
		["lucide-loader"] = "rbxassetid://10723434070",
		["lucide-loader-2"] = "rbxassetid://10723433935",
		["lucide-locate"] = "rbxassetid://10723434557",
		["lucide-locate-fixed"] = "rbxassetid://10723434236",
		["lucide-locate-off"] = "rbxassetid://10723434379",
		["lucide-lock"] = "rbxassetid://10723434711",
		["lucide-log-in"] = "rbxassetid://10723434830",
		["lucide-log-out"] = "rbxassetid://10723434906",
		["lucide-luggage"] = "rbxassetid://10723434993",
		["lucide-magnet"] = "rbxassetid://10723435069",
		["lucide-mail"] = "rbxassetid://10734885430",
		["lucide-mail-check"] = "rbxassetid://10723435182",
		["lucide-mail-minus"] = "rbxassetid://10723435261",
		["lucide-mail-open"] = "rbxassetid://10723435342",
		["lucide-mail-plus"] = "rbxassetid://10723435443",
		["lucide-mail-question"] = "rbxassetid://10723435515",
		["lucide-mail-search"] = "rbxassetid://10734884739",
		["lucide-mail-warning"] = "rbxassetid://10734885015",
		["lucide-mail-x"] = "rbxassetid://10734885247",
		["lucide-mails"] = "rbxassetid://10734885614",
		["lucide-map"] = "rbxassetid://10734886202",
		["lucide-map-pin"] = "rbxassetid://10734886004",
		["lucide-map-pin-off"] = "rbxassetid://10734885803",
		["lucide-maximize"] = "rbxassetid://10734886735",
		["lucide-maximize-2"] = "rbxassetid://10734886496",
		["lucide-medal"] = "rbxassetid://10734887072",
		["lucide-megaphone"] = "rbxassetid://10734887454",
		["lucide-megaphone-off"] = "rbxassetid://10734887311",
		["lucide-meh"] = "rbxassetid://10734887603",
		["lucide-menu"] = "rbxassetid://10734887784",
		["lucide-message-circle"] = "rbxassetid://10734888000",
		["lucide-message-square"] = "rbxassetid://10734888228",
		["lucide-mic"] = "rbxassetid://10734888864",
		["lucide-mic-2"] = "rbxassetid://10734888430",
		["lucide-mic-off"] = "rbxassetid://10734888646",
		["lucide-microscope"] = "rbxassetid://10734889106",
		["lucide-microwave"] = "rbxassetid://10734895076",
		["lucide-milestone"] = "rbxassetid://10734895310",
		["lucide-minimize"] = "rbxassetid://10734895698",
		["lucide-minimize-2"] = "rbxassetid://10734895530",
		["lucide-minus"] = "rbxassetid://10734896206",
		["lucide-minus-circle"] = "rbxassetid://10734895856",
		["lucide-minus-square"] = "rbxassetid://10734896029",
		["lucide-monitor"] = "rbxassetid://10734896881",
		["lucide-monitor-off"] = "rbxassetid://10734896360",
		["lucide-monitor-speaker"] = "rbxassetid://10734896512",
		["lucide-moon"] = "rbxassetid://10734897102",
		["lucide-more-horizontal"] = "rbxassetid://10734897250",
		["lucide-more-vertical"] = "rbxassetid://10734897387",
		["lucide-mountain"] = "rbxassetid://10734897956",
		["lucide-mountain-snow"] = "rbxassetid://10734897665",
		["lucide-mouse"] = "rbxassetid://10734898592",
		["lucide-mouse-pointer"] = "rbxassetid://10734898476",
		["lucide-mouse-pointer-2"] = "rbxassetid://10734898194",
		["lucide-mouse-pointer-click"] = "rbxassetid://10734898355",
		["lucide-move"] = "rbxassetid://10734900011",
		["lucide-move-3d"] = "rbxassetid://10734898756",
		["lucide-move-diagonal"] = "rbxassetid://10734899164",
		["lucide-move-diagonal-2"] = "rbxassetid://10734898934",
		["lucide-move-horizontal"] = "rbxassetid://10734899414",
		["lucide-move-vertical"] = "rbxassetid://10734899821",
		["lucide-music"] = "rbxassetid://10734905958",
		["lucide-music-2"] = "rbxassetid://10734900215",
		["lucide-music-3"] = "rbxassetid://10734905665",
		["lucide-music-4"] = "rbxassetid://10734905823",
		["lucide-navigation"] = "rbxassetid://10734906744",
		["lucide-navigation-2"] = "rbxassetid://10734906332",
		["lucide-navigation-2-off"] = "rbxassetid://10734906144",
		["lucide-navigation-off"] = "rbxassetid://10734906580",
		["lucide-network"] = "rbxassetid://10734906975",
		["lucide-newspaper"] = "rbxassetid://10734907168",
		["lucide-octagon"] = "rbxassetid://10734907361",
		["lucide-option"] = "rbxassetid://10734907649",
		["lucide-outdent"] = "rbxassetid://10734907933",
		["lucide-package"] = "rbxassetid://10734909540",
		["lucide-package-2"] = "rbxassetid://10734908151",
		["lucide-package-check"] = "rbxassetid://10734908384",
		["lucide-package-minus"] = "rbxassetid://10734908626",
		["lucide-package-open"] = "rbxassetid://10734908793",
		["lucide-package-plus"] = "rbxassetid://10734909016",
		["lucide-package-search"] = "rbxassetid://10734909196",
		["lucide-package-x"] = "rbxassetid://10734909375",
		["lucide-paint-bucket"] = "rbxassetid://10734909847",
		["lucide-paintbrush"] = "rbxassetid://10734910187",
		["lucide-paintbrush-2"] = "rbxassetid://10734910030",
		["lucide-palette"] = "rbxassetid://10734910430",
		["lucide-palmtree"] = "rbxassetid://10734910680",
		["lucide-paperclip"] = "rbxassetid://10734910927",
		["lucide-party-popper"] = "rbxassetid://10734918735",
		["lucide-pause"] = "rbxassetid://10734919336",
		["lucide-pause-circle"] = "rbxassetid://10735024209",
		["lucide-pause-octagon"] = "rbxassetid://10734919143",
		["lucide-pen-tool"] = "rbxassetid://10734919503",
		["lucide-pencil"] = "rbxassetid://10734919691",
		["lucide-percent"] = "rbxassetid://10734919919",
		["lucide-person-standing"] = "rbxassetid://10734920149",
		["lucide-phone"] = "rbxassetid://10734921524",
		["lucide-phone-call"] = "rbxassetid://10734920305",
		["lucide-phone-forwarded"] = "rbxassetid://10734920508",
		["lucide-phone-incoming"] = "rbxassetid://10734920694",
		["lucide-phone-missed"] = "rbxassetid://10734920845",
		["lucide-phone-off"] = "rbxassetid://10734921077",
		["lucide-phone-outgoing"] = "rbxassetid://10734921288",
		["lucide-pie-chart"] = "rbxassetid://10734921727",
		["lucide-piggy-bank"] = "rbxassetid://10734921935",
		["lucide-pin"] = "rbxassetid://10734922324",
		["lucide-pin-off"] = "rbxassetid://10734922180",
		["lucide-pipette"] = "rbxassetid://10734922497",
		["lucide-pizza"] = "rbxassetid://10734922774",
		["lucide-plane"] = "rbxassetid://10734922971",
		["lucide-plane-landing"] = "rbxassetid://17376029914",
		["lucide-play"] = "rbxassetid://10734923549",
		["lucide-play-circle"] = "rbxassetid://10734923214",
		["lucide-plus"] = "rbxassetid://10734924532",
		["lucide-plus-circle"] = "rbxassetid://10734923868",
		["lucide-plus-square"] = "rbxassetid://10734924219",
		["lucide-podcast"] = "rbxassetid://10734929553",
		["lucide-pointer"] = "rbxassetid://10734929723",
		["lucide-pound-sterling"] = "rbxassetid://10734929981",
		["lucide-power"] = "rbxassetid://10734930466",
		["lucide-power-off"] = "rbxassetid://10734930257",
		["lucide-printer"] = "rbxassetid://10734930632",
		["lucide-puzzle"] = "rbxassetid://10734930886",
		["lucide-quote"] = "rbxassetid://10734931234",
		["lucide-radio"] = "rbxassetid://10734931596",
		["lucide-radio-receiver"] = "rbxassetid://10734931402",
		["lucide-rectangle-horizontal"] = "rbxassetid://10734931777",
		["lucide-rectangle-vertical"] = "rbxassetid://10734932081",
		["lucide-recycle"] = "rbxassetid://10734932295",
		["lucide-redo"] = "rbxassetid://10734932822",
		["lucide-redo-2"] = "rbxassetid://10734932586",
		["lucide-refresh-ccw"] = "rbxassetid://10734933056",
		["lucide-refresh-cw"] = "rbxassetid://10734933222",
		["lucide-refrigerator"] = "rbxassetid://10734933465",
		["lucide-regex"] = "rbxassetid://10734933655",
		["lucide-repeat"] = "rbxassetid://10734933966",
		["lucide-repeat-1"] = "rbxassetid://10734933826",
		["lucide-reply"] = "rbxassetid://10734934252",
		["lucide-reply-all"] = "rbxassetid://10734934132",
		["lucide-rewind"] = "rbxassetid://10734934347",
		["lucide-rocket"] = "rbxassetid://10734934585",
		["lucide-rocking-chair"] = "rbxassetid://10734939942",
		["lucide-rotate-3d"] = "rbxassetid://10734940107",
		["lucide-rotate-ccw"] = "rbxassetid://10734940376",
		["lucide-rotate-cw"] = "rbxassetid://10734940654",
		["lucide-rss"] = "rbxassetid://10734940825",
		["lucide-ruler"] = "rbxassetid://10734941018",
		["lucide-russian-ruble"] = "rbxassetid://10734941199",
		["lucide-sailboat"] = "rbxassetid://10734941354",
		["lucide-save"] = "rbxassetid://10734941499",
		["lucide-scale"] = "rbxassetid://10734941912",
		["lucide-scale-3d"] = "rbxassetid://10734941739",
		["lucide-scaling"] = "rbxassetid://10734942072",
		["lucide-scan"] = "rbxassetid://10734942565",
		["lucide-scan-face"] = "rbxassetid://10734942198",
		["lucide-scan-line"] = "rbxassetid://10734942351",
		["lucide-scissors"] = "rbxassetid://10734942778",
		["lucide-screen-share"] = "rbxassetid://10734943193",
		["lucide-screen-share-off"] = "rbxassetid://10734942967",
		["lucide-scroll"] = "rbxassetid://10734943448",
		["lucide-search"] = "rbxassetid://10734943674",
		["lucide-send"] = "rbxassetid://10734943902",
		["lucide-separator-horizontal"] = "rbxassetid://10734944115",
		["lucide-separator-vertical"] = "rbxassetid://10734944326",
		["lucide-server"] = "rbxassetid://10734949856",
		["lucide-server-cog"] = "rbxassetid://10734944444",
		["lucide-server-crash"] = "rbxassetid://10734944554",
		["lucide-server-off"] = "rbxassetid://10734944668",
		["lucide-settings"] = "rbxassetid://10734950309",
		["lucide-settings-2"] = "rbxassetid://10734950020",
		["lucide-share"] = "rbxassetid://10734950813",
		["lucide-share-2"] = "rbxassetid://10734950553",
		["lucide-sheet"] = "rbxassetid://10734951038",
		["lucide-shield"] = "rbxassetid://10734951847",
		["lucide-shield-alert"] = "rbxassetid://10734951173",
		["lucide-shield-check"] = "rbxassetid://10734951367",
		["lucide-shield-close"] = "rbxassetid://10734951535",
		["lucide-shield-off"] = "rbxassetid://10734951684",
		["lucide-shirt"] = "rbxassetid://10734952036",
		["lucide-shopping-bag"] = "rbxassetid://10734952273",
		["lucide-shopping-cart"] = "rbxassetid://10734952479",
		["lucide-shovel"] = "rbxassetid://10734952773",
		["lucide-shower-head"] = "rbxassetid://10734952942",
		["lucide-shrink"] = "rbxassetid://10734953073",
		["lucide-shrub"] = "rbxassetid://10734953241",
		["lucide-shuffle"] = "rbxassetid://10734953451",
		["lucide-sidebar"] = "rbxassetid://10734954301",
		["lucide-sidebar-close"] = "rbxassetid://10734953715",
		["lucide-sidebar-open"] = "rbxassetid://10734954000",
		["lucide-sigma"] = "rbxassetid://10734954538",
		["lucide-signal"] = "rbxassetid://10734961133",
		["lucide-signal-high"] = "rbxassetid://10734954807",
		["lucide-signal-low"] = "rbxassetid://10734955080",
		["lucide-signal-medium"] = "rbxassetid://10734955336",
		["lucide-signal-zero"] = "rbxassetid://10734960878",
		["lucide-siren"] = "rbxassetid://10734961284",
		["lucide-skip-back"] = "rbxassetid://10734961526",
		["lucide-skip-forward"] = "rbxassetid://10734961809",
		["lucide-skull"] = "rbxassetid://10734962068",
		["lucide-slack"] = "rbxassetid://10734962339",
		["lucide-slash"] = "rbxassetid://10734962600",
		["lucide-slice"] = "rbxassetid://10734963024",
		["lucide-sliders"] = "rbxassetid://10734963400",
		["lucide-sliders-horizontal"] = "rbxassetid://10734963191",
		["lucide-smartphone"] = "rbxassetid://10734963940",
		["lucide-smartphone-charging"] = "rbxassetid://10734963671",
		["lucide-smile"] = "rbxassetid://10734964441",
		["lucide-smile-plus"] = "rbxassetid://10734964188",
		["lucide-snowflake"] = "rbxassetid://10734964600",
		["lucide-sofa"] = "rbxassetid://10734964852",
		["lucide-sort-asc"] = "rbxassetid://10734965115",
		["lucide-sort-desc"] = "rbxassetid://10734965287",
		["lucide-speaker"] = "rbxassetid://10734965419",
		["lucide-sprout"] = "rbxassetid://10734965572",
		["lucide-square"] = "rbxassetid://10734965702",
		["lucide-star"] = "rbxassetid://10734966248",
		["lucide-star-half"] = "rbxassetid://10734965897",
		["lucide-star-off"] = "rbxassetid://10734966097",
		["lucide-stethoscope"] = "rbxassetid://10734966384",
		["lucide-sticker"] = "rbxassetid://10734972234",
		["lucide-sticky-note"] = "rbxassetid://10734972463",
		["lucide-stop-circle"] = "rbxassetid://10734972621",
		["lucide-stretch-horizontal"] = "rbxassetid://10734972862",
		["lucide-stretch-vertical"] = "rbxassetid://10734973130",
		["lucide-strikethrough"] = "rbxassetid://10734973290",
		["lucide-subscript"] = "rbxassetid://10734973457",
		["lucide-sun"] = "rbxassetid://10734974297",
		["lucide-sun-dim"] = "rbxassetid://10734973645",
		["lucide-sun-medium"] = "rbxassetid://10734973778",
		["lucide-sun-moon"] = "rbxassetid://10734973999",
		["lucide-sun-snow"] = "rbxassetid://10734974130",
		["lucide-sunrise"] = "rbxassetid://10734974522",
		["lucide-sunset"] = "rbxassetid://10734974689",
		["lucide-superscript"] = "rbxassetid://10734974850",
		["lucide-swiss-franc"] = "rbxassetid://10734975024",
		["lucide-switch-camera"] = "rbxassetid://10734975214",
		["lucide-sword"] = "rbxassetid://10734975486",
		["lucide-swords"] = "rbxassetid://10734975692",
		["lucide-syringe"] = "rbxassetid://10734975932",
		["lucide-table"] = "rbxassetid://10734976230",
		["lucide-table-2"] = "rbxassetid://10734976097",
		["lucide-tablet"] = "rbxassetid://10734976394",
		["lucide-tag"] = "rbxassetid://10734976528",
		["lucide-tags"] = "rbxassetid://10734976739",
		["lucide-target"] = "rbxassetid://10734977012",
		["lucide-tent"] = "rbxassetid://10734981750",
		["lucide-terminal"] = "rbxassetid://10734982144",
		["lucide-terminal-square"] = "rbxassetid://10734981995",
		["lucide-text-cursor"] = "rbxassetid://10734982395",
		["lucide-text-cursor-input"] = "rbxassetid://10734982297",
		["lucide-thermometer"] = "rbxassetid://10734983134",
		["lucide-thermometer-snowflake"] = "rbxassetid://10734982571",
		["lucide-thermometer-sun"] = "rbxassetid://10734982771",
		["lucide-thumbs-down"] = "rbxassetid://10734983359",
		["lucide-thumbs-up"] = "rbxassetid://10734983629",
		["lucide-ticket"] = "rbxassetid://10734983868",
		["lucide-timer"] = "rbxassetid://10734984606",
		["lucide-timer-off"] = "rbxassetid://10734984138",
		["lucide-timer-reset"] = "rbxassetid://10734984355",
		["lucide-toggle-left"] = "rbxassetid://10734984834",
		["lucide-toggle-right"] = "rbxassetid://10734985040",
		["lucide-tornado"] = "rbxassetid://10734985247",
		["lucide-toy-brick"] = "rbxassetid://10747361919",
		["lucide-train"] = "rbxassetid://10747362105",
		["lucide-trash"] = "rbxassetid://10747362393",
		["lucide-trash-2"] = "rbxassetid://10747362241",
		["lucide-tree-deciduous"] = "rbxassetid://10747362534",
		["lucide-tree-pine"] = "rbxassetid://10747362748",
		["lucide-trees"] = "rbxassetid://10747363016",
		["lucide-trending-down"] = "rbxassetid://10747363205",
		["lucide-trending-up"] = "rbxassetid://10747363465",
		["lucide-triangle"] = "rbxassetid://10747363621",
		["lucide-trophy"] = "rbxassetid://10747363809",
		["lucide-truck"] = "rbxassetid://10747364031",
		["lucide-tv"] = "rbxassetid://10747364593",
		["lucide-tv-2"] = "rbxassetid://10747364302",
		["lucide-type"] = "rbxassetid://10747364761",
		["lucide-umbrella"] = "rbxassetid://10747364971",
		["lucide-underline"] = "rbxassetid://10747365191",
		["lucide-undo"] = "rbxassetid://10747365484",
		["lucide-undo-2"] = "rbxassetid://10747365359",
		["lucide-unlink"] = "rbxassetid://10747365771",
		["lucide-unlink-2"] = "rbxassetid://10747397871",
		["lucide-unlock"] = "rbxassetid://10747366027",
		["lucide-upload"] = "rbxassetid://10747366434",
		["lucide-upload-cloud"] = "rbxassetid://10747366266",
		["lucide-usb"] = "rbxassetid://10747366606",
		["lucide-user"] = "rbxassetid://10747373176",
		["lucide-user-check"] = "rbxassetid://10747371901",
		["lucide-user-cog"] = "rbxassetid://10747372167",
		["lucide-user-minus"] = "rbxassetid://10747372346",
		["lucide-user-plus"] = "rbxassetid://10747372702",
		["lucide-user-x"] = "rbxassetid://10747372992",
		["lucide-users"] = "rbxassetid://10747373426",
		["lucide-utensils"] = "rbxassetid://10747373821",
		["lucide-utensils-crossed"] = "rbxassetid://10747373629",
		["lucide-venetian-mask"] = "rbxassetid://10747374003",
		["lucide-verified"] = "rbxassetid://10747374131",
		["lucide-vibrate"] = "rbxassetid://10747374489",
		["lucide-vibrate-off"] = "rbxassetid://10747374269",
		["lucide-video"] = "rbxassetid://10747374938",
		["lucide-video-off"] = "rbxassetid://10747374721",
		["lucide-view"] = "rbxassetid://10747375132",
		["lucide-voicemail"] = "rbxassetid://10747375281",
		["lucide-volume"] = "rbxassetid://10747376008",
		["lucide-volume-1"] = "rbxassetid://10747375450",
		["lucide-volume-2"] = "rbxassetid://10747375679",
		["lucide-volume-x"] = "rbxassetid://10747375880",
		["lucide-wheat"] = "rbxassetid://80877624162595",
		["lucide-wallet"] = "rbxassetid://10747376205",
		["lucide-wand"] = "rbxassetid://10747376565",
		["lucide-wand-2"] = "rbxassetid://10747376349",
		["lucide-watch"] = "rbxassetid://10747376722",
		["lucide-waves"] = "rbxassetid://10747376931",
		["lucide-webcam"] = "rbxassetid://10747381992",
		["lucide-wifi"] = "rbxassetid://10747382504",
		["lucide-wifi-off"] = "rbxassetid://10747382268",
		["lucide-wind"] = "rbxassetid://10747382750",
		["lucide-wrap-text"] = "rbxassetid://10747383065",
		["lucide-wrench"] = "rbxassetid://10747383470",
		["lucide-x"] = "rbxassetid://10747384394",
		["lucide-x-circle"] = "rbxassetid://10747383819",
		["lucide-x-octagon"] = "rbxassetid://10747384037",
		["lucide-x-square"] = "rbxassetid://10747384217",
		["lucide-zoom-in"] = "rbxassetid://10747384552",
		["lucide-zoom-out"] = "rbxassetid://10747384679",
		["lucide-cat"] = "rbxassetid://16935650691",
		["lucide-message-circle-question"] = "rbxassetid://16970049192",
		["lucide-webhook"] = "rbxassetid://17320556264",
		["lucide-dumbbell"] = "rbxassetid://18273453053"
	}

	local IconModule = {
		Map = Icons,
	}

	function IconModule.Get(name)
		if type(name) ~= "string" or name == "" then
			return nil
		end
		if Icons[name] then
			return Icons[name]
		end
		local prefixed = "lucide-" .. name
		if Icons[prefixed] then
			return Icons[prefixed]
		end
		if name:match("^rbxassetid://%d+$") or name:match("^rbxasset://") or name:match("^https?://") then
			return name
		end
		return nil
	end

	return IconModule
end

__modules["Utilities/MathUtils"] = function()
	-- Utilities/MathUtils.lua
	-- Shared math, rounding, and color parsing helpers.

	local MathUtils = {}

	function MathUtils.Round(number, factor)
		if factor == nil or factor <= 0 then
			return math.floor(number + 0.5)
		end
		local mult = 10 ^ factor
		return math.floor(number * mult + 0.5) / mult
	end

	function MathUtils.Map(value, inMin, inMax, outMin, outMax)
		if inMax == inMin then
			return outMin
		end
		return (value - inMin) * (outMax - outMin) / (inMax - inMin) + outMin
	end

	function MathUtils.ParseColor(value, fallback)
		if typeof(value) == "Color3" then
			return value
		end
		if type(value) == "string" then
			local hex = value:gsub("#", "")
			if #hex == 6 then
				local r = tonumber(hex:sub(1, 2), 16)
				local g = tonumber(hex:sub(3, 4), 16)
				local b = tonumber(hex:sub(5, 6), 16)
				if r and g and b then
					return Color3.fromRGB(r, g, b)
				end
			end
		end
		return fallback or Color3.fromRGB(170, 170, 170)
	end

	return MathUtils
end

__modules["Utilities/RichText"] = function()
	-- Utilities/RichText.lua
	-- MiniMessage-to-RichText converter with bounded LRU-style cache.

	local RichText = {}

	local MiniMessageColors = {
		black = "#000000",
		dark_blue = "#0000AA",
		dark_green = "#00AA00",
		dark_aqua = "#00AAAA",
		dark_red = "#AA0000",
		dark_purple = "#AA00AA",
		gold = "#FFAA00",
		gray = "#AAAAAA",
		grey = "#AAAAAA",
		dark_gray = "#555555",
		dark_grey = "#555555",
		blue = "#5555FF",
		green = "#55FF55",
		aqua = "#55FFFF",
		cyan = "#55FFFF",
		red = "#FF5555",
		light_purple = "#FF55FF",
		magenta = "#FF55FF",
		yellow = "#FFFF55",
		white = "#FFFFFF",
		reset = "#FFFFFF",
		orange = "#FFAA00",
		pink = "#FF55FF",
		lime = "#55FF55",
		brown = "#AA5500",
	}

	local SortedColorNames = {}
	for colorName in pairs(MiniMessageColors) do
		table.insert(SortedColorNames, colorName)
	end
	table.sort(SortedColorNames, function(a, b)
		return #a > #b
	end)

	local Cache = {}
	local CacheCount = 0
	local MAX_CACHE = 256

	local function hexToRgb(hex)
		hex = hex:gsub("#", "")
		local r = tonumber("0x" .. hex:sub(1, 2)) or 255
		local g = tonumber("0x" .. hex:sub(3, 4)) or 255
		local b = tonumber("0x" .. hex:sub(5, 6)) or 255
		return r, g, b
	end

	local function rgbToHex(r, g, b)
		return string.format("#%02X%02X%02X", math.floor(r), math.floor(g), math.floor(b))
	end

	local function interpolateColor(c1, c2, t)
		local r1, g1, b1 = hexToRgb(c1)
		local r2, g2, b2 = hexToRgb(c2)
		return rgbToHex(r1 + (r2 - r1) * t, g1 + (g2 - g1) * t, b1 + (b2 - b1) * t)
	end

	function RichText.HasMiniMessageTags(text)
		if type(text) ~= "string" or not text:find("<", 1, true) then
			return false
		end
		if text:match('<font color="[^"]+">') then
			return false
		end
		return text:match("<%w+>") ~= nil
			or text:match("<color:") ~= nil
			or text:match("<#%x%x%x%x%x%x>") ~= nil
			or text:match("<gradient:") ~= nil
			or text:match("<reset>") ~= nil
			or text:match("<br%s*/?>") ~= nil
			or text:match("</%w+>") ~= nil
			or text:match("</color>") ~= nil
	end

	function RichText.MiniMessageToRichText(text)
		if type(text) ~= "string" or text == "" then
			return text
		end
		if not text:find("<", 1, true) then
			return text
		end
		if Cache[text] ~= nil then
			return Cache[text]
		end

		local result = text
		result = result:gsub("<br%s*/?>", "\n")
		result = result:gsub("<nl>", "\n")
		result = result:gsub("<newline>", "\n")
		result = result:gsub("<reset>", "</font></b></i></u></s>")
		result = result:gsub("<obfuscated>(.-)</obfuscated>", "%1")
		result = result:gsub("</?obfuscated>", "")

		for _ = 1, 8 do
			local newResult = result:gsub("<gradient:([^>]+)>(.-)</gradient>", function(colorsStr, content)
				local colors = {}
				for colorMatch in colorsStr:gmatch("(#%x%x%x%x%x%x)") do
					table.insert(colors, colorMatch)
				end
				if #colors == 0 then
					for colorMatch in colorsStr:gmatch("(%x%x%x%x%x%x)") do
						table.insert(colors, "#" .. colorMatch)
					end
				end
				if #colors == 0 then
					return content
				elseif #colors == 1 then
					return '<font color="' .. colors[1] .. '">' .. content .. "</font>"
				end

				local cleanText = content:gsub("<[^>]+>", "")
				local textLength = #cleanText
				if textLength == 0 then
					return content
				elseif textLength == 1 then
					return '<font color="' .. colors[1] .. '">' .. content .. "</font>"
				end

				local function getGradientColor(t)
					t = math.clamp(t, 0, 1)
					if #colors == 2 then
						return interpolateColor(colors[1], colors[2], t)
					end
					local numSegments = #colors - 1
					local segmentSize = 1 / numSegments
					local segmentIndex = math.min(numSegments - 1, math.floor(t / segmentSize))
					local segmentStart = segmentIndex * segmentSize
					local segmentT = math.clamp((t - segmentStart) / segmentSize, 0, 1)
					return interpolateColor(colors[segmentIndex + 1], colors[segmentIndex + 2], segmentT)
				end

				local parts = {}
				local pos = 1
				local charIndex = 0
				while pos <= #content do
					if content:sub(pos, pos) == "<" then
						local tagEnd = content:find(">", pos, true)
						if tagEnd then
							table.insert(parts, { type = "tag", value = content:sub(pos, tagEnd) })
							pos = tagEnd + 1
						else
							table.insert(parts, { type = "char", value = content:sub(pos, pos), index = charIndex })
							charIndex = charIndex + 1
							pos = pos + 1
						end
					else
						table.insert(parts, { type = "char", value = content:sub(pos, pos), index = charIndex })
						charIndex = charIndex + 1
						pos = pos + 1
					end
				end

				local out = {}
				local currentSeg = ""
				local currentColor = nil
				for _, part in ipairs(parts) do
					if part.type == "tag" then
						if currentSeg ~= "" and currentColor then
							table.insert(out, '<font color="' .. currentColor .. '">' .. currentSeg .. "</font>")
							currentSeg = ""
							currentColor = nil
						end
						table.insert(out, part.value)
					else
						local t = part.index / math.max(1, textLength - 1)
						local charColor = getGradientColor(t)
						if currentColor == charColor then
							currentSeg = currentSeg .. part.value
						else
							if currentSeg ~= "" and currentColor then
								table.insert(out, '<font color="' .. currentColor .. '">' .. currentSeg .. "</font>")
							end
							currentSeg = part.value
							currentColor = charColor
						end
					end
				end
				if currentSeg ~= "" and currentColor then
					table.insert(out, '<font color="' .. currentColor .. '">' .. currentSeg .. "</font>")
				end

				return table.concat(out)
			end)
			if newResult == result then
				break
			end
			result = newResult
		end

		result = result:gsub("<color:(#%x%x%x%x%x%x)>(.-)</color>", '<font color="%1">%2</font>')
		result = result:gsub("<color:(#%x%x%x%x%x%x)>", '<font color="%1">')
		result = result:gsub("<color:(%x%x%x%x%x%x)>(.-)</color>", '<font color="#%1">%2</font>')
		result = result:gsub("<color:(%x%x%x%x%x%x)>", '<font color="#%1">')
		result = result:gsub("</color>", "</font>")

		result = result:gsub("<(#%x%x%x%x%x%x)>(.-)</#%x%x%x%x%x%x>", '<font color="%1">%2</font>')
		result = result:gsub("<(#%x%x%x%x%x%x)>", '<font color="%1">')
		result = result:gsub("</(#%x%x%x%x%x%x)>", "</font>")

		for _, colorName in ipairs(SortedColorNames) do
			local hexColor = MiniMessageColors[colorName]
			result = result:gsub("<" .. colorName .. ">(.-)</" .. colorName .. ">", '<font color="' .. hexColor .. '">%1</font>')
			result = result:gsub("<" .. colorName .. ">", '<font color="' .. hexColor .. '">')
			result = result:gsub("</" .. colorName .. ">", "</font>")
		end

		result = result:gsub("<bold>(.-)</bold>", "<b>%1</b>")
		result = result:gsub("<bold>", "<b>"):gsub("</bold>", "</b>")
		result = result:gsub("<italic>(.-)</italic>", "<i>%1</i>")
		result = result:gsub("<italic>", "<i>"):gsub("</italic>", "</i>")
		result = result:gsub("<underlined?>(.-)</underlined?>", "<u>%1</u>")
		result = result:gsub("<underlined?>", "<u>"):gsub("</underlined?>", "</u>")
		result = result:gsub("<strikethrough>(.-)</strikethrough>", "<s>%1</s>")
		result = result:gsub("<strike>(.-)</strike>", "<s>%1</s>")
		result = result:gsub("<strikethrough>", "<s>"):gsub("</strikethrough>", "</s>")
		result = result:gsub("<strike>", "<s>"):gsub("</strike>", "</s>")
		result = result:gsub('<font color="[^"]+"></font>', "")

		if CacheCount >= MAX_CACHE then
			Cache = {}
			CacheCount = 0
		end
		Cache[text] = result
		CacheCount = CacheCount + 1

		return result
	end

	return RichText
end

-- Entry point (init)
-- init.lua
-- FluentRemake entry point: clean modular Library export with zero global pollution.

local Environment = __require("Core/Environment")
local Logger = __require("Core/Logger")
local MathUtils = __require("Utilities/MathUtils")
local RichText = __require("Utilities/RichText")
local Icons = __require("Utilities/Icons")
local Localization = __require("Localization/Translator")
local ThemeRegistry = __require("Themes/ThemeRegistry")
local Presets = __require("Themes/Presets")
local Acrylic = __require("Services/Acrylic")
local SaveManager = __require("Services/SaveManager")
local InterfaceManager = __require("Services/InterfaceManager")
local Creator = __require("Components/Creator")
local Tooltip = __require("Components/Tooltip")
local NotificationModule = __require("Components/Notification")
local WindowComponent = __require("Components/Window")
local MinimizerComponent = __require("Components/Minimizer")
local WatermarkComponent = __require("Components/Watermark")

local ElementModules = {
	__require("Elements/Button"),
	__require("Elements/Toggle"),
	__require("Elements/Dropdown"),
	__require("Elements/Paragraph"),
	__require("Elements/Slider"),
	__require("Elements/Keybind"),
	__require("Elements/Colorpicker"),
	__require("Elements/Input"),
	__require("Elements/Status"),
	__require("Elements/ProgressBar"),
	__require("Elements/Image"),
}

local Library = {
	Version = "2.0.0",
	OpenFrames = {},
	Options = {},
	Themes = Presets.Names,
	Theme = "Dark",
	Language = Localization.GetLanguage(),
	Localization = Localization,
	Windows = {},
	ActiveNotifications = {},
	Window = nil,
	Unloaded = false,
	Creator = Creator,
	DialogOpen = false,
	UseAcrylic = false,
	Acrylic = false,
	Transparency = true,
	MinimizeKeybind = nil,
	MinimizeKey = Enum.KeyCode.LeftControl,
	NotificationTransparency = 1,
	MiniMessageToRichText = RichText.MiniMessageToRichText,
}

local GUI = Creator.New("ScreenGui", {
	Name = "FluentRemakeGUI",
	Parent = Environment.GetSafeGuiParent(),
})
Library.GUI = GUI
Environment.ProtectGui(GUI)

NotificationModule:Init(GUI, Library)
Tooltip:Init(GUI)

function Library:SafeCallback(func, ...)
	if type(func) ~= "function" then
		return
	end
	local success, err = pcall(func, ...)
	if not success then
		local errStr = tostring(err)
		local _, i = errStr:find(":%d+: ")
		Library:Notify({
			Title = "Interface",
			Content = "Callback error",
			SubContent = i and errStr:sub(i + 1) or errStr,
			Duration = 5,
		})
		Logger.Warn("Callback error: %s", errStr)
	end
end

function Library:Round(number, factor)
	return MathUtils.Round(number, factor)
end

function Library:GetIcon(name)
	return Icons.Get(name)
end

local Elements = {}
Elements.__index = Elements

for _, ElementModule in ipairs(ElementModules) do
	local typeName = ElementModule.__type
	Elements["Add" .. typeName] = function(self, idx, config)
		local context = {
			Container = self.Container,
			Type = self.Type,
			ScrollFrame = self.ScrollFrame,
			Library = Library,
			Window = self.Window or Library.Window,
		}
		if typeName == "Button" or typeName == "Paragraph" then
			return ElementModule.new(context, idx)
		end
		return ElementModule.new(context, idx, config)
	end
end

Library.Elements = Elements

function Library:CreateWindow(config)
	assert(config and config.Title, "Window - Missing Title")
	if Library.Window then
		Logger.Warn("You cannot create more than one window.")
		return Library.Window
	end

	Library.MinimizeKey = config.MinimizeKey or Enum.KeyCode.LeftControl
	Library.UseAcrylic = config.Acrylic or false
	Library.Acrylic = config.Acrylic or false
	Library.Theme = config.Theme or "Dark"

	if config.BackgroundImage == nil then
		config.BackgroundImage = "rbxassetid://13196113628"
	end
	if config.BackgroundTransparency == nil then
		config.BackgroundTransparency = 0.5
	end

	if Library.UseAcrylic then
		Acrylic.init()
	end

	local icon = config.Icon
	if not Environment.IsFisch then
		local resolved = Library:GetIcon(icon)
		if resolved then
			icon = resolved
		elseif icon == "" then
			icon = nil
		end
	elseif icon == "" then
		icon = nil
	end

	local window = WindowComponent({
		Parent = GUI,
		Size = config.Size,
		Title = config.Title,
		Icon = icon,
		Image = config.Image,
		BackgroundImage = config.BackgroundImage,
		BackgroundTransparency = config.BackgroundTransparency,
		BackgroundImageTransparency = config.BackgroundImageTransparency,
		SubTitle = config.SubTitle,
		TabWidth = config.TabWidth,
		DropdownsOutsideWindow = config.DropdownsOutsideWindow,
		Search = config.Search,
		UserInfoTitle = config.UserInfoTitle,
		UserInfo = config.UserInfo,
		UserInfoTop = config.UserInfoTop,
		UserInfoSubtitle = config.UserInfoSubtitle,
		UserInfoSubtitleColor = config.UserInfoSubtitleColor,
	}, Library, Elements)

	Library.Window = window
	table.insert(Library.Windows, window)
	InterfaceManager:SetTheme(Library.Theme)
	Library:SetTheme(Library.Theme)

	return window
end

function Library:CreateMinimizer(config)
	if self.Minimizer and self.Minimizer.Parent then
		return self.Minimizer
	end
	local controller = MinimizerComponent(config, Library.GUI or GUI, Library)
	self.MinimizerController = controller
	self.Minimizer = controller.Holder
	return controller.Holder
end

function Library:CreateWatermark(config)
	if self.WatermarkController and self.WatermarkController.Frame and self.WatermarkController.Frame.Parent then
		if type(config) == "table" and config.Visible ~= nil then
			self.WatermarkController:SetVisible(config.Visible)
		end
		return self.WatermarkController
	end
	local controller = WatermarkComponent(config, Library.GUI or GUI, Library)
	self.WatermarkController = controller
	self.Watermark = controller.Frame
	return controller
end

function Library:SetUIScale(scale)
	if Library.Window and Library.Window.SetScale then
		return Library.Window:SetScale(scale)
	end
	return scale
end

function Library:SetAccentColor(color)
	return ThemeRegistry.SetAccentOverride(color)
end

function Library:SetLanguage(langCode)
	local ok = Localization.SetLanguage(langCode)
	if ok then
		Library.Language = Localization.GetLanguage()
	end
	return ok
end

function Library:GetLanguage()
	return Localization.GetLanguage()
end

function Library:GetLanguages()
	return Localization.GetLanguages()
end

function Library:AddTranslations(langCode, dictTable, displayName)
	return Localization.AddTranslations(langCode, dictTable, displayName)
end

function Library:Translate(key, ...)
	return Localization.T(key, ...)
end

function Library:SetTheme(value)
	if Presets[value] then
		Library.Theme = value
		ThemeRegistry.SetTheme(value)
		if value == "Glass" then
			Library:SetWindowTransparency(0.9)
		end
	end
end

function Library:ToggleAcrylic(value)
	if Library.Window and Library.UseAcrylic then
		Library.Acrylic = value
		if Library.Window.AcrylicPaint and Library.Window.AcrylicPaint.Model then
			Library.Window.AcrylicPaint.Model.Transparency = value and 0.95 or 1
		end
	end
end

function Library:ToggleTransparency(value)
	if Library.Window and Library.Window.AcrylicPaint and Library.Window.AcrylicPaint.Frame then
		local bg = Library.Window.AcrylicPaint.Frame:FindFirstChild("Background")
		if bg then
			bg.BackgroundTransparency = value and 0.35 or 0
		end
	end
end

function Library:SetWindowTransparency(value)
	if Library.Window and Library.UseAcrylic then
		value = math.clamp(value, 0, 3)
		local paint = Library.Window.AcrylicPaint
		if not (paint and paint.Frame) then
			return
		end
		local bg = paint.Frame:FindFirstChild("Background")

		if Library.Theme == "Glass" then
			local glassTransparency = 0.8 + (value * 0.05)
			if value > 1 then
				glassTransparency = 0.85 + ((value - 1) * 0.04)
			end
			if value > 2 then
				glassTransparency = 0.93 + ((value - 2) * 0.04)
			end
			if paint.Model then
				paint.Model.Transparency = math.min(glassTransparency, 0.99)
			end

			local bgTransparency = 0.7 + (value * 0.08)
			if value > 1 then
				bgTransparency = 0.78 + ((value - 1) * 0.07)
			end
			if value > 2 then
				bgTransparency = 0.85 + ((value - 2) * 0.1)
			end
			if bg then
				bg.BackgroundTransparency = math.min(bgTransparency, 0.99)
			end

			Library.NotificationTransparency = value
			for _, notification in ipairs(Library.ActiveNotifications) do
				if notification and notification.ApplyTransparency then
					notification:ApplyTransparency()
				end
			end
		else
			if paint.Model then
				paint.Model.Transparency = 0.98
			end
			if bg then
				bg.BackgroundTransparency = value * 0.3
			end
		end
	end
end

function Library:Notify(config)
	return NotificationModule:New(config)
end

function Library:Destroy()
	Library.Unloaded = true
	if Library.MinimizerController then
		Library.MinimizerController:Destroy()
		Library.MinimizerController = nil
		Library.Minimizer = nil
	end
	if Library.WatermarkController then
		Library.WatermarkController:Destroy()
		Library.WatermarkController = nil
		Library.Watermark = nil
	end
	Tooltip:Destroy()
	if Library.Window then
		Library.Window:Destroy()
		Library.Window = nil
	end
	for _, notif in ipairs(Library.ActiveNotifications) do
		if notif and notif.Scope then
			notif.Scope:Destroy()
		end
	end
	Library.ActiveNotifications = {}
	Library.OpenFrames = {}
	Library.Options = {}
	Library.Windows = {}
	Acrylic.Destroy()
	Creator.Disconnect()
	if Library.GUI then
		Library.GUI:Destroy()
		Library.GUI = nil
	end
end

if getgenv then
	getgenv().Fluent = Library
end

return Library, SaveManager, InterfaceManager, Environment.Mobile

