-- REVIEW: 29.09.2026
local ms_ProbeResult = {}

function ms_ProbeResult.known(value, kind, key, reason, details)
    local result = {
        known = true,
        value = value,
        kind = kind,
        key = key,
        reason = reason
    }
    for name, detail in pairs(details or {}) do
        result[name] = detail
    end
    return result
end

function ms_ProbeResult.unknown(reason, kind, key)
    return {
        known = false,
        value = nil,
        kind = kind,
        key = key,
        reason = reason
    }
end

return ms_ProbeResult
