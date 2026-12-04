local function iscclosure(fn)
    return debug.info(fn, "s") == "[C]"
end
