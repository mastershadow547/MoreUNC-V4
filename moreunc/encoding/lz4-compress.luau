--!strict

local EncodingService = game:GetService("EncodingService")

local ALGORITHM = Enum.CompressionAlgorithm.Zstd
local DEFAULT_LEVEL = 1

local function lz4compress(data: string): string
	local compressed = EncodingService:CompressBuffer(buffer.fromstring(data), ALGORITHM, DEFAULT_LEVEL)
	return buffer.tostring(compressed)
end
