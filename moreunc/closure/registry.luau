--!strict
local registry: { [any]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local M = {}

function M.mark<T>(fn: T): T
	registry[fn] = true
	return fn
end

function M.has(fn: any): boolean
	return registry[fn] == true
end

return M
