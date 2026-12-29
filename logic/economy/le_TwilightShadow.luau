-- REVIEW: 30.09.2026   
local Config = require("config.Config")
local le_Random = require("logic.economy.le_Random")
local le_Twilight = require("logic.economy.le_Twilight")

local le_TwilightShadow = {}

local function clamp(value, minimum, maximum)
    return math.max(minimum, math.min(maximum, value))
end

function le_TwilightShadow.applyGainReduction(amount)
    local state = le_Twilight.getState()
    if not state.eligible or not le_Random.chance(Config.get("twilightShadowLeakChance") or 0) then
        return amount, state
    end
    local leakage = clamp(tonumber(Config.get("twilightShadowLeakAmount")) or 0, 0, amount)
    return math.max(0, amount - leakage), state
end

return le_TwilightShadow
