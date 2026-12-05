--!strict
local UserInputService = game:GetService("UserInputService")
local isWindowFocused = true

UserInputService.WindowFocused:Connect(function()
    isWindowFocused = true
end)

UserInputService.WindowFocusReleased:Connect(function()
    isWindowFocused = false
end)

local function isrbxactive(): boolean
    return isWindowFocused
end

return isrbxactive