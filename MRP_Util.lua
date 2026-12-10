-- MRP.lua
-- local _, MRP = ...

local L = MRP.L

local Util = {}
MRP.Util = Util

---@generic T
---@generic U
---@param arr T[]
---@param selector fun(currentValue: T, index: number, arr: T[]):U
---@return U[] array
function Util.Map(arr, selector)
    local result = {}
    for i, v in ipairs(arr) do
        result[i] = selector(v, i, arr)
    end
    return result
end

--- Shallow-copy a table (one level deep).
---@param t table
---@return table
function Util.ShallowCopy(t)
    local copy = {}
    for k, v in pairs(t) do
        copy[k] = v
    end
    return copy
end

---@param value any
---@return boolean
function Util.IsSecret(value)
    return issecretvalue ~= nil and issecretvalue(value)
end

---@type table<number, ItemMixin>
local itemCache = {}

---@param itemId number
---@return ItemMixin
function Util.GetItem(itemId)
    if not itemCache[itemId] then
        itemCache[itemId] = Item:CreateFromItemID(itemId)
    end

    return itemCache[itemId]
end

---@param itemId number
---@return string itemName
function Util.GetItemNameSafe(itemId)
    return Util.GetItem(itemId):GetItemName() or L["Item_" .. itemId]
end

---@type table<number, SpellMixin>
local spellCache = {}

function Util.GetSpell(spellId)
    if not spellCache[spellId] then
        spellCache[spellId] = Spell:CreateFromSpellID(spellId)
    end

    return spellCache[spellId]
end

function Util.GetSpellNameSafe(spellId)
    return Util.GetSpell(spellId):GetSpellName() or L["Spell_" .. spellId]
end

---@param spellId number
---@return boolean? known
function Util.IsSpellMountKnown(spellId)
    return (C_SpellBook and C_SpellBook.IsSpellInSpellBook and C_SpellBook.IsSpellInSpellBook(spellId)) or (IsPlayerSpell and IsPlayerSpell(spellId)) or (IsSpellKnown and IsSpellKnown(spellId))
end

---@param itemId number
---@return number count
local function GetOwnedItemCount(itemId)
    if C_Item and C_Item.GetItemCount then
        return C_Item.GetItemCount(itemId, true, true, true, true) or 0
    elseif GetItemCount then
        return GetItemCount(itemId, true) or 0
    end
    return 0
end

---@param mount Mount
---@return number? itemId the first owned item that teaches the mount
local function FindOwnedMountItem(mount)
    if mount.itemId and mount.itemId > 0 and GetOwnedItemCount(mount.itemId) > 0 then
        return mount.itemId
    end
    if mount.altItemIds then
        for _, itemId in ipairs(mount.altItemIds) do
            if GetOwnedItemCount(itemId) > 0 then
                return itemId
            end
        end
    end
    return nil
end

---@param mount Mount
---@return string name
---@return any icon
---@return boolean isCollected
function Util.GetMountInfoSafe(mount)
    local name = mount.name or ""
    ---@type any
    local icon = (mount.icon and mount.icon ~= 0) and mount.icon or nil
    if not icon and mount.spellId then
        icon = (C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(mount.spellId)) or (GetSpellTexture and GetSpellTexture(mount.spellId))
    end
    icon = icon or "Interface\\Icons\\INV_Misc_QuestionMark"
    local isCollected = false

    if C_MountJournal and C_MountJournal.GetMountInfoByID then
        local journalName, _, journalIcon, _, _, _, _, _, _, _, journalCollected = C_MountJournal.GetMountInfoByID(mount.id)
        if journalName then
            name = journalName
        end
        if journalIcon then
            icon = journalIcon
        end
        -- Era, TBC and Forever mounts can be owned as bag items or class spells the journal may not report
        local journalIsFinal = journalCollected or not (MRP.IS_FOREVER or WOW_PROJECT_ID == WOW_PROJECT_CLASSIC or WOW_PROJECT_ID == WOW_PROJECT_BURNING_CRUSADE_CLASSIC)
        if journalCollected ~= nil and journalIsFinal then
            isCollected = journalCollected
            return name, icon, isCollected
        end
    end

    if mount.spellId and Util.IsSpellMountKnown(mount.spellId) then
        if C_Spell and C_Spell.GetSpellInfo then
            local spellInfo = C_Spell.GetSpellInfo(mount.spellId)
            if spellInfo then
                if spellInfo.name then
                    name = spellInfo.name
                end
                if spellInfo.iconID then
                    icon = spellInfo.iconID
                end
            end
        elseif GetSpellInfo then
            local spellName, _, spellIcon = GetSpellInfo(mount.spellId)
            if spellName then
                name = spellName
            end
            if spellIcon then
                icon = spellIcon
            end
        end
        isCollected = true
    end

    if not isCollected then
        local ownedItemId = FindOwnedMountItem(mount)
        if ownedItemId then
            isCollected = true
            local item = Util.GetItem(ownedItemId)
            local itemName = item:GetItemName()
            local itemIcon = item:GetItemIcon()
            if itemName then
                name = itemName
            end
            if itemIcon then
                icon = itemIcon
            end
        end
    end

    return name, icon, isCollected
end

---@param step Step
---@return Collectible[]
function Util.GetCollectibles(step)
    local toys = step.toys
    if not toys or #toys == 0 then
        return step.mounts
    end

    local collectibles = step.collectibles
    if not collectibles then
        collectibles = {}
        for _, mount in ipairs(step.mounts) do
            table.insert(collectibles, mount)
        end
        for _, toy in ipairs(toys) do
            toy.isToy = true
            table.insert(collectibles, toy)
        end
        step.collectibles = collectibles
    end
    return collectibles
end

---@param collectible Collectible
---@return FilterCollectibleType
function Util.GetCollectibleType(collectible)
    return collectible.isToy and MRP.FilterCollectibleType.Toy or MRP.FilterCollectibleType.Mount
end

---@param collectible Collectible
---@return string name
---@return any icon
---@return boolean isCollected
function Util.GetCollectibleInfo(collectible)
    if not collectible.isToy then
        return Util.GetMountInfoSafe(collectible)
    end

    local name = collectible.name or ""
    ---@type any
    local icon = (collectible.icon and collectible.icon ~= 0) and collectible.icon or nil
    if C_ToyBox and C_ToyBox.GetToyInfo then
        local _, toyName, toyIcon = C_ToyBox.GetToyInfo(collectible.itemId)
        if toyName then
            name = toyName
        end
        if toyIcon then
            icon = toyIcon
        end
    end

    return name, icon or "Interface\\Icons\\INV_Misc_QuestionMark", PlayerHasToy ~= nil and PlayerHasToy(collectible.itemId) == true
end

function Util.HasData()
    return MRP.Data.VERSION > 0
end

function Util.HasFarstrider()
    return MRP.Farstrider.VERSION > 0
end

function Util.HasFarstriderData()
    return MRP.Farstrider.DATA.VERSION > 0
end

-- =====================================================================
-- Unified step conditions API
-- =====================================================================

--- Condition types returned by GetStepConditions.
---@alias ConditionType "faction"|"warfront"|"reputation"|"holiday"|"timewalking"|"class"

---@class StepCondition
---@field type ConditionType
---@field key string the raw condition/holiday key (e.g. "horde_only", "event_brewfest")
---@field met boolean whether this condition is currently satisfied
---@field message string human-readable description of the requirement

--- Look up the data-table entry for any step, regardless of source type.
---@param step Step
---@return table?
function Util.GetStepEntry(step)
    local t = step.source.type
    local name = step.source.name
    if t == MRP.FilterSourceType.Dungeon then
        return MRP.Data.DUNGEONS[name]
    elseif t == MRP.FilterSourceType.Raid then
        return MRP.Data.RAIDS[name]
    elseif t == MRP.FilterSourceType.WorldBoss then
        return MRP.Data.WORLD_BOSSES[name]
    else
        return MRP.Data.OPEN_WORLD[name]
    end
end

---@param factionId number
---@return string? name
---@return number? standing
function Util.GetFactionStanding(factionId)
    local factionData = C_Reputation and C_Reputation.GetFactionDataByID and C_Reputation.GetFactionDataByID(factionId)
    if factionData then
        return factionData.name, factionData.reaction
    end
    if GetFactionInfoByID then
        local name, _, standing = GetFactionInfoByID(factionId)
        return name, standing
    end
end

---@param factionId number
---@param requiredStanding number
---@return boolean
function Util.IsReputationMet(factionId, requiredStanding)
    -- Renown factions have no standing to compare.
    if C_Reputation and C_Reputation.IsMajorFaction and C_Reputation.IsMajorFaction(factionId) then
        return true
    end
    local _, standing = Util.GetFactionStanding(factionId)
    if Util.IsSecret(standing) or standing == nil then
        return false
    end
    return standing >= requiredStanding
end

---@param spellId number?
---@return string? name
function Util.GetSpellNameOrNil(spellId)
    if not spellId then
        return nil
    end
    return (C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(spellId)) or (GetSpellInfo and (GetSpellInfo(spellId))) or nil
end

---@param profession { skillLineId: number, rank: number?, spellId: number }
---@return boolean? known nil when the profession list cannot be read
---@return number? rank
function Util.GetProfessionRank(profession)
    local IsSecret = Util.IsSecret
    if GetProfessions and GetProfessionInfo then
        local indexes = { GetProfessions() }
        local anyIndex = false
        for i = 1, 5 do
            local index = indexes[i]
            if IsSecret(index) then
                return nil
            end
            if index then
                anyIndex = true
                local _, _, skillLevel, _, _, _, skillLine = GetProfessionInfo(index)
                if IsSecret(skillLine) or IsSecret(skillLevel) then
                    return nil
                end
                if skillLine == profession.skillLineId then
                    return true, skillLevel
                end
            end
        end
        -- Era and TBC may expose an empty GetProfessions next to the skill lines
        if anyIndex or not (GetNumSkillLines and GetSkillLineInfo) then
            return false
        end
    end

    if GetNumSkillLines and GetSkillLineInfo then
        local professionName = Util.GetSpellNameOrNil(profession.spellId)
        if not professionName or IsSecret(professionName) then
            return nil
        end
        local anyCollapsed = false
        for i = 1, GetNumSkillLines() do
            local skillName, isHeader, isExpanded, skillRank = GetSkillLineInfo(i)
            if IsSecret(skillName) or IsSecret(isHeader) or IsSecret(isExpanded) or IsSecret(skillRank) then
                return nil
            end
            if isHeader then
                if not isExpanded then
                    anyCollapsed = true
                end
            elseif skillName == professionName then
                return true, skillRank
            end
        end
        if anyCollapsed then
            return nil
        end
        return false
    end

    return nil
end

--- Build the list of ALL conditions that apply to a step.
--- Each entry is { type, key, met, message }.
---@param step Step
---@return StepCondition[]
function Util.GetStepConditions(step)
    local entry = Util.GetStepEntry(step)
    if not entry then return {} end

    -- Gather every raw condition key from the entry
    local rawKeys = {}
    if entry.conditions then
        for _, key in ipairs(entry.conditions) do
            table.insert(rawKeys, key)
        end
    end

    local conditions = {}
    for _, key in ipairs(rawKeys) do
        local condType, met
        if key == "horde_only" then
            condType = "faction"
            met = UnitFactionGroup("player") == "Horde"
        elseif key == "alliance_only" then
            condType = "faction"
            met = UnitFactionGroup("player") == "Alliance"
        elseif key:find("^warfront_") then
            condType = "warfront"
            local mapID = (key == "warfront_arathi") and 14 or 62
            if C_QuestLog and C_QuestLog.GetQuestsOnMap then
                local quests = C_QuestLog.GetQuestsOnMap(mapID)
                met = quests ~= nil and #quests > 0
            else
                met = false
            end
        elseif key:find("^rep_") then
            condType = "reputation"
            local factionId, requiredStanding = key:match("^rep_(%d+)_(%d+)$")
            if factionId then
                met = Util.IsReputationMet(tonumber(factionId), tonumber(requiredStanding))
            else
                met = true
            end
        elseif key:find("^event_") then
            condType = "holiday"
            met = MRP.Holidays:IsHolidayEventActive(key)
        elseif key == "timewalking_any" then
            condType = "timewalking"
            met = next(MRP.Core:GetActiveTimewalkingMap()) ~= nil
        elseif key:find("^timewalking_") then
            condType = "timewalking"
            local expansion = tonumber(key:match("^timewalking_(%d+)$"))
            met = expansion ~= nil and MRP.Core:GetActiveTimewalkingMap()[expansion] or false
        elseif key:find("^class_") then
            condType = "class"
            local _, classFile = UnitClass("player")
            met = false
            for token in key:sub(7):gmatch("[^_]+") do
                if token == classFile then
                    met = true
                end
            end
        else
            condType = "faction"
            met = true
        end
        table.insert(conditions, {
            type = condType,
            key = key,
            met = met,
            message = MRP.Core:GetConditionMessage(key),
        })
    end

    return conditions
end

--- Returns true only when every condition on the step is satisfied.
---@param step Step
---@return boolean
function Util.AreStepConditionsMet(step)
    local conditions = Util.GetStepConditions(step)
    for _, c in ipairs(conditions) do
        if not c.met then return false end
    end
    return true
end

--- Returns true if the Blizzard's waypoint system can be used for navigation
--- @return boolean
function Util.IsWaypointNavigationSupported()
    return MRP.IS_FOREVER or GetExpansionLevel() >= 8
end

--- Returns true if TomTom can be used for navigation
function Util.IsTomTomNavigationSupported()
    return TomTom and TomTom.AddWaypoint
end
