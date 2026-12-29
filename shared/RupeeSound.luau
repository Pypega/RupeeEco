local Player = require("Courage.Player")
local Mixin = require("Augment.Mixin")
local Config = require("config.Config")
local Logger = require("shared.Logger")

local RupeeSound = {}
local failureLogged = false
-- Native HUD rupee-count completion chimes.
local GAIN_SOUND = 0x74
local LOSS_SOUND = 0x76

function RupeeSound.play(delta)
    if delta == 0 or not Config.get("playRupeeSound") then
        return
    end
    local ok, played, reason = pcall(function()
        local actor = Player.actor()
        if not actor then
            return nil, "player actor unavailable"
        end
        return Mixin.call("daAlink_c::seStartSystem", {"ptr", "u32"},
            {actor, delta > 0 and GAIN_SOUND or LOSS_SOUND})
    end)
    if not ok or not played then
        if not failureLogged then
            Logger.log("Rupee sound could not be played: " .. tostring(ok and reason or played))
            failureLogged = true
        end
        return
    end
    failureLogged = false
end

return RupeeSound
