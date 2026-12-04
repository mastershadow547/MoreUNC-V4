local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local function gethwid(): string
    return RbxAnalyticsService:GetClientId()
end
