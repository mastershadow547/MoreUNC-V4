--!strict

local function getfpscap(): number?
	local fps = getfflag("TaskSchedulerTargetFps")
	if fps then
		return tonumber(fps)
	end
	return fps
end
