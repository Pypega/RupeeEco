-- REVIEW: 29.09.2026
local ms_Save = require("state.ms_Save")

local ms_Identity = {}
local FIELD_ORDER = {"subject", "object", "possessive_adjective", "possessive_pronoun", "reflexive"}
-- limit is in bytes, not Unicode characters.
local MAX_LENGTH = 32

local PRESETS = {
    male = {
        subject = "he",
        object = "him",
        possessive_adjective = "his",
        possessive_pronoun = "his",
        reflexive = "himself"
    },
    female = {
        subject = "she",
        object = "her",
        possessive_adjective = "her",
        possessive_pronoun = "hers",
        reflexive = "herself"
    },
    neutral = {
        subject = "they",
        object = "them",
        possessive_adjective = "their",
        possessive_pronoun = "theirs",
        reflexive = "themself"
    }
}

local function copyPronounValues(values)
    local copy = {}
    for _, field in ipairs(FIELD_ORDER) do
        copy[field] = values[field]
    end
    return copy
end

local function trimWhitespace(value)
    return (value:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function normalizePronounValue(value)
    if type(value) ~= "string" then
        return nil
    end
    value = trimWhitespace(value)
    if value == "" or #value > MAX_LENGTH or value:find("%c") then
        return nil
    end
    return value
end

local function normalizeCustomPronouns(custom)
    custom = type(custom) == "table" and custom or {}
    local normalized = {}
    for _, field in ipairs(FIELD_ORDER) do
        -- Missing or invalid custom fields fall back to the male preset
        normalized[field] = normalizePronounValue(custom[field]) or PRESETS.male[field]
    end
    return normalized
end

local function normalizeIdentity(source)
    source = type(source) == "table" and source or {}
    local mode = source.mode
    if mode ~= "male" and mode ~= "female" and mode ~= "neutral" and mode ~= "custom" then
        mode = "male"
    end
    local custom = normalizeCustomPronouns(source.custom)
    local values = mode == "custom" and copyPronounValues(custom) or copyPronounValues(PRESETS[mode])
    return {
        mode = mode,
        custom = custom,
        values = values
    }
end

local function buildIdentitySnapshot(identity, active)
    return {
        active = active,
        mode = identity.mode,
        custom = copyPronounValues(identity.custom),
        values = copyPronounValues(identity.values),
        presets = {
            male = copyPronounValues(PRESETS.male),
            female = copyPronounValues(PRESETS.female),
            neutral = copyPronounValues(PRESETS.neutral)
        },
        fields = {table.unpack(FIELD_ORDER)}
    }
end

local function ensureIdentityContainer(save)
    if type(save.identity) ~= "table" then
        save.identity = {}
    end
    return save.identity
end

function ms_Identity.get()
    local activeSave = ms_Save.active()
    local savedIdentity = activeSave and type(activeSave.identity) == "table" and activeSave.identity.pronouns
    local identity = normalizeIdentity(savedIdentity)
    return buildIdentitySnapshot(identity, activeSave ~= nil)
end

function ms_Identity.save(source)
    local activeSave = ms_Save.active()
    if not activeSave then
        return false
    end
    local identity = normalizeIdentity(source)
    ensureIdentityContainer(activeSave).pronouns = identity
    ms_Save.persist()
    return true
end

function ms_Identity.importFromSave(saveKey)
    local activeSave = ms_Save.active()
    local sourceSave = ms_Save.getSave(saveKey)
    if not activeSave or type(sourceSave) ~= "table" then
        return false
    end
    local sourceIdentity = type(sourceSave.identity) == "table" and sourceSave.identity.pronouns
    local identity = normalizeIdentity(sourceIdentity)
    ensureIdentityContainer(activeSave).pronouns = identity
    ms_Save.persist()
    return true
end

return ms_Identity
