--!strict
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local cachedHwid: string? = nil

local function gethwid(): string?
	if cachedHwid then
		return cachedHwid
	end

	local ok: boolean, clientId: unknown = pcall(function(): unknown
		return RbxAnalyticsService:GetClientId()
	end)

	if ok and type(clientId) == "string" and clientId ~= "" and clientId ~= "nil" then
		cachedHwid = clientId
		return cachedHwid
	end

	return nil
end

return gethwid