-- REVIEW: 02.10.2026
local Player = require("Courage.Player")
local Logger = require("shared.Logger")
local ms_Save = require("state.ms_Save")
local lq_Flags = require("logic.quests.lq_Flags")
local lq_Registry = require("logic.quests.lq_Registry")
local ls_Stats = require("logic.stats.ls_Stats")
local RupeeSound = require("shared.RupeeSound")
local RupeeChanges = require("ui.Rupee_Changes")

local lq_Rewards = {}

local function normalizeRewardState(save)
    save.oneTimeRewards = type(save.oneTimeRewards) == "table" and save.oneTimeRewards or {}
    return save.oneTimeRewards
end

local function getActiveContext()
    local save = ms_Save.active()
    if not save then
        return nil, nil, "unknown"
    end

    local saveInfo = ms_Save.info()
    local saveKey = ms_Save.activeKey() or "unknown"
    normalizeRewardState(save)
    return save, saveInfo, saveKey
end

function lq_Rewards.syncQuestRewardState(questId)
    local save = ms_Save.active()
    if not save then
        Logger.debug("Skipped quest reward-state sync without an active save")
        return
    end

    local definition = lq_Registry.get(questId)
    if not definition or not definition.reward then
        Logger.log("Skipped quest reward-state sync for unknown quest " .. tostring(questId))
        return
    end
    local completion = lq_Flags.readCompletionState(definition)
    normalizeRewardState(save)
    local markerKey = definition.reward.markerKey
    if completion.known and not completion.completed and save.oneTimeRewards[markerKey] then
        save.oneTimeRewards[markerKey] = nil
        ms_Save.persist()
        Logger.debug("Cleared stale reward marker for quest " .. questId)
        return
    end

    Logger.debug("Quest reward-state sync complete for " .. questId)
end

function lq_Rewards.syncAllQuestRewardState()
    for _, definition in ipairs(lq_Registry.list()) do
        lq_Rewards.syncQuestRewardState(definition.id)
    end
end

function lq_Rewards.deliverQuestReward(questId, trigger)
    local save, saveInfo, saveKey = getActiveContext()
    if not save then
        Logger.log("Skipped quest reward without an active save")
        return false
    end

    local definition = lq_Registry.get(questId)
    if not definition or not definition.reward then
        Logger.log("Skipped reward for unknown quest " .. tostring(questId))
        return false
    end
    local completion = lq_Flags.readCompletionState(definition)
    local reward = definition.reward
    Logger.debug(
        "Quest reward check (" .. tostring(trigger or "unknown") .. ") for " .. questId .. " on save " .. saveKey ..
            " (file=" .. tostring(saveInfo and saveInfo.fileName) .. ", slot=" .. tostring(saveInfo and saveInfo.fileNo) ..
            ")")
    Logger.debug("Quest native completion: known=" .. tostring(completion.known) .. " completed=" ..
                   tostring(completion.completed) .. " key=" .. tostring(completion.eventBit))

    if save.oneTimeRewards[reward.markerKey] then
        if completion.known and completion.completed then
            Logger.debug("Skipped quest reward; native completion and marker are complete for save " .. saveKey)
        else
            Logger.debug("Skipped quest reward; marker is already recorded for save " .. saveKey)
        end
        return false
    end

    if not completion.known or not completion.completed then
        Logger.log("Skipped quest reward; native completion is not confirmed for save " .. saveKey)
        return false
    end

    if reward.kind ~= "rupees" or type(reward.markerKey) ~= "string" or reward.markerKey == "" or type(reward.amount) ~=
        "number" or reward.amount ~= reward.amount or math.abs(reward.amount) == math.huge or reward.amount <= 0 then
        Logger.log("Skipped quest reward; unsupported reward definition for " .. questId)
        return false
    end
    local okBefore, before = pcall(Player.get_rupees)
    if not okBefore or type(before) ~= "number" or before ~= before or math.abs(before) == math.huge then
        Logger.log("Failed to read rupee balance before quest reward for " .. questId .. " on save " .. saveKey)
        return false
    end
    local target = before + reward.amount
    if target ~= target or math.abs(target) == math.huge then
        Logger.log("Skipped quest reward; invalid resulting rupee balance for " .. questId)
        return false
    end
    local okSet, setError = pcall(Player.set_rupees, target)
    if not okSet then
        Logger.log("Failed to set rupee balance for quest reward " .. questId .. " on save " .. saveKey .. ": " ..
                       tostring(setError))
        return false
    end

    save.oneTimeRewards[reward.markerKey] = true
    ms_Save.persist()
    local okAfter, after = pcall(Player.get_rupees)
    if not okAfter or type(after) ~= "number" or after ~= after or math.abs(after) == math.huge then
        Logger.log("Quest reward setter returned successfully, but balance verification failed for " .. questId ..
                       " on save " .. saveKey .. "; one-time marker recorded to prevent duplicate payout")
        return true
    end
    if after < before then
        Logger.log("Quest reward balance decreased unexpectedly for " .. questId .. " on save " .. saveKey ..
                       "; one-time marker recorded to prevent duplicate payout")
        return true
    end

    local amountGranted = after - before
    local noticeToken
    if amountGranted > 0 then
        noticeToken = RupeeChanges.record(before, after, true)
        ls_Stats.recordGain(ls_Stats.questSource(questId), amountGranted)
        RupeeSound.play(amountGranted)
    end
    if amountGranted < reward.amount then
        Logger.log("Quest reward partially applied: " .. questId .. " requested=" .. tostring(reward.amount) ..
                       " observed=" .. tostring(amountGranted))
        return true, amountGranted, noticeToken
    end
    Logger.debug("Quest reward granted: " .. questId .. " amount=" .. tostring(reward.amount))
    return true, amountGranted, noticeToken
end

return lq_Rewards
