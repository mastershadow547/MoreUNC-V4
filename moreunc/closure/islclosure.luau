local function islclosure(fn)
	return debug.info(fn, "s") ~= "[C]"
end
