--!strict

local function getfflag(fflag: string)
	assert(type(fflag) == "string", "bad argument #1 to 'getfflag' (string expected)")
	local name = fflag:gsub("^D?FFlag", ""):gsub("^D?FInt", ""):gsub("^D?FString", "")
	for _, method in { "GetFastFlag", "GetFastInt", "GetFastString" } do
		local ok, value = pcall(function()
			return (game :: any)[method](game, name)
		end)
		if ok then
			return value
		end
	end
	error("FFlag doesn't exist: " .. fflag, 2)
end

return getfflag
