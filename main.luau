-- REVIEW: 28.09.2026
local RupeeEco = mod("idRupeeEco")
local Bridge_Hooks = require("Bridge_Hooks")
local Config = require("config.Config")
local ls_Stats = require("logic.stats.ls_Stats")
local Hub_State = require("state.Hub_State")
local PanelBridge = require("ui.Bridge_Panel")
local CourageHooks = require("Courage.Hooks")
local Logger = require("shared.Logger")
local lq_Rewards = require("logic.quests.lq_Rewards")
local mh_Heart = require("hooks.mh_Heart")
local mh_Chest = require("hooks.mh_Chest")
local mh_Shop = require("hooks.mh_Shop")
local mh_ItemDiscovery = require("hooks.mh_ItemDiscovery")
local ItemBaseline = require("state.ms_ItemBaseline")
local NearbyDiagnostic = require("state.ms_NearbyDiagnostic")
local Pickpocket = require("logic.economy.le_Pickpocket")
local Notifications = require("ui.Notifications")
local NativeBanner = require("ui.Native_Banner")
local RupeeNotice = require("ui.Native_RupeeNotice")
local RupeeChanges = require("ui.Rupee_Changes")
local RupeeCounter = require("ui.Rupee_Counter")
local RupeeNoticeTest = require("ui.RupeeNotice_Test")
local TEST_RUPEE_NOTICE = false

function RupeeEco:init()
    if Hub_State.load() then ItemBaseline.load() end
    Config.load()
    ls_Stats.load()
    lq_Rewards.syncAllQuestRewardState()
    self.saveTracker = CourageHooks.trackSaveFile(self, {
        onChange = function(slot, previousSlot)
            -- Actions when save slot changes 
            RupeeChanges.reset()
            RupeeCounter.reset()
            mh_Shop.reset()
            mh_ItemDiscovery.reset()
            ls_Stats.flush()
            Hub_State.refreshActive()
            Logger.debug("Save slot changed from " .. tostring(previousSlot) .. " to " .. tostring(slot))
            lq_Rewards.syncAllQuestRewardState()
            mh_Shop.syncDialogue()
            PanelBridge.pushState()
        end
    })
    Bridge_Hooks.registerAll(self)
    RupeeChanges.register(RupeeNotice.register())
    RupeeCounter.register()
    NativeBanner.register()
    PanelBridge.init()
end

function RupeeEco:tick(delta)
    RupeeCounter.tick(delta)
    RupeeChanges.sample()
    mh_Chest.tick(delta)
    mh_Shop.tick(delta)
    if mh_ItemDiscovery.tick(delta) then PanelBridge.pushState() end
    PanelBridge.tick(delta)
    NearbyDiagnostic.tick(delta)
    Pickpocket.tick(delta)
    RupeeNotice.tick(delta)
    RupeeChanges.tick(delta, not mh_Chest.isActive() and Notifications.canShowRupeeNotice())
    Notifications.tick(delta)
    if TEST_RUPEE_NOTICE then
        RupeeNoticeTest.tick(delta)
    end
    -- Batched stat write | Theoretical performance stability
    self.statsFlushTimer = (self.statsFlushTimer or 0) + (delta or 0)
    if self.statsFlushTimer >= 2.0 then
        self.statsFlushTimer = 0
        ls_Stats.flush()
    end
end

function RupeeEco:shutdown()
    mh_Chest.shutdown()
    mh_Shop.reset()
    mh_ItemDiscovery.tick(0)
    mh_ItemDiscovery.reset()
    mh_Heart.shutdown()
    Notifications.shutdown()
    RupeeChanges.reset()
    RupeeCounter.reset()
    RupeeNotice.stop()
    ls_Stats.flush()
    Hub_State.persist()
end

return RupeeEco
