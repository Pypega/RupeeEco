-- REVIEW: 29.09.2026
local Config = require("config.Config")
local ls_Stats = require("logic.stats.ls_Stats")
local ms_Identity = require("state.ms_Identity")
local mh_Heart = require("hooks.mh_Heart")
local UI = require("Courage.UI")

local Node_Settings = {}

function Node_Settings.register(on, pushState)
    on("capturePronounText", function(data)
        if data and type(data.active) == "boolean" then
            UI.captureText(data.active)
        end
    end)
    on("setDifficulty", function(data)
        if data and data.value then
            Config.setDifficulty(data.value)
        end
        mh_Heart.refresh()
        pushState()
    end)
    on("setSetting", function(data)
        if data and data.key ~= nil then
            Config.set(data.key, data.value)
        end
        pushState()
    end)
    on("savePronouns", function(data)
        if data then
            ms_Identity.save(data)
        end
        pushState()
    end)
    on("resetStats", function()
        ls_Stats.reset()
        pushState()
    end)
    on("resetGlobalStats", function()
        ls_Stats.resetGlobal()
        pushState()
    end)
    on("importSettings", function(data)
        if data and data.saveNo then
            Config.importFromSave(data.saveNo)
            ms_Identity.importFromSave(data.saveNo)
        end
        pushState()
    end)
end

return Node_Settings
