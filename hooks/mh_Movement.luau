-- REVIEW: 05.10.2026
local mh_Safe = require("hooks.mh_Safe")
local Logger = require("shared.Logger")
local Config = require("config.Config")
local ls_Stats = require("logic.stats.ls_Stats")
local le_Effects = require("logic.economy.le_Effects")

local mh_Movement = {}

local function onMovement(statKey, label)
    return function()
        ls_Stats.incrementCounter(statKey)

        if not Config.get("newEventsLive") then
            Logger.debug("[dry-run] Movement detected: " .. label)
            return
        end

        le_Effects.tryRandomRupeeGainOrLoss(Config.get("movementEventOdds"), Config.get("movementGainAmount"),
            Config.get("movementLoseAmount"), "random:movement:" .. label:lower():gsub("%s+", "_"))
    end
end

function mh_Movement.register()
    mh_Safe.try("daAlink_c::procSwimMoveInit", "before", onMovement("swims", "Swim"))
    mh_Safe.try("daAlink_c::procWolfSwimMoveInit", "before", onMovement("swims", "Wolf swim"))
    mh_Safe.try("daAlink_c::procLadderUpStartInit", "before", onMovement("climbs", "Ladder up"))
    mh_Safe.try("daAlink_c::procHangWallCatchInit", "before", onMovement("climbs", "Wall catch"))
    mh_Safe.try("daAlink_c::procHorseRideInit", "before", onMovement("horseRides", "Horse ride"))
end

return mh_Movement
