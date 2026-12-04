--!strict

local MESSAGE_TOPIC = "__ActorRuntimeExecute"

type Callback = (...any) -> ...any

local callbacks: { [string]: Callback } = {}

local started = false
local parallel = false

local function register_actor_callback(name: string, callback: Callback)
	assert(type(name) == "string", "bad argument #1 to 'register_actor_callback' (string expected)")

	assert(type(callback) == "function", "bad argument #2 to 'register_actor_callback' (function expected)")

	callbacks[name] = callback
end

local function unregister_actor_callback(name: string)
	callbacks[name] = nil
end

local function is_parallel(): boolean
	return parallel
end

local function start(actor: Actor)
	assert(actor:IsA("Actor"), "bad argument #1 to 'start' (Actor expected)")

	if started then
		return
	end

	started = true

	actor:BindToMessageParallel(MESSAGE_TOPIC, function(callbackName: string, ...: any)
		local callback = callbacks[callbackName]

		if not callback then
			warn("Unknown Actor callback:", callbackName)
			return
		end

		parallel = true

		local success, err = pcall(callback, ...)

		parallel = false

		if not success then
			warn("Actor callback failed:", err)
		end
	end)
end

return {
	start = start,
	register_actor_callback = register_actor_callback,
	unregister_actor_callback = unregister_actor_callback,
	is_parallel = is_parallel,
	MESSAGE_TOPIC = MESSAGE_TOPIC,
}
