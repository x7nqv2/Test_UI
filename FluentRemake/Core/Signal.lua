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
