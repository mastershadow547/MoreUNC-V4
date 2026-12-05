--!strict

local rng = Random.new()

local function generatebytes(amount: number): string
	assert(typeof(amount) == "number", `Invalid argument #1 to 'generatebytes', number expected, got {typeof(amount)}`)
	assert(amount >= 0 and amount == math.floor(amount), "Invalid argument #1 to 'generatebytes', non-negative integer expected")

	if amount == 0 then
		return base64encode("")
	end

	local raw = buffer.create(amount)
	for i = 0, amount - 1 do
		buffer.writeu8(raw, i, rng:NextInteger(0, 255))
	end

	return base64encode(buffer.tostring(raw))
end

return generatebytes