local ActorClass = require("Courage.ActorClass")
local Actors = require("Courage.Actors")
local Player = require("Courage.Player")
local World = require("Courage.World")
local Logger = require("shared.Logger")

local Diagnostic = {}
local elapsed = 0
local interval = 30
local radius = 9000

local function snapshot()
    local stage, room = World.current_stage(), World.current_room()
    local x, y, z = Player.get_position()
    if not stage or room == nil or type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number" then
        error("Game location or player position is unavailable")
    end
    local entries = ActorClass.scan_actors(radius)
    if type(entries) ~= "table" or #entries % 10 ~= 0 then
        error("Nearby actor scan returned an invalid result")
    end
    local found = {}
    for i = 1, #entries, 10 do
        local dx, dy, dz = entries[i + 2] - x, entries[i + 3] - y, entries[i + 4] - z
        local profile = entries[i + 7]
        found[#found + 1] = {
            distance = math.sqrt(dx * dx + dy * dy + dz * dz),
            horizontal = math.sqrt(dx * dx + dz * dz),
            name = Actors.proc_name(profile) or ("profile " .. tostring(profile)),
            group = entries[i + 6]
        }
    end
    table.sort(found, function(a, b) return a.distance < b.distance end)
    local lines = {
        string.format("Nearby actor snapshot: stage=%s room=%s Link=(%.1f, %.1f, %.1f) radius=%d count=%d",
            stage, tostring(room), x, y, z, radius, #found),
        "Distances are game units (3D and horizontal); actor rooms are not filtered."
    }
    for _, actor in ipairs(found) do
        lines[#lines + 1] = string.format("%s group=%s distance=%.1f horizontal=%.1f",
            actor.name, tostring(actor.group), actor.distance, actor.horizontal)
    end
    Logger.log(table.concat(lines, "\n"))
end

function Diagnostic.tick(delta)
    if not Logger.isDebugEnabled() then
        elapsed = 0
        return
    end
    if not World.has_control() then
        return
    end
    elapsed = elapsed + (delta or 0)
    if elapsed < interval then
        return
    end
    elapsed = 0
    local ok, err = pcall(snapshot)
    if not ok then
        Logger.log("Nearby actor diagnostic failed: " .. tostring(err))
    end
end

return Diagnostic
