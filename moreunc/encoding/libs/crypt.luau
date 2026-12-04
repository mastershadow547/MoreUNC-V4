--!strict
-- Crypt Library
-- Wraps HashLib with the Roblox-style crypt API:
--   base64encode / base64decode / hash / hmac / lz4compress / lz4decompress

local HashLib = require("../libs/hash-lib")

--------------------------------------------------------------------------------
-- Locals
--------------------------------------------------------------------------------
local byte, char, concat = string.byte, string.char, table.concat
local unpack_: (list: { number }, i: number?, j: number?) -> ...number = (table.unpack or unpack) :: any
local floor = math.floor
local band, rshift = bit32.band, bit32.rshift

local function bytesToString(bytes: { number }, length: number?): string
	local len = if length ~= nil then math.clamp(math.floor(length), 0, #bytes) else #bytes
	if len == 0 then
		return ""
	end

	local buf = buffer.create(len)
	for i = 0, len - 1 do
		buffer.writeu8(buf, i, bit32.band(bytes[i + 1] or 0, 0xFF))
	end

	return buffer.tostring(buf)
end

--------------------------------------------------------------------------------
-- LZ4 (block format) — compressor
--------------------------------------------------------------------------------
local function lz4_compress(src)
	local srcLen = #src
	if srcLen == 0 then
		return "\0"
	end

	local out, outLen = {}, 0
	local function put(b)
		outLen = outLen + 1
		out[outLen] = b
	end
	local function putLength(n)
		while n >= 255 do
			put(255)
			n = n - 255
		end
		put(n)
	end

	local dict = {}
	local anchor = 1
	local pos = 1
	local mfLimit = srcLen - 12
	local matchLimit = srcLen - 5

	while pos <= mfLimit do
		local a, b, c, d = byte(src, pos, pos + 3)
		local v = a + b * 256 + c * 65536 + d * 16777216
		local ref = dict[v]
		dict[v] = pos

		if ref and pos - ref <= 65535 then
			local len = 4
			local maxLen = matchLimit - pos + 1
			while len < maxLen and byte(src, ref + len) == byte(src, pos + len) do
				len = len + 1
			end

			local litLen = pos - anchor
			local matchCode = len - 4

			put((litLen < 15 and litLen or 15) * 16 + (matchCode < 15 and matchCode or 15))
			if litLen >= 15 then
				putLength(litLen - 15)
			end
			for i = anchor, pos - 1 do
				put(byte(src, i))
			end

			local offset = pos - ref
			put(offset % 256)
			put(floor(offset / 256))
			if matchCode >= 15 then
				putLength(matchCode - 15)
			end

			pos = pos + len
			anchor = pos
		else
			pos = pos + 1
		end
	end

	local litLen = srcLen - anchor + 1
	put((litLen < 15 and litLen or 15) * 16)
	if litLen >= 15 then
		putLength(litLen - 15)
	end
	for i = anchor, srcLen do
		put(byte(src, i))
	end

	return bytesToString(out, outLen)
end

--------------------------------------------------------------------------------
-- LZ4 (block format) — decompressor
--------------------------------------------------------------------------------
local function lz4_decompress(src, expectedLength)
	local srcLen = #src
	local out, outLen = {}, 0
	local pos = 1

	while pos <= srcLen do
		local token = byte(src, pos)
		pos = pos + 1

		local litLen = rshift(token, 4)
		if litLen == 15 then
			local b
			repeat
				b = byte(src, pos)
				pos = pos + 1
				litLen = litLen + b
			until b ~= 255
		end
		for i = 1, litLen do
			outLen = outLen + 1
			out[outLen] = byte(src, pos)
			pos = pos + 1
		end

		if pos > srcLen then
			break
		end

		local offset = byte(src, pos) + byte(src, pos + 1) * 256
		pos = pos + 2

		local matchLen = band(token, 15)
		if matchLen == 15 then
			local b
			repeat
				b = byte(src, pos)
				pos = pos + 1
				matchLen = matchLen + b
			until b ~= 255
		end
		matchLen = matchLen + 4

		local start = outLen - offset
		for i = 1, matchLen do
			out[outLen + i] = out[start + i]
		end
		outLen = outLen + matchLen
	end

	return bytesToString(out, outLen)
end

--------------------------------------------------------------------------------
-- Crypt API
--------------------------------------------------------------------------------
local crypt = {}

function crypt.base64encode(data)
	assert(type(data) == "string", "crypt.base64encode: data must be a string")
	return HashLib.base64_encode(data)
end

function crypt.base64decode(data)
	assert(type(data) == "string", "crypt.base64decode: data must be a string")
	local r = #data % 4
	if r ~= 0 then
		data = data .. string.rep("=", 4 - r)
	end
	return HashLib.base64_decode(data)
end

local HASH_ALGORITHMS = {
	md5 = HashLib.md5,
	sha1 = HashLib.sha1,
	sha224 = HashLib.sha224,
	sha256 = HashLib.sha256,
	sha384 = HashLib.sha384,
	sha512 = HashLib.sha512,
	["sha3-224"] = HashLib.sha3_224,
	["sha3-256"] = HashLib.sha3_256,
	["sha3-384"] = HashLib.sha3_384,
	["sha3-512"] = HashLib.sha3_512,
	blake2b = HashLib.blake2b,
	blake3 = HashLib.blake3,
}

local function normalizeAlgorithm(a)
	return (string.lower(a):gsub("_", "-"))
end

function crypt.hash(data, algorithm)
	assert(type(data) == "string", "crypt.hash: data must be a string")
	assert(type(algorithm) == "string", "crypt.hash: algorithm must be a string")
	local hasher = HASH_ALGORITHMS[normalizeAlgorithm(algorithm)]
	if not hasher then
		error("crypt.hash: unsupported algorithm '" .. algorithm .. "'", 2)
	end
	return hasher(data)
end

function crypt.hmac(key: string, data: string, algorithm: string): string
	assert(type(key) == "string", "crypt.hmac: key must be a string")
	assert(type(data) == "string", "crypt.hmac: data must be a string")
	assert(type(algorithm) == "string", "crypt.hmac: algorithm must be a string")

	local hasher = HASH_ALGORITHMS[normalizeAlgorithm(algorithm)]
	if not hasher then
		error("crypt.hmac: unsupported algorithm '" .. algorithm .. "'", 2)
	end

	return HashLib.hmac(hasher, key, data)
end

function crypt.lz4compress(data)
	assert(type(data) == "string", "crypt.lz4compress: data must be a string")
	return lz4_compress(data)
end

function crypt.lz4decompress(data, originalLength)
	assert(type(data) == "string", "crypt.lz4decompress: data must be a string")
	assert(type(originalLength) == "number", "crypt.lz4decompress: originalLength must be a number")
	return lz4_decompress(data, originalLength)
end

return crypt
