--!strict
local Keycodes = require("./keycodes")

local function resolveKeyCode(keycode: number): Enum.KeyCode
	if type(keycode) ~= "number" then
		error(`keycode must be a number, got {typeof(keycode)}`, 3)
	end
	local name = Keycodes[keycode]
	if not name then
		error(`unsupported or invalid Windows Virtual-Key code: 0x{string.format("%X", keycode)}`, 3)
	end
	local ok, item = pcall(function()
		return (Enum.KeyCode :: any)[name]
	end)
	if not ok or typeof(item) ~= "EnumItem" then
		error(`Enum.KeyCode.{name} does not exist`, 3)
	end
	return item :: Enum.KeyCode
end

return resolveKeyCode
