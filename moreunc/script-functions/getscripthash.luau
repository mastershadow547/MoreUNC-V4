--!strict
local function getscripthash(scriptInstance: BaseScript?): string?
	assert(
		typeof(scriptInstance) == "Instance" and scriptInstance:IsA("LuaSourceContainer"),
		"bad argument #1 to 'getscripthash' (LuaSourceContainer expected)"
	)

	local ok, result = pcall(function()
		return (scriptInstance :: any):GetHash()
	end)

	if not ok or result == nil then
		return nil
	end

	return tostring(result)
end

return getscripthash
