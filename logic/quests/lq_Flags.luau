-- REVIEW: 02.10.2026
local ms_Game = require("state.ms_Game")

local lq_Flags = {}

function lq_Flags.readCompletionState(definition)
    local completion = definition and definition.completion
    if not completion then
        return {
            known = false,
            completed = nil,
            eventBit = nil,
            reason = "Quest has no completion predicate"
        }
    end
    if completion.kind ~= "event_bit" then
        return {
            known = false,
            completed = nil,
            eventBit = completion.flag,
            reason = "Unsupported quest completion predicate"
        }
    end

    local result = ms_Game.isEventBit(completion.flag)
    if not result.known then
        return {
            known = false,
            completed = nil,
            eventBit = completion.flag,
            reason = result.reason
        }
    end

    return {
        known = true,
        completed = result.value,
        eventBit = completion.flag,
        name = completion.name,
        description = completion.description,
        reason = result.reason
    }
end

return lq_Flags
