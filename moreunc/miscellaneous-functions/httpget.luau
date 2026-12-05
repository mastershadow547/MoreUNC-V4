--!strict

local HttpService = game:GetService("HttpService")

type RequestFn = (
	options: {
		Url: string,
		Method: string,
		Body: string?,
		Headers: { [string]: string }?,
		Cookies: { [string]: string }?,
	}
) -> {
	Body: string,
	StatusCode: number,
	StatusMessage: string,
	Success: boolean,
	Headers: { [string]: string },
}

local function ResolveUrl(firstArg: any, secondArg: any): string
	if secondArg ~= nil then
		if type(secondArg) ~= "string" or secondArg == "" then
			error(`url must be a non-empty string, got {typeof(secondArg)}`, 3)
		end
		return secondArg
	end

	if type(firstArg) ~= "string" or firstArg == "" then
		error(`url must be a non-empty string, got {typeof(firstArg)}`, 3)
	end
	return firstArg
end

function httpget(selfOrUrl: any, url: string?): string
	local targetUrl = ResolveUrl(selfOrUrl, url)

	local reqFn = (request :: any) :: RequestFn?
	if type(reqFn) == "function" then
		local response = reqFn({
			Url = targetUrl,
			Method = "GET",
			Body = nil,
			Headers = nil,
			Cookies = nil,
		})
		if not response.Success then
			error(`httpget HTTP {response.StatusCode} ({response.StatusMessage}) for "{targetUrl}"`, 2)
		end
		return response.Body
	end

	local ok, body = pcall(function()
		return HttpService:GetAsync(targetUrl, false)
	end)
	if not ok then
		error(`httpget failed for "{targetUrl}": {tostring(body)}`, 2)
	end

	return body :: string
end

return httpget
