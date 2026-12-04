--!strict

local VirtualInputManager = game:GetService("VirtualInputManager")

local Keycodes: { [number]: string } = {
	-- Letters
	[0x41] = "A",
	[0x42] = "B",
	[0x43] = "C",
	[0x44] = "D",
	[0x45] = "E",
	[0x46] = "F",
	[0x47] = "G",
	[0x48] = "H",
	[0x49] = "I",
	[0x4A] = "J",
	[0x4B] = "K",
	[0x4C] = "L",
	[0x4D] = "M",
	[0x4E] = "N",
	[0x4F] = "O",
	[0x50] = "P",
	[0x51] = "Q",
	[0x52] = "R",
	[0x53] = "S",
	[0x54] = "T",
	[0x55] = "U",
	[0x56] = "V",
	[0x57] = "W",
	[0x58] = "X",
	[0x59] = "Y",
	[0x5A] = "Z",

	-- Digits
	[0x30] = "Zero",
	[0x31] = "One",
	[0x32] = "Two",
	[0x33] = "Three",
	[0x34] = "Four",
	[0x35] = "Five",
	[0x36] = "Six",
	[0x37] = "Seven",
	[0x38] = "Eight",
	[0x39] = "Nine",

	-- Function keys
	[0x70] = "F1",
	[0x71] = "F2",
	[0x72] = "F3",
	[0x73] = "F4",
	[0x74] = "F5",
	[0x75] = "F6",
	[0x76] = "F7",
	[0x77] = "F8",
	[0x78] = "F9",
	[0x79] = "F10",
	[0x7A] = "F11",
	[0x7B] = "F12",

	-- Numpad
	[0x60] = "KeypadZero",
	[0x61] = "KeypadOne",
	[0x62] = "KeypadTwo",
	[0x63] = "KeypadThree",
	[0x64] = "KeypadFour",
	[0x65] = "KeypadFive",
	[0x66] = "KeypadSix",
	[0x67] = "KeypadSeven",
	[0x68] = "KeypadEight",
	[0x69] = "KeypadNine",
	[0x6A] = "KeypadMultiply",
	[0x6B] = "KeypadPlus",
	[0x6C] = "KeypadSeparator",
	[0x6D] = "KeypadMinus",
	[0x6E] = "KeypadPeriod",
	[0x6F] = "KeypadDivide",

	-- Modifiers (generic)
	[0x10] = "Shift",
	[0x11] = "Control",
	[0x12] = "Alt",
	[0xA0] = "LeftShift",
	[0xA1] = "RightShift",
	[0xA2] = "LeftControl",
	[0xA3] = "RightControl",
	[0xA4] = "LeftAlt",
	[0xA5] = "RightAlt",
	[0x5B] = "LeftSuper",
	[0x5C] = "RightSuper",

	-- Whitespace / editing
	[0x08] = "Backspace",
	[0x09] = "Tab",
	[0x0D] = "Return",
	[0x20] = "Space",
	[0x1B] = "Escape",
	[0x14] = "CapsLock",
	[0x2D] = "Insert",
	[0x2E] = "Delete",
	[0x13] = "Pause",
	[0x2C] = "PrintScreen",
	[0x90] = "NumLock",
	[0x91] = "ScrollLock",

	-- Navigation
	[0x24] = "Home",
	[0x23] = "End",
	[0x21] = "PageUp",
	[0x22] = "PageDown",
	[0x25] = "Left",
	[0x26] = "Up",
	[0x27] = "Right",
	[0x28] = "Down",

	-- Punctuation / symbols
	[0xBA] = "Semicolon",
	[0xBB] = "Equals",
	[0xBC] = "Comma",
	[0xBD] = "Minus",
	[0xBE] = "Period",
	[0xBF] = "Slash",
	[0xC0] = "Backquote",
	[0xDB] = "LeftBracket",
	[0xDC] = "Backslash",
	[0xDD] = "RightBracket",
	[0xDE] = "Quote",
	[0x5D] = "ContextMenu",
}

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
