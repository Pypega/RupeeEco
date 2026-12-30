-- REVIEW: 02.10.2026
local CourageHooks = require("Courage.Hooks")
local Player = require("Courage.Player")
local Logger = require("shared.Logger")
local le_Effects = require("logic.economy.le_Effects")
local Config = require("config.Config")
local ls_Stats = require("logic.stats.ls_Stats")

local mh_Damage = {}

local function isFiniteNumber(value)
    return type(value) == "number" and value == value and math.abs(value) ~= math.huge
end

function mh_Damage.register(modInstance)
    CourageHooks.onPlayerDamaged(modInstance, function(damage, ctx)
        if isFiniteNumber(damage) and damage <= 0 then
            if damage < 0 then
                Logger.log("Positive-only diagnostic blocked negative damage: " .. tostring(damage))
            end
            ctx.ret = 0
            return false
        end
        Logger.debug("Link is taking damage!")
        if not isFiniteNumber(damage) then
            return
        end
        local okRupees, currentRupees = pcall(Player.get_rupees)
        if not okRupees or not isFiniteNumber(currentRupees) then
            Logger.log("Skipped damage rupee penalty because the rupee balance is unavailable or invalid")
            return
        end
        local rupeesToLose = damage * (Config.get("damageRupeeLossPerDamage") or 0)
        if currentRupees > 0 then
            le_Effects.loseRupees(rupeesToLose, ls_Stats.SOURCE.COMBAT_DAMAGE)
        elseif Config.get("deathAtZeroRupees") then
            ls_Stats.incrementCounter("deathsByZeroRupees")
            pcall(function()
                Player.set_hearts(0)
            end)
        end
    end)
end

return mh_Damage
