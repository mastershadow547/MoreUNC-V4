--!strict

local VirtualInputManager = game:GetService("VirtualInputManager")

function mousemoverel(x: number, y: number): ()
	if type(x) ~= "number" then
		error(`x must be a number, got {typeof(x)}`, 2)
	end
	if type(y) ~= "number" then
		error(`y must be a number, got {typeof(y)}`, 2)
	end

	if x ~= x or y ~= y or math.abs(x) == math.huge or math.abs(y) == math.huge then
		error("x and y must be finite", 2)
	end

	if not (isrbxactive :: () -> boolean)() then
		return
	end

	local ok = pcall(function()
		VirtualInputManager:SendMouseMoveDeltaEvent(x, y, nil)
	end)
	if not ok then
		error("mousemoverel is not supported on this client", 2)
	end
end

return mousemoverel
