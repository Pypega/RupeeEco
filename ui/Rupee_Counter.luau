local Player = require("Courage.Player")
local Mixin = require("Augment.Mixin")
local NativeFields = require("shared.NativeFields")
local Logger = require("shared.Logger")
local Safe = require("hooks.mh_Safe")

local Counter = {}
local DURATION = 1
local enabled, observationEnabled, offset, clock = false, false, nil, 0
local meter, target, start, startedAt
local observedActor, observedWallet, observedShown, observedAt
local warned = {}

local function warnOnce(key, message)
    if not warned[key] then
        warned[key] = true
        Logger.log(message)
    end
end

local function validAmount(value)
    return type(value) == "number" and value == value and value >= 0 and
        value <= 32767 and value % 1 == 0
end

local function beforeMove(ctx)
    local object = NativeFields.self(ctx)
    if type(object) ~= "userdata" or tostring(object):find("0x0+$") or not Player.actor() then
        meter, target = nil, nil
        return
    end
    local shown = NativeFields.read(object, "dMeter2_c", "mRupeeNum")
    local actual = Player.get_rupees()
    if not validAmount(shown) or not validAmount(actual) then
        warnOnce("balance", "Rupee counter acceleration: invalid displayed or wallet balance")
        meter, target = nil, nil
        return
    end
    if object ~= meter or actual ~= target then
        meter, target, start, startedAt = object, actual, shown, clock
    end
    if shown == target then return end

    local progress = math.min(1, math.max(0, (clock - startedAt) / DURATION))
    local distance = math.floor(math.abs(target - start) * progress)
    local nextValue
    if target > shown then
        nextValue = math.min(target - 1, math.max(shown, start + distance))
    else
        nextValue = math.max(target + 1, math.min(shown, start - distance))
    end
    if nextValue ~= shown then
        local ok, err = pcall(Mixin.write, object, offset, "i16", nextValue)
        if not ok then
            warnOnce("write", "Rupee counter acceleration could not update the HUD: " .. tostring(err))
        end
    end
end

local function afterMove(ctx)
    local object = NativeFields.self(ctx)
    local actor = Player.actor()
    if type(object) ~= "userdata" or tostring(object):find("0x0+$") or not actor then
        observedActor, observedWallet, observedShown, observedAt = nil, nil, nil, nil
        return
    end
    local shown = NativeFields.read(object, "dMeter2_c", "mRupeeNum")
    local actual = Player.get_rupees()
    if not validAmount(shown) or not validAmount(actual) then
        warnOnce("balance", "Rupee counter acceleration: invalid displayed or wallet balance")
        observedActor, observedWallet, observedShown, observedAt = nil, nil, nil, nil
        return
    end
    observedActor, observedWallet, observedShown, observedAt = actor, actual, shown, clock
end

function Counter.register()
    local kind
    offset, kind = NativeFields.offset("dMeter2_c", "mRupeeNum")
    if offset == nil or kind ~= "i16" then
        Logger.log("Rupee counter acceleration unavailable: unsupported HUD field")
        return false
    end
    enabled = Safe.try("dMeter2_c::moveRupee", "before", beforeMove)
    observationEnabled = Safe.try("dMeter2_c::moveRupee", "after", afterMove)
    return enabled and observationEnabled
end

function Counter.tick(delta)
    if enabled and type(delta) == "number" and delta == delta and delta > 0 and delta < math.huge then
        clock = clock + delta
    end
end

function Counter.isSettled()
    if not enabled or not observationEnabled or not observedAt or
        clock - observedAt > 0.25 or Player.actor() ~= observedActor then
        return nil
    end
    local actual = Player.get_rupees()
    if not validAmount(actual) then return nil end
    return actual == observedWallet and observedShown == actual
end

function Counter.reset()
    meter, target, start, startedAt, clock = nil, nil, nil, nil, 0
    observedActor, observedWallet, observedShown, observedAt = nil, nil, nil, nil
end

return Counter
