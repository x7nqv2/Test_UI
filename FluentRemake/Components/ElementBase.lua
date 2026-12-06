-- Components/ElementBase.lua
-- Base UI element card with Title, Description, Icon, Hover motor, Search registration, and Cleanup scope.

local Creator = require(script.Parent.Creator)
local Tooltip = require(script.Parent.Tooltip)
local Cleanup = require(script.Parent.Parent.Core.Cleanup)
local RichText = require(script.Parent.Parent.Utilities.RichText)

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
