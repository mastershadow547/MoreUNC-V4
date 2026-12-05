local function getinfo(target: number | (...any) -> ...any)
	local isFn = type(target) == "function"
	local lvl: any = if isFn then target else (target :: number) + 1
	local src, line, name, nparams, vararg = debug.info(lvl, "slna")
	if src == nil then
		return nil
	end -- invalid level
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
		func = if isFn then target else debug.info(lvl, "f"),
	}
end

return setmetatable({ getinfo = getinfo }, { __index = debug })
