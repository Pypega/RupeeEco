-- REVIEW: 02.10.2026
local Storage = require("Petrichor.Storage")
local Log = require("Petrichor.Log")
local Logger = {}
local TAG = "idRupeeEco"
local DEBUG_ENABLED = false
local timestamp = "session"
pcall(function()
    timestamp = os.date("%Y%m%d_%H%M")
end)
local FILE_NAME = string.format("%s_%s.log", TAG, timestamp)

function Logger.setDebug(enabled)
    DEBUG_ENABLED = enabled == true
end

function Logger.isDebugEnabled()
    return DEBUG_ENABLED == true
end

function Logger.log(msg)
    Log.info(TAG, msg)
    if not DEBUG_ENABLED then
        return
    end
    local existing = Storage.read_file(FILE_NAME) or ""
    Storage.write_file(FILE_NAME, existing .. msg .. "\n")
end

function Logger.debug(msg)
    if DEBUG_ENABLED then
        Logger.log(msg)
    end
end
return Logger
