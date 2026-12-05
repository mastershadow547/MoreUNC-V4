--!strict

local VirtualInputManager = game:GetService("VirtualInputManager")

local Keycodes = require("../input-functions/keycodes")

local ResolveKeyCode = require("./resolve")

local function keytap(keycode: number): ()
	local key = ResolveKeyCode(keycode)
	if not isrbxactive() then
		return
	end
	VirtualInputManager:SendKeyEvent(true, key, false, nil)
	task.wait()
	VirtualInputManager:SendKeyEvent(false, key, false, nil) -- always release
end

-- Example usage:
-- task.wait(1) -- Give the user time to put roblox in focus.
-- local H_KEYCODE = 0x48
-- keytap(H_KEYCODE)

return keytap
