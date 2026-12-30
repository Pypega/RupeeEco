-- REVIEW: 29.09.2026
local Player = require("Courage.Player")
local Actors = require("Courage.Actors")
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
                local quarters = math.floor(hearts) * 4
                Player.set_max_hearts(quarters)
                Player.set_hearts(quarters)
            end)
            if not ok then
                Logger.log("Debug heart update failed: " .. tostring(err))
            end
        end
        mh_Heart.refresh()
        pushState()
    end)
    on("debugSpawnHeartContainer", function()
        local ok, err = pcall(function()
            local x, y, z = Player.get_position()
            local facing = Player.facing()
            if x == nil or y == nil or z == nil or not facing then
                error("player position or facing is unavailable")
            end
            local angle = facing.angle_y * math.pi / 32768
            local id, reason = Actors.spawn_id(
                "Obj_LifeContainer", x + math.sin(angle) * 80, y + 20,
                z + math.cos(angle) * 80, 0, -1, 0xFFFFFF22
            )
            if not id then
                error(reason or "the game refused the spawn request")
            end
            Logger.log("Debug heart container spawn requested; it may not appear if this stage's heart was already collected")
        end)
        if not ok then
            Logger.log("Debug heart container spawn failed: " .. tostring(err))
        end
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
