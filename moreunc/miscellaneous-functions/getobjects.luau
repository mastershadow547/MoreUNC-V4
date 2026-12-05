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

	local id = assetId:match("^rbxassetid://(%d+)$")

	assert(id, "invalid asset identifier")

	local identity = getthreadidentity()

	if identity >= NATIVE_THREAD_IDENTITY then
		return game:GetObjects(assetId)
	end

	local model = InsertService:LoadAsset(tonumber(id) :: number)
	local children = model:GetChildren()

	for _, child in children do
		child.Parent = nil
	end

	model:Destroy()

	return children
end

return getobjects