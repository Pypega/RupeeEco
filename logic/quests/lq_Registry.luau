-- REVIEW: 02.10.2026
local lq_Registry = {}

local eventFlagCatalog = {
    [0x1208] = {
        name = "F_0051",
        description = "Spoke to Sera in the shop after saving the cat"
    },
    [0x1408] = {
        name = "F_0067",
        description = "Received milk jar (1/2) from Sera"
    }
}

local definitions = {{
    id = "q_r_slingshot",
    copyKey = "q_r_slingshot",
    completion = {
        kind = "event_bit",
        flag = 0x1408,
        name = "F_0067",
        description = "Received milk jar (1/2) from Sera"
    },
    reward = {
        markerKey = "q_r_slingshot",
        kind = "rupees",
        amount = 30
    },
    trigger = {
        kind = "hook",
        symbol = "item_func_HALF_MILK_BOTTLE",
        phase = "after"
    }
}}

local byId = {}
for _, definition in ipairs(definitions) do
    byId[definition.id] = definition
end

function lq_Registry.list()
    return definitions
end

function lq_Registry.get(id)
    return byId[id]
end

function lq_Registry.eventFlagMetadata(flag)
    return eventFlagCatalog[flag]
end

return lq_Registry
