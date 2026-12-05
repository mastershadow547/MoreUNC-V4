--!strict

local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local function mousescroll(scroll: number): ()
	if type(scroll) ~= "number" then
		error(`scroll must be a number, got {typeof(scroll)}`, 2)
	end
	if scroll ~= scroll or math.abs(scroll) == math.huge then
		error("scroll must be finite", 2)
	end
	if scroll == 0 or not isrbxactive() then
		return
	end

	local pos = UserInputService:GetMouseLocation()
	local x, y = math.floor(pos.X), math.floor(pos.Y)
	local forward = scroll > 0
	for _ = 1, math.clamp(math.floor(math.abs(scroll)), 1, 1000) do
		if not isrbxactive() then
			return
		end
		VirtualInputManager:SendMouseWheelEvent(x, y, forward, nil)
	end
end

return mousescroll
