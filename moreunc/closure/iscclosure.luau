--!strict
local function iscclosure(fn: (...any) -> ...any): boolean
	assert(type(fn) == "function", "bad argument #1 to 'iscclosure' (function expected)")
	return debug.info(fn, "s") == "[C]"
end
return iscclosure
