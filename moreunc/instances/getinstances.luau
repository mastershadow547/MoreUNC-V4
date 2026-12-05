--!strict

local function getinstances(root: Instance?): { Instance }
	local r = root or game
	assert(typeof(r) == "Instance", "bad argument #1 to 'getinstances' (Instance expected)")
	return r:GetDescendants()
end

-- Example usage
-- for _, instance in getinstances() do
-- 	print(instance)
-- end

return getinstances
