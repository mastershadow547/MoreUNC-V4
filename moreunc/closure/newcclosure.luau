--!strict

local function newcclosure<A..., R...>(functionToWrap: (A...) -> R..., name: string?): (A...) -> R...
	assert(type(functionToWrap) == "function", "bad argument #1 to 'newcclosure' (function expected)")

	local wrapped: (A...) -> R... = function(...: A...): R...
		return functionToWrap(...)
	end

	return wrapped
end

return newcclosure
