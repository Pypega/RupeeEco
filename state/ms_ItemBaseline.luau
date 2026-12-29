local Save = require("state.ms_Save")
local ItemNames = require("Constant.mc_ItemNames")
local Storage = require("Petrichor.Storage")
local Json = require("Petrichor.Json")
local Logger = require("shared.Logger")

local Baseline = {}
local FILE = "vanilla-baselines.json"
local BACKUP = "vanilla-baselines.backup.json"
local data, fileContent
local status = "Vanilla baselines have not been loaded."

local function fail(message)
    status = message
    Logger.log(message)
    return false, message
end

local function same(a, b)
    if type(a) ~= type(b) then return false end
    if type(a) ~= "table" then return a == b end
    for key, value in pairs(a) do
        if not same(value, b[key]) then return false end
    end
    for key in pairs(b) do
        if a[key] == nil then return false end
    end
    return true
end

local function validate(value)
    if type(value) ~= "table" or value.schemaVersion ~= 1 or
        type(value.baselines) ~= "table" or type(value.observations) ~= "table" or
        type(value.nextObservationId) ~= "number" or value.nextObservationId < 0 or
        value.nextObservationId % 1 ~= 0 then return false end
    for key, entry in pairs(value.baselines) do
        if type(key) ~= "string" or type(entry) ~= "table" or entry.checkId ~= key or
            type(entry.configuredItem) ~= "number" or type(entry.grantedItem) ~= "number" then return false end
    end
    local ids, count = {}, 0
    for key, entry in pairs(value.observations) do
        if type(key) ~= "number" or key < 1 or key % 1 ~= 0 or
            type(entry) ~= "table" or type(entry.observationId) ~= "number" or
            entry.observationId < 1 or entry.observationId % 1 ~= 0 or
            entry.observationId > value.nextObservationId or ids[entry.observationId] or
            type(entry.grantedItem) ~= "number" or type(entry.source) ~= "string" then return false end
        ids[entry.observationId] = true
        count = count + 1
    end
    return count == #value.observations
end

local function writeFile(nextData)
    local ok, result = pcall(function()
        local content = Json.encode(nextData)
        if type(content) ~= "string" then error("JSON encoder did not return text") end
        if Storage.read_file(FILE) ~= fileContent then
            error("baseline file changed externally; restart before making changes")
        end
        if fileContent ~= nil then
            if Storage.write_file(BACKUP, fileContent) == false or Storage.read_file(BACKUP) ~= fileContent then
                error("could not verify the previous-file backup")
            end
        end
        if Storage.write_file(FILE, content) == false or Storage.read_file(FILE) ~= content then
            error("could not verify the baseline file; the previous version is in " .. BACKUP)
        end
        return content
    end)
    if not ok then return fail("Vanilla baseline storage failed: " .. tostring(result)) end
    data, fileContent, status = nextData, result, nil
    return true
end

function Baseline.load()
    if data then return true end
    local ok, content = pcall(Storage.read_file, FILE)
    if not ok then return fail("Could not read " .. FILE .. ": " .. tostring(content)) end
    local global = Save.global()
    local legacyBaselines = global.itemBaselines
    local legacyObservations = global.itemBaselineObservations
    local legacyNext = global.itemBaselineNextId
    if legacyBaselines == nil then legacyBaselines = {} end
    if legacyObservations == nil then legacyObservations = {} end
    if legacyNext == nil then legacyNext = 0 end
    local legacy = {
        schemaVersion = 1,
        baselines = legacyBaselines,
        observations = legacyObservations,
        nextObservationId = legacyNext
    }
    if not validate(legacy) then return fail("Legacy vanilla baseline data is invalid; it was not changed.") end
    local loaded
    if content ~= nil then
        if type(content) ~= "string" then return fail("Could not read " .. FILE .. ": invalid file content.") end
        local decodedOk, decoded = pcall(Json.decode, content)
        if not decodedOk or not validate(decoded) then
            return fail("Invalid " .. FILE .. "; existing data was not changed.")
        end
        loaded, fileContent = decoded, content
        for key, entry in pairs(legacy.baselines) do
            if not same(entry, loaded.baselines[key]) then
                return fail("Vanilla baseline migration conflict: both storage files contain different data.")
            end
        end
        local existing = {}
        for _, entry in ipairs(loaded.observations) do existing[entry.observationId] = entry end
        for _, entry in ipairs(legacy.observations) do
            if not same(entry, existing[entry.observationId]) then
                return fail("Vanilla baseline migration conflict: both storage files contain different data.")
            end
        end
        if legacy.nextObservationId > loaded.nextObservationId then
            return fail("Vanilla baseline migration conflict: both storage files contain different data.")
        end
        data, status = loaded, nil
    else
        fileContent = nil
        if not writeFile(legacy) then return false, status end
    end
    if global.itemBaselines ~= nil or global.itemBaselineObservations ~= nil or global.itemBaselineNextId ~= nil then
        local oldBaselines, oldObservations, oldNext =
            global.itemBaselines, global.itemBaselineObservations, global.itemBaselineNextId
        global.itemBaselines, global.itemBaselineObservations, global.itemBaselineNextId = nil, nil, nil
        local saved, err = pcall(Save.persist)
        if not saved or err == false then
            global.itemBaselines, global.itemBaselineObservations, global.itemBaselineNextId =
                oldBaselines, oldObservations, oldNext
            data = nil
            return fail("Vanilla baseline migration could not update save state: " .. tostring(err))
        end
    end
    return true
end

function Baseline.status()
    return status
end

local function copyData()
    local copy = {schemaVersion = 1, baselines = {}, observations = {}, nextObservationId = data.nextObservationId}
    for key, entry in pairs(data.baselines) do copy.baselines[key] = entry end
    for _, entry in ipairs(data.observations) do copy.observations[#copy.observations + 1] = entry end
    return copy
end

function Baseline.get(id)
    return data and data.baselines[id] or nil
end

function Baseline.list()
    if not data or status then return nil, status end
    local result = {}
    for _, entry in pairs(data.baselines) do result[#result + 1] = entry end
    table.sort(result, function(a, b) return a.checkId < b.checkId end)
    for _, entry in ipairs(data.observations) do result[#result + 1] = entry end
    return result
end

local function contextId(record)
    local loc, details = record.location, record.details
    if type(loc) ~= "table" or type(loc.stage) ~= "string" or loc.stage == "" or
        type(loc.room) ~= "number" or type(record.source) ~= "string" then return nil end
    details = type(details) == "table" and details or {}
    local parts = {"context", record.source, loc.stage, tostring(loc.room)}
    if type(details.flow) == "number" and type(details.node) == "number" then
        parts[#parts + 1] = "flow=" .. details.flow .. "," .. details.node
    end
    if type(details.itemBitNo) == "number" and details.itemBitNo >= 0 and details.itemBitNo < 127 then
        parts[#parts + 1] = "bit=" .. details.itemBitNo
    end
    if type(details.shopCursor) == "number" and details.shopCursor > 0 then
        parts[#parts + 1] = "shop=" .. details.shopCursor
    end
    local partners = {}
    if type(details.eventPartners) == "table" then
        for _, partner in ipairs(details.eventPartners) do
            if type(partner.profile) == "number" and type(partner.actorParams) == "number" then
                partners[#partners + 1] = tostring(partner.profile) .. "," .. tostring(partner.actorParams)
            end
        end
    end
    table.sort(partners)
    if #partners > 0 then parts[#parts + 1] = "actors=" .. table.concat(partners, ";") end
    return table.concat(parts, ":")
end

function Baseline.capture(record, provenance)
    if not data then return false, status end
    if type(record) ~= "table" or type(record.item) ~= "number" then
        return false, "Vanilla capture failed: invalid item record."
    end
    local details = type(record.details) == "table" and record.details or {}
    if record.source == "chest" and type(details.checkId) == "string" and
        type(details.configuredItem) == "number" then
        local existing = data.baselines[details.checkId]
        if existing and (existing.configuredItem ~= details.configuredItem or existing.grantedItem ~= record.item) then
            return false, "Vanilla capture refused: this check already has a different baseline."
        end
        if existing and status then return false, status end
        if not existing then
            local nextData = copyData()
            nextData.baselines[details.checkId] = {
                checkId = details.checkId, configuredItem = details.configuredItem,
                configuredName = ItemNames.name(details.configuredItem),
                grantedItem = record.item, grantedName = record.name,
                capturedAt = record.timestamp, provenance = provenance
            }
            if not writeFile(nextData) then return false, status end
        end
        return true
    end
    if Baseline.hasObservation(record) then
        return false, "Vanilla capture refused: this observation is already recorded."
    end
    local id = contextId(record)
    local loc = type(record.location) == "table" and record.location or {}
    local evidence = {}
    for _, key in ipairs({"flow", "node", "message", "messageNo", "currentMessageNo", "flowEventId",
        "itemBitNo", "requestedRoom", "presentationItem", "eventAtSource", "eventAtGrant",
        "actorType", "actorSetId", "actorParams", "chestFlag", "shopCursor"}) do
        evidence[key] = details[key]
    end
    if type(details.eventPartners) == "table" then
        evidence.eventPartners = {}
        for _, partner in ipairs(details.eventPartners) do
            local copy = {}
            for key, value in pairs(partner) do
                if key ~= "x" and key ~= "y" and key ~= "z" then copy[key] = value end
            end
            evidence.eventPartners[#evidence.eventPartners + 1] = copy
        end
    end
    local nextData = copyData()
    local nextId = nextData.nextObservationId + 1
    nextData.nextObservationId = nextId
    local observation = {
        observationId = nextId,
        contextId = id, matchQuality = id and "candidate" or "unmatched",
        source = record.source, location = {stage = loc.stage, room = loc.room},
        grantedItem = record.item, grantedName = record.name,
        configuredItem = details.configuredItem, configuredName = details.configuredName,
        capturedAt = record.timestamp, provenance = provenance, details = evidence
    }
    nextData.observations[#nextData.observations + 1] = observation
    if not writeFile(nextData) then return false, status end
    record.baselineObservationId = nextId
    return true
end

local function matchesRecord(record, observation)
    local loc = type(record.location) == "table" and record.location or {}
    local baselineLoc = type(observation.location) == "table" and observation.location or {}
    return observation.observationId == record.baselineObservationId and
        observation.grantedItem == record.item and observation.source == record.source and
        observation.capturedAt == record.timestamp and observation.contextId == contextId(record) and
        baselineLoc.stage == loc.stage and baselineLoc.room == loc.room
end

function Baseline.hasObservation(record)
    if not data or type(record) ~= "table" or type(record.baselineObservationId) ~= "number" then return false end
    for _, observation in ipairs(data.observations) do
        if matchesRecord(record, observation) then return true end
    end
    return false
end

function Baseline.remove(record)
    if not data then return false, status end
    if type(record) ~= "table" then return false, "Could not remove vanilla baseline: invalid record." end
    for i, observation in ipairs(data.observations) do
        if matchesRecord(record, observation) then
            local nextData = copyData()
            table.remove(nextData.observations, i)
            if not writeFile(nextData) then return false, status end
            record.baselineObservationId = nil
            return true
        end
    end
    local id = type(record.details) == "table" and record.details.checkId
    if id and data.baselines[id] then
        local nextData = copyData()
        nextData.baselines[id] = nil
        if not writeFile(nextData) then return false, status end
        return true
    end
    return false, "Could not remove vanilla baseline. Refresh and retry."
end

function Baseline.candidates(record)
    local id = contextId(record)
    if not id or not data then return nil end
    local result = {}
    for _, observation in ipairs(data.observations) do
        if observation.contextId == id then result[#result + 1] = observation end
    end
    return #result > 0 and result or nil
end

return Baseline
