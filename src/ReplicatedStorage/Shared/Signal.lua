export type Connection = {
	Disconnect: (self: Connection) -> (),
}

local Signal = {}
Signal.__index = Signal

function Signal.new()
	return setmetatable({
		_callbacks = {},
		_destroyed = false,
	}, Signal)
end

function Signal:Connect(callback)
	assert(type(callback) == "function", "callback must be a function")
	assert(not self._destroyed, "cannot connect to a destroyed signal")

	local callbacks = self._callbacks
	local connection = {
		Connected = true,
	}

	function connection:Disconnect()
		if not self.Connected then
			return
		end

		self.Connected = false
		callbacks[connection] = nil
	end

	callbacks[connection] = callback
	return connection
end

function Signal:Fire(...)
	if self._destroyed then
		return
	end

	for connection, callback in pairs(self._callbacks) do
		if connection.Connected then
			task.spawn(callback, ...)
		end
	end
end

function Signal:Destroy()
	self._destroyed = true
	table.clear(self._callbacks)
end

return Signal

