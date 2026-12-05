local env = (getgenv and getgenv()) or _G

local hasExecutor = false
if type(env.identifyexecutor) == "function" then
	local success, name, version = pcall(env.identifyexecutor)
	if success and name and version then
		hasExecutor = true
	end
end

if not hasExecutor then
	env.identifyexecutor = function(): (string, string)
		return "MoreUNCV4", "v1.0.0"
	end
end

-- already auto sets itself to global env so dont need return
