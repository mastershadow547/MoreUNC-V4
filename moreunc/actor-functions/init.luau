--!strict

local ActorRegistry = require("@self/ActorRegistry")
local CommChannels = require("@self/CommChannels")
local ActorRuntime = require("@self/ActorRuntime")

local function run_on_actor(actor: Actor, callbackName: string, ...: any)
	assert(typeof(actor) == "Instance" and actor:IsA("Actor"), "bad argument #1 to 'run_on_actor' (Actor expected)")

	assert(type(callbackName) == "string", "bad argument #2 to 'run_on_actor' (string expected)")

	actor:SendMessage(ActorRuntime.MESSAGE_TOPIC, callbackName, ...)
end

return {
	getactors = ActorRegistry.getactors,
	get_actors = ActorRegistry.get_actors,

	getdeletedactors = ActorRegistry.getdeletedactors,
	get_deleted_actors = ActorRegistry.get_deleted_actors,

	create_comm_channel = CommChannels.create_comm_channel,
	get_comm_channel = CommChannels.get_comm_channel,

	run_on_actor = run_on_actor,

	start = ActorRuntime.start,
	register_actor_callback = ActorRuntime.register_actor_callback,
	unregister_actor_callback = ActorRuntime.unregister_actor_callback,

	is_parallel = ActorRuntime.is_parallel,
}
