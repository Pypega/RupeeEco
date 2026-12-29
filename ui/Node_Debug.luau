-- REVIEW: 29.09.2026
local Player = require("Courage.Player")
local le_Effects = require("logic.economy.le_Effects")
local ls_Stats = require("logic.stats.ls_Stats")
local mh_Heart = require("hooks.mh_Heart")
local Logger = require("shared.Logger")

local Node_Debug = {}

function Node_Debug.register(on, pushState)
    on("debugRupees", function(data)
        local amount = data and tonumber(data.amount)
        if amount and amount > 0 then
            le_Effects.gainRupees(amount, ls_Stats.SOURCE.DEBUG)
        elseif amount and amount < 0 then
            le_Effects.loseRupees(-amount, ls_Stats.SOURCE.DEBUG)
        end
        pushState()
    end)
    on("debugHearts", function(data)
        local hearts = data and tonumber(data.hearts)
        if hearts and hearts >= 1 then
            local ok, err = pcall(function()
                Player.set_max_hearts(math.floor(hearts * 5))
                Player.set_hearts(math.floor(hearts * 4))
            end)
            if not ok then
                Logger.log("Debug heart update failed: " .. tostring(err))
            end
        end
        mh_Heart.refresh()
        pushState()
    end)
    on("debugDamage", function(data)
        local damage = data and tonumber(data.amount)
        if damage and damage > 0 then
            local ok, err = pcall(function()
                local hearts = Player.get_hearts()
                Player.set_hearts(math.max(0, hearts - math.floor(damage * 4)))
            end)
            if not ok then
                Logger.log("Debug damage action failed: " .. tostring(err))
            end
        end
        mh_Heart.refresh()
        pushState()
    end)
end

return Node_Debug
