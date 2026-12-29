-- REVIEW: 05.10.2026
local mh_Safe = require("hooks.mh_Safe")
local Mixin = require("Augment.Mixin")
local CourageHooks = require("Courage.Hooks")
local World = require("Courage.World")
local NativeFields = require("shared.NativeFields")
local Logger = require("shared.Logger")
local Config = require("config.Config")
local ls_Stats = require("logic.stats.ls_Stats")
local le_Effects = require("logic.economy.le_Effects")
local le_Random = require("logic.economy.le_Random")

local mh_Item = {}
local hookshotPlayer, hookshotCharged

local normalOrHigher = {yellow = true, red = true, purple = true, orange = true, silver = true}
local itemDungeons = {
    ["Boomerang"] = "D_MN05",
    ["Bow"] = "D_MN04",
    ["Bomb arrow"] = "D_MN04",
    ["Clawshot"] = {"D_MN01", "D_MN07"},
    ["Spinner"] = "D_MN10",
    ["Ball and Chain"] = "D_MN11",
    ["Dominion Rod"] = "D_MN06"
}

local function matchesDungeon(stage, prefix)
    return stage == prefix or
        (stage:sub(1, #prefix) == prefix and stage:sub(#prefix + 1):match("^[A-Z]$") ~= nil)
end

local function dungeonDiscount(itemName)
    local stage = World.current_stage()
    if type(stage) ~= "string" then
        Logger.log("Item dungeon discount unavailable: current stage could not be read")
        return false
    end
    if matchesDungeon(stage, "D_MN08") or matchesDungeon(stage, "D_MN09") then
        return stage, 0.5
    end
    local stages = itemDungeons[itemName]
    if not stages then
        return false
    end
    if type(stages) == "string" then
        stages = {stages}
    end
    for _, prefix in ipairs(stages) do
        if matchesDungeon(stage, prefix) then
            return stage, 0.2
        end
    end
    return false
end

local function onItemUse(itemName, combat, candidate)
    ls_Stats.incrementCounter("itemUses")
    if candidate and not Config.get("newEventsLive") then
        Logger.debug("[dry-run] Item use detected: " .. itemName)
        return
    end
    if combat then
        if not le_Random.chance(Config.get("itemUseCostChance")) then
            return
        end
    elseif not normalOrHigher[Config.getDifficulty()] then
        return
    end

    local amount = Config.get("itemUseCostAmount")
    if amount > 0 then
        local stage, factor = dungeonDiscount(itemName)
        if stage then
            local discounted = math.max(1, math.floor(amount * factor + 0.5))
            Logger.debug("Dungeon item discount: " .. itemName .. " in " .. stage ..
                ", base cost " .. tostring(amount) .. " -> " .. tostring(discounted) .. " (before scaling)")
            amount = discounted
        end
    end
    le_Effects.loseRupees(amount, ls_Stats.itemSource(itemName))
end

local function afterSuccessfulUse(itemName, combat)
    return function(ctx)
        if ctx.ret == 1 or ctx.ret == true then
            onItemUse(itemName, combat, true)
        end
    end
end

local function validPointer(ptr)
    return ptr ~= nil and not tostring(ptr):find("0x0+$")
end

local function registerClawshot()
    local shotTracking = mh_Safe.try("daAlink_c::setHookshotPos", "before", function(ctx)
        local player = NativeFields.self(ctx)
        if validPointer(player) and NativeFields.read(player, "daAlink_c", "mItemMode") == 2 then
            hookshotPlayer, hookshotCharged = player, false
        end
    end)

    if shotTracking then
        mh_Safe.try("daAlink_c::hookshotAtHitCallBack", "before", function(ctx)
            local player = NativeFields.self(ctx)
            if not validPointer(player) or hookshotPlayer ~= player or hookshotCharged or
                NativeFields.read(player, "daAlink_c", "mItemMode") ~= 3 then
                return
            end
            local target = Mixin.arg(1, "ptr")
            if not validPointer(target) or NativeFields.read(target, "daPy_py_c", "group") ~= 2 then
                return
            end
            local proc = CourageHooks.actorProc(target)
            local name = proc and CourageHooks.procName(proc)
            if not name or name:sub(1, 9) == "PROC_OBJ_" then
                return
            end
            hookshotCharged = true
            onItemUse("Clawshot", true, true)
        end)
    else
        Logger.log("Clawshot enemy-hit detection disabled: shot tracking is unavailable")
    end

    mh_Safe.try("daAlink_c::procHookshotFlyInit", "after", function(ctx)
        if ctx.ret ~= 1 and ctx.ret ~= true then return end
        local player = NativeFields.self(ctx)
        if shotTracking and validPointer(player) and hookshotPlayer == player and hookshotCharged then
            return
        end
        hookshotPlayer, hookshotCharged = player, true
        onItemUse("Clawshot", true, true)
    end)
end

function mh_Item.register()
    mh_Safe.try("daArrow_c::arrowShooting", "before", function(ctx)
        local arrow = NativeFields.self(ctx)
        local arrowType = NativeFields.read(arrow, "daArrow_c", "mArrowType")
        if arrowType == 0 then
            onItemUse("Bow", true, false)
        elseif arrowType == 1 then
            onItemUse("Bomb arrow", true, false)
        elseif arrowType == 4 then
            onItemUse("Slingshot", true, true)
        end
    end)
    mh_Safe.try("daAlink_c::throwBoomerang", "before", function()
        onItemUse("Boomerang", true, false)
    end)
    mh_Safe.try("daNbomb_c::create", "after", function(ctx)
        if ctx.ret ~= 4 then
            return
        end
        local flags = NativeFields.read(NativeFields.self(ctx), "daNbomb_c", "mStateFlg0")
        if type(flags) == "number" and bit32.band(flags, 1) ~= 0 then
            onItemUse("Bomb", true, true)
        end
    end)
    registerClawshot()
    mh_Safe.try("daAlink_c::procIronBallThrowInit", "after", afterSuccessfulUse("Ball and Chain", true))
    for _, symbol in ipairs({"procBottleDrinkInit", "procHorseBottleDrinkInit", "procCanoeBottleDrinkInit",
        "procBottleOpenInit"}) do
        mh_Safe.try("daAlink_c::" .. symbol, "after", afterSuccessfulUse("Bottle", true))
    end
    mh_Safe.try("daAlink_c::procFishingCastInit", "after", afterSuccessfulUse("Fishing rod", false))
    mh_Safe.try("daAlink_c::procSpinnerReadyInit", "after", afterSuccessfulUse("Spinner", false))
    mh_Safe.try("daAlink_c::procCopyRodSwingInit", "after", afterSuccessfulUse("Dominion Rod", false))
    for _, symbol in ipairs({"procKandelaarPourInit", "procHorseKandelaarPourInit", "procCanoeKandelaarPourInit"}) do
        mh_Safe.try("daAlink_c::" .. symbol, "after", afterSuccessfulUse("Lantern refill", false))
    end
end

return mh_Item
