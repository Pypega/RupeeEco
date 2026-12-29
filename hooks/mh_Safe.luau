-- REVIEW: 02.10.2026
local Hook = require("Augment.Hook")
local Logger = require("shared.Logger")

local mh_Safe = {}

function mh_Safe.try(symbol, phase, fn, signature)
    local ok, err = pcall(function()
        local builder = Hook[symbol:gsub("::", "_")]
        if signature then
            builder = builder:sig(signature)
        end
        builder[phase](builder, fn)
    end)
    if ok then
        Logger.debug("Hook registered: " .. symbol .. " (" .. phase .. ")")
    else
        Logger.log("Hook UNAVAILABLE: " .. symbol .. " - " .. tostring(err))
    end
    return ok
end

return mh_Safe
