-- REVIEW: 28.09.2026
local mh_Damage = require("hooks.mh_Damage")
local mh_Roll = require("hooks.mh_Roll")
local mh_Combat = require("hooks.mh_Combat")
local mh_Item = require("hooks.mh_Item")
local mh_Movement = require("hooks.mh_Movement")
local mh_Heart = require("hooks.mh_Heart")
local mh_Chest = require("hooks.mh_Chest")
local mh_Shop = require("hooks.mh_Shop")
local mh_ItemDiscovery = require("hooks.mh_ItemDiscovery")

local Bridge_Hooks = {}

function Bridge_Hooks.registerAll(modInstance)
    mh_Roll.register()
    mh_Damage.register(modInstance)
    mh_Combat.register(modInstance)
    mh_Item.register()
    mh_Movement.register()
    mh_Heart.register()
    mh_Chest.register()
    mh_Shop.register()
    mh_ItemDiscovery.register()
end

return Bridge_Hooks
