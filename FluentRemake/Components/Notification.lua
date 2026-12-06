-- Components/Notification.lua
-- Toast notification stack with fixed Assets.Close icon, Glass transparency, and Cleanup scope.

local Creator = require(script.Parent.Creator)
local Assets = require(script.Parent.Assets)
local Acrylic = require(script.Parent.Parent.Services.Acrylic)
local Flipper = require(script.Parent.Parent.Core.Flipper)
local Cleanup = require(script.Parent.Parent.Core.Cleanup)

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
