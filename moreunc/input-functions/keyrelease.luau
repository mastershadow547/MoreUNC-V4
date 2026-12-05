--!strict
local VirtualInputManager = game:GetService("VirtualInputManager")
local Keycodes = require("../input-functions/keycodes")

local heldKeys: { [number]: boolean } = {}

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

function keyrelease(keycode: number): ()
	local enumKeyCode = ResolveKeyCode(keycode)
	heldKeys[keycode] = nil

	if not (isrbxactive :: () -> boolean)() then
		return
	end

	VirtualInputManager:SendKeyEvent(false, enumKeyCode, false, nil)
end
