-- REVIEW: 30.09.2026
-- TODO: Might need to revise as i am not sure if there are bugs here.
local Player = require("Courage.Player")
local Logger = require("shared.Logger")
local RupeeSound = require("shared.RupeeSound")
local RupeeChanges = require("ui.Rupee_Changes")
local le_Random = require("logic.economy.le_Random")
local ls_Stats = require("logic.stats.ls_Stats")
local le_Scaling = require("logic.economy.le_Scaling")
local le_Twilight = require("logic.economy.le_Twilight")
local le_TwilightShadow = require("logic.economy.le_TwilightShadow")
local le_TwilightLight = require("logic.economy.le_TwilightLight")

local le_Effects = {}

local function getCurrentRupeesSafely()
    local ok, value = pcall(function()
        return Player.get_rupees()
    end)
    if ok and type(value) == "number" and value == value and math.abs(value) ~= math.huge then
        return value
    end
    Logger.log("Current rupee balance could not be read.")
    return nil
end

local function applyRupeeDeltaSafely(delta)
    local current = getCurrentRupeesSafely()
    if current == nil then
        return false
    end
    local ok, reason = pcall(function()
        Player.set_rupees(math.max(0, current + delta))
    end)
    if not ok then
        Logger.log("Rupee adjustment failed: " .. tostring(reason))
        return false
    end
    local after = getCurrentRupeesSafely()
    if after ~= nil then
        RupeeChanges.record(current, after)
        RupeeSound.play(after - current)
    end
    return true
end

local function applyResolvedRupeeDelta(amount, source, isGain, baselineDelta, inverted)
    amount = le_Scaling.apply(amount, isGain)
    baselineDelta = baselineDelta or (isGain and amount or -amount)
    local twilight = {}
    if inverted then
        twilight[isGain and "invertedToGain" or "invertedToLoss"] = amount
    end
    if isGain then
        local beforeTwilight = amount
        amount = le_TwilightShadow.applyGainReduction(amount)
        twilight.gainSuppressed = beforeTwilight - amount
        if not applyRupeeDeltaSafely(amount) then
            return
        end
        ls_Stats.recordRupeeAction(source or "other:unknown", baselineDelta, amount, amount, twilight)
        if source then
            Logger.debug(source .. " granted " .. tostring(amount) .. " rupees.")
        else
            Logger.debug("Granted " .. tostring(amount) .. " rupees.")
        end
        return
    end

    local currentRupees = getCurrentRupeesSafely()
    if currentRupees == nil then
        return
    end
    local beforeTwilight = amount
    amount = le_TwilightLight.applyLossReduction(amount)
    twilight.lossPrevented = beforeTwilight - amount
    if not applyRupeeDeltaSafely(-amount) then
        return
    end
    ls_Stats.recordRupeeAction(source or "other:unknown", baselineDelta, -amount, -math.min(amount, currentRupees), twilight)
    if source then
        Logger.debug(source .. " lost " .. tostring(amount) .. " rupees.")
    else
        Logger.debug("Lost " .. tostring(amount) .. " rupees.")
    end
end

function le_Effects.gainRupees(amount, source)
    applyResolvedRupeeDelta(amount, source, true)
end

function le_Effects.loseRupees(amount, source)
    applyResolvedRupeeDelta(amount, source, false)
end

function le_Effects.tryRandomRupeeGainOrLoss(odds, gainAmount, loseAmount, source)
    if not le_Random.oneIn(odds) then
        return
    end
    source = source or ls_Stats.SOURCE.RANDOM_GENERIC
    local isGain = le_Random.coinFlip()
    local originalIsGain = isGain
    local originalAmount = isGain and gainAmount or loseAmount
    local baselineDelta = le_Scaling.apply(originalAmount, isGain) * (isGain and 1 or -1)
    local resolvedDelta
    isGain, resolvedDelta = le_Twilight.resolveRandom(isGain, isGain and gainAmount or loseAmount)
    applyResolvedRupeeDelta(resolvedDelta, source, isGain, baselineDelta, isGain ~= originalIsGain)
end

function le_Effects.tryRupeeLoss(chancePercent, amount, source)
    if le_Random.chance(chancePercent) then
        le_Effects.loseRupees(amount, source or ls_Stats.SOURCE.RANDOM_GENERIC)
    end
end

return le_Effects
