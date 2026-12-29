-- REVIEW: 29.09.2026
-- TODO: Decide if captureRupeeIcons should be used further. 
local Hook = require("Augment.Hook")
local Layout = require("Courage.Layout")
local Save = require("Courage.Save")
local Logger = require("shared.Logger")

local RupeeIcons = {}
local COLORS = {
    green = 0x60FF00FF,
    blue = 0x00FFFFFF,
    yellow = 0xFFFFFF00,
    red = 0xFFFF8080,
    purple = 0xBE40FFFF,
    orange = 0xFFC000FF,
    silver = 0xC0C0C0FF
}
local activeColor
local icons = {}
local registered = false
local RUPEES = {{
    id = "green",
    itemId = 1,
    value = 1,
    colorIndex = 1
}, {
    id = "blue",
    itemId = 2,
    value = 5,
    colorIndex = 2
}, {
    id = "yellow",
    itemId = 3,
    value = 10,
    colorIndex = 3
}, {
    id = "red",
    itemId = 4,
    value = 20,
    colorIndex = 4
}, {
    id = "purple",
    itemId = 5,
    value = 50,
    colorIndex = 5
}, {
    id = "orange",
    itemId = 6,
    value = 100,
    colorIndex = 6
}, {
    id = "silver",
    itemId = 7,
    value = 200,
    colorIndex = 7
}}
local function applyCaptureTint(ctx)
    if not activeColor then
        return
    end
    local tint = COLORS[activeColor]
    if not tint then
        return
    end
    pcall(function()
        ctx.hasCustomColor = 1;
        ctx.tint = tint
    end)
end
local function registerTintHook()
    if registered then
        return true
    end
    local ok, err = pcall(function()
        Hook["applyRupeeCosmeticPicturesInSubtree"]:before(applyCaptureTint)
    end)
    if not ok then
        Logger.log("Rupee icon tint hook unavailable: " .. tostring(err));
        return false
    end
    registered = true
    Logger.debug("Rupee icon tint hook registered")
    return true
end
local function resourceSummary(resource)
    if type(resource) ~= "table" then
        return "none"
    end
    return string.format("arc=%s bmd=%s btk=%s bpk=%s bck=%s bxa=%s brk=%s btp=%s", tostring(resource.arc),
        tostring(resource.bmd), tostring(resource.btk), tostring(resource.bpk), tostring(resource.bck),
        tostring(resource.bxa), tostring(resource.brk), tostring(resource.btp))
end
function RupeeIcons.logRupeeMessageDiagnostics()
    Logger.debug("Rupee item-get message reconstruction start")
    for _, rupee in ipairs(RUPEES) do
        local messageId = rupee.itemId + 0x65
        local resourceOk, resource = pcall(function()
            return Save.item_resource(rupee.itemId)
        end)
        Logger.debug(string.format(
            "Rupee message id=%s itemId=%d value=%d colorIndex=%d iconGlyph=30 iconTexture=im_zelda_item_icon_rupy_13 text=You got a %s Rupee (%d)! resource=%s",
            tostring(messageId), rupee.itemId, rupee.value, rupee.colorIndex, rupee.id:gsub("^%l", string.upper),
            rupee.value, resourceOk and resourceSummary(resource) or "error"))
    end
    Logger.debug("Rupee item-get message reconstruction end")
end
local function loadItemGetWindowLayout()
    local options = {{
        blo = "zelda_item_get_window.blo",
        archive = "res/Layout/itemres.arc"
    }, {
        blo = "zelda_item_get_window.blo",
        archive = "itemres.arc"
    }, {
        blo = "zelda_item_get_window.blo",
        useMain2D = true
    }}
    for _, option in ipairs(options) do
        local ok, loaded = pcall(function()
            return Layout.load(option)
        end)
        if ok and loaded then
            Logger.debug("Rupee item-get layout loaded");
            return true
        end
    end
    return false
end
function RupeeIcons.captureRupeeIcons()
    if not registerTintHook() then
        return {}
    end
    if not loadItemGetWindowLayout() then
        Logger.log("Rupee icon layout could not be loaded");
        return {}
    end
    -- applyCaptureTint reads activeColor while Layout.capture invokes the registered hook.
    for _, color in ipairs({"green", "blue", "yellow", "red", "purple", "orange", "silver"}) do
        activeColor = color
        local ok, key = pcall(function()
            return Layout.capture("cache/rupee_" .. color .. ".png", {
                pane = "n_all"
            })
        end)
        if ok and key then
            icons[color] = key
        else
            Logger.log("Rupee icon capture failed for " .. color)
        end
    end
    activeColor = nil
    return icons
end
return RupeeIcons


