--!strict
local getfflag = require("./getfflag")

local function getfpscap(): number
	local ok, v = pcall(getfflag, "TaskSchedulerTargetFps")
	local n = ok and tonumber(v) or nil
	return if n and n > 0 then n else 0
end

return getfpscap
