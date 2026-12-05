--!strict
local generatebytes = require("./generate-bytes")

local function generatekey(keylength: number?): string
	local size = if keylength == nil then 32 else keylength
	if type(size) ~= "number" or size < 1 or size > 1048576 or size ~= math.floor(size) then
		error(`crypt.generatekey: keylength must be an integer between 1 and 1048576, got {tostring(keylength)}`, 2)
	end
	return generatebytes(size)
end

return generatekey
