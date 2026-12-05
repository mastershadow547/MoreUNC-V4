--!strict
local registry = require("./registry")

local function newcclosure<A..., R...>(f: (A...) -> R..., name: string?): (A...) -> R...
	assert(type(f) == "function", "bad argument #1 to 'newcclosure' (function expected)")
	local wrapper = coroutine.wrap(function(...)
		local args = table.pack(...)
		while true do
			args = table.pack(coroutine.yield(f(table.unpack(args, 1, args.n))))
		end
	end)
	return registry.mark(wrapper :: any)
end

return newcclosure
