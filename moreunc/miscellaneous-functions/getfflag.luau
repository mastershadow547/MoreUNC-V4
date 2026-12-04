--!strict

local function getfflag(fflag: string)
    local name = (string.gsub(fflag, "^FFlag", "")) -- parentheses drop the substitution count

    local success, value = pcall(function()
        return game:GetFastFlag(name)
    end)

    assert(success, "FFlag doesn't exist: " .. fflag)
    return value
end