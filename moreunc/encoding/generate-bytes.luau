--!strict

local rng = Random.new()

local function generatebytes(amount: number): string
	assert(amount <= 2 ^ 24, "Invalid argument #1 to 'generatebytes', size too large")
	if amount == 0 then
		return ""
	end
	local raw = buffer.create(amount)
	local i = 0
	while i + 2 <= amount do
		buffer.writeu16(raw, i, rng:NextInteger(0, 65535))
		i += 2
	end
	if i < amount then
		buffer.writeu8(raw, i, rng:NextInteger(0, 255))
	end
	return base64encode(buffer.tostring(raw))
end

return generatebytes
