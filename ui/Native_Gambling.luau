local ActorClass = require("Courage.ActorClass")
local Attention = require("Courage.Attention")
local GameEvents = require("Courage.GameEvents")
local J2D = require("Courage.J2D")
local Mixin = require("Augment.Mixin")
local NativeFields = require("shared.NativeFields")
local Logger = require("shared.Logger")
local Safe = require("hooks.mh_Safe")

local Dialog = {}
local FLOW_ID = 0x1324
local FLOW_KEY = "flow:0x1324"
local SELECT = "\x1a\x06\x00\x00\x09"
local helperClass, helperId, active, cancelOffset
local speakSymbol = "fopAcM_orderSpeakEvent"

local function helper()
    return helperId and ActorClass.find_any(helperId)
end

local function ownsEvent(actor)
    local state = GameEvents.state()
    return state and state.mode == GameEvents.MODE_TALK and
        (state.talk_partner == actor or state.pt2 == actor)
end

local function clear()
    if not active then
        return
    end
    local actor = helper()
    if actor then
        Attention.withdraw(actor)
    end
    J2D.set(FLOW_KEY, "")
    active = nil
end

function Dialog.register()
    local cancelKind
    cancelOffset, cancelKind = NativeFields.offset("dMsgObject_c", "mSelectCancelPos")
    local pushOffset = NativeFields.offset("dMsgObject_c", "mSelectPushFlag")
    local messageOffset = NativeFields.offset("dMsgObject_c", "field_0x100")
    local selectOffset = NativeFields.offset("msg_class", "select_idx")
    if not cancelOffset or cancelKind ~= "u8" or not pushOffset or not messageOffset or not selectOffset or
        not Mixin.resolve(speakSymbol) then
        Logger.log("Native gambling dialogue unavailable: required game symbols or fields are missing")
        return false
    end
    local before = Safe.try("dMsgObject_c::selectProc", "before", function(ctx)
        if active and active.choices and Attention.is_talking(active.actor) then
            local ok, err = pcall(Mixin.write, NativeFields.self(ctx), cancelOffset, "u8", 1)
            if not ok and not active.error then
                Logger.log("Could not enable gambling cancellation: " .. tostring(err))
                active.error = "Dialogue error. No wager was charged."
            end
        end
    end)
    local after = Safe.try("dMsgObject_c::selectProc", "after", function(ctx)
        if not active or not active.choices or active.choice ~= nil or not Attention.is_talking(active.actor) then
            return
        end
        local object = NativeFields.self(ctx)
        local pushed = NativeFields.read(object, "dMsgObject_c", "mSelectPushFlag")
        if pushed == 1 or pushed == 2 then
            local message = NativeFields.read(object, "dMsgObject_c", "field_0x100")
            local selected = NativeFields.read(message, "msg_class", "select_idx")
            if pushed == 2 then
                active.choice = 0
            elseif type(selected) == "number" and selected >= 0 and selected <= 2 then
                active.choice = selected + 1
            else
                active.error = "Could not read the selected wager. No wager was charged."
            end
        end
    end)
    if not before or not after then
        Logger.log("Native gambling dialogue unavailable: required selection hooks are missing")
        return false
    end
    helperClass = ActorClass.define({heap_size = 0x1000})
    return true
end

function Dialog.spawn(x, y, z, room)
    local id, err = ActorClass.spawn(helperClass, x, y, z, 0, room)
    if not id then
        Logger.log("Could not spawn gambling dialogue actor: " .. tostring(err))
        return false
    end
    helperId = id
    return true
end

function Dialog.start(text, choices)
    local actor = helper()
    if active or not actor or GameEvents.running() then
        return false, "Dialogue is unavailable. No wager was charged."
    end
    if choices then
        text = text .. "\n" .. SELECT .. "\x01" .. choices[1] ..
            "\n" .. SELECT .. "\x00" .. choices[2] .. "\n" .. SELECT .. "\x00" .. choices[3]
    end
    J2D.set(FLOW_KEY, text)
    if not Attention.enroll(actor, {type = "none", can_talk = true, message = FLOW_ID}) then
        J2D.set(FLOW_KEY, "")
        return false, "Could not start dialogue. No wager was charged."
    end
    active = {actor = actor, phase = "prepare", choices = choices ~= nil, elapsed = 0}
    return true
end

function Dialog.tick(delta)
    if not active then
        return "error", "Dialogue ended unexpectedly."
    end
    if helper() ~= active.actor then
        clear()
        return "error", "Dialogue actor disappeared. No wager was charged."
    end
    active.elapsed = active.elapsed + (delta or 0)
    if active.phase == "prepare" then
        active.phase = "order"
    elseif active.phase == "order" then
        if GameEvents.running() then
            clear()
            return "error", "Another event started. No wager was charged."
        end
        local ok, result, err = pcall(Mixin.call, speakSymbol, {"ptr", "u16", "u16"}, {active.actor, 0, 0})
        if not ok or not result or result == 0 then
            Logger.log("Could not order gambling dialogue: " .. tostring(ok and err or result))
            clear()
            return "error", "Could not start dialogue. No wager was charged."
        end
        active.phase = "talk"
        active.elapsed = 0
    elseif active.phase == "talk" then
        if Attention.is_talking(active.actor) then
            if not active.started then
                Logger.debug(string.format("Gambling %s dialogue started after %.2fs",
                    active.choices and "selection" or "result", active.elapsed))
            end
            active.started = true
        elseif active.started and not GameEvents.running() then
            local choice, err = active.choice, active.error
            local choices = active.choices
            clear()
            if err then
                return "error", err
            elseif choices and choice == nil then
                return "error", "No wager was selected. No wager was charged."
            end
            return "complete", choice
        elseif not active.started and active.elapsed >= 10 then
            local state = GameEvents.state()
            Logger.log("Gambling " .. (active.choices and "selection" or "result") ..
                " dialogue timeout: running=" .. tostring(state and state.running) ..
                " mode=" .. tostring(state and state.mode) ..
                " event_id=" .. tostring(state and state.event_id) ..
                " helper_pt1=" .. tostring(state and state.pt1 == active.actor) ..
                " helper_pt2=" .. tostring(state and state.pt2 == active.actor) ..
                " helper_partner=" .. tostring(state and state.talk_partner == active.actor))
            if ownsEvent(active.actor) then
                GameEvents.reset()
            end
            clear()
            return "error", "Dialogue did not start."
        end
    end
    return "pending"
end

function Dialog.shutdown()
    if active and ownsEvent(active.actor) then
        GameEvents.reset()
    end
    clear()
    if helperId then
        local actor = helper()
        if actor then
            local ok, result, err = pcall(Mixin.call, "fopAcM_delete", {"ptr"}, {actor})
            if not ok or not result or result == 0 then
                Logger.log("Could not remove gambling dialogue actor: " .. tostring(ok and (err or result) or result))
                return false
            end
        end
        helperId = nil
    end
    return true
end

return Dialog
