local DEBUG_INFO = debug.info

local Debug = setmetatable({
	getinfo = function(fn)
		local i = {}
		local np, isvrg = DEBUG_INFO(fn, "a")
		i.what = islclosure(fn) and "Lua" or "C"
		i.short_src = DEBUG_INFO(fn, "s")
		i.source = DEBUG_INFO(fn, "s")
		i.name = DEBUG_INFO(fn, "n")
		i.func = typeof(fn) == "function" and fn or DEBUG_INFO(fn, "f")
		i.numparams = np
		i.is_vararg = isvrg and 1 or 0
		i.currentline = DEBUG_INFO(fn, "l")

		return i
	end,
}, {
	__index = debug,
})
