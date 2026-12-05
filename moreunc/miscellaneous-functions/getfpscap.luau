--!strict

local function getfpscap(): number?
	local ok: boolean, rawValue: unknown = pcall(function(): unknown
		return getfflag("TaskSchedulerTargetFps")
	end)

	if not ok or rawValue == nil then
		return nil
	end

	if typeof(rawValue) == "number" then
		return if rawValue > 0 then rawValue else nil
	end

	local numeric = tonumber(tostring(rawValue))
	if numeric and numeric > 0 then
		return numeric
	end

	return nil
end

return getfpscap