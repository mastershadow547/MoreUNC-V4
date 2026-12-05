--!strict
local iscclosure = require("./iscclosure")
local newcclosure = require("./newcclosure")

local function clonefunction(fn: (...any) -> ...any): (...any) -> ...any
	assert(type(fn) == "function", "bad argument #1 to 'clonefunction' (function expected)")
	if iscclosure(fn) then
		return newcclosure(fn)
	end
	local clone = function(...)
		return fn(...)
	end
	local ok, env = pcall(getfenv, fn)
	if ok then
		pcall(setfenv, clone, env)
	end
	return clone
end

return clonefunction
