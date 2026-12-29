-- REVIEW: 02.10.2026
local mh_Safe = require("hooks.mh_Safe")
local le_Effects = require("logic.economy.le_Effects")
local Config = require("config.Config")
local ls_Stats = require("logic.stats.ls_Stats")

local mh_Roll = {}

function mh_Roll.register()
    mh_Safe.try("daAlink_c::procFrontRollInit", "before", function(ctx)
        ls_Stats.incrementCounter("rolls")
        le_Effects.tryRandomRupeeGainOrLoss(Config.get("rollEventOdds"), Config.get("rollGainAmount"),
            Config.get("rollLoseAmount"), ls_Stats.SOURCE.RANDOM_FRONT_ROLL)
    end)
    mh_Safe.try("daAlink_c::procFrontRollCrashInit", "before", function(ctx)
        ls_Stats.incrementCounter("rollCrashes")
        le_Effects.tryRupeeLoss(Config.get("rollCrashLossChance"), Config.get("rollCrashLossAmount"),
            ls_Stats.SOURCE.RANDOM_ROLL_CRASH)
    end)
end

return mh_Roll
