-- Core/Flipper.lua
-- Frame-driven spring/linear/instant animation motors without RenderStepped yields.

local RunService = game:GetService("RunService")
local Signal = require(script.Parent.Signal).Signal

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
