-- REVIEW: 02.10.2026
local Logger = require("shared.Logger")

local le_Random = {}
local warnedInvalidInput = {}

local function isFiniteNumber(value)
    return type(value) == "number" and value == value and math.abs(value) ~= math.huge
end

local function warnInvalidInput(name, value, expectation)
    if warnedInvalidInput[name] then
        return
    end
    warnedInvalidInput[name] = true
    Logger.log("Invalid random " .. name .. " value " .. tostring(value) .. "; expected " .. expectation)
end

function le_Random.oneIn(odds)
    if not isFiniteNumber(odds) or odds < 1 or odds % 1 ~= 0 then
        warnInvalidInput("odds", odds, "a positive integer")
        return false
    end
    return math.random(odds) == 1
end

function le_Random.chance(percent)
    if not isFiniteNumber(percent) then
        warnInvalidInput("chance", percent, "a finite number")
        return false
    end
    return math.random(100) <= percent
end

function le_Random.coinFlip()
    return math.random(2) == 1
end

return le_Random
