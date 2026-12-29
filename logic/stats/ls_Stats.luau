-- REVIEW: 02.10.2026
local ms_Save = require("state.ms_Save")
local Logger = require("shared.Logger")

local ls_Stats = {}
local dirty = false
local SCHEMA_VERSION = 4

local function isFiniteNumber(value)
    return type(value) == "number" and value == value and math.abs(value) ~= math.huge
end

local function cloneTable(value)
    local copy = {}
    for key, child in pairs(value) do
        copy[key] = type(child) == "table" and cloneTable(child) or child
    end
    return copy
end

local function isValidRupeeAmount(amount, operation)
    if not isFiniteNumber(amount) or amount < 0 then
        Logger.log("Ignored invalid rupee " .. operation .. " statistic amount: " .. tostring(amount))
        return false
    end
    return true
end

ls_Stats.SOURCE = {
    DEBUG = "debug",
    RANDOM_FRONT_ROLL = "random:front_roll",
    RANDOM_ROLL_CRASH = "random:roll_crash",
    RANDOM_MOVEMENT = "random:movement",
    RANDOM_GENERIC = "random:other",
    RANDOM_PICKPOCKET = "random:pickpocket",
    COMBAT_DAMAGE = "combat:damage",
    COMBAT_ENEMY_KILL = "combat:enemy_kill",
    COMBAT_HIT_STATUS_0 = "combat:hit_status_0",
    COMBAT_HIT_STATUS_1 = "combat:hit_status_1",
    COMBAT_HIT_STATUS_2 = "combat:hit_status_2",
    COMBAT_PARRY = "combat:parry",
    COMBAT_SHIELD_BLOCK = "combat:shield_block",
    ITEM_BOW = "item:bow",
    ITEM_BOOMERANG = "item:boomerang",
    ITEM_BOMB = "item:bomb",
    ITEM_CLAWSHOT = "item:clawshot",
    ITEM_BALL_AND_CHAIN = "item:ball_and_chain"
}

local SOURCE_INFO = {
    ["other:gambling"] = {group = "other", label = "Gambling chest"},
    [ls_Stats.SOURCE.RANDOM_PICKPOCKET] = {group = "random_event", label = "Pickpocket"},
    ["random:movement:swim"] = {group = "random_event", label = "Swim"},
    ["random:movement:wolf_swim"] = {group = "random_event", label = "Wolf swim"},
    ["random:movement:ladder_up"] = {group = "random_event", label = "Ladder climb"},
    ["random:movement:wall_catch"] = {group = "random_event", label = "Wall catch"},
    ["random:movement:horse_ride"] = {group = "random_event", label = "Horse ride"},
    ["item:bomb_arrow"] = {group = "item", label = "Bomb arrow"},
    ["item:slingshot"] = {group = "item", label = "Slingshot"},
    ["item:bottle"] = {group = "item", label = "Bottle"},
    ["item:fishing_rod"] = {group = "item", label = "Fishing rod"},
    ["item:spinner"] = {group = "item", label = "Spinner"},
    ["item:dominion_rod"] = {group = "item", label = "Dominion Rod"},
    ["item:lantern_refill"] = {group = "item", label = "Lantern refill"},
    [ls_Stats.SOURCE.DEBUG] = {
        group = "debug",
        label = "Debug"
    },
    [ls_Stats.SOURCE.RANDOM_FRONT_ROLL] = {
        group = "random_event",
        label = "Front roll"
    },
    [ls_Stats.SOURCE.RANDOM_ROLL_CRASH] = {
        group = "random_event",
        label = "Roll crash"
    },
    [ls_Stats.SOURCE.RANDOM_MOVEMENT] = {
        group = "random_event",
        label = "Movement event"
    },
    [ls_Stats.SOURCE.RANDOM_GENERIC] = {
        group = "random_event",
        label = "Other random event"
    },
    [ls_Stats.SOURCE.COMBAT_DAMAGE] = {
        group = "combat",
        label = "Damage taken"
    },
    [ls_Stats.SOURCE.COMBAT_ENEMY_KILL] = {
        group = "combat",
        label = "Enemy kill"
    },
    [ls_Stats.SOURCE.COMBAT_HIT_STATUS_0] = {
        group = "combat",
        label = "Hit status 0"
    },
    [ls_Stats.SOURCE.COMBAT_HIT_STATUS_1] = {
        group = "combat",
        label = "Hit status 1"
    },
    [ls_Stats.SOURCE.COMBAT_HIT_STATUS_2] = {
        group = "combat",
        label = "Hit status 2"
    },
    [ls_Stats.SOURCE.COMBAT_PARRY] = {
        group = "combat",
        label = "Parry"
    },
    [ls_Stats.SOURCE.COMBAT_SHIELD_BLOCK] = {
        group = "combat",
        label = "Shield block"
    },
    [ls_Stats.SOURCE.ITEM_BOW] = {
        group = "item",
        label = "Bow"
    },
    [ls_Stats.SOURCE.ITEM_BOOMERANG] = {
        group = "item",
        label = "Boomerang"
    },
    [ls_Stats.SOURCE.ITEM_BOMB] = {
        group = "item",
        label = "Bomb"
    },
    [ls_Stats.SOURCE.ITEM_CLAWSHOT] = {
        group = "item",
        label = "Clawshot"
    },
    [ls_Stats.SOURCE.ITEM_BALL_AND_CHAIN] = {
        group = "item",
        label = "Ball and Chain"
    }
}

local GROUP_INFO = {{
    id = "debug",
    label = "Debug"
}, {
    id = "random_event",
    label = "Random Event"
}, {
    id = "combat",
    label = "Combat"
}, {
    id = "quest",
    label = "Quest"
}, {
    id = "item",
    label = "Item"
}, {
    id = "other",
    label = "Other"
}}

local function sourceInfo(source)
    if SOURCE_INFO[source] then
        return SOURCE_INFO[source]
    end
    if type(source) == "string" and source:sub(1, 6) == "quest:" then
        return {
            group = "quest",
            label = source:sub(7)
        }
    end
    if type(source) == "string" and source:sub(1, 7) == "random:" then
        return {
            group = "random_event",
            label = source:sub(8)
        }
    end
    if type(source) == "string" and source:sub(1, 7) == "combat:" then
        return {
            group = "combat",
            label = source:sub(8)
        }
    end
    if type(source) == "string" and source:sub(1, 5) == "item:" then
        return {
            group = "item",
            label = source:sub(6)
        }
    end
    if type(source) == "string" and source:sub(1, 6) == "other:" then
        return {
            group = "other",
            label = source:sub(7)
        }
    end
    return {
        group = "other",
        label = tostring(source)
    }
end

local function otherSource(label)
    local safe = tostring(label):gsub("%s+", "_"):gsub("[^%w_%-]", "_")
    return "other:" .. (safe ~= "" and safe or "unknown")
end

function ls_Stats.normalizeSource(source)
    if type(source) == "string" then
        if SOURCE_INFO[source] or source:sub(1, 7) == "random:" or source:sub(1, 7) == "combat:" or source:sub(1, 5) ==
            "item:" or source:sub(1, 6) == "quest:" then
            return source
        end
    end
    return otherSource(source)
end

local function newStats()
    return {
        statsSchemaVersion = SCHEMA_VERSION,
        rupeesGained = 0,
        rupeesLost = 0,
        sourceTotals = {}
    }
end

local function addSource(stats, source, direction, amount)
    if type(amount) ~= "number" or amount == 0 then
        return
    end
    local info = sourceInfo(source)
    stats.sourceTotals[source] = stats.sourceTotals[source] or {
        group = info.group,
        label = info.label,
        gained = 0,
        lost = 0,
        reversed = 0
    }
    stats.sourceTotals[source][direction] = stats.sourceTotals[source][direction] + amount
end

local function normalize(value)
    if type(value) == "table" and value.statsSchemaVersion == SCHEMA_VERSION and type(value.sourceTotals) == "table" then
        return value, false
    end
    if type(value) == "table" and value.statsSchemaVersion == 3 and type(value.sourceTotals) == "table" then
        value.statsSchemaVersion = SCHEMA_VERSION
        value.hasLegacyTotals = true
        for _, totals in pairs(value.sourceTotals) do
            totals.finalGained = totals.gained or 0
            totals.finalLost = totals.lost or 0
        end
        return value, true
    end
    return newStats(), true
end

local fallbackStats = newStats()
local persist
local function activeStats()
    local save = ms_Save.active()
    if not save then
        return fallbackStats
    end
    local normalized, changed = normalize(save.stats)
    save.stats = normalized
    if changed then
        persist()
    end
    return save.stats
end
local function globalStats()
    local global = ms_Save.global()
    local normalized, changed = normalize(global.stats)
    global.stats = normalized
    if changed then
        persist()
    end
    return global.stats
end
persist = function()
    dirty = true
end
function ls_Stats.flush()
    if not dirty then
        return false
    end
    ms_Save.persist()
    dirty = false
    return true
end
function ls_Stats.load()
    local save = ms_Save.active()
    local global = ms_Save.global()
    if save then
        save.stats = normalize(save.stats)
    end
    global.stats = normalize(global.stats)
    ms_Save.persist()
    dirty = false
end
function ls_Stats.incrementCounter(key, amount)
    amount = amount == nil and 1 or amount
    if type(key) ~= "string" or key == "" or not isFiniteNumber(amount) or amount < 1 or amount % 1 ~= 0 then
        Logger.log("Ignored invalid statistic counter increment: key=" .. tostring(key) .. ", amount=" ..
                       tostring(amount))
        return false
    end
    local stats, global = activeStats(), globalStats()
    stats[key] = (stats[key] or 0) + amount
    global[key] = (global[key] or 0) + amount
    persist()
    return true
end
local TWILIGHT_EFFECTS = {"gainSuppressed", "lossPrevented", "invertedToGain", "invertedToLoss"}

function ls_Stats.recordRupeeAction(source, baselineDelta, resolvedDelta, actualDelta, twilight)
    if not isFiniteNumber(baselineDelta) or not isFiniteNumber(resolvedDelta) or not isFiniteNumber(actualDelta) then
        Logger.log("Ignored invalid rupee action statistic: " .. tostring(source))
        return false
    end
    for _, effect in ipairs(TWILIGHT_EFFECTS) do
        if twilight and twilight[effect] ~= nil and not isValidRupeeAmount(twilight[effect], effect) then
            return false
        end
    end
    local stats, global = activeStats(), globalStats()
    source = ls_Stats.normalizeSource(source)
    for _, target in ipairs({stats, global}) do
        local info = sourceInfo(source)
        target.sourceTotals[source] = target.sourceTotals[source] or {
            group = info.group, label = info.label, gained = 0, lost = 0, reversed = 0
        }
        local totals = target.sourceTotals[source]
        totals.actions = (totals.actions or 0) + 1
        target.rupeeActions = (target.rupeeActions or 0) + 1
        target.rupeesGained = target.rupeesGained + math.max(0, actualDelta)
        target.rupeesLost = target.rupeesLost + math.max(0, -actualDelta)
        totals.finalGained = (totals.finalGained or 0) + math.max(0, actualDelta)
        totals.finalLost = (totals.finalLost or 0) + math.max(0, -actualDelta)
        addSource(target, source, baselineDelta >= 0 and "gained" or "lost", math.abs(baselineDelta))
        local reversed = resolvedDelta - baselineDelta
        if reversed ~= 0 then
            totals.reversed = (totals.reversed or 0) + reversed
        end
        if twilight then
            for _, effect in ipairs(TWILIGHT_EFFECTS) do
                local amount = twilight[effect] or 0
                if amount > 0 then
                    totals.twilight = totals.twilight or {}
                    target.twilight = target.twilight or {}
                    for _, summary in ipairs({totals.twilight, target.twilight}) do
                        summary[effect] = (summary[effect] or 0) + amount
                        summary[effect .. "Count"] = (summary[effect .. "Count"] or 0) + 1
                    end
                end
            end
        end
    end
    persist()
    return true
end
function ls_Stats.recordGain(source, amount)
    if not isValidRupeeAmount(amount, "gain") then
        return false
    end
    return ls_Stats.recordRupeeAction(source, amount, amount, amount)
end
function ls_Stats.recordLoss(source, amount)
    if not isValidRupeeAmount(amount, "loss") then
        return false
    end
    return ls_Stats.recordRupeeAction(source, -amount, -amount, -amount)
end
function ls_Stats.questSource(questId)
    return "quest:" .. tostring(questId)
end
function ls_Stats.itemSource(itemName)
    local safe = tostring(itemName):lower():gsub("%s+", "_"):gsub("[^%w_%-]", "_")
    return "item:" .. safe
end
function ls_Stats.getSourceBreakdown(stats)
    local groups = {}
    local byGroup = {}
    for _, groupInfo in ipairs(GROUP_INFO) do
        local group = {
            id = groupInfo.id,
            label = groupInfo.label,
            gained = 0,
            lost = 0,
            reversed = 0,
            details = {}
        }
        groups[#groups + 1] = group
        byGroup[group.id] = group
    end
    local sourceIds = {}
    local sources = {}
    for source in pairs(SOURCE_INFO) do
        sources[source] = true
    end
    for source in pairs(stats.sourceTotals or {}) do
        sources[source] = true
    end
    for source in pairs(sources) do
        sourceIds[#sourceIds + 1] = source
    end
    table.sort(sourceIds)
    for _, source in ipairs(sourceIds) do
        local totals = (stats.sourceTotals or {})[source] or {}
        local info = sourceInfo(source)
        local group = byGroup[totals.group or info.group] or byGroup.other
        local detail = {
            id = source,
            label = totals.label or info.label,
            gained = totals.gained or 0,
            lost = totals.lost or 0,
            reversed = totals.reversed or 0,
            actions = totals.actions or 0,
            finalGained = totals.finalGained or 0,
            finalLost = totals.finalLost or 0,
            twilight = cloneTable(totals.twilight or {})
        }
        group.details[#group.details + 1] = detail
        group.gained = group.gained + detail.gained
        group.lost = group.lost + detail.lost
        group.reversed = group.reversed + detail.reversed
    end
    return groups
end
function ls_Stats.getAll()
    return cloneTable(activeStats())
end
function ls_Stats.reset()
    local save = ms_Save.active()
    if save then
        save.stats = newStats()
    else
        fallbackStats = newStats()
    end
    persist()
end
function ls_Stats.getGlobal()
    return cloneTable(globalStats())
end
function ls_Stats.resetGlobal()
    ms_Save.global().stats = newStats()
    persist()
end
return ls_Stats
