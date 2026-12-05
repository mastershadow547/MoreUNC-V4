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
	local steps = math.floor(math.abs(scroll))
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
