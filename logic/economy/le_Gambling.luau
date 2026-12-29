local Player = require("Courage.Player")
local ls_Stats = require("logic.stats.ls_Stats")
local RupeeSound = require("shared.RupeeSound")
local RupeeChanges = require("ui.Rupee_Changes")
local Logger = require("shared.Logger")

local Gambling = {}
local JACKPOT = 200
Gambling.JACKPOT = JACKPOT
local pools = {
    [10] = {{1, 400}, {5, 300}, {10, 170}, {20, 90}, {50, 30}, {100, 9}, {JACKPOT, 1}},
    [50] = {{20, 600}, {50, 250}, {100, 120}, {JACKPOT, 30}},
    [100] = {{20, 250}, {50, 300}, {100, 300}, {JACKPOT, 150}}
}
local items = {[1] = 1, [5] = 2, [10] = 3, [20] = 4, [50] = 5, [100] = 6, [JACKPOT] = 7}
local view

function Gambling.getView()
    return view
end

function Gambling.setView(value)
    view = value
end

function Gambling.roll(fee, draw)
    local pool = pools[fee]
    if not pool then
        error("Invalid gambling fee: " .. tostring(fee))
    end
    local roll = draw or math.random(1, 1000)
    if type(roll) ~= "number" or roll % 1 ~= 0 or roll < 1 or roll > 1000 then
        error("Invalid gambling roll: " .. tostring(roll))
    end
    for _, prize in ipairs(pool) do
        roll = roll - prize[2]
        if roll <= 0 then
            return prize[1], items[prize[1]]
        end
    end
    error("Invalid gambling pool for fee " .. tostring(fee))
end

function Gambling.settle(fee, prize)
    if not pools[fee] or not items[prize] then
        error("Invalid gambling transaction")
    end
    local before = Player.get_rupees()
    local maximum = Player.get_max_rupees()
    if type(before) ~= "number" or type(maximum) ~= "number" or before < 0 or maximum < before then
        return nil, "Could not read your wallet."
    end
    if before < fee then
        return nil, "Not enough rupees for this wager."
    end
    local afterFee = before - fee
    local awarded = math.min(prize, maximum - afterFee)
    local target = afterFee + awarded
    local ok, err = pcall(Player.set_rupees, target)
    if not ok then
        Logger.log("Gambling wallet update failed: " .. tostring(err))
        return nil, "Wallet update failed; check your rupees before trying again."
    end
    local observed = Player.get_rupees()
    if observed ~= target then
        Logger.log("Gambling wallet update could not be verified: expected=" .. target ..
            " observed=" .. tostring(observed))
        return nil, "Wallet update could not be verified; check your rupees."
    end
    RupeeChanges.record(before, observed)
    Logger.debug(string.format("Gambling settlement: before=%d wager=%d prize=%d awarded=%d wallet=%d max=%d",
        before, fee, prize, awarded, observed, maximum))
    ls_Stats.recordLoss("other:gambling", fee)
    ls_Stats.recordGain("other:gambling", awarded)
    RupeeSound.play(target - before)
    return {fee = fee, prize = prize, awarded = awarded, balance = target}
end

return Gambling
