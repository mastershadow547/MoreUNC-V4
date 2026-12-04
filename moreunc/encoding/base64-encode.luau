--!strict
local EncodingService = game:GetService("EncodingService")

local function base64encode(data: string): string
	return buffer.tostring(EncodingService:Base64Encode(buffer.fromstring(data)))
end
