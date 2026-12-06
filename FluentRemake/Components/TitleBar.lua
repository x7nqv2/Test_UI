-- Components/TitleBar.lua
-- Window title bar with Icon, Title, SubTitle, and Min/Max/Close controls.

local Creator = require(script.Parent.Creator)
local Assets = require(script.Parent.Assets)
local Cleanup = require(script.Parent.Parent.Core.Cleanup)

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
