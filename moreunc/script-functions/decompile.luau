--!strict

local HttpService = game:GetService("HttpService")

local DECOMPILE_ENDPOINT = "https://api.lua.expert/v1/decompile"

type anyFunc = (...any) -> ...any
type DecompileTarget = anyFunc | LuaSourceContainer | string

local function IsValidTarget(target: any): boolean
	local targetType = typeof(target)
	if targetType == "function" or targetType == "string" then
		return true
	end
	if targetType == "Instance" then
		return (target :: Instance):IsA("LuaSourceContainer")
	end
	return false
end

local function ExtractBytecode(target: DecompileTarget): string
	if typeof(target) == "string" then
		return target
	end

	local rawDump: any = (getscriptbytecode :: any) or (dumpbytecode :: any)
	if type(rawDump) ~= "function" then
		error("No bytecode dumper available ('getscriptbytecode' / 'dumpbytecode' is missing)", 3)
	end

	local dumpFn = rawDump :: (any) -> any
	local ok, bytecode = pcall(dumpFn, target)
	if not ok or type(bytecode) ~= "string" or bytecode == "" then
		error(`Failed to dump bytecode for {typeof(target)}: {tostring(bytecode)}`, 3)
	end

	return bytecode
end

local function SendDecompileRequest(encodedScript: string): string
	local payload = HttpService:JSONEncode({
		script = encodedScript,
	})

	local httpTable = rawget(_G, "http") or http
	local rawReq: any = request or (type(httpTable) == "table" and (httpTable :: any).request) or http_request

	if type(rawReq) == "function" then
		local reqFn = rawReq :: (
			opts: {
				Url: string,
				Method: string,
				Headers: { [string]: string },
				Body: string,
			}
		) -> {
			Success: boolean?,
			StatusCode: number?,
			StatusMessage: string?,
			Body: string?,
		}

		local response = reqFn({
			Url = DECOMPILE_ENDPOINT,
			Method = "POST",
			Headers = {
				["Content-Type"] = "application/json",
			},
			Body = payload,
		})

		if type(response) ~= "table" or response.Success ~= true then
			local code = if type(response) == "table" then tostring(response.StatusCode) else "0"
			local msg = if type(response) == "table" then tostring(response.StatusMessage) else "Invalid response"
			local body = if type(response) == "table" then tostring(response.Body) else ""
			error(`Decompile request failed with HTTP {code} ({msg}): {body}`, 3)
		end

		return if type(response.Body) == "string" then response.Body else ""
	end

	local ok, result = pcall(function()
		return HttpService:RequestAsync({
			Url = DECOMPILE_ENDPOINT,
			Method = "POST",
			Headers = {
				["Content-Type"] = "application/json",
			},
			Body = payload,
		})
	end)

	if not ok then
		error(`Decompile HTTP request error: {tostring(result)}`, 3)
	end

	if not result.Success then
		error(`Decompile request failed with HTTP {result.StatusCode} ({result.StatusMessage}): {result.Body}`, 3)
	end

	return result.Body
end

local function decompile(target: DecompileTarget): string
	if not IsValidTarget(target) then
		error(
			`Invalid argument #1 to 'decompile' (function, LuaSourceContainer, or string expected, got {typeof(target)})`,
			2
		)
	end

	local bytecode = ExtractBytecode(target)
	local encoded = base64_encode(bytecode)
	return SendDecompileRequest(encoded)
end

return decompile
