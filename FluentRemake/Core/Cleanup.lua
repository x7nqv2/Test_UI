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
