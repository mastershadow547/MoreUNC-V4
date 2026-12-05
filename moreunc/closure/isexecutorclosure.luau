--!strict

local function isexecutorclosure(func: (...any) -> ...any): boolean
	assert(type(func) == "function", "bad argument #1 to 'isexecutorclosure' (function expected)")

	local currentSource = debug.info(function() end, "s")
	local functionSource = debug.info(func, "s")

	if functionSource == currentSource then
		return true
	end

	for _, value in next, getfenv(0) do
		if value == func then
			return true
		end
	end

	return false
end

return isexecutorclosure