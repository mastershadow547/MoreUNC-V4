--!strict
local EncodingService = game:GetService("EncodingService")

local function base64decode(data: string): string
	return buffer.tostring(EncodingService:Base64Decode(buffer.fromstring(data)))
end
