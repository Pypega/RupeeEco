local GameEvents = require("Courage.GameEvents")
local J2D = require("Courage.J2D")
local Mixin = require("Augment.Mixin")
local NativeFields = require("shared.NativeFields")
local Logger = require("shared.Logger")
local Safe = require("hooks.mh_Safe")

local Notice = {}
local MESSAGE_ID = 2047
local HOLD_FRAMES = 32767
local FADE_FRAMES = 10
local MIN_VISIBLE = 0.35
local TEXT_SCALE = string.char(0x1a, 7, 0xff, 0, 1, 0, 70)
local enabled, meterInfo, hud, button, current, overriding, moved, setting
local testOffsetX, testOffsetY = 283, 8
local SET = "dMeter2Info_c::setFloatingMessage"
local VISIBLE = "dMeter2Info_c::isFloatingMessageVisible"
local RESET = "dMeter2Info_c::resetFloatingMessage"
local POS_X, POS_Y = "CPaneMgr::getGlobalPosX", "CPaneMgr::getGlobalPosY"
local ADD = "J2DPane::add"
local BOUNDS = "J2DPane::getBounds"
local warnedPosition = false

local function warnPosition(message)
    if not warnedPosition then
        warnedPosition = true
        Logger.log(message)
    end
end

local function valid(ptr)
    if type(ptr) ~= "userdata" then return false end
    return not tostring(ptr):find("0x0+$")
end

local function call(symbol, kinds, values)
    local ok, value, reason = pcall(Mixin.call, symbol, kinds, values)
    if not ok or value == nil then
        Logger.log("Rupee notice native call failed (" .. symbol .. "): " .. tostring(ok and reason or value))
        return nil
    end
    return value
end

local function pointer(object, structName, field, extra)
    local offset = NativeFields.offset(structName, field)
    if not offset or not valid(object) then return nil end
    local ok, value = pcall(Mixin.read, object, offset + (extra or 0), "ptr")
    if not ok or not valid(value) then return nil end
    return value
end

local function clearOverride()
    if overriding then
        J2D.set(MESSAGE_ID, "")
        overriding = false
    end
end

local function panePosition(pane)
    local bounds = call(BOUNDS, {"ptr"}, {pane})
    if not valid(bounds) then
        warnPosition("Rupee notice could not read pane bounds")
        return nil
    end
    local ok, x, y = pcall(function()
        return Mixin.read(bounds, 0, "f32"), Mixin.read(bounds, 4, "f32")
    end)
    if not ok or type(x) ~= "number" or type(y) ~= "number" or x ~= x or y ~= y or
        math.abs(x) == math.huge or math.abs(y) == math.huge then
        warnPosition("Rupee notice could not read pane position: " .. tostring(ok and "invalid coordinates" or x))
        return nil
    end
    return x, y
end

local function restorePosition()
    if not moved then return end
    for _, pane in ipairs(moved.panes) do
        local x, y = panePosition(pane.ptr)
        if x and y and math.abs(x - pane.x - moved.x) < 0.1 and
            math.abs(y - pane.y - moved.y) < 0.1 then
            call(ADD, {"ptr", "f32", "f32"}, {pane.ptr, -moved.x, -moved.y})
        elseif x and y and (math.abs(x - pane.x) >= 0.1 or math.abs(y - pane.y) >= 0.1) then
            warnPosition("Rupee notice pane changed unexpectedly; leaving the game's position unchanged")
        end
    end
    moved = nil
end

local function ownsMessage()
    return valid(meterInfo) and NativeFields.read(meterInfo, "dMeter2Info_c", "mFloatingMessageID") == MESSAGE_ID
end

local function ended()
    if current.status == "loaded" and (current.ending or current.elapsed - current.loadedAt >= 1) then
        current.status = "complete"
    else
        current.status = "failed"
        Logger.log("Rupee notice ended before it could be displayed")
    end
end

local function beforeUpdate(ctx)
    restorePosition()
    local object = NativeFields.self(ctx)
    if valid(object) then button = object end
    if not enabled or not current or current.status == "failed" or current.status == "complete" then return end
    if not ownsMessage() then
        ended()
        return
    end
    J2D.set(MESSAGE_ID, current.text)
    overriding = true
end

local function center(manager)
    local x = call(POS_X, {"ptr"}, {manager})
    local y = call(POS_Y, {"ptr"}, {manager})
    local offset = NativeFields.offset("CPaneMgr", "mInitSize")
    if type(x) ~= "number" or type(y) ~= "number" or not offset then return nil end
    local ok, width, height = pcall(function()
        return Mixin.read(manager, offset, "f32"), Mixin.read(manager, offset + 4, "f32")
    end)
    if not ok or type(width) ~= "number" or type(height) ~= "number" then
        Logger.log("Rupee notice could not read HUD pane size")
        return nil
    end
    return x + width / 2, y + height / 2
end

local function afterUpdate(ctx)
    clearOverride()
    if not enabled or not current or
        (current.status ~= "loading" and current.status ~= "loaded") or
        not ownsMessage() or not valid(hud) then return end
    local object = NativeFields.self(ctx)
    if NativeFields.read(object, "dMeterButton_c", "mMsgID") ~= MESSAGE_ID then return end
    current.refreshPending = false
    local text = pointer(object, "dMeterButton_c", "mpTm_c")
    local shadow = pointer(object, "dMeterButton_c", "mpTm_c", 8)
    local pane = text and pointer(text, "CPaneMgrAlpha", "mPane")
    local shadowPane = shadow and pointer(shadow, "CPaneMgrAlpha", "mPane")
    local rupee = pointer(hud, "dMeter2Draw_c", "mpRupeeParent")
    if not pane or not shadowPane or not rupee then return end
    local x, y = center(text)
    local rx, ry = center(rupee)
    if not x or not rx then return end
    local paneX, paneY = panePosition(pane)
    local shadowX, shadowY = panePosition(shadowPane)
    if not paneX or not paneY or not shadowX or not shadowY then return end
    local dx, dy = rx - x + testOffsetX, ry - y - 28 + testOffsetY
    if call(ADD, {"ptr", "f32", "f32"}, {pane, dx, dy}) then
        moved = {panes = {{ptr = pane, x = paneX, y = paneY}}, x = dx, y = dy}
        if not call(ADD, {"ptr", "f32", "f32"}, {shadowPane, dx, dy}) then
            restorePosition()
        else
            moved.panes[#moved.panes + 1] = {ptr = shadowPane, x = shadowX, y = shadowY}
        end
        if moved and current.status == "loading" then
            current.status = "loaded"
            current.loadedAt = current.elapsed
            local afterX, afterY = center(text)
            Logger.debug(string.format("Rupee notice positioned: text %.1f,%.1f; rupee %.1f,%.1f; offset %.1f,%.1f; after %s,%s",
                x, y, rx, ry, dx, dy, tostring(afterX), tostring(afterY)))
        end
    end
end

function Notice.register()
    for _, field in ipairs({
        {"dMeter2Info_c", "mFloatingMessageID"}, {"dMeterButton_c", "mMsgID"},
        {"dMeterButton_c", "mpTm_c"}, {"dMeter2Draw_c", "mpRupeeParent"},
        {"CPaneMgrAlpha", "mPane"}, {"CPaneMgr", "mInitSize"}
    }) do
        if not NativeFields.offset(field[1], field[2]) then
            Logger.log("Rupee notice unavailable: required HUD fields are missing")
            return false
        end
    end
    for _, symbol in ipairs({SET, VISIBLE, RESET, POS_X, POS_Y, ADD, BOUNDS}) do
        if not Mixin.resolve(symbol) then
            Logger.log("Rupee notice unavailable: missing " .. symbol)
            return false
        end
    end
    local capture = Safe.try("dMeter2Info_c::readItemTexture", "before", function(ctx)
        local ptr = NativeFields.self(ctx)
        if valid(ptr) then meterInfo = ptr end
    end)
    local updateHud = Safe.try("dMeter2Draw_c::exec", "after", function(ctx)
        local ptr = NativeFields.self(ctx)
        if valid(ptr) then hud = ptr end
    end)
    local destroy = Safe.try("dMeter2Draw_c::~dMeter2Draw_c", "before", function(ctx)
        if NativeFields.self(ctx) == hud then hud = nil end
    end, "")
    local updateBefore = Safe.try("dMeterButton_c::updateText", "before", beforeUpdate)
    local updateAfter = Safe.try("dMeterButton_c::updateText", "after", afterUpdate)
    local destroyButton = Safe.try("dMeterButton_c::~dMeterButton_c", "before", function(ctx)
        if NativeFields.self(ctx) == button then
            restorePosition()
            button = nil
        end
    end, "")
    local replace = Safe.try("dMeter2Info_c::setFloatingMessage", "after", function(ctx)
        if not setting and ctx.ret == 1 then
            if current and (current.status == "loading" or current.status == "loaded") then
                restorePosition()
                current.status = "failed"
                Logger.log("Rupee notice was replaced by a game message")
            end
        end
    end)
    enabled = capture and updateHud and destroy and updateBefore and updateAfter and destroyButton and replace
    if not enabled then Logger.log("Rupee notice unavailable: required HUD hooks are missing") end
    return enabled
end

local function amountText(amount)
    return TEXT_SCALE .. J2D.color(amount < 0 and "red" or "green") ..
        (amount > 0 and "+" or "") .. tostring(amount)
end

local function show(amount, frames, test)
    if type(amount) ~= "number" or amount ~= amount or amount == math.huge or
        amount == -math.huge or amount % 1 ~= 0 or amount == 0 then
        Logger.log("Rupee notice requires a non-zero integer amount")
        return false
    end
    if current and (current.status == "failed" or current.status == "complete") then current = nil end
    if not enabled then return false, "notice hooks unavailable" end
    if not valid(meterInfo) then return false, "meter info unavailable" end
    if not valid(hud) then return false, "HUD unavailable" end
    if current then return false, "notice already active: " .. tostring(current.status) end
    if GameEvents.running() then return false, "game event running" end
    local visible = call(VISIBLE, {"ptr"}, {meterInfo})
    if visible == nil then return false, "message visibility unavailable" end
    if visible ~= 0 then return false, "game floating message visible" end
    local buttonId = valid(button) and NativeFields.read(button, "dMeterButton_c", "mMsgID")
    if valid(button) and buttonId == nil then return false, "HUD message id unavailable" end
    if buttonId == MESSAGE_ID then
        local offset = NativeFields.offset("dMeterButton_c", "mMsgID")
        local ok, err = pcall(Mixin.write, button, offset, "u16", 0xffff)
        if not ok then
            Logger.log("Rupee notice could not clear its stale HUD message: " .. tostring(err))
            return false, "could not clear stale HUD message"
        end
    end
    local result = call(SET, {"ptr", "u16", "i16", "u8"}, {meterInfo, MESSAGE_ID, frames, 0})
    if result ~= 1 then
        Logger.log("Could not start rupee notice")
        return false, "native message start failed"
    end
    current = {status = "loading", text = amountText(amount), elapsed = 0, test = test}
    return true
end

function Notice.show(amount)
    return show(amount, HOLD_FRAMES, false)
end

function Notice.update(amount)
    if type(amount) ~= "number" or amount ~= amount or math.abs(amount) == math.huge or
        amount % 1 ~= 0 or amount == 0 or not current or current.test or
        (current.status ~= "loading" and current.status ~= "loaded") or
        not ownsMessage() or GameEvents.running() then
        return false
    end
    if current.status == "loaded" then
        local offset = NativeFields.offset("dMeterButton_c", "mMsgID")
        local id = valid(button) and NativeFields.read(button, "dMeterButton_c", "mMsgID")
        if not offset or (id ~= MESSAGE_ID and not (current.refreshPending and id == 0xffff)) then
            return false
        end
    end
    setting = true
    local result = call(SET, {"ptr", "u16", "i16", "u8"}, {meterInfo, MESSAGE_ID, HOLD_FRAMES, 0})
    setting = false
    if result ~= 1 then return false end
    if current.status == "loaded" and not current.refreshPending then
        local offset = NativeFields.offset("dMeterButton_c", "mMsgID")
        local ok, err = pcall(Mixin.write, button, offset, "u16", 0xffff)
        if not ok then
            Logger.log("Rupee notice could not refresh its amount: " .. tostring(err))
            return false
        end
        current.refreshPending = true
    end
    current.text = amountText(amount)
    current.elapsed = 0
    current.ending = false
    if current.status == "loaded" then current.loadedAt = 0 end
    return true
end

function Notice.finish()
    if not current or current.test or current.status ~= "loaded" or not ownsMessage() or
        current.elapsed - current.loadedAt < MIN_VISIBLE or GameEvents.running() then
        return false
    end
    if current.ending then return true end
    setting = true
    local result = call(SET, {"ptr", "u16", "i16", "u8"}, {meterInfo, MESSAGE_ID, FADE_FRAMES, 0})
    setting = false
    if result ~= 1 then
        if not current.finishWarning then
            current.finishWarning = true
            Logger.log("Rupee notice could not start its fade-out")
        end
        return false
    end
    current.ending = true
    return true
end

function Notice.showTest()
    return show(-30, HOLD_FRAMES, true)
end

function Notice.setTestOffset(x, y)
    if type(x) ~= "number" or type(y) ~= "number" or x ~= x or y ~= y or
        math.abs(x) > 1000 or math.abs(y) > 1000 then
        return false
    end
    testOffsetX, testOffsetY = x, y
    return true
end

local function cancelCurrent()
    clearOverride()
    restorePosition()
    if (current.status == "loading" or current.status == "loaded") and ownsMessage() then
        call(RESET, {"ptr"}, {meterInfo})
    end
    current = nil
end

function Notice.cancel()
    if current and not current.test then cancelCurrent() end
end

function Notice.cancelTest()
    if current and current.test then cancelCurrent() end
end

function Notice.status()
    return current and current.status
end

function Notice.tick(delta)
    if not current then return end
    if type(delta) ~= "number" or delta ~= delta or delta <= 0 or delta == math.huge then return end
    if current.status == "loading" or current.status == "loaded" then
        current.elapsed = current.elapsed + delta
    end
    if current.status == "loading" then
        if current.elapsed >= 8 then
            if ownsMessage() then call(RESET, {"ptr"}, {meterInfo}) end
            current.status = "failed"
            Logger.log("Rupee notice did not load; retaining the amount in the banner")
        end
    elseif current.status == "loaded" and not ownsMessage() then
        ended()
    end
end

function Notice.stop()
    clearOverride()
    restorePosition()
    if current and (current.status == "loading" or current.status == "loaded") and ownsMessage() then
        call(RESET, {"ptr"}, {meterInfo})
    end
    current, hud, button, meterInfo = nil, nil, nil, nil
end

return Notice
