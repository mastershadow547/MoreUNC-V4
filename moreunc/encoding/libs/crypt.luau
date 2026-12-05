--!strict
-- Crypt Library
-- Wraps HashLib with the Roblox-style crypt API:
--   base64encode / base64decode / hash / hmac / lz4compress / lz4decompress

local HashLib = require("../libs/hash-lib")

--------------------------------------------------------------------------------
-- Locals
--------------------------------------------------------------------------------
local byte = string.byte
local band, rshift = bit32.band, bit32.rshift
local floor = math.floor

type HasherFn = (message: string?) -> any

local function bytesToString(bytes: { number }, length: number): string
	if length <= 0 then
		return ""
	end

	local buf = buffer.create(length)
	for i = 0, length - 1 do
		buffer.writeu8(buf, i, band(bytes[i + 1] or 0, 0xFF))
	end

	return buffer.tostring(buf)
end

--------------------------------------------------------------------------------
-- LZ4 (block format) — compressor
--------------------------------------------------------------------------------
local function lz4_compress(src: string): string
	local srcLen = #src
	if srcLen == 0 then
		return "\0"
	end

	local out: { number } = {}
	local outLen = 0

	local function put(b: number)
		outLen += 1
		out[outLen] = b
	end

	local function putLength(n: number)
		local rem = n
		while rem >= 255 do
			put(255)
			rem -= 255
		end
		put(rem)
	end

	local dict: { [number]: number } = {}
	local anchor = 1
	local pos = 1
	local mfLimit = srcLen - 12
	local matchLimit = srcLen - 5

	while pos <= mfLimit do
		local a, b, c, d = byte(src, pos, pos + 3)
		local v = a + b * 256 + c * 65536 + d * 16777216
		local ref = dict[v]
		dict[v] = pos

		if ref and (pos - ref) <= 65535 then
			local len = 4
			local maxLen = matchLimit - pos + 1
			while len < maxLen and byte(src, ref + len) == byte(src, pos + len) do
				len += 1
			end

			local litLen = pos - anchor
			local matchCode = len - 4

			put((if litLen < 15 then litLen else 15) * 16 + (if matchCode < 15 then matchCode else 15))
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

			pos += len
			anchor = pos
		else
			pos += 1
		end
	end

	local litLen = srcLen - anchor + 1
	put((if litLen < 15 then litLen else 15) * 16)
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
local function lz4_decompress(src: string, expectedLength: number?): string
	local srcLen = #src
	if srcLen == 0 then
		if expectedLength ~= nil and expectedLength ~= 0 then
			error(`LZ4 decompressed length mismatch: got 0, expected {expectedLength}`, 2)
		end
		return ""
	end

	local LIMIT = expectedLength or 67108864 -- 64 MB

	local out: { number } = {}
	local outLen = 0
	local pos = 1

	while pos <= srcLen do
		local token = byte(src, pos)
		pos += 1

		local litLen = rshift(token, 4)
		if litLen == 15 then
			local b: number
			repeat
				assert(pos <= srcLen, "corrupt LZ4 stream: unexpected end in literal length")
				b = byte(src, pos)
				pos += 1
				litLen += b
			until b ~= 255
		end

		assert(pos + litLen - 1 <= srcLen, "corrupt LZ4 stream: literal exceeds input")
		assert(outLen + litLen <= LIMIT, "LZ4 output exceeds limit")
		for _ = 1, litLen do
			outLen += 1
			out[outLen] = byte(src, pos)
			pos += 1
		end

		if pos > srcLen then
			break
		end

		assert(pos + 1 <= srcLen, "corrupt LZ4 stream: truncated match offset")
		local offset = byte(src, pos) + byte(src, pos + 1) * 256
		pos += 2

		assert(offset >= 1 and offset <= outLen, `corrupt LZ4 stream: invalid match offset {offset}`)

		local matchLen = band(token, 15)
		if matchLen == 15 then
			local b: number
			repeat
				assert(pos <= srcLen, "corrupt LZ4 stream: unexpected end in match length")
				b = byte(src, pos)
				pos += 1
				matchLen += b
			until b ~= 255
		end
		matchLen += 4
		assert(outLen + matchLen <= LIMIT, "LZ4 output exceeds limit")

		local start = outLen - offset
		for i = 1, matchLen do
			out[outLen + i] = out[start + i]
		end
		outLen += matchLen
	end

	if expectedLength ~= nil and outLen ~= expectedLength then
		error(`LZ4 decompressed length mismatch: got {outLen}, expected {expectedLength}`, 2)
	end

	return bytesToString(out, outLen)
end

--------------------------------------------------------------------------------
-- Crypt API
--------------------------------------------------------------------------------
local crypt = {}

function crypt.base64encode(data: string): string
	assert(type(data) == "string", "crypt.base64encode: data must be a string")
	return HashLib.base64_encode(data)
end

function crypt.base64decode(data: string): string
	assert(type(data) == "string", "crypt.base64decode: data must be a string")
	local s = data:gsub("%s+", "")
	s = s:gsub("%-", "+"):gsub("_", "/"):gsub("=+$", "")
	assert(not s:find("[^%w%+/]"), "crypt.base64decode: invalid character")
	assert(#s % 4 ~= 1, "crypt.base64decode: invalid length")
	s ..= string.rep("=", (4 - #s % 4) % 4)
	return HashLib.base64_decode(s)
end

local HASH_ALGORITHMS: { [string]: HasherFn } = {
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

local function normalizeAlgorithm(a: string): string
	return (string.lower(a):gsub("_", "-"))
end

function crypt.hash(data: string, algorithm: string): string
	assert(type(data) == "string", "crypt.hash: data must be a string")
	assert(type(algorithm) == "string", "crypt.hash: algorithm must be a string")
	local hasher = HASH_ALGORITHMS[normalizeAlgorithm(algorithm)]
	if not hasher then
		error(`crypt.hash: unsupported algorithm '{algorithm}'`, 2)
	end
	local ok, res = pcall(hasher, data)
	if not ok then
		error(`crypt.hash: '{algorithm}' failed: {res}`, 2)
	end
	return res
end

local ONE_SHOT_BLOCK: { [string]: number } = { blake2b = 128, blake3 = 64 }

local function hexToBin(hex: string): string
	return (hex:gsub("%x%x", function(h)
		return string.char(tonumber(h, 16) :: number)
	end))
end

local function hmacOneShot(hasher: HasherFn, blockSize: number, key: string, msg: string): string
	if #key > blockSize then
		key = hexToBin(hasher(key))
	end
	key ..= string.rep("\0", blockSize - #key)
	local ipad = key:gsub(".", function(c)
		return string.char(bit32.bxor(c:byte(), 0x36))
	end)
	local opad = key:gsub(".", function(c)
		return string.char(bit32.bxor(c:byte(), 0x5c))
	end)
	return hasher(opad .. hexToBin(hasher(ipad .. msg)))
end

function crypt.hmac(key: string, data: string, algorithm: string): string
	assert(type(key) == "string", "crypt.hmac: key must be a string")
	assert(type(data) == "string", "crypt.hmac: data must be a string")
	assert(type(algorithm) == "string", "crypt.hmac: algorithm must be a string")

	local hasher = HASH_ALGORITHMS[normalizeAlgorithm(algorithm)]
	if not hasher then
		error(`crypt.hmac: unsupported algorithm '{algorithm}'`, 2)
	end

	local algo = normalizeAlgorithm(algorithm)
	local block = ONE_SHOT_BLOCK[algo]
	if block then
		return hmacOneShot(hasher, block, key, data)
	end

	return HashLib.hmac(hasher, key, data)
end

function crypt.lz4compress(data: string): string
	assert(type(data) == "string", "crypt.lz4compress: data must be a string")
	return lz4_compress(data)
end

function crypt.lz4decompress(data: string, originalLength: number?): string
	assert(type(data) == "string", "crypt.lz4decompress: data must be a string")
	if originalLength ~= nil then
		assert(type(originalLength) == "number", "crypt.lz4decompress: originalLength must be a number")
		assert(
			originalLength >= 0 and floor(originalLength) == originalLength,
			"crypt.lz4decompress: originalLength must be a non-negative integer"
		)
	end
	return lz4_decompress(data, originalLength)
end

return crypt
