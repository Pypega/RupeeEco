local ActorClass = require("Courage.ActorClass")
local Actors = require("Courage.Actors")
local Native = require("Augment.Native")
local Player = require("Courage.Player")
local World = require("Courage.World")
local GameEvents = require("Courage.GameEvents")
local Save = require("state.ms_Save")
local NativeFields = require("shared.NativeFields")
local Logger = require("shared.Logger")
local Safe = require("hooks.mh_Safe")
local ItemNames = require("Constant.mc_ItemNames")
local Config = require("config.Config")
local ItemExport = require("state.ms_ItemExport")
local ItemBaseline = require("state.ms_ItemBaseline")

local Discovery = {}
local MAX_RECORDS = 100
local MAX_PENDING = 64
local PENDING_TIMEOUT = 120
local pending, queue = {}, {}
local chestDepth, dialogueDepth, worldDropDepth = 0, 0, 0
local chestStack, dialogueStack = {}, {}
local demoStack, shopStack = {}, {}
local hookStatus = {}
local pickupSaveKey, pickupCount, sessionId, previousSessionId, sessionDirty
local vanillaCapture = false
local vanillaMessage

local function ensureSession(key)
    if not key then
        pickupSaveKey, pickupCount, sessionId = nil, 0, nil
        vanillaCapture, vanillaMessage = false, nil
        return nil
    end
    if pickupSaveKey ~= key or not sessionId then
        local previous = previousSessionId or Save.global().itemDiscoveryLastSessionId
        local value = math.random(0, 999)
        if string.format("%03d", value) == previous then value = (value + 1) % 1000 end
        sessionId = string.format("%03d", value)
        previousSessionId, pickupSaveKey, pickupCount, sessionDirty = sessionId, key, 0, true
        vanillaCapture, vanillaMessage = false, nil
        ItemExport.resetSession()
    end
    return sessionId
end

local function location()
    local result = {stage = World.current_stage(), room = World.current_room()}
    if Config.get("itemDiscoveryCoordinates") then
        result.x, result.y, result.z = Player.get_position()
    end
    return result
end

local function eventContext()
    local event = GameEvents.state()
    if not event then return nil, nil end
    return {
        running = event.running, mode = event.mode, status = event.status,
        eventId = event.event_id, talkXY = event.talk_xy,
        preItemNo = event.pre_item_no, getItemNo = event.get_item_no
    }, event
end

local function actorCandidates(event)
    if not event or not event.running then return nil end
    local roles = {
        {name = "pt1", actor = event.pt1}, {name = "pt2", actor = event.pt2},
        {name = "talk", actor = event.talk_partner}, {name = "door", actor = event.door_partner}
    }
    if not event.pt1 and not event.pt2 and not event.talk_partner and not event.door_partner then return nil end
    local scan = ActorClass.scan_actors(9000)
    if type(scan) ~= "table" or #scan % 10 ~= 0 then
        Logger.log("Item discovery could not inspect event partners: invalid actor scan")
        return nil
    end
    local partners = {}
    for i = 1, #scan, 10 do
        local actorRoles = {}
        for _, role in ipairs(roles) do
            if role.actor and scan[i] == role.actor then actorRoles[#actorRoles + 1] = role.name end
        end
        if #actorRoles > 0 then
            local entry = {
                profile = scan[i + 7], name = Actors.proc_name(scan[i + 7]),
                actorKey = scan[i + 1], runtimeId = ActorClass.id_of(scan[i]),
                actorParams = scan[i + 8], group = scan[i + 6], roles = actorRoles
            }
            if Config.get("itemDiscoveryCoordinates") then
                entry.x, entry.y, entry.z = scan[i + 2], scan[i + 3], scan[i + 4]
            end
            partners[#partners + 1] = entry
        end
    end
    return #partners > 0 and partners or nil
end

local function presentationOrigin()
    if not Config.get("itemDiscoveryCoordinates") then return nil end
    local pos = Native.arg(0, "ptr")
    if not pos then return nil end
    local x = NativeFields.read(pos, "cXyz", "x")
    local y = NativeFields.read(pos, "cXyz", "y")
    local z = NativeFields.read(pos, "cXyz", "z")
    if type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number" then return nil end
    return {x = x, y = y, z = z}
end

local function chestContext(ctx, className)
    local actor = NativeFields.self(ctx)
    if not actor then return {} end
    local params = NativeFields.read(actor, className, "parameters")
    local data = {actorType = className}
    data.actorSetId = NativeFields.read(actor, className, "setID")
    data.runtimeId = ActorClass.id_of(actor)
    if type(params) ~= "number" then return data end
    data.actorParams = params
    if className == "daTbox_c" then
        local flag = math.floor(params / 64) % 64
        local rawItem = NativeFields.read(actor, className, "field_0x982")
        if type(rawItem) == "number" then
            data.chestItemPath = rawItem
            data.configuredItem = math.floor(rawItem / 256) % 256
        end
        data.chestFlag = flag
        data.switchNo = math.floor(params / 4096) % 256
        data.shapeType = math.floor(params / 1048576) % 16
        data.eventNo = math.floor(params / 16777216) % 256
        local stage = World.current_stage()
        if type(stage) == "string" and stage ~= "" and flag < 63 then
            data.checkId = string.format("chest:%s:%d", stage, flag)
        end
    else
        data.configuredItem = params % 256
    end
    return data
end

local function remember(id, source, details)
    if type(id) ~= "number" or id < 0 or id >= 4294967295.0 then return end
    local key = Save.activeKey()
    if not key then return end
    if #pending >= MAX_PENDING then table.remove(pending, 1) end
    pending[#pending + 1] = {
        id = id, source = source, saveKey = key, location = location(), elapsed = 0,
        details = details
    }
end

local function pushDemo(ctx)
    local actor = NativeFields.self(ctx)
    local id = actor and ActorClass.id_of(actor)
    local match
    if id then
        for i = #pending, 1, -1 do
            if pending[i].id == id and pending[i].location.stage == World.current_stage() then
                match = pending[i]
                break
            end
        end
    end
    demoStack[#demoStack + 1] = match or false
end

local function onGrant()
    local source = demoStack[#demoStack]
    if not source and dialogueDepth > 0 then
        local key = Save.activeKey()
        if key then
            source = {source = "dialogue", saveKey = key, location = location(),
                details = dialogueStack[#dialogueStack]}
        end
    end
    if not source or source.saveKey ~= Save.activeKey() then return end
    local item = Native.arg(0, "u8")
    if type(item) ~= "number" or item < 0 or item >= 0xff then return end
    local timestamp = os.date("%Y-%m-%d %H:%M:%S")
    local details = {}
    for key, value in pairs(source.details or {}) do details[key] = value end
    details.eventAtGrant = eventContext()
    local currentSession = ensureSession(source.saveKey)
    pickupCount = pickupCount + 1
    queue[#queue + 1] = {
        saveKey = source.saveKey,
        autoExport = Config.get("itemDiscoveryAutoExport") == true,
        includeCoordinates = Config.get("itemDiscoveryCoordinates") == true,
        vanillaCapture = vanillaCapture,
        pickupCount = pickupCount,
        sessionId = currentSession,
        exportDate = os.date("%Y_%m_%d_%Hhh%Mmm%Sss"),
        record = {
            item = item, name = ItemNames.name(item), source = source.source,
            location = source.location, timestamp = timestamp, details = details
        }
    }
    if source.id then
        for i = #pending, 1, -1 do
            if pending[i] == source then table.remove(pending, i) break end
        end
    end
end

function Discovery.register()
    local function hook(name, phase, callback)
        local ok = Safe.try(name, phase, callback)
        hookStatus[#hookStatus + 1] = {name = name .. " (" .. phase .. ")", available = ok}
        return ok
    end
    local grant = hook("execItemGet", "after", onGrant)
    local demoEnabled, dialogueEnabled = false, false
    local demoBefore = hook("daDitem_c::actionEvent", "before", function(ctx)
        if demoEnabled then pushDemo(ctx) end
    end)
    local demoAfter = hook("daDitem_c::actionEvent", "after", function()
        if demoEnabled then demoStack[#demoStack] = nil end
    end)
    local dialogueBefore = hook("dMsgFlow_c::event017", "before", function(ctx)
        if dialogueEnabled then
            dialogueDepth = dialogueDepth + 1
            local actor = NativeFields.self(ctx)
            local event, eventActors = eventContext()
            dialogueStack[#dialogueStack + 1] = {
                flow = NativeFields.read(actor, "dMsgFlow_c", "mFlow"),
                node = NativeFields.read(actor, "dMsgFlow_c", "mNodeIdx"),
                message = NativeFields.read(actor, "dMsgFlow_c", "mMsg"),
                messageNo = NativeFields.read(actor, "dMsgFlow_c", "mMsgNo"),
                currentMessageNo = NativeFields.read(actor, "dMsgFlow_c", "mNowMsgNo"),
                flowEventId = NativeFields.read(actor, "dMsgFlow_c", "mEventId"),
                eventAtSource = event,
                eventPartners = actorCandidates(eventActors)
            }
        end
    end)
    local dialogueAfter = hook("dMsgFlow_c::event017", "after", function()
        if dialogueEnabled then
            dialogueDepth = math.max(0, dialogueDepth - 1)
            dialogueStack[#dialogueStack] = nil
        end
    end)
    local readyDemo = grant and demoBefore and demoAfter
    local readyDialogue = grant and dialogueBefore and dialogueAfter
    demoEnabled, dialogueEnabled = readyDemo, readyDialogue
    for _, symbol in ipairs({"dShopSystem_c::seq_start", "dShopSystem_c::seq_decide_yes"}) do
        local scope = {enabled = false}
        local before = hook(symbol, "before", function(ctx)
            if scope.enabled then shopStack[#shopStack + 1] = NativeFields.self(ctx) or false end
        end)
        local after = hook(symbol, "after", function()
            if scope.enabled then shopStack[#shopStack] = nil end
        end)
        scope.enabled = before and after
    end
    local chestScopes = {}
    for _, symbol in ipairs({"daTbox_c::setGetDemoItem", "daTbox2_c::setGetDemoItem"}) do
        local scope = {enabled = false}
        local before = hook(symbol, "before", function(ctx)
            if scope.enabled then
                chestDepth = chestDepth + 1
                chestStack[#chestStack + 1] = chestContext(ctx, symbol:match("^(.-)::"))
            end
        end)
        local after = hook(symbol, "after", function()
            if scope.enabled then
                chestDepth = math.max(0, chestDepth - 1)
                chestStack[#chestStack] = nil
            end
        end)
        scope.enabled = before and after
        chestScopes[#chestScopes + 1] = scope.enabled
    end
    local worldDropScope = {enabled = false}
    local dropBefore = hook("daItem_c::procInitGetDemoEvent", "before", function()
        if worldDropScope.enabled then worldDropDepth = worldDropDepth + 1 end
    end)
    local dropAfter = hook("daItem_c::procInitGetDemoEvent", "after", function()
        if worldDropScope.enabled then worldDropDepth = math.max(0, worldDropDepth - 1) end
    end)
    worldDropScope.enabled = dropBefore and dropAfter
    local function demoDetails(isChest, isPresented)
        local details = {}
        local event, eventActors = eventContext()
        details.eventAtSource = event
        if isChest then
            for key, value in pairs(chestStack[#chestStack] or {}) do details[key] = value end
        else
            details.eventPartners = actorCandidates(eventActors)
            local shop = shopStack[#shopStack]
            if shop then details.shopCursor = NativeFields.read(shop, "dShopSystem_c", "mCursorPos") end
        end
        details.presentationItem = Native.arg(1, "i32")
        if isPresented then
            details.presentationFlags = Native.arg(2, "u8")
            details.itemBitNo = Native.arg(3, "i32")
            details.requestedRoom = Native.arg(4, "i32")
        else
            details.itemBitNo = Native.arg(2, "i32")
            details.requestedRoom = Native.arg(3, "i32")
        end
        if type(details.configuredItem) == "number" and details.configuredItem < 255 then
            details.configuredName = ItemNames.name(details.configuredItem)
        else
            details.configuredItem = nil
        end
        if type(details.presentationItem) == "number" and details.presentationItem >= 0 and
            details.presentationItem < 255 then
            details.presentationName = ItemNames.name(details.presentationItem)
        end
        details.origin = presentationOrigin()
        return details
    end
    local chest = hook("fopAcM_createItemForTrBoxDemo", "after", function(ctx)
        if readyDemo and chestDepth > 0 then
            remember(ctx.ret, "chest", demoDetails(true, false))
        elseif readyDemo and chestScopes[1] and chestScopes[2] and worldDropScope.enabled and
            worldDropDepth == 0 then
            remember(ctx.ret, "pickup", demoDetails(false, false))
        end
    end)
    local presented = hook("fopAcM_createItemForPresentDemo", "after", function(ctx)
        if readyDemo and chestScopes[1] and chestScopes[2] then
            remember(ctx.ret, chestDepth > 0 and "chest" or "presented", demoDetails(chestDepth > 0, true))
        end
    end)
    Discovery.capabilities = {
        chest = readyDemo and chest and (chestScopes[1] or chestScopes[2]),
        pickup = readyDemo and chest and worldDropScope.enabled and chestScopes[1] and chestScopes[2],
        presented = readyDemo and presented and chestScopes[1] and chestScopes[2],
        dialogue = readyDialogue
    }
    if not Discovery.capabilities.chest or not Discovery.capabilities.pickup or
        not Discovery.capabilities.presented or
        not Discovery.capabilities.dialogue then
        Logger.log("Item discovery is partially unavailable; see discovery hook status")
    end
end

function Discovery.status()
    local currentSession = ensureSession(Save.activeKey())
    return {
        capabilities = Discovery.capabilities or {}, hooks = hookStatus,
        sessionId = currentSession,
        vanillaCapture = vanillaCapture, vanillaMessage = vanillaMessage
    }
end

function Discovery.setVanillaCapture(enabled)
    if type(enabled) ~= "boolean" or not ensureSession(Save.activeKey()) then
        return false
    end
    vanillaCapture = enabled
    vanillaMessage = nil
    return true
end

function Discovery.sessionId()
    return ensureSession(Save.activeKey())
end

function Discovery.tick(delta)
    ensureSession(Save.activeKey())
    if type(delta) == "number" and delta > 0 and delta == delta and delta < math.huge then
        local key = Save.activeKey()
        for i = #pending, 1, -1 do
            local entry = pending[i]
            entry.elapsed = entry.elapsed + delta
            if entry.saveKey ~= key or entry.elapsed >= PENDING_TIMEOUT then
                table.remove(pending, i)
            end
        end
    end
    if sessionDirty then
        Save.global().itemDiscoveryLastSessionId = previousSessionId
        Save.persist()
        sessionDirty = false
    end
    if #queue == 0 then return false end
    local wrote = false
    for _, entry in ipairs(queue) do
        local save = Save.getSave(entry.saveKey)
        if save then
            if type(save.discovery) ~= "table" then save.discovery = {} end
            if type(save.discovery.items) ~= "table" then save.discovery.items = {} end
            local records = save.discovery.items
            records[#records + 1] = entry.record
            while #records > MAX_RECORDS do table.remove(records, 1) end
            wrote = true
            if entry.vanillaCapture then
                local ok, message = ItemBaseline.capture(entry.record, "vanilla session")
                if not ok then
                    vanillaMessage = message
                    Logger.log(message)
                end
            end
            if entry.autoExport then
                ItemExport.write({entry.record}, entry.includeCoordinates, entry.sessionId,
                    entry.pickupCount, entry.exportDate)
            end
        else
            Logger.log("Item discovery could not find its save; record was not stored")
        end
    end
    queue = {}
    if wrote then Save.persist() end
    return wrote
end

function Discovery.reset()
    pending, demoStack, chestStack, dialogueStack, shopStack = {}, {}, {}, {}, {}
    chestDepth, dialogueDepth, worldDropDepth = 0, 0, 0
    pickupSaveKey, pickupCount, sessionId = nil, 0, nil
    vanillaCapture, vanillaMessage = false, nil
end

return Discovery
