-- REVIEW: 29.09.2026
local Config = require("config.Config")
local ms_Save = require("state.ms_Save")
local ms_Discovery = require("state.ms_Discovery")
local ItemDiscovery = require("hooks.mh_ItemDiscovery")
local ItemExport = require("state.ms_ItemExport")
local ItemBaseline = require("state.ms_ItemBaseline")
local Logger = require("shared.Logger")

local Node_Discovery = {}
local MAX_CHECKPOINTS = 12
local itemMessage

local function selectedItem(data)
    local save = ms_Save.active()
    local items = save and type(save.discovery) == "table" and save.discovery.items
    if type(data) ~= "table" or type(data.index) ~= "number" or data.index % 1 ~= 0 or
        type(items) ~= "table" then return nil end
    local record = items[data.index]
    if type(record) ~= "table" or type(record.details) ~= "table" or
        record.details.checkId ~= data.checkId or
        (data.item ~= nil and record.item ~= data.item) or
        (data.source ~= nil and record.source ~= data.source) or
        record.timestamp ~= data.timestamp then return nil end
    return record
end

local function ensureDiscoveryState(save)
    if type(save) ~= "table" then
        return nil
    end
    if type(save.discovery) ~= "table" then
        save.discovery = {}
    end
    return save.discovery
end

local function captureDiscoveryCheckpoint(save, label)
    local discovery = ensureDiscoveryState(save)
    if not discovery then
        return nil
    end
    discovery.timeline = type(discovery.timeline) == "table" and discovery.timeline or {}
    local eventBits = ms_Discovery.captureRawEventBitSnapshot(Config.get("eventBitSnapshotBytes"))
    local probes = ms_Discovery.readConfiguredDiscoveryState(Config.get("discoveryEventBits"),
        Config.get("discoveryEventRegisters"))
    local previous = discovery.timeline[#discovery.timeline]
    local changes = ms_Discovery.analyzeEventBitSnapshotChanges(
        previous and previous.eventBits and previous.eventBits.bytes, eventBits.bytes)
    local timestamp = "unknown"
    pcall(function()
        timestamp = os.date("%Y-%m-%d %H:%M:%S")
    end)
    discovery.timeline[#discovery.timeline + 1] = {
        label = label,
        timestamp = timestamp,
        eventBits = eventBits,
        probes = probes,
        changes = changes
    }
    while #discovery.timeline > MAX_CHECKPOINTS do
        table.remove(discovery.timeline, 1)
    end
    return {
        eventBits = eventBits,
        probes = probes
    }
end

function Node_Discovery.getDiscoveryState(save)
    local discovery = type(save) == "table" and type(save.discovery) == "table" and save.discovery or {}
    local beforeEventBits = type(discovery.beforeEventBits) == "table" and discovery.beforeEventBits or nil
    local afterEventBits = type(discovery.afterEventBits) == "table" and discovery.afterEventBits or nil
    return {
        probes = ms_Discovery.readConfiguredDiscoveryState(Config.get("discoveryEventBits"),
            Config.get("discoveryEventRegisters")),
        before = type(discovery.before) == "table" and discovery.before or {},
        after = type(discovery.after) == "table" and discovery.after or {},
        eventBits = {
            size = Config.get("eventBitSnapshotBytes"),
            before = beforeEventBits,
            after = afterEventBits,
            changes = ms_Discovery.analyzeEventBitSnapshotChanges(beforeEventBits and beforeEventBits.bytes,
                afterEventBits and afterEventBits.bytes)
        },
        timeline = type(discovery.timeline) == "table" and discovery.timeline or {},
        items = ItemExport.records(save, Config.get("itemDiscoveryCoordinates") == true),
        itemStatus = ItemDiscovery.status(),
        itemMessage = itemMessage,
        itemBaselineMessage = ItemBaseline.status(),
        itemExportMessage = ItemExport.status(),
        itemCoordinates = Config.get("itemDiscoveryCoordinates") == true,
        itemAutoExport = Config.get("itemDiscoveryAutoExport") == true
    }
end

function Node_Discovery.register(on, pushState)
    on("captureDiscoveryBefore", function()
        local save = ms_Save.active()
        if save then
            local captured = captureDiscoveryCheckpoint(save, "Before")
            if captured then
                save.discovery.beforeEventBits = captured.eventBits
                save.discovery.before = captured.probes
                ms_Save.persist()
            end
        end
        pushState()
    end)
    on("captureDiscoveryAfter", function()
        local save = ms_Save.active()
        if save then
            local captured = captureDiscoveryCheckpoint(save, "After")
            if captured then
                save.discovery.afterEventBits = captured.eventBits
                save.discovery.after = captured.probes
                ms_Save.persist()
            end
        end
        pushState()
    end)
    on("captureDiscoveryCheckpoint", function()
        local save = ms_Save.active()
        if captureDiscoveryCheckpoint(save, "Checkpoint") then
            ms_Save.persist()
        end
        pushState()
    end)
    on("clearDiscovery", function()
        local save = ms_Save.active()
        if save then
            local discovery = ensureDiscoveryState(save)
            if discovery then
                discovery.before = nil
                discovery.after = nil
                discovery.beforeEventBits = nil
                discovery.afterEventBits = nil
                discovery.timeline = nil
                ms_Save.persist()
            end
        end
        pushState()
    end)
    on("clearItemDiscovery", function()
        ItemDiscovery.tick(0)
        local save = ms_Save.active()
        if save and type(save.discovery) == "table" then
            save.discovery.items = nil
            ms_Save.persist()
        end
        pushState()
    end)
    on("setItemDiscoveryOption", function(data)
        if type(data) ~= "table" or
            (data.key ~= "itemDiscoveryCoordinates" and data.key ~= "itemDiscoveryAutoExport") or
            type(data.value) ~= "boolean" or not Config.set(data.key, data.value) then
            itemMessage = "Could not update item discovery option."
            Logger.log(itemMessage)
        else
            itemMessage = nil
        end
        pushState()
    end)
    on("setVanillaCapture", function(data)
        if type(data) ~= "table" or not ItemDiscovery.setVanillaCapture(data.value) then
            itemMessage = "Could not change vanilla capture: an active save is required."
            Logger.log(itemMessage)
        else
            itemMessage = nil
        end
        pushState()
    end)
    on("captureVanillaItem", function(data)
        local record = selectedItem(data)
        local ok, message = ItemBaseline.capture(record, "user-confirmed vanilla")
        if ok then
            ms_Save.persist()
            itemMessage = "Vanilla capture saved. Non-chest matches are candidates only."
        else
            itemMessage = message
            Logger.log(message)
        end
        pushState()
    end)
    on("removeVanillaItem", function(data)
        local record = selectedItem(data)
        local ok, message = ItemBaseline.remove(record)
        if ok then
            ms_Save.persist()
            itemMessage = "Vanilla baseline removed."
        else
            itemMessage = message
            Logger.log(itemMessage)
        end
        pushState()
    end)
    on("exportItemDiscovery", function()
        ItemDiscovery.tick(0)
        local save = ms_Save.active()
        if not save then
            itemMessage = "Export failed: no active save."
            Logger.log(itemMessage)
        else
            itemMessage = nil
            ItemExport.manual(save, Config.get("itemDiscoveryCoordinates") == true, ItemDiscovery.sessionId())
        end
        pushState()
    end)
end

return Node_Discovery
