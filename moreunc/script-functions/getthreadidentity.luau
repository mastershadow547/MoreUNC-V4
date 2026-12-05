--!strict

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
		return Instance_new("Player")
	end,
	function()
		return game:GetService("CorePackages").Name
	end,
	function()
		return Instance_new("SurfaceAppearance").TexturePack
	end,
	function()
		local part = Instance_new("MeshPart")
		part.MeshId = ""
		return part
	end,
}

local function getthreadidentity(): number
	for i, check in checks do
		if not pcall(check) then
			return i - 1
		end
	end

	return 7
end

return getthreadidentity
