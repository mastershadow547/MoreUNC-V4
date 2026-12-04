--!strict

local function getinstances(root: Instance?): { Instance }
	local rootInstance: Instance = root or game
	local cloneTable: { Instance } = {}
	local count: number = 0

	local function collect(parent: Instance)
		local children = parent:GetChildren()
		for i = 1, #children do
			local child = children[i]
			count += 1
			cloneTable[count] = child
			collect(child)
		end
	end

	collect(rootInstance)
	return cloneTable
end

-- Example usage
-- for _, instance in getinstances() do
-- 	print(instance)
-- end
