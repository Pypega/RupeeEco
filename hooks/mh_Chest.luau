local Actors = require("Courage.Actors")
local ActorClass = require("Courage.ActorClass")
local World = require("Courage.World")
local Player = require("Courage.Player")
local Input = require("Courage.Input")
local UI = require("Courage.UI")
local GameEvents = require("Courage.GameEvents")
local Native = require("Augment.Native")
local Mixin = require("Augment.Mixin")
local NativeFields = require("shared.NativeFields")
local Logger = require("shared.Logger")
local Gambling = require("logic.economy.le_Gambling")
local Dialog = require("ui.Native_Gambling")
local Notifications = require("ui.Notifications")
local RupeeChanges = require("ui.Rupee_Changes")
local Save = require("state.ms_Save")
local mh_Safe = require("hooks.mh_Safe")

local mh_Chest = {}
local chestId
local attempted = false
local enabled = false
local deleteSymbol
local returnOffset
local itemOffset
local orderSymbol
local waitSymbol = "daAlink_c::procWaitInit"
local session
local bypassOrder = false
local fees = {10, 50, 100}
local MOD_ID = "idRupeeEco"

local function publish(view)
    Gambling.setView(view)
    local state = UI.getState(MOD_ID)
    state.gambling = view
    UI.setState(MOD_ID, state)
end

local function closePopup()
    publish(nil)
    if not UI.getState(MOD_ID).notification then
        UI.hidePopup(MOD_ID)
    end
end

local function showError(message)
    session.phase = "error"
    session.ready = false
    publish({title = "Gambling chest", message = message, hint = "A or B: close"})
    if not UI.isPopupShown(MOD_ID) and not UI.showPopup(MOD_ID) then
        Logger.log("Could not display gambling error: " .. tostring(message))
        session = nil
        publish(nil)
    end
end

local function showResult(message)
    session.resultMessage = message
    local ok, err = Dialog.start(message, nil)
    if not ok then
        Logger.log("Could not show gambling result: " .. tostring(err))
        showError(message)
        return
    end
    session.phase = "result"
end

local function cancelSession()
    if session then
        if session.phase == "error" then
            closePopup()
        end
        session = nil
    end
end

local function isOurChest(ctx)
    if not chestId then
        return false
    end
    local actor = NativeFields.self(ctx)
    return actor ~= nil and actor == ActorClass.find_any(chestId)
end

local function removeChest()
    if not chestId then
        return
    end
    local actor = ActorClass.find_any(chestId)
    if actor then
        local ok, result, err = pcall(Mixin.call, deleteSymbol, {"ptr"}, {actor})
        if not ok or result == nil or result == 0 then
            Logger.log("Could not remove test chest: " .. tostring(ok and (err or result) or result))
            return false
        end
    end
    chestId = nil
    return true
end

function mh_Chest.register()
    local kind
    returnOffset, kind = NativeFields.offset("daTbox_c", "field_0x718")
    local itemKind
    itemOffset, itemKind = NativeFields.offset("daTbox_c", "field_0x982")
    deleteSymbol = Native.resolveSig("fopAcM_delete", "ptr")
    orderSymbol = Native.resolveSig("fopAcM_orderTreasureEvent", "ptr,ptr,u16,u16")
    if returnOffset == nil or kind ~= "u8" or itemOffset == nil or itemKind ~= "u16" or
        not deleteSymbol or not orderSymbol or not Mixin.resolve(waitSymbol) then
        Logger.log("Gambling chest disabled: required native fields or functions are unavailable")
        return
    end

    local orderHook = mh_Safe.try("fopAcM_orderTreasureEvent", "before", function(ctx)
        local actor = chestId and ActorClass.find_any(chestId)
        if bypassOrder or not actor or Native.arg(1, "ptr") ~= actor then
            return
        end
        ctx.cancelled = true
        ctx.ret = 0
        if session then
            return
        end
        local saveKey = Save.activeKey()
        if not saveKey then
            Logger.log("Gambling chest unavailable: no active save")
            return
        end
        local player = Native.arg(0, "ptr")
        local ok, result, reason = pcall(Mixin.call, waitSymbol, {"ptr"}, {player})
        if not ok or result == nil then
            Logger.log("Could not stop Link for gambling: " .. tostring(ok and reason or result))
            return
        end
        session = {phase = "select", player = player, saveKey = saveKey}
        RupeeChanges.deferActive()
        local started, err = Dialog.start("Choose your wager:", {
            "10 rupees - standard", "50 rupees - boosted", "100 rupees - jackpot boost"
        })
        if not started then
            Logger.log("Could not start gambling selection: " .. tostring(err))
            showError(err)
        end
    end)
    local inputHook = mh_Safe.try("daAlink_c::checkNextAction", "before", function(ctx)
        if session and session.phase == "error" and
            NativeFields.self(ctx) == session.player then
            ctx.ret = 1
            ctx.cancelled = true
        end
    end)
    local itemHook = mh_Safe.try("daTbox_c::setGetDemoItem", "before", function(ctx)
        if not isOurChest(ctx) then
            return
        end
        local actor = NativeFields.self(ctx)
        -- The native rupee-return path closes the chest without granting the displayed item.
        local ok, err = pcall(Mixin.write, actor, returnOffset, "u8", 1)
        if not ok then
            Logger.log("Could not make gambling chest reusable: " .. tostring(err))
        end
        if session and session.phase == "ordered" then
            session.phase = "settling"
            local settled, result, failure = pcall(function()
                if not ok or NativeFields.read(actor, "daTbox_c", "field_0x718") ~= 1 then
                    return nil, "The chest could not open safely. No wager was charged."
                end
                if Save.activeKey() ~= session.saveKey then
                    return nil, "The active save changed. No wager was charged."
                end
                return Gambling.settle(session.fee, session.prize)
            end)
            if not settled then
                Logger.log("Gambling transaction failed: " .. tostring(result))
                session.message = "Transaction error; check your rupees before trying again."
            elseif not result then
                Logger.log("Gambling settlement rejected: " .. tostring(failure))
                session.message = failure
            else
                session.jackpot = result.prize == Gambling.JACKPOT
            end
            session.phase = "spinning"
            session.elapsed = 0
        end
    end)
    local openHook = mh_Safe.try("daTbox_c::OpenInit_com", "before", function(ctx)
        if isOurChest(ctx) and NativeFields.read(NativeFields.self(ctx), "daTbox_c", "field_0x718") ~= 1 then
            ctx.cancelled = true
            Logger.log("Blocked gambling chest opening because its return state was not set")
        end
    end)
    enabled = orderHook and inputHook and itemHook and openHook and Dialog.register()
    if not enabled then
        Logger.log("Gambling chest disabled: required hooks are unavailable")
    end
end

function mh_Chest.isActive()
    return session ~= nil
end

local function confirmWager()
    local fee = fees[session.selected]
    if Player.get_rupees() < fee then
        showResult("Not enough rupees.\nNo wager was charged.")
        return
    end
    if Save.activeKey() ~= session.saveKey then
        showResult("The active save changed. No wager was charged.")
        return
    end
    local actor = ActorClass.find_any(chestId)
    if not actor or Player.actor() ~= session.player or GameEvents.running() then
        showResult("The chest is unavailable. No wager was charged.")
        return
    end
    local prize, item = Gambling.roll(fee)
    Logger.debug(string.format("Gambling wager selected: wager=%d prize=%d wallet=%s",
        fee, prize, tostring(Player.get_rupees())))
    local previous = NativeFields.read(actor, "daTbox_c", "field_0x982")
    if type(previous) ~= "number" then
        showResult("Could not prepare the chest. No wager was charged.")
        return
    end
    local itemValue = bit32.band(previous, 0xff) + item * 256
    local ok, err = pcall(Mixin.write, actor, itemOffset, "u16", itemValue)
    if not ok or NativeFields.read(actor, "daTbox_c", "field_0x982") ~= itemValue then
        Logger.log("Could not prepare gambling chest prize: " .. tostring(err))
        showResult("Could not prepare the chest. No wager was charged.")
        return
    end
    session.fee, session.prize, session.phase, session.elapsed = fee, prize, "ordered", 0
    bypassOrder = true
    local called, result, reason = pcall(Mixin.call, orderSymbol, {"ptr", "ptr", "u16", "u16"},
        {session.player, actor, 0, 0})
    bypassOrder = false
    if not called or not result or result == 0 then
        Logger.log("Could not start gambling chest event: " .. tostring(called and reason or result))
        showResult("The chest could not open. No wager was charged.")
    end
end

local function tickSession(delta)
    if not session then
        return
    end
    if session.phase == "ordered" then
        session.elapsed = session.elapsed + (delta or 0)
        if session.elapsed >= 10 then
            showResult("The chest did not open. No wager was charged.")
        end
        return
    elseif session.phase == "spinning" then
        if not GameEvents.running() then
            Logger.debug(string.format("Gambling chest event ended after %.2fs; wallet=%s",
                session.elapsed, tostring(Player.get_rupees())))
            if session.message then
                showError(session.message)
            else
                if session.jackpot and not Notifications.show("Jackpot", 3) then
                    Logger.log("Could not display gambling jackpot notification")
                end
                cancelSession()
            end
        else
            session.elapsed = session.elapsed + (delta or 0)
            if session.elapsed >= 10 and not session.waitLogged then
                session.waitLogged = true
                local state = GameEvents.state()
                Logger.log("Gambling chest event still running after 10s: mode=" ..
                    tostring(state and state.mode) .. " event_id=" .. tostring(state and state.event_id))
            end
        end
        return
    elseif session.phase == "select" or session.phase == "result" then
        local phase = session.phase
        local status, choice = Dialog.tick(delta)
        if status == "error" then
            Logger.log("Gambling " .. phase .. " dialogue failed: " .. tostring(choice))
            showError(phase == "result" and session.resultMessage or choice)
        elseif status == "complete" then
            if phase == "result" or choice == 0 then
                cancelSession()
            else
                session.selected = choice
                confirmWager()
            end
        end
        return
    elseif session.phase ~= "error" then
        return
    end
    local buttons = Input.BUTTON
    local held = Input.pad_hold()
    if not session.ready then
        session.ready = bit32.band(held, bit32.bor(buttons.A, buttons.B)) == 0
        return
    end
    local pressed = Input.pad_trigger()
    if bit32.band(pressed, bit32.bor(buttons.A, buttons.B)) ~= 0 then
        cancelSession()
    end
end

function mh_Chest.tick(delta)
    if not enabled then
        return
    end
    if World.current_stage() ~= "R_SP116" or World.current_room() ~= 5 then
        cancelSession()
        if Dialog.shutdown() == false then
            return
        end
        if removeChest() == false then
            return
        end
        attempted = false
        return
    end
    tickSession(delta)
    if attempted then
        return
    end
    attempted = true

    local flags = {ActorClass.stage_flags_get(5)}
    if type(flags[13]) ~= "number" or bit32.band(flags[13], 0x80000000) ~= 0 then
        Logger.log("Test chest disabled for this visit: treasure flag 63 is unavailable or already set")
        return
    end

    local id, err = Actors.spawn_id("TBOX", 1471.9005, -1150, 3772.8433, 0x4000, 5, 0xFF2FFFC0)
    if not id then
        Logger.log("Could not spawn test chest: " .. tostring(err))
        return
    end
    chestId = id
    if not Dialog.spawn(1471.9005, -1150, 3772.8433, 5) then
        removeChest()
        return
    end
    Logger.debug("Spawned reusable test chest: " .. tostring(id))
end

function mh_Chest.shutdown()
    cancelSession()
    Dialog.shutdown()
    removeChest()
    attempted = false
end

return mh_Chest
