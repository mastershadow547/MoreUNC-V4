local function getinfo(target: number | (...any) -> ...any)
	local isFn = type(target) == "function"
	local lvl: any = isFn and target or (target :: number) + 1 -- +1 for this frame
	local src, line, name, nparams, vararg = debug.info(lvl, "slna")
	local isC = src == "[C]"
	return {
		what = isC and "C" or "Lua",
		short_src = src,
		source = isC and "=[C]" or "@" .. src,
		name = (name ~= "") and name or nil,
		linedefined = isC and -1 or (isFn and line or -1),
		currentline = isFn and -1 or line,
		numparams = nparams,
		is_vararg = vararg and 1 or 0,
		func = isFn and target or debug.info(lvl, "f"),
	}
end
