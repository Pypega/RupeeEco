-- REVIEW: 29.09.2026
local Save = require("Courage.Save")
local Mixin = require("Augment.Mixin")
local Logger = require("shared.Logger")
local ms_ProbeResult = require("state.ms_ProbeResult")
local lq_Registry = require("logic.quests.lq_Registry")

local ms_Game = {}
local loggedReadFailures = {}

local function isInteger(value)
    return type(value) == "number" and value % 1 == 0
end

local function logReadFailureOnce(key, message)
    if loggedReadFailures[key] then
        return
    end
    loggedReadFailures[key] = true
    Logger.log(message)
end

local function normalizeNativeReturn(value, kind)
    if kind == "boolean" then
        if type(value) == "boolean" then
            return value
        end
        -- native booleans may arrive as numeric 0 or 1
        if value == 0 or value == 1 then
            return value == 1
        end
        return nil
    end
    if type(value) == kind then
        return value
    end
    return nil
end

local function readNativeString(symbol, label, maxLength)
    local okPointer, pointer = pcall(function()
        return Mixin.call(symbol, {}, {})
    end)
    if not okPointer or not pointer then
        return ms_ProbeResult.unknown("Native string pointer unavailable", label, nil)
    end
    local bytes = {}
    -- read bytes until null terminator or max length | Safety check
    for offset = 0, maxLength - 1 do
        local okByte, byte = pcall(function()
            return Mixin.read(pointer, offset, "u8")
        end)
        if not okByte or type(byte) ~= "number" then
            return ms_ProbeResult.unknown("Native string read failed", label, nil)
        end
        if byte == 0 then
            return ms_ProbeResult.known(string.char(table.unpack(bytes)), label, nil, "Native string read")
        end
        bytes[#bytes + 1] = byte
    end
    return ms_ProbeResult.unknown("Native string was not null terminated", label, nil)
end

local function readNativeProbe(symbol, kind, key, label)
    if not isInteger(key) or key < 0 or key > 0xffff then
        return ms_ProbeResult.unknown(label .. " key must be an integer in the u16 range", label, key)
    end
    local ok, rawValue = pcall(function()
        return Mixin.call(symbol, {"u16"}, {key})
    end)
    local value = normalizeNativeReturn(rawValue, kind)
    if not ok or value == nil then
        local failureKey = "native:" .. label .. ":" .. tostring(key)
        logReadFailureOnce(failureKey, "Game state read unavailable: " .. label .. " " .. tostring(key) ..
            " error=" .. tostring(rawValue))
        return ms_ProbeResult.unknown(ok and "Native call returned no usable value" or "Native call raised an error",
            label, key)
    end
    return ms_ProbeResult.known(value, label, key, "Native read")
end

function ms_Game.isEventBit(flag)
    if not isInteger(flag) or flag < 0 or flag > 0xffff then
        return ms_ProbeResult.unknown("Event flag must be an integer in the u16 range", "event bit", flag)
    end
    local byteOffset = bit32.rshift(flag, 8)
    local mask = bit32.band(flag, 0xff)
    if mask == 0 then
        return ms_ProbeResult.unknown("Event flag mask is zero", "event bit", flag)
    end
    local baseOk, base = pcall(Save.event_bits)
    if not baseOk or not base then
        return ms_ProbeResult.unknown("Event-bit pointer unavailable", "event bit", flag)
    end
    local ok, byte = pcall(function()
        return Mixin.read(base, byteOffset, "u8")
    end)
    if not ok or type(byte) ~= "number" then
        local failureKey = "event-bit:" .. tostring(flag)
        logReadFailureOnce(failureKey, "Event-bit byte read unavailable: flag=" .. tostring(flag) ..
            " offset=" .. tostring(byteOffset))
        return ms_ProbeResult.unknown("Event-bit byte read failed", "event bit", flag)
    end
    return ms_ProbeResult.known(bit32.band(byte, mask) ~= 0, "event bit", flag, "Save.event_bits raw read", {
        byteOffset = byteOffset,
        mask = mask
    })
end

function ms_Game.hasItem(itemCheck)
    if type(itemCheck) ~= "string" or itemCheck == "" then
        return ms_ProbeResult.unknown("Item check symbol must be a non-empty string", "item", itemCheck)
    end
    local ok, rawValue = pcall(function()
        return Mixin.call(itemCheck, {}, {})
    end)
    local value = normalizeNativeReturn(rawValue, "boolean")
    if not ok or value == nil then
        logReadFailureOnce("item:" .. itemCheck, "Item ownership read unavailable: " .. itemCheck ..
            " error=" .. tostring(rawValue))
        return ms_ProbeResult.unknown(ok and "Native call returned no usable value" or "Native call raised an error",
            "item", itemCheck)
    end
    return ms_ProbeResult.known(value, "item", itemCheck, "Native item-get check")
end

function ms_Game.countItems(itemCheck)
    if type(itemCheck) ~= "string" or itemCheck == "" then
        return ms_ProbeResult.unknown("Item check symbol must be a non-empty string", "item count", itemCheck)
    end
    local ok, rawValue = pcall(function()
        return Mixin.call(itemCheck, {}, {})
    end)
    if not ok or type(rawValue) ~= "number" or rawValue % 1 ~= 0 or rawValue < 0 then
        logReadFailureOnce("item-count:" .. itemCheck, "Item count read unavailable: " .. itemCheck ..
            " error=" .. tostring(rawValue))
        return ms_ProbeResult.unknown(ok and "Native call returned no usable count" or "Native call raised an error",
            "item count", itemCheck)
    end
    return ms_ProbeResult.known(rawValue, "item count", itemCheck, "Native item count check")
end

function ms_Game.eventFlagMetadata(flag)
    return lq_Registry.eventFlagMetadata(flag)
end
function ms_Game.getEventRegister(register)
    return readNativeProbe("dComIfGs_getEventReg__FUs", "number", register, "event register")
end
function ms_Game.getPlayerName()
    return readNativeString("dComIfGs_getPlayerName", "player name", 32)
end
function ms_Game.isBossCleared(levelIndex)
    if not isInteger(levelIndex) or levelIndex < 0 then
        return ms_ProbeResult.unknown("Dungeon level must be a non-negative integer", "boss", levelIndex)
    end
    local ok, cleared = pcall(function()
        return Save.is_dungeon_boss_cleared(levelIndex)
    end)
    if not ok or type(cleared) ~= "boolean" then
        return ms_ProbeResult.unknown("Dungeon boss state read failed", "boss", levelIndex)
    end
    return ms_ProbeResult.known(cleared, "boss", levelIndex, "Courage.Save read")
end

return ms_Game
