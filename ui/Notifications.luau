local UI = require("Courage.UI")
local Logger = require("shared.Logger")
local Banner = require("ui.Native_Banner")

local Notifications = {}
local MOD_ID = "idRupeeEco"
local DEFAULT_DURATION = 5
local current
local queue = {}

local function view()
    if not current or current.native then
        return nil
    end
    return {eventType = current.eventType, message = current.message, action = current.action}
end

local function publish()
    local state = UI.getState(MOD_ID)
    state.notification = view()
    UI.setState(MOD_ID, state)
    return state
end

local function hideIfUnused(state)
    if not state.gambling and not current then
        UI.hidePopup(MOD_ID)
    end
end

local function start(notification)
    current = notification
    current.native = Banner.start(notification)
    if current.native then
        return true
    end
    publish()
    if not UI.isPopupShown(MOD_ID) and not UI.showPopup(MOD_ID) then
        current = nil
        publish()
        Logger.log("Could not display notification: popup bundle not found")
        return false
    end
    return true
end

function Notifications.getView()
    return view()
end

function Notifications.isActive()
    return current ~= nil or #queue > 0
end

function Notifications.canShowRupeeNotice()
    if not current then return true end
    return current.native and Banner.status() == "waiting" and
        current.noticeToken ~= nil and current.noticeToken.status == "pending"
end

function Notifications.show(content, duration)
    local message, eventType, action, separateAction, noticeToken
    if type(content) == "string" then
        message = content
    elseif type(content) == "table" then
        message, eventType, action, separateAction, noticeToken =
            content.message, content.eventType, content.action, content.separateAction, content.noticeToken
    end
    if type(message) ~= "string" or not message:find("%S") then
        Logger.log("Notification requires a non-empty message")
        return false
    end
    if (eventType ~= nil and (type(eventType) ~= "string" or not eventType:find("%S"))) or
        (action ~= nil and (type(action) ~= "string" or not action:find("%S"))) or
        (separateAction ~= nil and type(separateAction) ~= "boolean") or
        (noticeToken ~= nil and (type(noticeToken) ~= "table" or not separateAction)) then
        Logger.log("Notification event type and action must be non-empty strings when provided")
        return false
    end
    if duration == nil then
        duration = DEFAULT_DURATION
    end
    if type(duration) ~= "number" or duration ~= duration or duration <= 0 or duration == math.huge then
        Logger.log("Notification duration must be a positive finite number")
        return false
    end
    local notification = {eventType = eventType, message = message, action = action,
        separateAction = separateAction, noticeToken = noticeToken, duration = duration, elapsed = 0}
    if current then
        queue[#queue + 1] = notification
        return true
    end
    return start(notification)
end

function Notifications.tick(delta)
    if not current then
        local nextNotification = table.remove(queue, 1)
        if nextNotification then
            start(nextNotification)
        end
        return
    end
    if type(delta) ~= "number" or delta ~= delta or delta <= 0 or delta == math.huge then
        return
    end
    if current.native then
        local status = Banner.status()
        if status == "waiting" then
            return
        elseif status == "failed" or status == nil then
            Banner.stop()
            current.native = false
            publish()
            if not UI.isPopupShown(MOD_ID) and not UI.showPopup(MOD_ID) then
                Logger.log("Could not display notification: popup bundle not found")
                current = nil
            end
            return
        end
    end
    current.elapsed = current.elapsed + delta
    if current.elapsed < current.duration then
        return
    end
    if current.native then
        Banner.stop()
    end
    current = nil
    hideIfUnused(publish())
    local nextNotification = table.remove(queue, 1)
    if nextNotification then
        start(nextNotification)
    end
end

function Notifications.shutdown()
    Banner.stop()
    current = nil
    queue = {}
    hideIfUnused(publish())
end

return Notifications
