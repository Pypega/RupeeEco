-- REVIEW: 29.09.2026
local UI = require("Courage.UI")
local Events = require("Petrichor.Events")
local Json = require("Petrichor.Json")
local Logger = require("shared.Logger")
local RupeeIcons = require("ui.RupeeIcons")
local Node_State = require("ui.Node_State")
local Node_Discovery = require("ui.Node_Discovery")
local Node_Debug = require("ui.Node_Debug")
local Node_Settings = require("ui.Node_Settings")
local Save = require("state.ms_Save")
local lq_Flags = require("logic.quests.lq_Flags")
local lq_Registry = require("logic.quests.lq_Registry")

local Bridge_Panel = {}
local MOD_ID = "idRupeeEco"
local activeTab = "intro"
local activeSettingsTab = "breakdown"
local difficultyIcons = {}
local pushPanelState
local payloadErrorLogged = false
local questSnapshot
local questSaveKey
local questCheckElapsed = 0
local panelWasShown = false
local QUEST_CHECK_INTERVAL = 0.25

local function logPayloadErrorOnce(message)
    if payloadErrorLogged then
        return
    end
    payloadErrorLogged = true
    Logger.log(message)
end

-- Event payloads may be absent, already decoded tables, or JSON-encoded tables.
local function decodeEventPayload(data)
    if data == nil or type(data) == "table" then
        return data
    end
    if type(data) == "string" then
        local ok, parsed = pcall(Json.decode, data)
        if not ok then
            logPayloadErrorOnce("Panel event payload JSON decode failed: " .. tostring(parsed))
            return nil
        end
        if parsed == nil or type(parsed) == "table" then
            return parsed
        end
        logPayloadErrorOnce("Panel event payload must decode to a table; got " .. type(parsed))
        return nil
    end
    logPayloadErrorOnce("Panel event payload must be a table or JSON string; got " .. type(data))
    return nil
end

local function onPanelEvent(action, handler)
    Events.on(MOD_ID .. ":" .. action, function(data)
        handler(decodeEventPayload(data))
    end)
end

function Bridge_Panel.init()
    pushPanelState = Node_State.createPanelStatePusher({
        getActiveTab = function()
            return activeTab
        end,
        getActiveSettingsTab = function()
            return activeSettingsTab
        end,
        getDifficultyIcons = function()
            return difficultyIcons
        end,
        getDiscoveryState = Node_Discovery.getDiscoveryState
    })
    onPanelEvent("setTab", function(data)
        if data and data.value then
            activeTab = data.value
        end
        pushPanelState()
    end)
    onPanelEvent("setSettingsTab", function(data)
        if data and data.value then
            activeSettingsTab = data.value
        end
        pushPanelState()
    end)
    onPanelEvent("refresh", function()
        pushPanelState()
    end)
    Node_Settings.register(onPanelEvent, pushPanelState)
    Node_Discovery.register(onPanelEvent, pushPanelState)
    Node_Debug.register(onPanelEvent, pushPanelState)
    onPanelEvent("item/open-panel", function()
        pushPanelState()
        if not UI.show(MOD_ID) then
            Logger.log("Panel could not be opened: panel bundle not found")
        end
    end)
    local registered, err = UI.registerItem({
        id = "open-panel",
        label = "Rupee Eco",
        hint = "Panel_RupeeEco",
        scope = "both"
    })
    if not registered then
        Logger.log("More Item registration failed: " .. tostring(err))
    end
    pushPanelState()
    Logger.debug("Bridge_Panel initialized")
end

function Bridge_Panel.pushState()
    if pushPanelState then
        pushPanelState()
    end
end

function Bridge_Panel.tick(delta)
    if not pushPanelState then return end
    local shown = UI.isShown(MOD_ID)
    local refresh = shown and not panelWasShown
    panelWasShown = shown
    if type(delta) == "number" and delta == delta and delta > 0 and delta < math.huge then
        questCheckElapsed = questCheckElapsed + delta
        if questCheckElapsed >= QUEST_CHECK_INTERVAL then
            questCheckElapsed = 0
            local save = Save.active()
            local saveKey = save and Save.activeKey() or nil
            local nextSnapshot = {}
            local changed = not questSnapshot or saveKey ~= questSaveKey
            for _, definition in ipairs(lq_Registry.list()) do
                local completion = save and lq_Flags.readCompletionState(definition) or nil
                local markers = save and save.oneTimeRewards
                local markerKey = definition.reward and definition.reward.markerKey
                local state = {
                    known = completion and completion.known == true or false,
                    completed = completion and completion.completed == true or false,
                    marker = type(markers) == "table" and markers[markerKey] == true or false
                }
                nextSnapshot[definition.id] = state
                local previous = questSnapshot and questSnapshot[definition.id]
                if not previous or previous.known ~= state.known or previous.completed ~= state.completed or
                    previous.marker ~= state.marker then
                    changed = true
                end
            end
            questSnapshot = nextSnapshot
            questSaveKey = saveKey
            refresh = refresh or changed
        end
    end
    if refresh then
        pushPanelState()
    end
end

return Bridge_Panel
