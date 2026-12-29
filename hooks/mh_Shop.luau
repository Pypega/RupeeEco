local mh_Safe = require("hooks.mh_Safe")
local Logger = require("shared.Logger")
local Save = require("state.ms_Save")
local lq_Flags = require("logic.quests.lq_Flags")
local lq_Rewards = require("logic.quests.lq_Rewards")
local lq_Registry = require("logic.quests.lq_Registry")
local J2D = require("Courage.J2D")

local mh_Shop = {}
local pending = {}
local elapsed = 0
local dialogueApplied = false
local CHECK_INTERVAL = 0.25
local SERA_MESSAGE = "arc:1:0x1529"

local function deliver(definition)
    lq_Rewards.deliverQuestReward(definition.id, definition.trigger.symbol)
    mh_Shop.syncDialogue()
end

function mh_Shop.syncDialogue()
    local definition = lq_Registry.get("q_r_slingshot")
    local save = Save.active()
    local markers = save and save.oneTimeRewards
    local shouldApply = save ~= nil and not (type(markers) == "table" and markers[definition.reward.markerKey])
    if shouldApply ~= dialogueApplied then
        local text = ""
        if shouldApply then
            text = "Here, dear! Have some milk,\nand " .. tostring(definition.reward.amount) ..
                " Rupees for your trouble!\nI hope there's room in your wallet!"
        end
        J2D.set(SERA_MESSAGE, text)
        dialogueApplied = shouldApply
    end
end

local function onItem(definition)
    local key = Save.activeKey()
    if not key then
        Logger.log("Skipped quest reward without an active save: " .. definition.id)
        return
    end
    local completion = lq_Flags.readCompletionState(definition)
    if completion.known and completion.completed then
        pending[definition.id] = nil
        deliver(definition)
    else
        pending[definition.id] = {definition = definition, saveKey = key}
        Logger.debug("Quest reward waiting for completion: " .. definition.id)
    end
end

function mh_Shop.register()
    mh_Shop.syncDialogue()
    for _, definition in ipairs(lq_Registry.list()) do
        if definition.trigger and definition.trigger.kind == "hook" then
            mh_Safe.try(definition.trigger.symbol, definition.trigger.phase, function()
                onItem(definition)
            end)
        end
    end
end

function mh_Shop.tick(delta)
    if type(delta) ~= "number" or delta ~= delta or delta <= 0 or delta == math.huge then return end
    elapsed = elapsed + delta
    if elapsed < CHECK_INTERVAL then return end
    elapsed = 0
    mh_Shop.syncDialogue()
    if not next(pending) then return end
    local key = Save.activeKey()
    for id, entry in pairs(pending) do
        if not key or key ~= entry.saveKey then
            pending[id] = nil
        else
            local completion = lq_Flags.readCompletionState(entry.definition)
            if completion.known and completion.completed then
                pending[id] = nil
                deliver(entry.definition)
            end
        end
    end
end

function mh_Shop.reset()
    pending = {}
    elapsed = 0
    if dialogueApplied then
        J2D.set(SERA_MESSAGE, "")
        dialogueApplied = false
    end
end

return mh_Shop
