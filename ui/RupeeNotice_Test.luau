local GameEvents = require("Courage.GameEvents")
local World = require("Courage.World")
local Storage = require("Petrichor.Storage")
local Logger = require("shared.Logger")
local Notice = require("ui.Native_RupeeNotice")
local Notifications = require("ui.Notifications")

local Test = {}
local FILE = "rupee_notice_alignment.txt"
local elapsed = 0
local lastContent
local firstRead = true

function Test.tick(delta)
    if type(delta) ~= "number" or delta ~= delta or delta <= 0 or delta == math.huge then return end
    elapsed = elapsed + delta
    if elapsed < 1 then return end
    elapsed = 0

    local content = Storage.read_file(FILE)
    if firstRead or content ~= lastContent then
        firstRead = false
        lastContent = content
        local x, y
        if type(content) == "string" then
            x, y = content:match("^%s*([%+%-]?[%d%.]+)%s+([%+%-]?[%d%.]+)%s*$")
            x, y = tonumber(x), tonumber(y)
        end
        if not Notice.setTestOffset(x, y) then
            Logger.log("Rupee notice test: alignment file must contain two numbers between -1000 and 1000")
        else
            Logger.log("Rupee notice test offset: " .. x .. ", " .. y)
        end
    end

    if not World.has_control() or GameEvents.running() or Notifications.isActive() then
        Notice.cancelTest()
        return
    end
    local status = Notice.status()
    if status == nil or status == "complete" or status == "failed" then
        Notice.showTest()
    end
end

return Test
