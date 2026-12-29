local Storage = require("Petrichor.Storage")
local Json = require("Petrichor.Json")
local Logger = require("shared.Logger")
local ItemNames = require("Constant.mc_ItemNames")
local ItemBaseline = require("state.ms_ItemBaseline")

local Export = {}
local manualCount = 0
local message

local function numberHex(value, width)
    if type(value) ~= "number" or value < 0 or value >= 4294967296.0 or value % 1 ~= 0 then return nil end
    local digits, hex = "0123456789ABCDEF", ""
    repeat
        local digit = value % 16
        hex = digits:sub(digit + 1, digit + 1) .. hex
        value = math.floor(value / 16)
    until value == 0
    return "0x" .. string.rep("0", math.max(0, width - #hex)) .. hex
end

local function addItemIdentity(target, prefix, item)
    if type(item) == "number" and item >= 0 and item < 255 and item % 1 == 0 then
        target[prefix .. "Hex"] = string.format("0x%02X", item)
        target[prefix .. "NativeName"] = ItemNames.nativeName(item)
    end
end

local function copyRecord(record, includeCoordinates)
    local copy = {}
    for key, value in pairs(record) do copy[key] = value end
    if copy.baselineObservationId and not ItemBaseline.hasObservation(record) then
        copy.baselineObservationId = nil
    end
    addItemIdentity(copy, "item", record.item)
    if type(record.details) == "table" then
        copy.details = {}
        for key, value in pairs(record.details) do copy.details[key] = value end
        addItemIdentity(copy.details, "configuredItem", record.details.configuredItem)
        addItemIdentity(copy.details, "presentationItem", record.details.presentationItem)
        copy.details.actorParamsHex = numberHex(record.details.actorParams, 8)
        copy.details.chestItemPathHex = numberHex(record.details.chestItemPath, 4)
        if type(record.details.eventPartners) == "table" then
            copy.details.eventPartners = {}
            for _, partner in ipairs(record.details.eventPartners) do
                local partnerCopy = {}
                for key, value in pairs(partner) do
                    if includeCoordinates or (key ~= "x" and key ~= "y" and key ~= "z") then
                        partnerCopy[key] = value
                    end
                end
                partnerCopy.actorParamsHex = numberHex(partner.actorParams, 8)
                partnerCopy.actorKeyHex = numberHex(partner.actorKey, 8)
                copy.details.eventPartners[#copy.details.eventPartners + 1] = partnerCopy
            end
        end
    end
    if not includeCoordinates then
        if type(record.location) == "table" then
            copy.location = {stage = record.location.stage, room = record.location.room}
        end
        if type(record.details) == "table" then
            copy.details.origin = nil
        end
    end
    local id = type(record.details) == "table" and record.details.checkId
    if id then copy.vanilla = ItemBaseline.get(id) end
    copy.vanillaCandidates = ItemBaseline.candidates(record)
    return copy
end

function Export.records(save, includeCoordinates)
    local result = {}
    local records = type(save) == "table" and type(save.discovery) == "table" and save.discovery.items
    if type(records) == "table" then
        for _, record in ipairs(records) do
            result[#result + 1] = copyRecord(record, includeCoordinates)
        end
    end
    return result
end

function Export.status()
    return message
end

function Export.write(records, includeCoordinates, sessionId, count, date)
    local ok, result = pcall(function()
        local items = {}
        local baselineList, baselineError = ItemBaseline.list()
        if not baselineList then error(baselineError) end
        for _, record in ipairs(records) do items[#items + 1] = copyRecord(record, includeCoordinates) end
        local content = Json.encode({
            schemaVersion = 1, exportedAt = os.date("%Y-%m-%d %H:%M:%S"), sessionId = sessionId,
            items = items, vanillaBaselines = baselineList
        })
        if type(content) ~= "string" then error("JSON encoder did not return text") end
        local base = string.format("%s_%s_%d", sessionId, date or os.date("%Y_%m_%d_%Hhh%Mmm%Sss"), count)
        local filename, suffix = base .. ".json", 1
        while Storage.read_file(filename) ~= nil do
            suffix = suffix + 1
            filename = base .. "_" .. suffix .. ".json"
        end
        if Storage.write_file(filename, content) == false then error("storage rejected the write") end
        if Storage.read_file(filename) ~= content then error("export verification failed") end
        return filename
    end)
    if not ok then
        message = "Item export failed: " .. tostring(result)
        Logger.log(message)
        return false
    end
    message = "Exported to mod storage: " .. result
    return true
end

function Export.resetSession()
    manualCount = 0
end

function Export.manual(save, includeCoordinates, sessionId)
    manualCount = manualCount + 1
    local records = type(save.discovery) == "table" and save.discovery.items or {}
    return Export.write(type(records) == "table" and records or {}, includeCoordinates, sessionId, manualCount)
end

return Export
