--!strict

local function getscripthash(script: BaseScript?): string?
	local target = assert(script, "getscripthash: script is nil")

	local success, result = pcall(target.GetHash, target)

	if not success then
		return nil
	end

	return tostring(result)
end
