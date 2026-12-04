--!strict

--[[
    Not made by me took from MoreUncV3 in script blox credits to vxsty
]]

local Instance_new = Instance.new

local checks: { () -> ...any } = {
	function()
		return game.Name
	end,
	function()
		return game:GetService("CoreGui").Name
	end,
	function()
		return game.DataCost
	end,
	function()
		return Instance_new, "Player"
	end,
	function()
		return game:GetService("CorePackages").Name
	end,
	function()
		return Instance_new("SurfaceAppearance").TexturePack
	end,
	function()
		Instance_new("MeshPart").MeshId = ""
	end,
}

local function getthreadidentity(): number
	for i, check in checks do
		if not pcall(check) then
			return i - 1 -- Previous level because the current isnt available
		end
	end

	return 7
end
