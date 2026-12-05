--!strict

local function clonefunction<A..., R...>(functionToClone: (A...) -> R...): (A...) -> R...
	assert(type(functionToClone) == "function", "bad argument #1 to 'clonefunction' (function expected)")

	local original = functionToClone
	local environment = getfenv(original)

	local cloned = function(...: A...): R...
		return original(...)
	end

	setfenv(cloned, environment)

	return cloned
end

return clonefunction