--!strict

local env: { [any]: any } = (type(getgenv) == "function" and getgenv()) or _G
local newcclosureFn = if type(env.newcclosure) == "function" then env.newcclosure else nil
local hookfunctionFn = if type(env.hookfunction) == "function" then env.hookfunction else nil
local getrawmetatableFn = if type(env.getrawmetatable) == "function" then env.getrawmetatable else nil

if hookfunctionFn and getrawmetatableFn then
	local function hookmetamethod(obj: any, method: string, func: (...any) -> ...any)
		assert(obj ~= nil, "bad argument #1 to 'hookmetamethod' (object expected)")
		assert(type(method) == "string", "bad argument #2 to 'hookmetamethod' (string expected)")
		assert(type(func) == "function", "bad argument #3 to 'hookmetamethod' (function expected)")

		local mt = getrawmetatableFn(obj)
		assert(type(mt) == "table", "object does not have a valid metatable")

		local target = rawget(mt, method)
		assert(type(target) == "function", `metamethod '{method}' is not a function`)

		return hookfunctionFn(target, func)
	end

	env.hookmetamethod = if newcclosureFn then newcclosureFn(hookmetamethod) else hookmetamethod
end
