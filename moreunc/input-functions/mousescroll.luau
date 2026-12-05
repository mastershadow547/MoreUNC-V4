--!strict

local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")

function mousescroll(scroll: number): ()
	if type(scroll) ~= "number" then
		error(`scroll must be a number, got {typeof(scroll)}`, 2)
	end

	if scroll == 0 then
		return
	end

	if not (isrbxactive :: () -> boolean)() then
		return
	end

	local pos = UserInputService:GetMouseLocation()
	local isForwardScroll = scroll > 0
	if scroll ~= scroll or math.abs(scroll) == math.huge then
		error("scroll must be finite", 2)
	end
	local steps = math.clamp(math.floor(math.abs(scroll)), 1, 1000)
	if steps < 1 then
		steps = 1
	end

	for _ = 1, steps do
		if not (isrbxactive :: () -> boolean)() then
			return
		end
		VirtualInputManager:SendMouseWheelEvent(pos.X, pos.Y, isForwardScroll, nil)
	end
end

return mousescroll
