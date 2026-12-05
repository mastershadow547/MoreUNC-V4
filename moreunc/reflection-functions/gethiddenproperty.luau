--!strict
local UGCValidationService = game:GetService("UGCValidationService")

local function gethiddenproperty(instance: Instance, propertyname: string): any
	assert(typeof(instance) == "Instance", "bad argument #1 to 'gethiddenproperty' (Instance expected)")
	assert(type(propertyname) == "string", "bad argument #2 to 'gethiddenproperty' (string expected)")

	local ok: boolean, val: unknown = pcall(function(): unknown
		return UGCValidationService:GetPropertyValue(instance, propertyname)
	end)

	assert(ok, `failed to read hidden property '{propertyname}' on {instance:GetFullName()}`)
	return val
end
