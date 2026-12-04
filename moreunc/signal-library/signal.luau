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
	Callback: (...any) -> (),
	Disconnect: (self: InternalConnection) -> (),
}

local PsmConnection = {}
PsmConnection.__index = PsmConnection

function PsmConnection.Disconnect(self: InternalConnection)
	if not self.Connected then
		return
	end
	self.Connected = false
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
	local conn: Connection

	conn = self:Once(function(...: any)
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

	-- Snapshot active connections so mid-fire disconnects stay safe
	local snapshot = table.clone(list)
	local remaining: { InternalConnection } = {}

	for _, conn in ipairs(snapshot) do
		if conn.Connected then
			if conn.Once then
				conn.Connected = false
			else
				table.insert(remaining, conn)
			end

			local cb = conn.Callback
			task.spawn(function(...: any)
				cb(...)
			end, ...)
		end
	end

	-- Keep any newly connected listeners added during :Fire(), plus non-Once active ones
	local nextList: { InternalConnection } = {}
	for _, conn in ipairs(list) do
		if conn.Connected then
			table.insert(nextList, conn)
		end
	end
	self._connections = nextList
end

function PsmSignal:DisconnectAll()
	for _, conn in ipairs(self._connections) do
		conn.Connected = false
	end
	table.clear(self._connections)
end

return PsmSignal
