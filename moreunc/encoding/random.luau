--!strict

local rng = Random.new()

local function random(amount: number): string
	assert(typeof(amount) == "number", `Invalid argument #1 to 'random', number expected, got {typeof(amount)}`)
	assert(
		amount >= 0 and amount == math.floor(amount),
		"Invalid argument #1 to 'random', non-negative integer expected"
	)

	if amount == 0 then
		return ""
	end

	local raw = buffer.create(amount)
	for i = 0, amount - 1 do
		buffer.writeu8(raw, i, rng:NextInteger(0, 255))
	end

	return buffer.tostring(raw)
end


return random