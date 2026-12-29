-- REVIEW: 02.10.2026
local Config = require("config.Config")
local ms_Game = require("state.ms_Game")

local le_Progression = {}
function le_Progression.getDungeonState()
    local count, reasons, warnings = 0, {}, {}
    for level = 0, 8 do
        local result = ms_Game.isBossCleared(level)
        if result.known and result.value then
            count = count + 1;
            reasons[#reasons + 1] = "Dungeon boss " .. tostring(level) .. " cleared"
        elseif not result.known then
            warnings[#warnings + 1] = "Dungeon boss " .. tostring(level) .. " state unavailable: " ..
                                          tostring(result.reason)
        end
    end
    return count, reasons, warnings
end
local function keyItemState()
    local count, reasons, warnings = 0, {}, {}
    local walletLevel = 0
    local walletMultiplier = 0
    local walletReason

    local function hasValue(value)
        return value == true or (type(value) == "number" and value > 0)
    end

    local function readDefinition(definition)
        if definition.itemChecks and #definition.itemChecks > 0 then
            if definition.CheckMode == "count" then
                local total = 0
                for _, itemCheck in ipairs(definition.itemChecks) do
                    local result = ms_Game.countItems(itemCheck)
                    if not result.known then
                        return result
                    end
                    total = total + result.value
                end
                return { known = true, value = total }
            end

            local unknown
            for _, itemCheck in ipairs(definition.itemChecks) do
                local result = ms_Game.hasItem(itemCheck)
                if result.known and result.value then
                    return result
                elseif not result.known then
                    unknown = result
                end
            end
            return unknown or { known = true, value = false }
        elseif definition.itemCheck and definition.itemCheck ~= "" then
            return ms_Game.hasItem(definition.itemCheck)
        elseif definition.flag then
            return ms_Game.isEventBit(definition.flag)
        end

        return { known = true, value = true }
    end

    for _, definition in ipairs(Config.get("progressionKeyItemFlags") or {}) do
        if definition.Active == nil or definition.Active == 1 then
            local result = readDefinition(definition)
            local fallbackName = definition.name or definition.itemCheck or "Key item"
            if definition.WalletLevel and definition.WalletLevel > 0 then
                if result.known and hasValue(result.value) and definition.WalletLevel > walletLevel then
                    walletLevel = definition.WalletLevel
                    walletMultiplier = definition.Multiplier or definition.WalletLevel
                    walletReason = definition.name or "Wallet"
                elseif not result.known then
                    warnings[#warnings + 1] = fallbackName .. " state unavailable: " .. tostring(result.reason)
                end
            elseif not result.known then
                warnings[#warnings + 1] = fallbackName .. " state unavailable: " .. tostring(result.reason)
            elseif hasValue(result.value) then
                local itemMultiplier = definition.Multiplier or 1
                local itemCount = type(result.value) == "number" and result.value or 1
                count = count + itemCount * itemMultiplier
                reasons[#reasons + 1] = itemCount > 1 and (fallbackName .. " x" .. tostring(itemCount)) or fallbackName
            end
        end
    end

    if walletMultiplier > 0 then
        count = count + walletMultiplier
        reasons[#reasons + 1] = walletReason .. " (level " .. tostring(walletLevel) .. ")"
    end

    return count, reasons, warnings
end
function le_Progression.getFactors()
    local dungeonCount, dungeonReasons, warnings = le_Progression.getDungeonState()
    local keyItemCount, keyItemReasons, keyItemWarnings = keyItemState()
    local dungeonGain = Config.get("progressionDungeonGainPerClear") or 0
    local dungeonLoss = Config.get("progressionDungeonLossPerClear") or 0
    local itemGain = Config.get("progressionKeyItemGainPerItem") or 0
    local itemLoss = Config.get("progressionKeyItemLossPerItem") or 0
    local reasons = {}
    for _, reason in ipairs(dungeonReasons) do
        reasons[#reasons + 1] = reason
    end
    for _, reason in ipairs(keyItemReasons) do
        reasons[#reasons + 1] = reason
    end
    for _, warning in ipairs(keyItemWarnings) do
        warnings[#warnings + 1] = warning
    end
    return {
        gain = 1 + dungeonCount * dungeonGain + keyItemCount * itemGain,
        loss = 1 + dungeonCount * dungeonLoss + keyItemCount * itemLoss,
        reasons = reasons,
        warnings = warnings,
        categories = {
            dungeons = {
                count = dungeonCount,
                gain = 1 + dungeonCount * dungeonGain,
                loss = 1 + dungeonCount * dungeonLoss
            },
            keyItems = {
                count = keyItemCount,
                gain = 1 + keyItemCount * itemGain,
                loss = 1 + keyItemCount * itemLoss
            }
        }
    }
end
return le_Progression
