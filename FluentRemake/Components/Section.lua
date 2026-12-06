-- Components/Section.lua
-- Section container with SearchService registration and Cleanup scope.

local Creator = require(script.Parent.Creator)
local Cleanup = require(script.Parent.Parent.Core.Cleanup)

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
