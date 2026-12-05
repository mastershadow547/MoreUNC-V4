--!strict
local registry = require("./registry")

local function newlclosure(func: (...any) -> ...any, name: string?): (...any) -> ...any
	assert(type(func) == "function", "bad argument #1 to 'newlclosure' (function expected)")

	local wrapped = function(...: any): ...any
		return func(...)
	end

	return registry.mark(wrapped)
end

return newlclosure
