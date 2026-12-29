-- REVIEW: 29.09.2026
local UI = require("Courage.UI")
local Player = require("Courage.Player")
local Config = require("config.Config")
local ls_Stats = require("logic.stats.ls_Stats")
local ms_Save = require("state.ms_Save")
local le_Scaling = require("logic.economy.le_Scaling")
local le_Gambling = require("logic.economy.le_Gambling")
local Notifications = require("ui.Notifications")
local lq_Flags = require("logic.quests.lq_Flags")
local lq_Registry = require("logic.quests.lq_Registry")
local ms_Game = require("state.ms_Game")
local mc_Character = require("Constant.mc_Character")
local ms_Identity = require("state.ms_Identity")
local UiCopy = require("config.UiCopy")

local Node_State = {}
local MOD_ID = "idRupeeEco"

local function resolveUiCopyTemplates(value, replacements)
    if type(value) == "string" then
        for token, replacement in pairs(replacements) do
            value = value:gsub(token, function()
                return replacement
            end)
        end
        return value
    end
    if type(value) ~= "table" then
        return value
    end
    local resolved = {}
    for key, child in pairs(value) do
        resolved[key] = resolveUiCopyTemplates(child, replacements)
    end
    return resolved
end

local function buildQuestState(definition, activeSave, resolvedUiCopy)
    local nativeFlag = lq_Flags.readCompletionState(definition)
    local markerKey = definition.reward and definition.reward.markerKey
    local markerSet = activeSave and markerKey and type(activeSave.oneTimeRewards) == "table" and
                          activeSave.oneTimeRewards[markerKey] == true or false
    -- Trust native completion, use the save marker only when native state is unknown.
    local completed = activeSave and
                          ((nativeFlag.known and nativeFlag.completed) or (not nativeFlag.known and markerSet)) or false
    local copy = resolvedUiCopy.quest and resolvedUiCopy.quest[definition.copyKey] or {}
    return {
        id = definition.id,
        completed = completed,
        nativeFlag = nativeFlag,
        name = copy.name or definition.id,
        hint = copy.hint or "",
        description = copy.description or "",
        reward = copy.reward or ""
    }
end

local function readStoryUnlock(unlock)
    if type(unlock) ~= "table" then
        return {
            known = false,
            value = false
        }
    end
    if unlock.kind == "override" then
        return {
            known = true,
            value = unlock.value == true
        }
    end
    if unlock.kind ~= "event_bit" then
        return {
            known = false,
            value = false
        }
    end

    local flag = unlock.flag
    if type(flag) == "string" then
        local hex = flag:match("^0[xX]([%da-fA-F]+)$")
        flag = hex and tonumber(hex, 16) or nil
    end
    if type(flag) ~= "number" then
        return {
            known = false,
            value = false
        }
    end
    return ms_Game.isEventBit(flag)
end

local function buildStoryState(storyCopy, activeSave)
    local chapters = {}
    for _, chapter in ipairs(storyCopy or {}) do
        local entries = {}
        for _, entry in ipairs(chapter.entries or {}) do
            local completion = readStoryUnlock(entry.unlock)
            local completed = activeSave ~= nil and completion.known and completion.value == true
            local sourceSections = entry.sections
            if type(sourceSections) ~= "table" and type(entry.details) == "string" then
                sourceSections = {{
                    details = entry.details,
                    unlock = {
                        kind = "override",
                        value = true
                    }
                }}
            elseif type(sourceSections) ~= "table" then
                sourceSections = {}
            end
            local sections = {}
            if completed then
                for _, section in ipairs(sourceSections) do
                    if type(section) ~= "table" then
                        sections[#sections + 1] = {
                            details = "???",
                            completed = false
                        }
                    else
                        local sectionCompletion = readStoryUnlock(section.unlock)
                        local sectionCompleted = activeSave ~= nil and sectionCompletion.known and
                                                     sectionCompletion.value == true and type(section.details) ==
                                                     "string"
                        sections[#sections + 1] = {
                            details = sectionCompleted and section.details or "???",
                            completed = sectionCompleted
                        }
                    end
                end
            end
            entries[#entries + 1] = {
                id = entry.id,
                chapter = chapter.chapter,
                entry = entry.entry,
                title = completed and entry.title or "???",
                canon = entry.canon == true,
                importance = entry.importance == "main" and "main" or "side",
                sections = sections,
                completed = completed
            }
        end
        chapters[#chapters + 1] = {
            chapter = chapter.chapter,
            name = chapter.name,
            entries = entries
        }
    end
    return chapters
end

local function buildCharacterState(characterCopy, activeSave)
    local characters = {}
    for _, character in ipairs(characterCopy or {}) do
        local knownUnlock = mc_Character.getCharacter(character.id)
        local knownCompletion = {
            known = false,
            value = false
        }
        if knownUnlock and knownUnlock.kind == "override" then
            knownCompletion = {
                known = true,
                value = true
            }
        elseif knownUnlock and knownUnlock.kind == "event_bit" then
            knownCompletion = ms_Game.isEventBit(knownUnlock.flag)
        end
        local known = activeSave ~= nil and knownCompletion.known and knownCompletion.value == true
        local segments = {}
        for _, segment in ipairs(character.segments or {}) do
            local unlock = mc_Character.getSegment(segment.id)
            local completion = {
                known = false,
                value = false
            }
            if unlock and unlock.kind == "event_bit" then
                completion = ms_Game.isEventBit(unlock.flag)
            end
            local completed = activeSave ~= nil and completion.known and completion.value == true
            segments[#segments + 1] = {
                id = segment.id,
                title = completed and segment.title or "???",
                details = completed and segment.details or nil,
                completed = completed
            }
        end
        characters[#characters + 1] = {
            id = character.id,
            name = known and character.name or "???",
            description = known and character.description or nil,
            relevance = known and character.relevance or nil,
            image = known and character.image or nil,
            known = known,
            segments = segments
        }
    end
    return characters
end

function Node_State.createPanelStatePusher(options)
    return function()
        ls_Stats.flush()
        local ok, rupees = pcall(function()
            return Player.get_rupees()
        end)
        local danger = le_Scaling.getDangerState()
        local activeSave = ms_Save.active()
        local saveInfo = ms_Save.info()
        local playerName = ms_Game.getPlayerName()
        local identity = ms_Identity.get()
        local resolvedName = playerName.known and type(playerName.value) == "string" and playerName.value ~= "" and
                                 playerName.value or "Link"
        local replacements = {
            ["{{Player_name}}"] = resolvedName,
            ["{{Player_Name}}"] = resolvedName,
            ["{{Player_subject}}"] = identity.values.subject,
            ["{{Player_Subject}}"] = identity.values.subject:gsub("^%l", string.upper),
            ["{{Player_object}}"] = identity.values.object,
            ["{{Player_Object}}"] = identity.values.object:gsub("^%l", string.upper),
            ["{{Player_possessive_adjective}}"] = identity.values.possessive_adjective,
            ["{{Player_Possessive_adjective}}"] = identity.values.possessive_adjective:gsub("^%l", string.upper),
            ["{{Player_possessive_pronoun}}"] = identity.values.possessive_pronoun,
            ["{{Player_Possessive_pronoun}}"] = identity.values.possessive_pronoun:gsub("^%l", string.upper),
            ["{{Player_reflexive}}"] = identity.values.reflexive,
            ["{{Player_Reflexive}}"] = identity.values.reflexive:gsub("^%l", string.upper)
        }
        local resolvedUiCopy = resolveUiCopyTemplates(UiCopy, replacements)
        local quests = {}
        for _, definition in ipairs(lq_Registry.list()) do
            quests[#quests + 1] = buildQuestState(definition, activeSave, resolvedUiCopy)
        end
        local discovery = options.getDiscoveryState(activeSave)
        local stats = ls_Stats.getAll()
        local globalStats = ls_Stats.getGlobal()
        globalStats.sourceBreakdown = ls_Stats.getSourceBreakdown(globalStats)
        local economy = le_Scaling.getEconomyScale()
        local scalingDetails = le_Scaling.getScalingDetails()
        local progressionCategories = {{
            category = "Heart containers",
            units = scalingDetails.containers or danger.max or 3,
            gainByUnit = scalingDetails.heartGainPerContainer or 0,
            totalGain = scalingDetails.heartGain or 1,
            lossByUnit = scalingDetails.heartLossPerContainer or 0,
            totalLoss = scalingDetails.heartLoss or 1
        }, {
            category = "Dungeons",
            units = scalingDetails.progressionCategories.dungeons and
                scalingDetails.progressionCategories.dungeons.count or 0,
            gainByUnit = Config.get("progressionDungeonGainPerClear") or 0,
            totalGain = scalingDetails.progressionCategories.dungeons and
                scalingDetails.progressionCategories.dungeons.gain or 1,
            lossByUnit = Config.get("progressionDungeonLossPerClear") or 0,
            totalLoss = scalingDetails.progressionCategories.dungeons and
                scalingDetails.progressionCategories.dungeons.loss or 1
        }, {
            category = "Key items",
            units = scalingDetails.progressionCategories.keyItems and
                scalingDetails.progressionCategories.keyItems.count or 0,
            gainByUnit = Config.get("progressionKeyItemGainPerItem") or 0,
            totalGain = scalingDetails.progressionCategories.keyItems and
                scalingDetails.progressionCategories.keyItems.gain or 1,
            lossByUnit = Config.get("progressionKeyItemLossPerItem") or 0,
            totalLoss = scalingDetails.progressionCategories.keyItems and
                scalingDetails.progressionCategories.keyItems.loss or 1
        }}
        UI.setState(MOD_ID, {
            gambling = le_Gambling.getView(),
            notification = Notifications.getView(),
            tab = options.getActiveTab(),
            settingsTab = options.getActiveSettingsTab and options.getActiveSettingsTab() or "breakdown",
            intro = resolvedUiCopy.intro,
            story = buildStoryState(resolvedUiCopy.story, activeSave),
            characters = buildCharacterState(resolvedUiCopy.characters, activeSave),
            rupees = ok and rupees or nil,
            difficulty = Config.getDifficulty(),
            difficulties = Config.DIFFICULTIES,
            difficultyData = Config.difficultyPresets(),
            difficultyIcons = options.getDifficultyIcons(),
            settings = Config.snapshot(),
            identity = identity,
            stats = stats,
            globalStats = globalStats,
            sourceBreakdown = ls_Stats.getSourceBreakdown(stats),
            save = {
                active = activeSave ~= nil,
                fileName = saveInfo and saveInfo.fileName or nil,
                fileNo = saveInfo and saveInfo.fileNo or nil
            },
            saveProfiles = ms_Save.listSaves(),
            quests = quests,
            danger = danger,
            economy = economy,
            scaling = scalingDetails,
            progressionCategories = progressionCategories,
            discovery = discovery
        })
    end
end

return Node_State
