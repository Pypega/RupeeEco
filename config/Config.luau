-- REVIEW: 02.10.2026
local Storage = require("Petrichor.Storage")
local Logger = require("shared.Logger")
local ms_Save = require("state.ms_Save")
local mc_Difficulty = require("Constant.mc_Difficulty")
local mc_Economy = require("Constant.mc_Economy")
local mc_Combat = require("Constant.mc_Combat")
local mc_Progression = require("Constant.mc_Progression")
local mc_Events = require("Constant.mc_Events")

local Config = {}
Config.DIFFICULTIES = mc_Difficulty.names

local DEFAULTS = {
    devTools = false,
    diagnosticLogging = false,
    itemDiscoveryCoordinates = false,
    itemDiscoveryAutoExport = false,
    damageRupeeLossPerDamage = mc_Combat.damage.rupeeLossPerDamage,
    deathAtZeroRupees = mc_Combat.damage.deathAtZeroRupees,
    hitRewardAmount = mc_Economy.reward.hitRewardAmount,
    hitStatus0Chance = mc_Combat.hit.status0Chance,
    hitStatus1Chance = mc_Combat.hit.status1Chance,
    hitStatus2Chance = mc_Combat.hit.status2Chance,
    hitStatus2Rolls = mc_Combat.hit.status2Rolls,
    rollEventOdds = mc_Events.roll.eventOdds,
    rollGainAmount = mc_Economy.reward.rollGainAmount,
    rollLoseAmount = mc_Economy.penalty.rollLoseAmount,
    rollCrashLossChance = mc_Events.roll.crashLossChance,
    rollCrashLossAmount = mc_Economy.penalty.rollCrashLossAmount,
    newEventsLive = mc_Events.system.newEventsLive,
    enemyKillRewardChance = mc_Events.enemy.enemyKillRewardChance,
    enemyKillRewardAmount = mc_Economy.reward.enemyKillRewardAmount,
    shieldBlockRewardChance = mc_Events.enemy.shieldBlockRewardChance,
    shieldBlockRewardAmount = mc_Economy.reward.shieldBlockRewardAmount,
    parryWindowMs = mc_Combat.parry.windowMs,
    parryRewardChance = mc_Combat.parry.rewardChance,
    parryRewardAmount = mc_Combat.parry.rewardAmount,
    itemUseCostChance = mc_Economy.chance.itemUseCostChance,
    itemUseCostAmount = mc_Economy.penalty.itemUseCostAmount,
    movementEventOdds = mc_Events.movement.eventOdds,
    movementGainAmount = mc_Economy.reward.movementGainAmount,
    movementLoseAmount = mc_Economy.penalty.movementLoseAmount,
    playRupeeSound = mc_Events.system.playRupeeSound,
    discoveryEventBits = mc_Events.discovery.eventBits,
    discoveryEventRegisters = mc_Events.discovery.eventRegisters,
    eventBitSnapshotBytes = mc_Events.discovery.snapshotBytes,
    criticalMissingHearts = mc_Combat.damage.criticalMissingHearts,
    criticalDamageMultiplier = mc_Combat.damage.criticalDamageMultiplier,
    criticalRewardMultiplier = mc_Combat.damage.criticalRewardMultiplier,
    criticalHeartThresholds = mc_Combat.damage.criticalHeartThresholds,
    enemyScalingMultiplier = mc_Combat.damage.enemyScalingMultiplier,
    playerScalingMultiplier = mc_Combat.damage.playerScalingMultiplier,
    shopPriceMultiplier = mc_Economy.penalty.shopPriceMultiplier,
    magicArmorReduction = mc_Combat.damage.magicArmorReduction,
    progressionDungeonGainPerClear = mc_Progression.dungeon.gainPerClear,
    progressionDungeonLossPerClear = mc_Progression.dungeon.lossPerClear,
    progressionKeyItemGainPerItem = mc_Progression.keyItem.gainPerItem,
    progressionKeyItemLossPerItem = mc_Progression.keyItem.lossPerItem,
    progressionKeyItemFlags = mc_Progression.keyItem.flags,
    heartScalingBaselineContainers = mc_Progression.hearts.baselineContainers,
    heartGainScalingPerContainer = mc_Progression.hearts.gainScalingPerContainer,
    heartLossScalingPerContainer = mc_Progression.hearts.lossScalingPerContainer
}

local function cloneDynamic(value, path)
    if type(value) == "number" and (value ~= value or math.abs(value) == math.huge) then
        return nil, path .. " must be a finite number"
    end
    if type(value) ~= "table" then
        if type(value) == "nil" or type(value) == "function" or type(value) == "userdata" or type(value) == "thread" then
            return nil, path .. " has an unsupported value"
        end
        return value
    end

    local copy = {}
    for key, child in pairs(value) do
        if type(key) ~= "string" and (type(key) ~= "number" or key ~= key or math.abs(key) == math.huge) then
            return nil, path .. " has an invalid key"
        end
        local cloned, reason = cloneDynamic(child, path .. "." .. tostring(key))
        if reason then
            return nil, reason
        end
        copy[key] = cloned
    end
    return copy
end

local function cloneValidated(value, template, path)
    if type(value) ~= type(template) then
        return nil, path .. " must be a " .. type(template)
    end
    if type(template) == "number" then
        if value ~= value or math.abs(value) == math.huge then
            return nil, path .. " must be a finite number"
        end
        return value
    end
    if type(template) ~= "table" then
        return value
    end

    local templateArrayLength = #template
    local templateIsArray = templateArrayLength > 0
    if templateIsArray then
        local entryCount = 0
        local highestIndex = 0
        for key in pairs(value) do
            if type(key) ~= "number" or key < 1 or key % 1 ~= 0 then
                return nil, path .. " must be a dense array"
            end
            entryCount = entryCount + 1
            highestIndex = math.max(highestIndex, key)
        end
        if entryCount ~= highestIndex then
            return nil, path .. " must be a dense array"
        end

        local copy = {}
        for index, child in ipairs(value) do
            local cloned, reason = cloneValidated(child, template[1], path .. "[" .. tostring(index) .. "]")
            if reason then
                return nil, reason
            end
            copy[index] = cloned
        end
        return copy
    end

    local templateValue
    local templateKeyType
    for key, child in pairs(template) do
        templateValue = child
        templateKeyType = type(key)
        break
    end
    if not templateValue then
        return cloneDynamic(value, path)
    end

    local copy = {}
    for key, child in pairs(value) do
        if type(key) ~= templateKeyType then
            return nil, path .. " has an invalid key type"
        end
        local childTemplate = template[key] or templateValue
        local cloned, reason = cloneValidated(child, childTemplate, path .. "." .. tostring(key))
        if reason then
            return nil, reason
        end
        copy[key] = cloned
    end
    return copy
end

local function cloneOverrides(source)
    local copy = {}
    if type(source) ~= "table" then
        return copy
    end
    for key, value in pairs(source) do
        local template = DEFAULTS[key]
        if template ~= nil then
            local cloned, reason = cloneValidated(value, template, tostring(key))
            if reason then
                Logger.log("Ignored invalid setting override: " .. tostring(reason))
            else
                copy[key] = cloned
            end
        else
            Logger.log("Ignored unknown setting override: " .. tostring(key))
        end
    end
    return copy
end

local function cloneTable(value)
    local copy = {}
    for key, child in pairs(value) do
        if type(child) == "table" then
            copy[key] = cloneTable(child)
        else
            copy[key] = child
        end
    end
    return copy
end

local difficulty = "green"
local overrides = {}
local resolved = {}
local function makePreset(name)
    local preset = {}
    for key, value in pairs(DEFAULTS) do
        preset[key] = type(value) == "table" and cloneTable(value) or value
    end
    for key, value in pairs(mc_Difficulty.values[name] or {}) do
        preset[key] = type(value) == "table" and cloneTable(value) or value
    end
    return preset
end
local function rebuild()
    resolved = makePreset(difficulty)
    for key, value in pairs(overrides) do
        resolved[key] = type(value) == "table" and cloneTable(value) or value
    end
    if difficulty == "silver" then
        resolved.deathAtZeroRupees = true
    end
    Logger.setDebug(resolved.diagnosticLogging)
end
local function persist()
    Storage.store("settings", {
        difficulty = difficulty,
        overrides = cloneTable(overrides)
    })
    local save = ms_Save.active()
    if save then
        save.settings = {
            difficulty = difficulty,
            overrides = cloneTable(overrides)
        }
    end
    ms_Save.persist()
    Storage.save()
end
function Config.load()
    local saved = Storage.retrieve("settings")
    local activeSave = ms_Save.active()
    local source = activeSave and activeSave.settings or saved
    if type(source) == "table" then
        local savedDifficulty = source.difficulty
        if mc_Difficulty.values[savedDifficulty] then
            difficulty = savedDifficulty
        end
        if type(source.overrides) == "table" then
            overrides = cloneOverrides(source.overrides)
        else
            overrides = {}
        end
    else
        overrides = {}
    end
    rebuild()
    if activeSave and type(activeSave.settings) ~= "table" and type(saved) == "table" then
        activeSave.settings = {
            difficulty = difficulty,
            overrides = overrides
        }
        ms_Save.persist()
    end
    Logger.debug("Config loaded (difficulty: " .. difficulty .. ")")
end
function Config.get(key)
    local value = resolved[key]
    return type(value) == "table" and cloneTable(value) or value
end
function Config.set(key, value)
    local template = DEFAULTS[key]
    if template == nil then
        Logger.log("Config.set ignored unknown key: " .. tostring(key))
        return false
    end
    local cloned, reason = cloneValidated(value, template, tostring(key))
    if reason then
        Logger.log("Config.set rejected invalid value: " .. tostring(reason))
        return false
    end
    if difficulty == "silver" and key == "deathAtZeroRupees" and not cloned then
        Logger.log("Config.set rejected deathAtZeroRupees: required on silver difficulty")
        return false
    end
    overrides[key] = cloned
    rebuild()
    persist()
    Logger.debug("Config override: " .. key .. " = " .. tostring(value))
    return true
end
function Config.getDifficulty()
    return difficulty
end
function Config.setDifficulty(name)
    if not mc_Difficulty.values[name] then
        Logger.log("Unknown difficulty: " .. tostring(name));
        return
    end
    difficulty = name
    rebuild()
    persist()
    Logger.debug("Difficulty set to " .. name)
end
function Config.importFromSave(saveKey)
    local saved = ms_Save.getSave(saveKey)
    local settings = type(saved) == "table" and saved.settings or nil
    if type(settings) ~= "table" then
        Logger.log("Settings import skipped; no settings found for " .. tostring(saveKey));
        return false
    end
    local importedDifficulty = settings.difficulty
    if type(importedDifficulty) ~= "string" or not mc_Difficulty.values[importedDifficulty] then
        Logger.log("Settings import skipped; unknown difficulty for " .. tostring(saveKey));
        return false
    end
    local importedOverrides = cloneOverrides(settings.overrides)
    difficulty = importedDifficulty
    overrides = importedOverrides
    rebuild()
    persist()
    Logger.debug("Imported settings from " .. tostring(saveKey) .. " (difficulty: " .. difficulty .. ")")
    return true
end
function Config.snapshot()
    return cloneTable(resolved)
end

function Config.difficultyPresets()
    local presets = {}
    for _, name in ipairs(Config.DIFFICULTIES) do
        local preset = makePreset(name)
        local display = {}
        for key, value in pairs(preset) do
            if type(value) ~= "table" or key == "criticalHeartThresholds" then
                display[key] = value
            end
        end
        presets[name] = display
    end
    return presets
end

return Config
