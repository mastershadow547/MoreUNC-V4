--!strict

local VirtualInputManager = game:GetService("VirtualInputManager")

local Keycodes = require("../input-functions/keycodes")

local function ResolveKeyCode(keycode: number): Enum.KeyCode
	if type(keycode) ~= "number" then
		error(`keycode must be a number, got {typeof(keycode)}`, 3)
	end

	local name = Keycodes[keycode]
	if not name then
		error(`unsupported or invalid Windows Virtual-Key code: 0x{string.format("%X", keycode)}`, 3)
	end

	local enumItem = (Enum.KeyCode :: any)[name]
	if typeof(enumItem) ~= "EnumItem" then
		error(`Enum.KeyCode.{name} does not exist`, 3)
	end

	return enumItem :: Enum.KeyCode
end

function keytap(keycode: number): ()
	local enumKeyCode = ResolveKeyCode(keycode)
	if not (isrbxactive :: () -> boolean)() then
		return
	end

	VirtualInputManager:SendKeyEvent(true, enumKeyCode, false, nil)
	task.wait()
	if not (isrbxactive :: () -> boolean)() then
		return
	end
	VirtualInputManager:SendKeyEvent(false, enumKeyCode, false, nil)
end

-- Example usage:
-- task.wait(1) -- Give the user time to put roblox in focus.
-- local H_KEYCODE = 0x48
-- keytap(H_KEYCODE)

return keytap