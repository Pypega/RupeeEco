-- REVIEW: Last review 28.09.2026
-- TODO: Need to check for further centralization and improvements.
local ms_Save = require("state.ms_Save")

local Hub_State = {}

function Hub_State.load()
    return ms_Save.load()
end

function Hub_State.refreshActive()
    return ms_Save.refreshActiveSave()
end

function Hub_State.persist()
    return ms_Save.persist()
end

return Hub_State
