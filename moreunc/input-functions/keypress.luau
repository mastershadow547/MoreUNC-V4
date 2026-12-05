--!strict

local VirtualInputManager = game:GetService("VirtualInputManager")
local Keycodes = require("../input-functions/keycodes")

local state = require("./state")
local ResolveKeyCode = require("./resolve")

function keypress(keycode: number): ()
	local enumKeyCode = ResolveKeyCode(keycode)
	if not (isrbxactive :: () -> boolean)() then
		return
	end

	local isRepeated = state.heldKeys[keycode] == true
	state.heldKeys[keycode] = true
	VirtualInputManager:SendKeyEvent(true, enumKeyCode, isRepeated, nil)
end

return keypress
