-- REVIEW: 28.09.2026
local Save = require("Courage.Save")
local Mixin = require("Augment.Mixin")
local ms_Game = require("state.ms_Game")
local ms_ProbeResult = require("state.ms_ProbeResult")
local Logger = require("shared.Logger")

local ms_Discovery = {}

function ms_Discovery.evaluateDiscoveryProbes(probes)
    local snapshot = {}
    for name, probe in pairs(probes or {}) do
        if probe.type == "event_bit" then
            snapshot[name] = ms_Game.isEventBit(probe.value)
        elseif probe.type == "event_register" then
            snapshot[name] = ms_Game.getEventRegister(probe.value)
        elseif probe.type == "boss" then
            snapshot[name] = ms_Game.isBossCleared(probe.value)
        else
            snapshot[name] = ms_ProbeResult.unknown("Unsupported probe type", tostring(probe.type), probe.value)
        end
    end
    return snapshot
end

function ms_Discovery.readConfiguredDiscoveryState(eventBits, eventRegisters)
    local probes = {}
    for name, value in pairs(eventBits or {}) do
        probes[name] = {
            type = "event_bit",
            value = value
        }
    end
    for name, value in pairs(eventRegisters or {}) do
        probes[name] = {
            type = "event_register",
            value = value
        }
    end
    return ms_Discovery.evaluateDiscoveryProbes(probes)
end

local function normalizeEventBitSnapshotSize(size)
    size = tonumber(size) or 0x200
    return math.max(1, math.min(math.floor(size), 0x1000))
end

function ms_Discovery.captureRawEventBitSnapshot(size)
    local base = Save.event_bits()
    if not base then
        return {
            known = false,
            bytes = nil,
            size = 0,
            reason = "Event-bit pointer unavailable"
        }
    end
    size = normalizeEventBitSnapshotSize(size)
    local parts = {}
    local ok = pcall(function()
        for offset = 0, size - 1 do
            parts[#parts + 1] = string.format("%02x", Mixin.read(base, offset, "u8"))
        end
    end)
    if not ok or #parts ~= size then
        Logger.log("Event-bit snapshot failed at " .. tostring(size) .. " bytes")
        return {
            known = false,
            bytes = nil,
            size = size,
            reason = "Event-bit byte read failed"
        }
    end
    return {
        known = true,
        bytes = table.concat(parts),
        size = size,
        reason = "Raw event-bit snapshot"
    }
end

function ms_Discovery.analyzeEventBitSnapshotChanges(before, after)
    if type(before) ~= "string" or type(after) ~= "string" then
        return {}
    end
    local changes = {}
    -- Compare only complete bytes in the shorter snapshot | trailing data is ignored.
    local size = math.min(#before, #after) / 2
    for offset = 0, size - 1 do
        local beforeByte = tonumber(before:sub(offset * 2 + 1, offset * 2 + 2), 16) or 0
        local afterByte = tonumber(after:sub(offset * 2 + 1, offset * 2 + 2), 16) or 0
        local changed = bit32.bxor(beforeByte, afterByte)
        if changed ~= 0 then
            local bits = {}
            for bit = 0, 7 do
                local bitMask = bit32.lshift(1, bit)
                if bit32.band(changed, bitMask) ~= 0 then
                    -- Packed event flags store the byte offset in the high byte and the bit mask in the low byte.
                    local packedValue = offset * 0x100 + bitMask
                    local packedResult = offset <= 0xff and ms_Game.isEventBit(packedValue) or nil
                    bits[#bits + 1] = {
                        bit = bit,
                        bitIndex = offset * 8 + bit,
                        packed = packedValue,
                        eventFlag = offset <= 0xff and packedValue or nil,
                        metadata = ms_Game.eventFlagMetadata(packedValue),
                        rawBeforeSet = bit32.band(beforeByte, bitMask) ~= 0,
                        rawAfterSet = bit32.band(afterByte, bitMask) ~= 0,
                        nativePacked = packedResult and packedResult.known and packedResult.value or nil
                    }
                end
            end
            changes[#changes + 1] = {
                offset = offset,
                before = beforeByte,
                after = afterByte,
                mask = changed,
                bits = bits
            }
        end
    end
    return changes
end
return ms_Discovery
