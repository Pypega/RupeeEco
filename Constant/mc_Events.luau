-- REVIEW: 02.10.2026
local mc_Events = {}

mc_Events.roll = {
    eventOdds = 100,
    crashLossChance = 20
}

mc_Events.movement = {
    eventOdds = 200
}

mc_Events.enemy = {
    enemyKillRewardChance = 25,
    shieldBlockRewardChance = 20
}

mc_Events.discovery = {
    eventBits = {
        first_vessel_of_light = 0x1380,
        rusl_first_conversation = 0x1040,
        opening_cutscene = 0x1010
    },
    eventRegisters = {},
    snapshotBytes = 0x200
}

mc_Events.system = {
    newEventsLive = true,
    playRupeeSound = true
}

return mc_Events
