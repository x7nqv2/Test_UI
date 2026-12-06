-- Components/Watermark.lua
-- Draggable floating HUD / Watermark with throttled FPS + Ping and custom status text.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Creator = require(script.Parent.Creator)
local Cleanup = require(script.Parent.Parent.Core.Cleanup)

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
