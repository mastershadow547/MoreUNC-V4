--!strict

local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")

function mouse1release(): ()
	if not (isrbxactive :: () -> boolean)() then
		return
	end

	local pos = UserInputService:GetMouseLocation()
	VirtualInputManager:SendMouseButtonEvent(math.floor(pos.X), math.floor(pos.Y), 0, false, nil, 1)
end

return mouse1release