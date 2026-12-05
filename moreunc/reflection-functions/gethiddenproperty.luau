--!strict

local ok, svc = pcall(game.GetService, game, "UGCValidationService")
local function gethiddenproperty(instance: Instance, propertyname: string): any
	assert(typeof(instance) == "Instance", "bad argument #1 to 'gethiddenproperty' (Instance expected)")
	assert(type(propertyname) == "string", "bad argument #2 to 'gethiddenproperty' (string expected)")
	assert(ok and svc, "UGCValidationService unavailable")
	local okRead, val = pcall(svc.GetPropertyValue, svc, instance, propertyname)
	assert(okRead, `failed to read property '{propertyname}' on {instance:GetFullName()}`)
	local isHidden = not pcall(function()
		return (instance :: any)[propertyname]
	end)
	return val, isHidden
end

return gethiddenproperty
