--!strict
local registry = require("./registry")

local function isexecutorclosure(fn: (...any) -> ...any): boolean
	assert(type(fn) == "function", "bad argument #1 to 'isexecutorclosure' (function expected)")
	return registry.has(fn)
end

return isexecutorclosure
