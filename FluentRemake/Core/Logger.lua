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
