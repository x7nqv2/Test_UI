-- Components/Tooltip.lua
-- Shared single-instance floating tooltip for PC hover and Mobile tap.

local TextService = game:GetService("TextService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Creator = require(script.Parent.Creator)
local Cleanup = require(script.Parent.Parent.Core.Cleanup)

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
