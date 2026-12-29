local mh_Safe = require("hooks.mh_Safe")
local Mixin = require("Augment.Mixin")
local Player = require("Courage.Player")
local Logger = require("shared.Logger")
local NativeFields = require("shared.NativeFields")
local le_Twilight = require("logic.economy.le_Twilight")
local Config = require("config.Config")

local mh_Heart = {}
local GREY_PALETTE = 7
local PICTURE_EX = 0x50494332
local POINTER_SIZE = 8
local MAX_HEARTS = 20
local UPDATE_INTERVAL = 0.5
local RUPEE_TAG = 0x72757069
local RUPEE_PALETTES = {blue = 2, yellow = 3, red = 4, purple = 5, orange = 6, silver = 7}

local hud = {ptr = nil, positions = {}, pictures = {}, life = 0, lastUpdated = 0}
local meterInfo
local tinted = {}
local rupee = {picture = nil, snapshot = nil, palette = nil}
local warned = {}
local enabled = false
local lastUpdate = -math.huge

local function warnOnce(key, message)
    if not warned[key] then
        warned[key] = true
        Logger.log(message)
    end
end

local function isValidPointer(ptr)
    if type(ptr) ~= "userdata" then
        return false
    end
    local str = tostring(ptr)
    return str ~= "userdata: 0x0000000000000000" and not str:find("0x0+$")
end

local function read(ptr, offset, kind, label)
    local ok, value = pcall(Mixin.read, ptr, offset, kind)
    if not ok or value == nil then
        warnOnce(label, "HUD color read failed (" .. label .. "): " .. tostring(value))
        return nil
    end
    return value
end

local function call(symbol, kinds, values)
    local ok, value, reason = pcall(Mixin.call, symbol, kinds, values)
    if not ok or value == nil then
        warnOnce(symbol, "HUD color call failed (" .. symbol .. "): " .. tostring(ok and reason or value))
        return nil
    end
    return value
end

local function fieldPointer(ptr, structName, fieldName, extra)
    local offset = NativeFields.offset(structName, fieldName)
    if offset == nil or not isValidPointer(ptr) then
        return nil
    end
    local value = read(ptr, offset + (extra or 0), "ptr", structName .. "." .. fieldName)
    return isValidPointer(value) and value or nil
end

local function pictureFromManager(manager)
    local pane = fieldPointer(manager, "CPaneMgrAlpha", "mPane")
    if not pane then
        return nil
    end
    local kind = NativeFields.read(pane, "J2DPane", "mKind")
    return kind == PICTURE_EX and pane or nil
end

local function snapshotPicture(picture, subject)
    local material = fieldPointer(picture, "J2DPictureEx", "mMaterial")
    local block = material and fieldPointer(material, "J2DMaterial", "mTevBlock")
    if not block then
        return nil
    end

    local vtable = read(block, 0, "ptr", "material vtable")
    -- Resolve the virtual methods instead of invoking them on an unknown block type.
    local okType, expectedType = pcall(Mixin.resolve, "J2DTevBlock2::getType")
    local okMax, expectedMax = pcall(Mixin.resolve, "J2DTevBlock2::getMaxStage")
    if not isValidPointer(vtable) or not okType or not okMax or
        not isValidPointer(expectedType) or not isValidPointer(expectedMax) or
        read(vtable, 3 * POINTER_SIZE, "ptr", "material type") ~= expectedType or
        read(vtable, 4 * POINTER_SIZE, "ptr", "material capacity") ~= expectedMax then
        warnOnce(subject .. "-material-type", subject .. ": unsupported material; leaving it unchanged")
        return nil
    end

    local first = NativeFields.offset("J2DTevBlock2", "mTevOrder")
    local last = NativeFields.offset("J2DTevBlock2", "mTevSwapModeTable")
    local corners = NativeFields.offset("J2DPicture", "mCornerColor")
    if first == nil or last == nil or corners == nil or last <= first or last - first > 256 then
        warnOnce(subject .. "-material-layout", subject .. ": unsupported material layout; leaving it unchanged")
        return nil
    end

    local snapshot = {block = block, first = first, corners = corners, material = {}, vertex = {}}
    for offset = first, last - 1 do
        local value = read(block, offset, "u8", "material colors")
        if value == nil then return nil end
        snapshot.material[#snapshot.material + 1] = value
    end
    for offset = 0, 15 do
        local value = read(picture, corners + offset, "u8", "vertex colors")
        if value == nil then return nil end
        snapshot.vertex[#snapshot.vertex + 1] = value
    end
    return snapshot
end

local function restore(picture, snapshot)
    local ok, reason = pcall(function()
        for index, value in ipairs(snapshot.material) do
            Mixin.write(snapshot.block, snapshot.first + index - 1, "u8", value)
        end
        if snapshot.swapOffset then
            Mixin.write(snapshot.block, snapshot.swapOffset, "u8", snapshot.swapValue)
        end
        for index, value in ipairs(snapshot.vertex) do
            Mixin.write(picture, snapshot.corners + index - 1, "u8", value)
        end
    end)
    if not ok then
        warnOnce("restore", "HUD color restore failed: " .. tostring(reason))
    end
    return ok
end

local function makeRupeeGrayscale(snapshot)
    local stage = NativeFields.offset("J2DTevBlock2", "mTevStage")
    local selector = NativeFields.offset("J2DTevStage", "field_0x7")
    local swap = NativeFields.offset("J2DTevBlock2", "mTevSwapModeTable")
    if stage == nil or selector ~= 7 or swap == nil or
        stage + selector < snapshot.first or stage + 8 + selector >= swap or
        swap ~= snapshot.first + #snapshot.material then
        warnOnce("rupee-swap-layout", "Rupee HUD color: unsupported grayscale material layout")
        return false
    end
    local first = read(snapshot.block, stage + selector, "u8", "rupee texture selector")
    local second = read(snapshot.block, stage + 8 + selector, "u8", "rupee raster selector")
    local original = read(snapshot.block, swap + 1, "u8", "rupee swap table")
    if first == nil or second == nil or original == nil then return false end
    if first % 4 == 1 or second % 4 == 1 or math.floor(second / 4) % 4 == 1 then
        warnOnce("rupee-swap-used", "Rupee HUD color: grayscale swap table is already in use")
        return false
    end
    snapshot.swapOffset, snapshot.swapValue = swap + 1, original
    local ok, reason = pcall(function()
        -- Replicate the texture's green channel into RGB while preserving its alpha.
        Mixin.write(snapshot.block, swap + 1, "u8", 0x57)
        Mixin.write(snapshot.block, stage + selector, "u8",
            first - (math.floor(first / 4) % 4) * 4 + 4)
    end)
    if not ok then
        warnOnce("rupee-swap-write", "Rupee HUD grayscale failed: " .. tostring(reason))
    end
    return ok
end

local function setGrey(picture, grey)
    local snapshot = tinted[picture]
    if not grey then
        if snapshot and restore(picture, snapshot) then
            tinted[picture] = nil
        end
        return
    end
    if not isValidPointer(meterInfo) then
        return
    end
    if snapshot then
        local unchanged = true
        for _, change in ipairs(snapshot.greyChanges) do
            local value = read(change.ptr, change.offset, "u8", "heart tint")
            if value == nil then return end
            if value ~= change.value then
                unchanged = false
                break
            end
        end
        if unchanged then return end
    else
        snapshot = snapshotPicture(picture, "Twilight hearts")
        if not snapshot then return end
        tinted[picture] = snapshot
    end
    if not call("dMeter2Info_c::set1stColor", {"ptr", "u8", "ptr"},
        {meterInfo, GREY_PALETTE, picture}) then
        if restore(picture, snapshot) then
            tinted[picture] = nil
        end
        return
    end
    local applied = snapshotPicture(picture, "Twilight hearts")
    if not applied then
        if restore(picture, snapshot) then tinted[picture] = nil end
        return
    end
    local changes = {}
    for index, value in ipairs(applied.material) do
        if value ~= snapshot.material[index] then
            changes[#changes + 1] = {ptr = snapshot.block, offset = snapshot.first + index - 1, value = value}
        end
    end
    for index, value in ipairs(applied.vertex) do
        if value ~= snapshot.vertex[index] then
            changes[#changes + 1] = {ptr = picture, offset = snapshot.corners + index - 1, value = value}
        end
    end
    snapshot.greyChanges = changes
end

local function updateRupeeColor()
    if not isValidPointer(meterInfo) then return end
    if not rupee.picture then
        local manager = fieldPointer(hud.ptr, "dMeter2Draw_c", "mpRupeeParent")
        local root = manager and fieldPointer(manager, "CPaneMgrAlpha", "mPane")
        if not root then return end
        local tagOffset = NativeFields.offset("J2DPane", "mInfoTag")
        if tagOffset == nil then return end
        local child = call("J2DPane::getFirstChildPane", {"ptr"}, {root})
        local count = 0
        while isValidPointer(child) and count < 64 do
            if NativeFields.read(child, "J2DPane", "mKind") == PICTURE_EX and
                read(child, tagOffset, "u32", "rupee pane tag") == RUPEE_TAG and
                read(child, tagOffset + 4, "u32", "rupee pane tag") == 0 then
                rupee.picture = child
                break
            end
            child = call("J2DPane::getNextChildPane", {"ptr"}, {child})
            count = count + 1
        end
        if not rupee.picture then
            warnOnce("rupee-pane", "Rupee HUD color: icon pane not found; leaving it unchanged")
            return
        end
    end

    local difficulty = Config.getDifficulty()
    local palette = RUPEE_PALETTES[difficulty]
    if difficulty ~= "green" and not palette then
        warnOnce("rupee-difficulty", "Rupee HUD color: unknown difficulty " .. tostring(difficulty))
        return
    end
    if palette == rupee.palette then return end
    if not palette then
        if rupee.snapshot and restore(rupee.picture, rupee.snapshot) then
            rupee.snapshot = nil
            rupee.palette = nil
        end
        return
    end
    if not rupee.snapshot then
        rupee.snapshot = snapshotPicture(rupee.picture, "Rupee HUD color")
        if not rupee.snapshot then return end
    elseif rupee.palette then
        if not restore(rupee.picture, rupee.snapshot) then return end
        rupee.palette = nil
    end
    if call("dMeter2Info_c::set1stColor", {"ptr", "u8", "ptr"},
        {meterInfo, palette, rupee.picture}) and
        makeRupeeGrayscale(rupee.snapshot) then
        rupee.palette = palette
    elseif restore(rupee.picture, rupee.snapshot) then
        rupee.snapshot = nil
        rupee.palette = nil
    end
end

local function addBigHeartPictures(manager)
    local root = fieldPointer(manager, "CPaneMgrAlpha", "mPane")
    if not root then return end
    local pending = {root}
    local visited = 0
    while #pending > 0 and visited < 64 do
        local pane = table.remove(pending)
        visited = visited + 1
        if NativeFields.read(pane, "J2DPane", "mKind") == PICTURE_EX then
            hud.pictures[pane] = "big"
        end
        local child = call("J2DPane::getFirstChildPane", {"ptr"}, {pane})
        local siblings = 0
        while isValidPointer(child) and siblings < 64 do
            pending[#pending + 1] = child
            siblings = siblings + 1
            child = call("J2DPane::getNextChildPane", {"ptr"}, {child})
        end
    end
    if #pending > 0 then
        warnOnce("heart-tree", "Twilight hearts: big-heart pane tree exceeded its safety limit")
    end
end

local function indexPictures(ptr)
    hud.pictures = {}
    for index = 0, MAX_HEARTS - 1 do
        local manager = fieldPointer(ptr, "dMeter2Draw_c", "mpLifeTexture",
            (index * 2 + 1) * POINTER_SIZE)
        local picture = manager and pictureFromManager(manager)
        if picture then
            hud.pictures[picture] = index
        end
    end
    local big = fieldPointer(ptr, "dMeter2Draw_c", "mpBigHeart")
    if big then addBigHeartPictures(big) end
end

local function updateColors()
    if not enabled or not isValidPointer(hud.ptr) then return end
    if not isValidPointer(meterInfo) then
        warnOnce("meter-info", "Twilight hearts are waiting for item UI initialization")
        return
    end
    local count = math.max(0, math.min(MAX_HEARTS, le_Twilight.getState().greyHeartCount))
    local bigIndex = math.ceil(hud.life / 4) - 1
    for picture, index in pairs(hud.pictures) do
        local grey = index == "big" and bigIndex >= 0 and bigIndex < count or
            type(index) == "number" and index < count
        setGrey(picture, grey)
    end
end

local function captureLife(ctx)
    local ptr = NativeFields.self(ctx)
    if not isValidPointer(ptr) then return end
    if hud.ptr ~= ptr then
        hud.ptr = ptr
        hud.pictures = {}
        tinted = {}
        rupee = {picture = nil, snapshot = nil, palette = nil}
    end
    hud.lastUpdated = os.clock()
    local ok, life, x, y = pcall(function()
        return Mixin.arg(1, "i16"), Mixin.arg(2, "f32"), Mixin.arg(3, "f32")
    end)
    if not ok then
        warnOnce("life-args", "Twilight heart HUD arguments unavailable: " .. tostring(life))
        return
    end
    hud.life = life
    hud.positions = {x, y}
end

local function afterLife()
    if not enabled or not isValidPointer(hud.ptr) then return end
    indexPictures(hud.ptr)
    updateColors()
end

local function updateOnExec(ctx)
    if not enabled or NativeFields.self(ctx) ~= hud.ptr then return end
    hud.lastUpdated = os.clock()
    if hud.lastUpdated - lastUpdate >= UPDATE_INTERVAL then
        lastUpdate = hud.lastUpdated
        updateColors()
        updateRupeeColor()
    end
end

function mh_Heart.refresh()
    if not isValidPointer(hud.ptr) or #hud.positions ~= 2 or os.clock() - hud.lastUpdated > 2 then
        return false
    end
    local okMax, maxLife = pcall(Player.get_max_hearts)
    local okLife, life = pcall(Player.get_hearts)
    if not okMax or not okLife or type(maxLife) ~= "number" or type(life) ~= "number" then
        warnOnce("refresh-life", "Twilight heart refresh could not read player health")
        return false
    end
    -- The player API returns quarters; drawLife expects five pieces per heart.
    local maxLifePieces = math.floor(maxLife / 4) * 5
    return call("dMeter2Draw_c::drawLife", {"ptr", "i16", "i16", "f32", "f32"},
        {hud.ptr, maxLifePieces, math.floor(life), hud.positions[1], hud.positions[2]}) ~= nil
end

function mh_Heart.shutdown()
    for picture, snapshot in pairs(tinted) do
        restore(picture, snapshot)
    end
    if rupee.picture and rupee.snapshot then
        restore(rupee.picture, rupee.snapshot)
    end
    rupee = {picture = nil, snapshot = nil, palette = nil}
    tinted = {}
    hud.ptr = nil
    hud.pictures = {}
end

function mh_Heart.register()
    local capture = mh_Safe.try("dMeter2Info_c::readItemTexture", "before", function(ctx)
        local ptr = NativeFields.self(ctx)
        if isValidPointer(ptr) then meterInfo = ptr end
    end)
    local destroy = mh_Safe.try("dMeter2Draw_c::~dMeter2Draw_c", "before", function(ctx)
        if NativeFields.self(ctx) == hud.ptr then mh_Heart.shutdown() end
    end, "")
    local before = mh_Safe.try("dMeter2Draw_c::drawLife", "before", captureLife)
    local after = mh_Safe.try("dMeter2Draw_c::drawLife", "after", afterLife)
    local exec = mh_Safe.try("dMeter2Draw_c::exec", "after", updateOnExec)
    enabled = capture and destroy and before and after and exec
    if not enabled then
        Logger.log("Twilight heart colors disabled: required HUD hooks are unavailable")
    end
end

return mh_Heart
