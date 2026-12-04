local UGCValidationService = game:GetService("UGCValidationService")

local function gethiddenproperty(instance: Instance, propertyname: string): any
	local success, val = pcall(function()
		return UGCValidationService:GetPropertyValue(instance, propertyname)
	end)

	assert(success, "Invalid argument #2 to 'gethiddenproperty', property is not a valid member of Instance")

	return val
end
