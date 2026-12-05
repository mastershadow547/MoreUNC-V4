--!strict

local B64_ALPHABET = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

local function encodeBase64Fallback(raw: buffer): string
	local len = buffer.len(raw)
	if len == 0 then
		return ""
	end

	local parts: { string } = table.create((len + 2) // 3)
	local idx = 0

	while idx + 2 < len do
		local b0 = buffer.readu8(raw, idx)
		local b1 = buffer.readu8(raw, idx + 1)
		local b2 = buffer.readu8(raw, idx + 2)
		local n = bit32.bor(bit32.lshift(b0, 16), bit32.lshift(b1, 8), b2)

		table.insert(parts, string.sub(B64_ALPHABET, bit32.rshift(n, 18) + 1, bit32.rshift(n, 18) + 1))
		table.insert(
			parts,
			string.sub(B64_ALPHABET, bit32.band(bit32.rshift(n, 12), 0x3F) + 1, bit32.band(bit32.rshift(n, 12), 0x3F) + 1)
		)
		table.insert(
			parts,
			string.sub(B64_ALPHABET, bit32.band(bit32.rshift(n, 6), 0x3F) + 1, bit32.band(bit32.rshift(n, 6), 0x3F) + 1)
		)
		table.insert(parts, string.sub(B64_ALPHABET, bit32.band(n, 0x3F) + 1, bit32.band(n, 0x3F) + 1))
		idx += 3
	end

	local rem = len - idx
	if rem == 1 then
		local b0 = buffer.readu8(raw, idx)
		local n = bit32.lshift(b0, 16)
		table.insert(parts, string.sub(B64_ALPHABET, bit32.rshift(n, 18) + 1, bit32.rshift(n, 18) + 1))
		table.insert(
			parts,
			string.sub(B64_ALPHABET, bit32.band(bit32.rshift(n, 12), 0x3F) + 1, bit32.band(bit32.rshift(n, 12), 0x3F) + 1)
		)
		table.insert(parts, "==")
	elseif rem == 2 then
		local b0 = buffer.readu8(raw, idx)
		local b1 = buffer.readu8(raw, idx + 1)
		local n = bit32.bor(bit32.lshift(b0, 16), bit32.lshift(b1, 8))
		table.insert(parts, string.sub(B64_ALPHABET, bit32.rshift(n, 18) + 1, bit32.rshift(n, 18) + 1))
		table.insert(
			parts,
			string.sub(B64_ALPHABET, bit32.band(bit32.rshift(n, 12), 0x3F) + 1, bit32.band(bit32.rshift(n, 12), 0x3F) + 1)
		)
		table.insert(
			parts,
			string.sub(B64_ALPHABET, bit32.band(bit32.rshift(n, 6), 0x3F) + 1, bit32.band(bit32.rshift(n, 6), 0x3F) + 1)
		)
		table.insert(parts, "=")
	end

	return table.concat(parts)
end

function generatekey(keylength: number?): string
	local size = if keylength == nil then 32 else keylength
	if type(size) ~= "number" or size < 1 or size > 1048576 or size ~= math.floor(size) then
		error(`crypt.generatekey: keylength must be an integer between 1 and 1048576, got {tostring(keylength)}`, 2)
	end

	local raw = buffer.create(size)
	local rng = Random.new()
	for i = 0, size - 1 do
		buffer.writeu8(raw, i, rng:NextInteger(0, 255))
	end

	if base64_encode and base64_encode == "function" then
		return base64_encode(buffer.tostring(raw))
	end

	return encodeBase64Fallback(raw)
end

return generatekey