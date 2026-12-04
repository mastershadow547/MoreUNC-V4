local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local success, clientId = pcall(function()
	return tostring(RbxAnalyticsService:GetClientId())
end)

local HWID = nil

if success and type(clientId) == "string" and clientId ~= "" and clientId ~= "nil" then
	HWID = clientId
end

local function gethwid(): string?
	return HWID -- if the hwid assigment in the if statment didnt succeed it just returns nil if it did then it returns the id
end
