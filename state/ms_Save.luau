-- REVIEW: 29.09.2026
local Save = require("Courage.Save")
local Storage = require("Petrichor.Storage")
local Logger = require("shared.Logger")

local ms_Save = {}
local SAVE_STATE_SCHEMA_VERSION = 3
local state = {
    schemaVersion = SAVE_STATE_SCHEMA_VERSION,
    saves = {},
    global = {},
    pending = {}
}
local activeKey
local activeInfo
local loaded

local function readActiveSaveInfo()
    local okActive, active = pcall(Save.has_active_save)
    if not okActive or not active then
        return nil
    end
    local okNo, fileNo = pcall(Save.file_no)
    local okName, fileName = pcall(Save.file_name)
    if not okNo then
        return nil
    end
    local key = okName and fileName ~= nil and tostring(fileName) or nil
    if not key or key == "" then
        if fileNo == nil then
            return nil
        end
        key = "unknown-save-file-slot-" .. tostring(fileNo)
    end
    return {
        key = key,
        fileNo = fileNo,
        fileName = okName and fileName or nil
    }
end

local function persist()
    if Storage.store("save_state", state) == false then return false end
    return Storage.save()
end

function ms_Save.load()
    if loaded then
        return true
    end
    local ok, saved = pcall(function()
        return Storage.retrieve("save_state")
    end)
    if not ok then
        Logger.log("Save-state load failed: " .. tostring(saved))
        return false
    end
    if type(saved) == "table" then
        state = saved
    end
    if type(state.saves) ~= "table" then
        state.saves = {}
    end
    if type(state.global) ~= "table" then
        state.global = {}
    end
    if type(state.pending) ~= "table" then
        state.pending = {}
    end
    state.schemaVersion = SAVE_STATE_SCHEMA_VERSION
    loaded = true
    ms_Save.refreshActiveSave()
    return true
end

-- Refreshes active save metadata and creates a state bucket for a newly seen save.
function ms_Save.refreshActiveSave()
    local info = readActiveSaveInfo()
    if not info then
        activeKey = nil;
        activeInfo = nil;
        return false
    end
    if activeKey ~= info.key then
        activeKey = info.key
        activeInfo = info
        if type(state.saves[activeKey]) ~= "table" then
            state.saves[activeKey] = {}
            persist()
            Logger.debug("Created save-scoped state for " .. activeKey .. " (file=" .. tostring(info.fileName) ..
                           ", slot=" .. tostring(info.fileNo) .. ")")
        else
            Logger.debug("Switched to save-scoped state for " .. activeKey .. " (file=" .. tostring(info.fileName) ..
                           ", slot=" .. tostring(info.fileNo) .. ")")
        end
    else
        activeInfo = info
    end
    return true
end

function ms_Save.activeKey()
    ms_Save.refreshActiveSave();
    return activeKey
end
function ms_Save.hasActiveSave()
    ms_Save.refreshActiveSave();
    return activeKey ~= nil
end
function ms_Save.info()
    ms_Save.refreshActiveSave();
    return activeInfo
end
function ms_Save.active()
    ms_Save.refreshActiveSave();
    if not activeKey then
        return nil
    end
    return state.saves[activeKey]
end
function ms_Save.global()
    return state.global
end
function ms_Save.pending()
    return state.pending
end
function ms_Save.getSave(key)
    return state.saves[tostring(key)]
end
function ms_Save.listSaves()
    local result = {}
    for key in pairs(state.saves) do
        result[#result + 1] = key
    end
    table.sort(result)
    return result
end
function ms_Save.persist()
    return persist()
end
return ms_Save
