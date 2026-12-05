local function islclosure(fn)
	assert(type(fn) == "function", "bad argument #1 to 'islclosure' (function expected)")
	return debug.info(fn, "s") ~= "[C]"
end

return islclosure
