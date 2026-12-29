-- REVIEW: 02.10.2026
local Player = require("Courage.Player")
local Config = require("config.Config")
local le_Progression = require("logic.economy.le_Progression")
local le_Twilight = require("logic.economy.le_Twilight")

local le_Scaling = {}

local function clamp(value, minimum, maximum)
    if value < minimum then
        return minimum
    end
    if value > maximum then
        return maximum
    end
    return value
end

local function readHeartValue(getter, label)
    local ok, value = pcall(getter)
    if not ok then
        return nil, "Could not read " .. label .. ": " .. tostring(value)
    end
    if type(value) ~= "number" or value ~= value or math.abs(value) == math.huge then
        return nil, "Invalid " .. label .. " value"
    end
    return value
end

local function unknownHeartState(reason)
    return {
        known = false,
        reason = reason,
        critical = false,
        remaining = nil,
        max = nil,
        missing = nil,
        lossMultiplier = 1,
        rewardMultiplier = 1
    }
end

local function getHeartDangerState()
    local hearts, heartsError = readHeartValue(Player.get_hearts, "current hearts")
    local maxHearts, maxHeartsError = readHeartValue(Player.get_max_hearts, "maximum hearts")
    if hearts == nil or maxHearts == nil then
        return unknownHeartState(heartsError or maxHeartsError)
    end
    local remaining = hearts / 4
    local maximum = math.max(1, math.floor(maxHearts / 5))
    remaining = clamp(remaining, 0, maximum)
    local missing = math.max(0, maximum - remaining)
    local thresholds = Config.get("criticalHeartThresholds") or {
        easy = 3,
        normal = 2,
        hard = 1
    }
    local threshold = thresholds[Config.getDifficulty()] or 2
    local critical = missing >= (Config.get("criticalMissingHearts") or 3) and remaining <= threshold
    if not critical then
        return {
            known = true,
            critical = false,
            remaining = remaining,
            max = maximum,
            missing = missing,
            lossMultiplier = 1,
            rewardMultiplier = 1
        }
    end
    local missingRatio = missing / maximum
    return {
        known = true,
        critical = true,
        remaining = remaining,
        max = maximum,
        missing = missing,
        lossMultiplier = 1 + missingRatio * (Config.get("criticalDamageMultiplier") or 1.5),
        rewardMultiplier = 1 + missingRatio * (Config.get("criticalRewardMultiplier") or 1.25)
    }
end

local function getEconomyScale()
    return {
        enemy = Config.get("enemyScalingMultiplier") or 1.0,
        player = Config.get("playerScalingMultiplier") or 1.0,
        shop = Config.get("shopPriceMultiplier") or 1.0,
        magicArmor = Config.get("magicArmorReduction") or 0.15
    }
end

local function getHeartScalingFactors()
    local maxHearts, reason = readHeartValue(Player.get_max_hearts, "maximum hearts")
    if maxHearts == nil then
        return {
            known = false,
            reason = reason,
            gain = 1.0,
            loss = 1.0,
            containers = nil
        }
    end
    local containers = math.max(1, math.floor(maxHearts / 5))
    local baseline = math.max(1, tonumber(Config.get("heartScalingBaselineContainers")) or 3)
    local extraContainers = math.max(0, containers - baseline)
    return {
        known = true,
        gain = 1.0 + extraContainers * (Config.get("heartGainScalingPerContainer") or 0),
        loss = 1.0 + extraContainers * (Config.get("heartLossScalingPerContainer") or 0),
        containers = containers
    }
end

local function composeFactor(base, progression, heart, danger)
    return 1.0 + (base - 1.0) + (progression - 1.0) + (heart - 1.0) + (danger - 1.0)
end

function le_Scaling.getDangerState()
    return getHeartDangerState()
end
function le_Scaling.getEconomyScale()
    return getEconomyScale()
end
function le_Scaling.getScalingDetails()
    local danger = getHeartDangerState()
    local economy = getEconomyScale()
    local progression = le_Progression.getFactors()
    local heart = getHeartScalingFactors()
    local twilight = le_Twilight.getState()
    local warnings = {}
    for _, warning in ipairs(progression.warnings or {}) do
        warnings[#warnings + 1] = warning
    end
    if not danger.known then
        warnings[#warnings + 1] = danger.reason
    end
    if not heart.known and heart.reason ~= danger.reason then
        warnings[#warnings + 1] = heart.reason
    end
    local base = 1.0 + ((economy.enemy or 1.0) - 1.0) + ((economy.player or 1.0) - 1.0)
    return {
        mode = "additive",
        containers = heart.containers,
        heartGainPerContainer = tonumber(Config.get("heartGainScalingPerContainer")) or 0,
        heartLossPerContainer = tonumber(Config.get("heartLossScalingPerContainer")) or 0,
        heartGain = heart.gain,
        heartLoss = heart.loss,
        progressionGain = progression.gain or 1.0,
        progressionLoss = progression.loss or 1.0,
        progressionReasons = progression.reasons or {},
        progressionWarnings = progression.warnings or {},
        warnings = warnings,
        progressionCategories = progression.categories or {},
        twilight = twilight,
        dangerGain = danger.rewardMultiplier or 1.0,
        dangerLoss = danger.lossMultiplier or 1.0,
        finalGain = composeFactor(base, progression.gain or 1.0, heart.gain, danger.rewardMultiplier or 1.0),
        finalLoss = composeFactor(base, progression.loss or 1.0, heart.loss, danger.lossMultiplier or 1.0)
    }
end

function le_Scaling.apply(amount, isGain)
    if amount == nil or amount == 0 then
        return amount
    end
    local details = le_Scaling.getScalingDetails()
    local factor = isGain and details.finalGain or details.finalLoss
    return math.max(1, math.floor((amount * factor) + 0.5))
end

return le_Scaling
