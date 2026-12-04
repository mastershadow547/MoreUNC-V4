--!strict

local UserInputManager = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")

function mouse2release(): ()
	if not (isrbxactive :: () -> boolean)() then
		return
	end

	local pos = UserInputService:GetMouseLocation()
	VirtualInputManager:SendMouseButtonEvent(math.floor(pos.X), math.floor(pos.Y), 1, false, nil, 1)
end
