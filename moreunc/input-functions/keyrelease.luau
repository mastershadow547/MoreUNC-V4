--!strict
local VirtualInputManager = game:GetService("VirtualInputManager")
local Keycodes = require("../input-functions/keycodes")

local state = require("./state")
local ResolveKeyCode = require("./resolve")

function keyrelease(keycode)
	local key = ResolveKeyCode(keycode)
	state.heldKeys[keycode] = nil
	VirtualInputManager:SendKeyEvent(false, key, false, nil)
end

return keyrelease
