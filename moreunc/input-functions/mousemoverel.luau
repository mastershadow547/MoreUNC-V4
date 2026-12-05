--!strict

local VirtualInputManager = game:GetService("VirtualInputManager")

function mousemoverel(x: number, y: number): ()
	if type(x) ~= "number" then
		error(`x must be a number, got {typeof(x)}`, 2)
	end
	if type(y) ~= "number" then
		error(`y must be a number, got {typeof(y)}`, 2)
	end

	if not (isrbxactive :: () -> boolean)() then
		return
	end

	VirtualInputManager:SendMouseMoveDeltaEvent(x, y, nil)
end

return mousemoverel