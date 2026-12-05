--!strict

local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")

function mouse1click()
	if not isrbxactive() then
		return
	end
	local pos = UserInputService:GetMouseLocation()
	local x, y = math.floor(pos.X), math.floor(pos.Y)
	VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, nil, 1)
	task.wait()
	VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, nil, 1) -- no focus check
end

return mouse1click
