-- REVIEW: 30.09.2026
local Player = require("Courage.Player")
local Config = require("config.Config")
local mc_Difficulty = require("Constant.mc_Difficulty")
local mc_Progression = require("Constant.mc_Progression")
local le_Progression = require("logic.economy.le_Progression")
local le_Random = require("logic.economy.le_Random")
local ms_Game = require("state.ms_Game")

local le_Twilight = {}
local CACHE_SECONDS = 0.5
local cachedState
local cachedAt = -math.huge

local difficultyRank = {}
for rank, name in ipairs(mc_Difficulty.names) do
    difficultyRank[name] = rank
end

local function isEligibleTwilightRandomness(current, greyHeartCount)
    return greyHeartCount > 0 and current <= greyHeartCount
end

local function readCurrentHearts()
    local ok, raw = pcall(Player.get_hearts)
    if not ok or type(raw) ~= "number" then
        return nil
    end
    return raw / 4
end

local function calculateState()
    local dungeonCount = le_Progression.getDungeonState()
    local difficulty = Config.getDifficulty()
    local rank = difficultyRank[difficulty] or 1
    local events = {}
    local eventCount = 0
    for _, definition in ipairs(mc_Progression.twilight.events or {}) do
        if rank >= (difficultyRank[definition.minimumDifficulty] or 1) then
            local result = ms_Game.isEventBit(definition.flag)
            events[#events + 1] = {
                id = definition.id,
                name = definition.name,
                known = result.known,
                completed = result.known and result.value == true or false,
                flag = definition.flag,
                minimumDifficulty = definition.minimumDifficulty
            }
            if result.known and result.value then
                eventCount = eventCount + 1
            end
        end
    end
    local greyHeartCount = dungeonCount + eventCount
    local current = readCurrentHearts()
    return {
        difficulty = difficulty,
        dungeonCount = dungeonCount,
        eventCount = eventCount,
        events = events,
        greyHeartCount = greyHeartCount,
        current = current,
        eligible = current ~= nil and isEligibleTwilightRandomness(current, greyHeartCount) or false
    }
end

function le_Twilight.getState()
    local now = os.clock()
    if cachedState and now - cachedAt < CACHE_SECONDS then
        return cachedState
    end
    cachedState = calculateState()
    cachedAt = now
    return cachedState
end

function le_Twilight.invalidate()
    cachedState = nil
    cachedAt = -math.huge
end

local function applyTwilightInversion(isGain, amount)
    local state = le_Twilight.getState()
    if not state.eligible or not le_Random.chance(Config.get("twilightInversionChance") or 0) then
        return isGain, amount, state
    end
    local inversionAmount = math.max(0, tonumber(Config.get("twilightInversionAmount")) or amount)
    return not isGain, inversionAmount, state
end

function le_Twilight.resolveRandom(isGain, amount)
    return applyTwilightInversion(isGain, amount)
end

return le_Twilight
