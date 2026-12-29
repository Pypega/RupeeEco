-- REVIEW: 02.10.2026
local mc_Combat = {}

mc_Combat.damage = {
    rupeeLossPerDamage = 5,
    deathAtZeroRupees = false,
    criticalMissingHearts = 3,
    criticalDamageMultiplier = 1.5,
    criticalRewardMultiplier = 1.25,
    enemyScalingMultiplier = 1.0,
    playerScalingMultiplier = 1.0,
    magicArmorReduction = 0.15,
    criticalHeartThresholds = {
        green = 3,
        blue = 3,
        yellow = 2,
        red = 2,
        purple = 1,
        orange = 1,
        silver = 1
    }
}

mc_Combat.parry = {
    windowMs = 250,
    rewardChance = 60,
    rewardAmount = 10
}

mc_Combat.hit = {
    status0Chance = 5,
    status1Chance = 30,
    status2Chance = 50,
    status2Rolls = 2
}

return mc_Combat
