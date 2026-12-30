local Player = require("Courage.Player")
local World = require("Courage.World")
local GameEvents = require("Courage.GameEvents")
local Save = require("state.ms_Save")
local Logger = require("shared.Logger")
local Safe = require("hooks.mh_Safe")
local Notice = require("ui.Native_RupeeNotice")
local Counter = require("ui.Rupee_Counter")

local Changes = {}
local WINDOW = 0.35
local MAX_PENDING = 128
local MAX_RETRIES = 2
local LINGER = 1
local CONTROL_GRACE = 1
local queue = {}
local active, saveKey, player, balance, clock, retry = nil, nil, nil, nil, 0, 0
local resumeAt = 0
local enabled = false
local warnedCounter = false

local function validBalance(value)
    return type(value) == "number" and value == value and value >= 0 and
        value < math.huge and value % 1 == 0
end

local function enqueue(amount, token)
    if amount == 0 then return end
    local last = queue[#queue]
    if not token and not last and active and not active.token and World.has_control() and
        ((active.amount > 0 and amount > 0) or (active.amount < 0 and amount < 0)) and
        Notice.update(active.amount + amount) then
        active.amount = active.amount + amount
        active.startedAt, active.settledAt = clock, nil
        Logger.debug("Rupee notice updated: " .. tostring(active.amount))
        return
    end
    if not token and last and not last.token and
        ((last.amount > 0 and amount > 0) or (last.amount < 0 and amount < 0)) then
        last.amount = last.amount + amount
        return
    end
    if #queue >= MAX_PENDING then
        Logger.log("Rupee notice queue is full; could not display change " .. tostring(amount))
        if token then token.status = "failed" end
        return
    end
    queue[#queue + 1] = {amount = amount, at = clock, token = token}
    Logger.debug("Rupee notice queued: " .. tostring(amount))
end

local function context()
    local key = Save.activeKey()
    local actor = Player.actor()
    if not key then
        Changes.reset()
        return false
    end
    if not actor then
        player, balance = nil, nil
        return false
    end
    if key ~= saveKey then
        for _, entry in ipairs(queue) do
            if entry.token then entry.token.status = "failed" end
        end
        if active then
            if active.token then active.token.status = "failed" end
            Notice.cancel()
        end
        queue, active, saveKey, player, balance = {}, nil, key, actor, nil
    elseif actor ~= player then
        player, balance = actor, nil
    end
    return true
end

local function observe(value, token)
    if not validBalance(value) then
        Logger.log("Rupee change monitor could not read a valid wallet balance")
        if token then token.status = "failed" end
        balance = nil
        return
    end
    if balance ~= nil then
        enqueue(value - balance, token)
    elseif token then
        token.status = "failed"
    end
    balance = value
end

function Changes.sample()
    if not enabled or not context() then return end
    observe(Player.get_rupees())
end

function Changes.record(before, after, separate)
    local token = separate and {status = "pending"} or nil
    if not enabled or not context() then
        if token then token.status = "failed" end
        return token
    end
    observe(before)
    observe(after, token)
    if token and before == after then token.status = "failed" end
    return token
end

function Changes.deferActive()
    if not active then return end
    local status = Notice.status()
    if status ~= "loading" and status ~= "loaded" then return end
    Notice.cancel()
    if active.token then active.token.status = "pending" end
    active.at, active.warned, active.reason = clock, nil, nil
    table.insert(queue, 1, active)
    active = nil
end

function Changes.register(noticeAvailable)
    enabled = noticeAvailable == true
    if not enabled then return false end
    local before = Safe.try("dMeter2_c::moveRupee", "before", Changes.sample)
    local after = Safe.try("dMeter2_c::moveRupee", "after", Changes.sample)
    if not before or not after then
        Logger.log("Rupee change monitor: native wallet hooks unavailable; using frame sampling")
    end
    return before and after
end

function Changes.tick(delta, mayShow)
    if not enabled or type(delta) ~= "number" or delta ~= delta or delta <= 0 or delta == math.huge then return end
    clock = clock + delta
    retry = math.max(0, retry - delta)
    Changes.sample()
    local control = World.has_control()
    local event = GameEvents.running()
    if not control or event then
        resumeAt = clock + CONTROL_GRACE
        if active and (Notice.status() == "loading" or Notice.status() == "loaded") then
            Logger.debug("Rupee notice deferred while gameplay is unavailable")
            Changes.deferActive()
        end
    end
    if active then
        local status = Notice.status()
        if status == "loaded" then
            local settled = Counter.isSettled()
            if settled == nil then
                if not warnedCounter then
                    warnedCounter = true
                    Logger.log("Rupee notice cannot observe the wallet counter; using timed fallback")
                end
                settled = clock - active.startedAt >= 1
            end
            if settled then
                active.settledAt = active.settledAt or clock
                if #queue > 0 or clock - active.settledAt >= LINGER then
                    Notice.finish()
                end
            else
                active.settledAt = nil
            end
        end
        if status == "complete" or status == "failed" or status == nil then
            if active.token then active.token.status = status == "complete" and "complete" or "failed" end
            if status ~= "complete" then
                Logger.log("Rupee notice could not be displayed: " .. tostring(active.amount))
                if not active.token and (active.retries or 0) < MAX_RETRIES then
                    active.retries = (active.retries or 0) + 1
                    active.at, active.warned, active.reason = clock, nil, nil
                    table.insert(queue, 1, active)
                    retry = 1
                    Logger.debug("Rupee notice queued for retry: " .. tostring(active.amount))
                end
            else
                Logger.debug(string.format("Rupee notice completed: %s elapsed=%.2f settled=%s queued=%d",
                    tostring(active.amount), clock - active.startedAt,
                    active.settledAt and string.format("%.2f", clock - active.settledAt) or "unknown", #queue))
            end
            active = nil
        end
    end
    local nextEntry = queue[1]
    if nextEntry and not nextEntry.warned and clock - nextEntry.at >= 5 then
        nextEntry.warned = true
        Logger.log(string.format("Rupee notice delayed: amount=%s age=%.1f active=%s state=%s notifications=%s control=%s retry=%.1f",
            tostring(nextEntry.amount), clock - nextEntry.at, tostring(active and active.amount),
            tostring(Notice.status()), tostring(mayShow), tostring(control), retry))
    end
    if not active and nextEntry and mayShow and control and not event and clock >= resumeAt and retry == 0 and
        clock - nextEntry.at >= WINDOW then
        local started, reason = Notice.show(nextEntry.amount)
        if started then
            active = table.remove(queue, 1)
            active.startedAt, active.settledAt = clock, nil
            Logger.debug(string.format("Rupee notice started: %s wait=%.2f",
                tostring(active.amount), clock - active.at))
            if active.token then active.token.status = "displaying" end
        else
            if reason ~= nextEntry.reason then
                nextEntry.reason = reason
                Logger.log("Rupee notice blocked: " .. tostring(reason))
            end
            retry = 1
        end
    end
end

function Changes.reset()
    for _, entry in ipairs(queue) do
        if entry.token then entry.token.status = "failed" end
    end
    if active then
        if active.token then active.token.status = "failed" end
        Notice.cancel()
    end
    queue, active, saveKey, player, balance, clock, retry, resumeAt = {}, nil, nil, nil, nil, 0, 0, 0
end

return Changes
