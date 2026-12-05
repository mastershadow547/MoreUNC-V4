--!strict

local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")

function mouse2click(): ()
	if not (isrbxactive :: () -> boolean)() then
		return
	end

	local pos = UserInputService:GetMouseLocation()
	local x, y = math.floor(pos.X), math.floor(pos.Y)

	VirtualInputManager:SendMouseButtonEvent(x, y, 1, true, nil, 1)
	task.wait()
	if not (isrbxactive :: () -> boolean)() then
		return
	end
	VirtualInputManager:SendMouseButtonEvent(x, y, 1, false, nil, 1)
end

return mouse2click