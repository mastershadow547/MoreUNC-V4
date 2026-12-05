--!strict

local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")

function mouse2press(): ()
	if not (isrbxactive :: () -> boolean)() then
		return
	end

	local pos = UserInputService:GetMouseLocation()
	VirtualInputManager:SendMouseButtonEvent(math.floor(pos.X), math.floor(pos.Y), 1, true, nil, 1)
end

return mouse2press