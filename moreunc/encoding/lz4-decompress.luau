--!strict

local EncodingService = game:GetService("EncodingService")

local ALGORITHM = Enum.CompressionAlgorithm.Zstd

local function lz4decompress(data: string): string
	local input = buffer.fromstring(data)
	local expectedSize = EncodingService:GetDecompressedBufferSize(input, ALGORITHM)
	if not expectedSize then
		warn("Invalid or corrupted compressed payload")
	end
	local decompressed = EncodingService:DecompressBuffer(input, ALGORITHM)
	return buffer.tostring(decompressed)
end
