-- REVIEW: 02.10.2026
local mc_Progression = {}

mc_Progression.dungeon = {
    gainPerClear = 0.05,
    lossPerClear = 0.05
}

mc_Progression.twilight = {
    events = {{
        id = "vessel_of_light_1",
        name = "First Vessel of Light",
        flag = 0x1380,
        minimumDifficulty = "blue"
    }, {
        id = "vessel_of_light_2",
        name = "Second Vessel of Light",
        flag = 0x1a01,
        minimumDifficulty = "yellow"
    }, {
        id = "vessel_of_light_3",
        name = "Third Vessel of Light",
        flag = 0x4b04,
        minimumDifficulty = "red"
    }}
}

mc_Progression.keyItem = {
    gainPerItem = 0.05,
    lossPerItem = 0.05,
    flags = {{
        name = "Wooden / Ordon Sword",
        Active = 1,
        itemCheck = "",
        itemChecks = {
            "item_getcheck_func_WOOD_STICK",
            "item_getcheck_func_SWORD"
        },
        CheckMode = "any",
        Multiplier = 1,
        WalletLevel = 0,
        flag = 0
    }, {
        name = "Master Sword",
        Active = 1,
        itemCheck = "item_getcheck_func_MASTER_SWORD"
    }, {
        name = "Light Sword",
        Active = 1,
        itemCheck = "item_getcheck_func_LIGHT_SWORD"
    }, {
        name = "Ordon / Wooden Shield",
        Active = 1,
        itemCheck = "",
        itemChecks = {
            "item_getcheck_func_WOOD_SHIELD",
            "item_getcheck_func_SHIELD"
        },
        CheckMode = "any"
    }, {
        name = "Hylian Shield",
        Active = 1,
        itemCheck = "item_getcheck_func_HYLIA_SHIELD"
    }, {
        name = "Magic Armor",
        Active = 1,
        itemCheck = "item_getcheck_func_ARMOR"
    }, {
        name = "Zora Armor",
        Active = 1,
        itemCheck = "item_getcheck_func_WEAR_ZORA"
    }, {
        name = "Hero's Clothes",
        Active = 1,
        itemCheck = "item_getcheck_func_WEAR_KOKIRI"
    }, {
        name = "Hawkeye",
        Active = 1,
        itemCheck = "item_getcheck_func_HAWK_EYE"
    }, {
        name = "Boomerang",
        Active = 1,
        itemCheck = "item_getcheck_func_BOOMERANG"
    }, {
        name = "Spinner",
        Active = 1,
        itemCheck = "item_getcheck_func_SPINNER"
    }, {
        name = "Ball and Chain",
        Active = 1,
        itemCheck = "item_getcheck_func_IRONBALL"
    }, {
        name = "Bow",
        Active = 1,
        itemCheck = "item_getcheck_func_BOW"
    }, {
        name = "Clawshot",
        Active = 1,
        itemCheck = "item_getcheck_func_HOOKSHOT"
    }, {
        name = "Iron Boots",
        Active = 1,
        itemCheck = "item_getcheck_func_HVY_BOOTS"
    }, {
        name = "Dominion Rod",
        Active = 1,
        itemCheck = "item_getcheck_func_COPY_ROD"
    }, {
        name = "Double Clawshots",
        Active = 1,
        itemCheck = "item_getcheck_func_W_HOOKSHOT"
    }, {
        name = "Lantern",
        Active = 1,
        itemCheck = "item_getcheck_func_KANTERA"
    }, {
        name = "Slingshot",
        Active = 1,
        itemCheck = "item_getcheck_func_PACHINKO"
    }, {
        name = "Fishing Rod",
        Active = 1,
        itemCheck = "item_getcheck_func_FISHING_ROD_1"
    }, {
        name = "Bomb Bag Upgrade I",
        Active = 1,
        itemCheck = "item_getcheck_func_BOMB_BAG_LV1"
    }, {
        name = "Bomb Bag Upgrade II",
        Active = 1,
        itemCheck = "item_getcheck_func_BOMB_BAG_LV2"
    }, {
        name = "Horse Call",
        Active = 1,
        itemCheck = "item_getcheck_func_HORSE_FLUTE"
    }, {
        name = "Bottles",
        Active = 1,
        itemCheck = "",
        itemChecks = {
            "item_getcheck_func_EMPTY_BOTTLE",
            "item_getcheck_func_RED_BOTTLE",
            "item_getcheck_func_GREEN_BOTTLE",
            "item_getcheck_func_BLUE_BOTTLE",
            "item_getcheck_func_MILK_BOTTLE",
            "item_getcheck_func_HALF_MILK_BOTTLE",
            "item_getcheck_func_OIL_BOTTLE",
            "item_getcheck_func_WATER_BOTTLE",
            "item_getcheck_func_OIL_BOTTLE2",
            "item_getcheck_func_RED_BOTTLE2",
            "item_getcheck_func_UGLY_SOUP",
            "item_getcheck_func_HOT_SPRING",
            "item_getcheck_func_FAIRY_BOTTLE",
            "item_getcheck_func_OIL2",
            "item_getcheck_func_OIL",
            "item_getcheck_func_FAIRY_DROP",
            "item_getcheck_func_WORM",
            "item_getcheck_func_CHUCHU_RARE",
            "item_getcheck_func_CHUCHU_RED",
            "item_getcheck_func_CHUCHU_BLUE",
            "item_getcheck_func_CHUCHU_GREEN",
            "item_getcheck_func_CHUCHU_YELLOW",
            "item_getcheck_func_CHUCHU_PURPLE"
        },
        CheckMode = "count"
    }, {
        name = "Wallet",
        Active = 1,
        itemCheck = "",
        WalletLevel = 1,
        Multiplier = 1
    }, {
        name = "Big Wallet",
        Active = 1,
        itemCheck = "",
        flag = 0x5001,
        WalletLevel = 2,
        Multiplier = 2
    }, {
        name = "Giant Wallet",
        Active = 1,
        itemCheck = "",
        flag = 0x2e04,
        WalletLevel = 3,
        Multiplier = 3
    }}
}

mc_Progression.hearts = {
    baselineContainers = 3,
    gainScalingPerContainer = 0.10,
    lossScalingPerContainer = 0.10
}

return mc_Progression
