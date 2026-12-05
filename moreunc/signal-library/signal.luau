--!strict
--!optimize 2

export type Connection = {
	Connected: boolean,
	Disconnect: (self: Connection) -> (),
}

export type Signal<T... = ...any> = {
	Connect: (self: Signal<T...>, callback: (T...) -> ()) -> Connection,
	Once: (self: Signal<T...>, callback: (T...) -> ()) -> Connection,
	Wait: (self: Signal<T...>) -> T...,
	Fire: (self: Signal<T...>, T...) -> (),
	DisconnectAll: (self: Signal<T...>) -> (),
}

type InternalConnection = {
	Connected: boolean,
	Once: boolean,
	Callback: ((...any) -> ())?,
	_signal: { _connections: { InternalConnection } }?,
	Disconnect: (self: InternalConnection) -> (),
}

local PsmConnection = {}
PsmConnection.__index = PsmConnection

function PsmConnection.Disconnect(self: InternalConnection)
	if not self.Connected then
		return
	end
	self.Connected = false

	local signal = self._signal
	if signal then
		local list = signal._connections
		local i = table.find(list, self)
		if i then
			table.remove(list, i)
		end
		self._signal = nil
	end

	self.Callback = nil
end

local PsmSignal = {}
PsmSignal.__index = PsmSignal

function PsmSignal.new<T...>(): Signal<T...>
	local connections: { InternalConnection } = {}

	local self: any = setmetatable({
		_connections = connections,
	}, PsmSignal)

	return self :: Signal<T...>
end

local function addConnection(
	signalSelf: { _connections: { InternalConnection } },
	callback: (...any) -> (),
	once: boolean
): Connection
	local conn: InternalConnection = setmetatable({
		Connected = true,
		Once = once,
		Callback = callback,
		_signal = signalSelf,
	}, PsmConnection) :: any

	table.insert(signalSelf._connections, conn)
	return conn :: Connection
end

function PsmSignal:Connect(callback: (...any) -> ()): Connection
	assert(typeof(callback) == "function", "Connect requires a function callback")
	return addConnection(self, callback, false)
end

function PsmSignal:Once(callback: (...any) -> ()): Connection
	assert(typeof(callback) == "function", "Once requires a function callback")
	return addConnection(self, callback, true)
end

function PsmSignal:Wait(): ...any
	local thread = coroutine.running()

	self:Once(function(...: any)
		if coroutine.status(thread) == "suspended" then
			task.spawn(thread, ...)
		end
	end)

	return coroutine.yield()
end

function PsmSignal:Fire(...: any)
	local list: { InternalConnection } = self._connections
	if #list == 0 then
		return
	end

	for _, conn in table.clone(list) do
		if conn.Connected then
			local callback = conn.Callback
			if conn.Once then
				conn:Disconnect()
			end
			if callback then
				task.spawn(callback, ...)
			end
		end
	end
end

function PsmSignal:DisconnectAll()
	for _, conn in self._connections do
		conn.Connected = false
		conn._signal = nil
		conn.Callback = nil
	end
	table.clear(self._connections)
end

return PsmSignal
