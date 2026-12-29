local GameEvents = require("Courage.GameEvents")
local J2D = require("Courage.J2D")
local World = require("Courage.World")
local Mixin = require("Augment.Mixin")
local NativeFields = require("shared.NativeFields")
local Logger = require("shared.Logger")
local Safe = require("hooks.mh_Safe")
local RupeeNotice = require("ui.Native_RupeeNotice")

local Banner = {}
local MESSAGE_ID = 1138
local SYMBOL = "fopMsgM_messageSetDemo"
local enabled, current, overriding = false, nil, false

local function clearOverride()
    if overriding then
        J2D.set(MESSAGE_ID, "")
        overriding = false
    end
end

local function idle(object)
    return World.has_control() and not GameEvents.running() and
        NativeFields.read(object, "msg_class", "mode") == 1 and
        NativeFields.read(object, "dMsgObject_c", "mNoDemoFlag") == 0 and
        NativeFields.read(object, "dMsgObject_c", "field_0x4cc") == 0 and
        NativeFields.read(object, "dMsgObject_c", "field_0x4ca") == 0 and
        NativeFields.read(object, "dMsgObject_c", "field_0x4cd") == 0
end

local function beforeWait(ctx)
    if not enabled or not current or current.status == "failed" then
        return
    end
    local object = NativeFields.self(ctx)
    if not object then
        current.status = "failed"
        Logger.log("Native notification unavailable: message object is missing")
        return
    end
    if current.status == "waiting" then
        local rupeeStatus = RupeeNotice.status()
        local token = current.notification.noticeToken
        local actionStatus = token and token.status or rupeeStatus
        if not idle(object) or rupeeStatus == "loading" or rupeeStatus == "loaded" or
            (current.notification.separateAction and
            (actionStatus == "pending" or actionStatus == "displaying")) then
            return
        end
        local text = current.notification.message
        if current.notification.action and not
            (current.notification.separateAction and actionStatus == "complete") then
            text = text .. "  " .. current.notification.action
        end
        text = text:gsub("[%c]", " ")
        local frames = math.min(65535, math.max(1, math.floor(current.notification.duration * 30 + 0.5)))
        -- Location messages use the game's auto-advance tag with a big-endian frame count.
        current.text = text .. string.char(0x1a, 7, 0, 0, 4, math.floor(frames / 256), frames % 256)
    elseif GameEvents.running() or
        NativeFields.read(object, "dMsgObject_c", "mMessageID") ~= MESSAGE_ID then
        return
    end

    J2D.set(MESSAGE_ID, current.text)
    overriding = true
    if current.status == "waiting" then
        local ok, result, err = pcall(Mixin.call, SYMBOL, {"u32"}, {MESSAGE_ID})
        if not ok or not result or result == 0 or result == 0xffffffff then
            current.status = "failed"
            Logger.log("Could not start native notification: " .. tostring(ok and (err or result) or result))
        else
            current.status = "displaying"
        end
    end
end

function Banner.register()
    for _, field in ipairs({
        {"msg_class", "mode"},
        {"dMsgObject_c", "mNoDemoFlag"},
        {"dMsgObject_c", "field_0x4cc"},
        {"dMsgObject_c", "field_0x4ca"},
        {"dMsgObject_c", "field_0x4cd"},
        {"dMsgObject_c", "mMessageID"}
    }) do
        if not NativeFields.offset(field[1], field[2]) then
            Logger.log("Native notification unavailable: required message fields are missing")
            return false
        end
    end
    if not Mixin.resolve(SYMBOL) then
        Logger.log("Native notification unavailable: message function is missing")
        return false
    end
    local before = Safe.try("dMsgObject_c::waitProc", "before", beforeWait)
    local after = Safe.try("dMsgObject_c::waitProc", "after", clearOverride)
    enabled = before and after
    if not enabled then
        Logger.log("Native notification unavailable: message hooks are missing")
    end
    return enabled
end

function Banner.start(notification)
    if not enabled then
        return false
    end
    current = {status = "waiting", notification = notification}
    return true
end

function Banner.status()
    return current and current.status
end

function Banner.stop()
    clearOverride()
    current = nil
end

return Banner
