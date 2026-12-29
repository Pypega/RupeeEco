local ActorClass = require("Courage.ActorClass")
local Actors = require("Courage.Actors")
local Player = require("Courage.Player")
local World = require("Courage.World")
local Save = require("state.ms_Save")
local Random = require("logic.economy.le_Random")
local Stats = require("logic.stats.ls_Stats")
local RupeeSound = require("shared.RupeeSound")
local Logger = require("shared.Logger")
local Notifications = require("ui.Notifications")
local RupeeChanges = require("ui.Rupee_Changes")

local Pickpocket = {}
local nearby = {}
local stage, room, saveKey
local scanTimer, cooldown = 0, 0
local scanErrorLogged = false
local RADIUS = 120
local SCAN_INTERVAL = 0.25
local COOLDOWN = 60
local CHANCE = 5
local AMOUNT = 30
local allowed = {NPC_CD3 = true, NPC_PASSER = true}

local function scan()
    local x, y, z = Player.get_position()
    if type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number" then
        error("Player position unavailable")
    end
    local entries = ActorClass.scan_actors(RADIUS)
    if type(entries) ~= "table" or #entries % 10 ~= 0 then
        error("Invalid actor scan")
    end
    local current, approaching = {}, {}
    for i = 1, #entries, 10 do
        local actor, profile = entries[i], entries[i + 7]
        if allowed[Actors.proc_name(profile)] then
            local dx, dy, dz = entries[i + 2] - x, entries[i + 3] - y, entries[i + 4] - z
            if dx * dx + dy * dy + dz * dz <= RADIUS * RADIUS then
                current[actor] = true
                if not nearby[actor] then
                    approaching[#approaching + 1] = actor
                end
            end
        end
    end
    return current, approaching
end

local function steal()
    local before = Player.get_rupees()
    if type(before) ~= "number" or before < 0 or before % 1 ~= 0 then
        Logger.log("Pickpocket transaction failed: could not read the wallet")
        return false
    end
    if before == 0 then
        return false
    end
    local amount = math.min(before, AMOUNT)
    local ok, err = pcall(Player.set_rupees, before - amount)
    if not ok then
        Logger.log("Pickpocket wallet update failed; check the wallet: " .. tostring(err))
        return false
    end
    if Player.get_rupees() ~= before - amount then
        Logger.log("Pickpocket wallet update could not be verified; check the wallet")
        return false
    end
    cooldown = COOLDOWN
    Stats.recordLoss(Stats.SOURCE.RANDOM_PICKPOCKET, amount)
    RupeeSound.play(-amount)
    local noticeToken = RupeeChanges.record(before, before - amount, true)
    Notifications.show({
        eventType = "Random Event",
        message = "You were robbed",
        action = "-" .. tostring(amount) .. " Rupees",
        separateAction = true,
        noticeToken = noticeToken
    }, 3)
    Logger.debug("Pickpocket stole " .. tostring(amount) .. " rupees.")
end

function Pickpocket.tick(delta)
    if not World.has_control() then
        return
    end
    local dt = type(delta) == "number" and math.max(0, delta) or 0
    cooldown = math.max(0, cooldown - dt)
    scanTimer = scanTimer + dt
    if scanTimer < SCAN_INTERVAL then
        return
    end
    scanTimer = 0

    local currentStage, currentRoom, currentSave = World.current_stage(), World.current_room(), Save.activeKey()
    if not currentStage or currentRoom == nil or not currentSave then
        return
    end
    if currentSave ~= saveKey then
        nearby, cooldown, saveKey = {}, 0, currentSave
    end
    if currentStage ~= stage or currentRoom ~= room then
        nearby, stage, room = {}, currentStage, currentRoom
    end
    local ok, current, approaching = pcall(scan)
    if not ok then
        if not scanErrorLogged then
            Logger.log("Pickpocket scan failed: " .. tostring(current))
            scanErrorLogged = true
        end
        return
    end
    scanErrorLogged = false
    nearby = current
    for _ in ipairs(approaching) do
        if cooldown <= 0 and Random.chance(CHANCE) then
            steal()
        end
    end
end

return Pickpocket
