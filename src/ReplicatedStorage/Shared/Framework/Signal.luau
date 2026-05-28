local Signal = {}
Signal.__index = Signal

function Signal.new()
	return setmetatable({ _callbacks = {} }, Signal)
end

function Signal:connect(fn: (...any) -> ())
	table.insert(self._callbacks, fn)
	return {
		disconnect = function()
			local idx = table.find(self._callbacks, fn)
			if idx then table.remove(self._callbacks, idx) end
		end,
	}
end

function Signal:fire(...)
	for _, fn in self._callbacks do
		task.spawn(fn, ...)
	end
end

-- Yields até o próximo :fire()
function Signal:wait()
	local thread = coroutine.running()
	local conn
	conn = self:connect(function(...)
		conn.disconnect()
		task.spawn(thread, ...)
	end)
	return coroutine.yield()
end

return Signal
