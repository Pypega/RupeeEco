-- REVIEW: 02.10.2026
local mc_Economy = {}

mc_Economy.reward = {
    hitRewardAmount = 5,
    enemyKillRewardAmount = 5,
    shieldBlockRewardAmount = 2,
    movementGainAmount = 1,
    rollGainAmount = 1
}

mc_Economy.penalty = {
    rollLoseAmount = 1,
    movementLoseAmount = 1,
    rollCrashLossAmount = 5,
    itemUseCostAmount = 1,
    shopPriceMultiplier = 1.0
}

mc_Economy.chance = {
    itemUseCostChance = 50
}

return mc_Economy
