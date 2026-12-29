-- REVIEW: 30.09.2026
local Config = require("config.Config")
local le_Random = require("logic.economy.le_Random")
local le_Twilight = require("logic.economy.le_Twilight")

local le_TwilightLight = {}

local function clamp(value, minimum, maximum)
    return math.max(minimum, math.min(maximum, value))
end

function le_TwilightLight.applyLossReduction(amount)
    local state = le_Twilight.getState()
    if not state.eligible or not le_Random.chance(Config.get("twilightLightSuppressionChance") or 0) then
        return amount, state
    end
    local suppression = clamp(tonumber(Config.get("twilightLightSuppressionAmount")) or 0, 0, amount)
    return math.max(0, amount - suppression), state
end

return le_TwilightLight
