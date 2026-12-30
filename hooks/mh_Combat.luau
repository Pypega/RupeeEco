-- REVIEW: 02.10.2026
local mh_Safe = require("hooks.mh_Safe")
local CourageHooks = require("Courage.Hooks")
local Mixin = require("Augment.Mixin")
local NativeFields = require("shared.NativeFields")
local Logger = require("shared.Logger")
local Config = require("config.Config")
local ls_Stats = require("logic.stats.ls_Stats")
local le_Effects = require("logic.economy.le_Effects")
local le_Random = require("logic.economy.le_Random")

local mh_Combat = {}

local HIT_TYPE_LINK_NORMAL_ATTACK = 1
-- Disabled: hooking checkUpperGuardAnime segfaults on Linux CR 1.0.0.
local PARRY_ENABLED = false
local guardRaisedAt = nil
local upperGuardAnimeActive = false
local lastGuardSlipAt = -math.huge
local guardState = "idle"
local seenKills = {}
local bombArrowExplosions = {}
local bombArrowDepth = 0
local hitStack = {}
local customStack = {}

local function onEnemyKilled()
    ls_Stats.incrementCounter("kills")
    if le_Random.chance(Config.get("enemyKillRewardChance")) then
        le_Effects.gainRupees(Config.get("enemyKillRewardAmount"), ls_Stats.SOURCE.COMBAT_ENEMY_KILL)
    else
        Logger.debug("Enemy killed; reward chance did not pass")
    end
end

local function isPlayerAttack(attacker)
    local proc = CourageHooks.actorProc(attacker)
    local name = proc and CourageHooks.procName(proc)
    if name == "PROC_ALINK" or name == "PROC_BOOMERANG" then
        return true
    end
    if name == "PROC_ARROW" then
        local arrowType = NativeFields.read(attacker, "daArrow_c", "mArrowType")
        return arrowType == 0 or arrowType == 1 or arrowType == 4
    end
    if name == "PROC_NBOMB" then
        if bombArrowExplosions[attacker] then
            return true
        end
        local flags = NativeFields.read(attacker, "daNbomb_c", "mStateFlg0")
        return type(flags) == "number" and bit32.band(flags, 1) ~= 0
    end
    return false
end

local function rewardHit(status)
    local reward = Config.get("hitRewardAmount") or 0
    local sources = {
        [0] = ls_Stats.SOURCE.COMBAT_HIT_STATUS_0,
        [1] = ls_Stats.SOURCE.COMBAT_HIT_STATUS_1,
        [2] = ls_Stats.SOURCE.COMBAT_HIT_STATUS_2
    }
    if not sources[status] then
        Logger.log("Skipped attack reward with unknown hit status: " .. tostring(status))
        return
    end
    ls_Stats.incrementCounter("hits")
    local chance = Config.get("hitStatus" .. tostring(status) .. "Chance")
    local rolls = status == 2 and (Config.get("hitStatus2Rolls") or 1) or 1
    for _ = 1, rolls do
        if le_Random.chance(chance) then
            le_Effects.gainRupees(reward, sources[status])
        end
    end
end

local function recordDamage(target, info, baseOffset, previousHealth, initialStatus)
    if not target or NativeFields.read(target, "daPy_py_c", "group") ~= 2 then
        return
    end
    local proc = CourageHooks.actorProc(target)
    local name = proc and CourageHooks.procName(proc)
    if not name or name:sub(1, 9) == "PROC_OBJ_" then
        return
    end
    local power = NativeFields.read(info, "dCcU_AtInfo", "mAttackPower", baseOffset)
    if type(power) ~= "number" or power <= 0 then
        return
    end
    ls_Stats.incrementCounter("enemyDamages")
    local attacker = NativeFields.read(info, "dCcU_AtInfo", "mpActor", baseOffset)
    if not isPlayerAttack(attacker) then
        return
    end
    local health = NativeFields.read(target, "daPy_py_c", "health")
    local lethal = type(previousHealth) == "number" and previousHealth > 0 and
        type(health) == "number" and health <= 0
    local hitType = NativeFields.read(info, "dCcU_AtInfo", "mHitType", baseOffset)
    if hitType == HIT_TYPE_LINK_NORMAL_ATTACK then
        local status = lethal and 2 or initialStatus
        if status == nil then
            status = NativeFields.read(info, "dCcU_AtInfo", "mHitStatus", baseOffset)
        end
        rewardHit(status)
    end
    if lethal and not seenKills[target] then
        seenKills[target] = true
        onEnemyKilled()
    end
end

local function registerAttackRewards()
    mh_Safe.try("cc_at_check", "before", function()
        local target = Mixin.arg(0, "ptr")
        hitStack[#hitStack + 1] = {
            target = target,
            health = NativeFields.read(target, "daPy_py_c", "health")
        }
    end)
    mh_Safe.try("cc_at_check", "after", function()
        local entry = table.remove(hitStack)
        if entry then
            recordDamage(entry.target, Mixin.arg(1, "ptr"), 0, entry.health)
        end
    end)
    mh_Safe.try("at_power_check", "after", function()
        local entry = customStack[#customStack]
        if entry then
            entry.status = NativeFields.read(Mixin.arg(0, "ptr"), "dCcU_AtInfo", "mHitStatus")
        end
    end)
    for _, actorType in ipairs({"daE_FK_c"}) do
        local actorStruct = actorType
        local symbol = actorStruct .. "::At_Check"
        mh_Safe.try(symbol, "before", function(ctx)
            local target = NativeFields.self(ctx)
            customStack[#customStack + 1] = {
                target = target,
                health = NativeFields.read(target, "daPy_py_c", "health"),
                infoOffset = NativeFields.offset(actorStruct, "mAtInfo")
            }
        end)
        mh_Safe.try(symbol, "after", function()
            local entry = table.remove(customStack)
            if entry and entry.infoOffset and entry.status ~= nil then
                recordDamage(entry.target, entry.target, entry.infoOffset, entry.health, entry.status)
            end
        end)
    end
    mh_Safe.try("daArrow_c::setBombArrowExplode", "before", function()
        bombArrowDepth = bombArrowDepth + 1
    end, "ptr")
    mh_Safe.try("daArrow_c::setBombArrowExplode", "after", function()
        bombArrowDepth = math.max(0, bombArrowDepth - 1)
    end, "ptr")
    mh_Safe.try("daNbomb_c::create", "after", function(ctx)
        if bombArrowDepth > 0 and ctx.ret == 4 then
            local bomb = NativeFields.self(ctx)
            if bomb then
                bombArrowExplosions[bomb] = true
            end
        end
    end)
    mh_Safe.try("fpcBs_Delete", "after", function(ctx)
        if ctx.ret == 1 then
            local target = Mixin.arg(0, "ptr")
            if target then
                seenKills[target] = nil
                bombArrowExplosions[target] = nil
            end
        end
    end)
end

local function onShieldBlock()
    local now = os.clock()
    if (now - lastGuardSlipAt) < 0.08 then
        Logger.debug("Guard slip duplicate ignored")
        return
    end
    lastGuardSlipAt = now
    local sinceRaiseMs = guardRaisedAt and (now - guardRaisedAt) * 1000 or math.huge
    local parryWindowMs = tonumber(Config.get("parryWindowMs")) or 250
    if guardState == "idle" then
        Logger.debug("Guard slip: no shield raise signal; counted as block")
    else
        Logger.debug(string.format("Guard slip: state=%s, %.0f ms after shield raise", guardState, sinceRaiseMs))
    end

    if guardState == "raised" and sinceRaiseMs >= 0 and sinceRaiseMs <= parryWindowMs then
        ls_Stats.incrementCounter("parries")
        if le_Random.chance(Config.get("parryRewardChance")) then
            le_Effects.gainRupees(Config.get("parryRewardAmount"), ls_Stats.SOURCE.COMBAT_PARRY)
        end
        guardState = "idle"
        guardRaisedAt = nil
        return
    end

    ls_Stats.incrementCounter("blocks")
    guardState = "idle"
    guardRaisedAt = nil

    if le_Random.chance(Config.get("shieldBlockRewardChance")) then
        le_Effects.gainRupees(Config.get("shieldBlockRewardAmount"), ls_Stats.SOURCE.COMBAT_SHIELD_BLOCK)
    end
end

function mh_Combat.register(modInstance)
    registerAttackRewards()

    if PARRY_ENABLED then
        mh_Safe.try("daAlink_c::checkUpperGuardAnime", "after", function(ctx)
            local active = ctx.ret == true or ctx.ret == 1
            if active and not upperGuardAnimeActive then
                guardRaisedAt = os.clock()
                guardState = "raised"
                Logger.debug("Shield raise edge detected")
            end
            upperGuardAnimeActive = active
        end)
    end

    mh_Safe.try("daAlink_c::procGuardSlipInit", "before", onShieldBlock)
    mh_Safe.try("daAlink_c::procGuardAttackInit", "before", function()
        ls_Stats.incrementCounter("shieldAttacks")
        Logger.debug("[dry-run] Shield attack detected")
    end)
end

return mh_Combat
