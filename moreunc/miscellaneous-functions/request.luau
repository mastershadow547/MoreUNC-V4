--!strict

local HttpService = game:GetService("HttpService")

export type HttpRequest = {
	Url: string,
	Method: string,
	Body: string?,
	Headers: { [string]: string }?,
	Cookies: { [string]: string }?,
}

export type HttpResponse = {
	Body: string,
	StatusCode: number,
	StatusMessage: string,
	Success: boolean,
	Headers: { [string]: string },
}

local function BuildCookieHeader(cookies: { [string]: string }): string
	local parts: { string } = {}
	for name, value in cookies do
		table.insert(parts, `{name}={value}`)
	end
	return table.concat(parts, "; ")
end

local function MergeHeaders(baseHeaders: { [string]: string }?, cookies: { [string]: string }?): { [string]: string }?
	local merged: { [string]: string } = {}
	local hasAny = false

	if baseHeaders then
		for k, v in baseHeaders do
			merged[k] = v
			hasAny = true
		end
	end

	if cookies then
		local cookieStr = BuildCookieHeader(cookies)
		if cookieStr ~= "" then
			if merged["Cookie"] and merged["Cookie"] ~= "" then
				merged["Cookie"] = `{merged["Cookie"]}; {cookieStr}`
			else
				merged["Cookie"] = cookieStr
			end
			hasAny = true
		end
	end

	return if hasAny then merged else nil
end

local function request(options: HttpRequest): HttpResponse
	if type(options) ~= "table" then
		error(`options must be a table, got {typeof(options)}`, 2)
	end
	if type(options.Url) ~= "string" or options.Url == "" then
		error(`options.Url must be a non-empty string, got {typeof(options.Url)}`, 2)
	end
	if type(options.Method) ~= "string" or options.Method == "" then
		error(`options.Method must be a non-empty string, got {typeof(options.Method)}`, 2)
	end
	if options.Body ~= nil and type(options.Body) ~= "string" then
		error(`options.Body must be a string or nil, got {typeof(options.Body)}`, 2)
	end
	if options.Headers ~= nil and type(options.Headers) ~= "table" then
		error(`options.Headers must be a table or nil, got {typeof(options.Headers)}`, 2)
	end
	if options.Cookies ~= nil and type(options.Cookies) ~= "table" then
		error(`options.Cookies must be a table or nil, got {typeof(options.Cookies)}`, 2)
	end

	local headers = MergeHeaders(options.Headers, options.Cookies)
	local method = string.upper(options.Method)

	if method == "GET" or method == "HEAD" then
		options.Body = nil
	end

	local asyncOptions: { [string]: any } = {
		Url = options.Url,
		Method = method,
	}
	if options.Body ~= nil then
		asyncOptions.Body = options.Body
	end
	if headers ~= nil then
		asyncOptions.Headers = headers
	end

	local ok, rawResult = pcall(function()
		return HttpService:RequestAsync(asyncOptions :: any)
	end)

	if not ok then
		return {
			Body = "",
			StatusCode = 0,
			StatusMessage = tostring(rawResult),
			Success = false,
			Headers = {},
		}
	end

	local res = rawResult :: {
		Success: boolean?,
		StatusCode: number?,
		StatusMessage: string?,
		Body: string?,
		Headers: { [string]: string }?,
	}

	return {
		Body = if type(res.Body) == "string" then res.Body else "",
		StatusCode = if type(res.StatusCode) == "number" then res.StatusCode else 0,
		StatusMessage = if type(res.StatusMessage) == "string" then res.StatusMessage else "",
		Success = res.Success == true,
		Headers = if type(res.Headers) == "table" then res.Headers else {},
	}
end

return request
