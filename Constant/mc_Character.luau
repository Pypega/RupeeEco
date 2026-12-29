-- REVIEW: 02.10.2026
local mc_Character = {}

local characters = {
    link = {
        kind = "override",
        value = true,
        name = "Link",
        description = "Always active for testing"
    },
    zelda = {
        kind = "event_bit",
        flag = 0x0d80,
        name = "F_0148",
        description = "Zelda identity revealed"
    }
}

local segments = {
    link_veil = {
        kind = "event_bit",
        flag = 0x1a01,
        name = "F_0221",
        description = "Link's first story segment unlocked"
    },
    link_orbit = {
        kind = "event_bit",
        flag = 0x4b04,
        name = "F_0615",
        description = "Link's second story segment unlocked"
    },
    zelda_veil = {
        kind = "event_bit",
        flag = 0x0804,
        name = "F_0302",
        description = "Zelda's first story segment unlocked"
    },
    zelda_orbit = {
        kind = "event_bit",
        flag = 0x1210,
        name = "F_0550",
        description = "Zelda's second story segment unlocked"
    }
}

function mc_Character.getCharacter(characterId)
    return characters[characterId]
end

function mc_Character.getSegment(segmentId)
    return segments[segmentId]
end

return mc_Character
