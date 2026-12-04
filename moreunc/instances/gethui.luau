--!strict

local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")

local cachedContainer: (BasePlayerGui | Folder | CoreGui)? = nil

local function resolveContainer(): BasePlayerGui | Folder | CoreGui
	local folder = Instance.new("Folder")
	folder.Name = "Main"

	local ok = pcall(function()
		folder.Parent = CoreGui
	end)

	if ok and folder.Parent == CoreGui then
		return folder
	end

	folder:Destroy()

	local localPlayer = Players.LocalPlayer
	if localPlayer then
		local playerGui = localPlayer:FindFirstChild("PlayerGui")
		if playerGui and playerGui:IsA("BasePlayerGui") then
			return playerGui
		end
	end

	return CoreGui
end

local function gethui(): BasePlayerGui | Folder | CoreGui
	if cachedContainer then
		return cachedContainer
	end

	local resolved = resolveContainer()
	cachedContainer = resolved
	return resolved
end
