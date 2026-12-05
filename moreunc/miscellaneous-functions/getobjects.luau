--!strict

local InsertService = game:GetService("InsertService")

local NATIVE_THREAD_IDENTITY = 6

local function getobjects(selfOrAsset: any, asset: string?): { Instance }
	local assetId: string

	if asset == nil then
		assert(type(selfOrAsset) == "string", "bad argument #1 to 'getobjects' (string expected)")

		assetId = selfOrAsset
	else
		assert(type(asset) == "string", "bad argument #2 to 'getobjects' (string expected)")

		assetId = asset
	end

	local id = assetId:match("^rbxassetid://(%d+)$") or assetId:match("[?&]id=(%d+)") or assetId:match("^(%d+)$")
	assert(id, "invalid asset identifier")
	assetId = "rbxassetid://" .. id

	if getthreadidentity() >= NATIVE_THREAD_IDENTITY then
		local ok, res = pcall(function()
			return game:GetObjects(assetId)
		end)
		if ok then
			return res
		end
	end

	local ok, model = pcall(InsertService.LoadAsset, InsertService, tonumber(id) :: number)
	assert(ok, "failed to load asset: " .. tostring(model))
	local children = (model :: Model):GetChildren()
	for _, child in children do
		child.Parent = nil
	end
	(model :: Model):Destroy()
	return children
end

return getobjects
