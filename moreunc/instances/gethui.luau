--!strict
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")

local cachedContainer: Instance? = nil

local function resolveContainer(): Instance
	local folder = Instance.new("Folder")
	folder.Name = tostring(HttpService:GenerateGUID(false))

	local ok = pcall(function()
		folder.Parent = CoreGui
	end)

	if ok and folder.Parent == CoreGui then
		return folder
	end

	folder:Destroy()

	local localPlayer = Players.LocalPlayer
	if localPlayer then
		local playerGui = localPlayer:WaitForChild("PlayerGui", 5)
		if playerGui and playerGui:IsA("BasePlayerGui") then
			return playerGui
		end
	end

	return CoreGui
end

local function gethui(): Instance
	if cachedContainer and cachedContainer.Parent ~= nil then
		return cachedContainer
	end

	local resolved = resolveContainer()
	cachedContainer = resolved
	return resolved
end

return gethui