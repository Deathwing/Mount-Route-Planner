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
    local known = C_SpellBook and C_SpellBook.IsSpellInSpellBook and C_SpellBook.IsSpellInSpellBook(spellId)
    if Util.IsSecret(known) then return nil end
    if not known and IsPlayerSpell then known = IsPlayerSpell(spellId) end
    if Util.IsSecret(known) then return nil end
    if not known and IsSpellKnown then known = IsSpellKnown(spellId) end
    if Util.IsSecret(known) then return nil end
    return known == true
end

function Util.ItemCount(itemId, includeBank)
    local count
    if C_Item and C_Item.GetItemCount then
        if includeBank then
            count = C_Item.GetItemCount(itemId, true, true, true, true)
        else
            count = C_Item.GetItemCount(itemId)
        end
    elseif GetItemCount then
        count = GetItemCount(itemId, includeBank)
    end
    if not Util.IsSecret(count) and type(count) == "number" then return count end
end

local function HasMountItem(itemId)
    local count = Util.ItemCount(itemId, true)
    if count ~= nil then return count > 0 end
end

function Util.IsToy(itemId)
    if not C_ToyBox or not C_ToyBox.GetToyInfo then return false end
    local id = C_ToyBox.GetToyInfo(itemId)
    if not Util.IsSecret(id) then return id ~= nil and id ~= false end
end

function Util.UsesMountFallback()
    return MRP.IS_FOREVER or WOW_PROJECT_ID == WOW_PROJECT_CLASSIC or WOW_PROJECT_ID == WOW_PROJECT_BURNING_CRUSADE_CLASSIC
end

-- Bag and spellbook events are frequent. Refilter only if a mount's ownership changed.
local mountItems, mountSpells, journalMounts = { tracked = {} }, { tracked = {} }, {}
local pendingMounts, pendingJournal = false, false

local journalRetries = {}

-- A mount can take several seconds to reach the journal. Only recheck the new ID.
function Util.RetryMountJournal(mountID, onLearned)
    if Util.IsSecret(mountID) or type(mountID) ~= "number" or journalMounts[mountID] or journalRetries[mountID]
        or not (C_MountJournal and C_MountJournal.GetMountInfoByID) then return end

    local delay = 1
    local function retry()
        if journalRetries[mountID] ~= retry then return end
        local collected = select(11, C_MountJournal.GetMountInfoByID(mountID))
        if not Util.IsSecret(collected) and collected then
            journalRetries[mountID] = nil
            onLearned()
        elseif delay < 8 then
            delay = delay * 2
            C_Timer.After(delay, retry)
        else
            journalRetries[mountID] = nil
            pendingJournal = true
        end
    end
    journalRetries[mountID] = retry
    C_Timer.After(delay, retry)
end

-- Keep confirmed ownership across restrictions, but only poll the current route.
function Util.BeginMountScan()
    if not Util.UsesMountFallback() then return end
    mountItems.tracked, mountSpells.tracked = {}, {}
end

-- Tooltip reads must leave the route's ownership snapshot intact.
local function CheckMount(states, id, probe, recordOwnership)
    local owned = probe(id)
    if owned == nil then
        pendingMounts = true
        owned = states[id] or false
    end
    if recordOwnership and Util.UsesMountFallback() then
        states[id] = owned
        states.tracked[id] = true
    end
    return owned
end

local function UpdateMountStates(states, probe)
    local changed = false
    for id in pairs(states.tracked) do
        local owned = probe(id)
        if owned == nil then
            pendingMounts = true
        elseif states[id] ~= owned then
            states[id] = owned
            changed = true
        end
    end
    return changed
end

function Util.MountOwnershipChanged(event, retry)
    if event == "BAG_UPDATE_DELAYED" then
        return UpdateMountStates(mountItems, HasMountItem)
    elseif event == "SPELLS_CHANGED" then
        return UpdateMountStates(mountSpells, Util.IsSpellMountKnown)
    elseif retry and (pendingMounts or pendingJournal or next(journalRetries)) then
        local journal = pendingJournal
        for id in pairs(journalRetries) do
            local collected = select(11, C_MountJournal.GetMountInfoByID(id))
            if not Util.IsSecret(collected) and collected then
                journalRetries[id] = nil
                journal = true
            end
        end
        pendingMounts, pendingJournal = false, false
        local items = UpdateMountStates(mountItems, HasMountItem)
        local spells = UpdateMountStates(mountSpells, Util.IsSpellMountKnown)
        return journal or items or spells
    end
    return false
end

---@param mount Mount
---@param recordOwnership boolean?
---@return number? itemId the first owned item that teaches the mount
local function FindOwnedMountItem(mount, recordOwnership)
    if mount.itemId and mount.itemId > 0 and CheckMount(mountItems, mount.itemId, HasMountItem, recordOwnership) then
        return mount.itemId
    end
    if mount.altItemIds then
        for _, itemId in ipairs(mount.altItemIds) do
            if CheckMount(mountItems, itemId, HasMountItem, recordOwnership) then
                return itemId
            end
        end
    end
    return nil
end

---@param mount Mount
---@param recordOwnership boolean?
---@return string name
---@return any icon
---@return boolean isCollected
function Util.GetMountInfoSafe(mount, recordOwnership)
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
        if not Util.IsSecret(journalName) and journalName then
            name = journalName
        end
        if not Util.IsSecret(journalIcon) and journalIcon then
            icon = journalIcon
        end
        if Util.IsSecret(journalCollected) then
            pendingJournal = true
            journalCollected = journalMounts[mount.id]
        elseif journalCollected ~= nil then
            journalMounts[mount.id] = journalCollected or nil
            if recordOwnership and journalCollected then journalRetries[mount.id] = nil end
        end
        -- Era, TBC and Forever mounts can be owned as bag items or class spells the journal may not report
        if journalCollected ~= nil and (journalCollected or not Util.UsesMountFallback()) then
            isCollected = journalCollected
            return name, icon, isCollected
        end
    end

    if mount.spellId and CheckMount(mountSpells, mount.spellId, Util.IsSpellMountKnown, recordOwnership) then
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
        local ownedItemId = FindOwnedMountItem(mount, recordOwnership)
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
    local pets = Util.SupportsPets() and step.pets or nil
    if (not toys or #toys == 0) and (not pets or #pets == 0) then
        return step.mounts
    end

    local collectibles = step.collectibles
    if not collectibles then
        collectibles = {}
        for _, mount in ipairs(step.mounts) do
            table.insert(collectibles, mount)
        end
        for _, toy in ipairs(toys or {}) do
            toy.isToy = true
            table.insert(collectibles, toy)
        end
        for _, pet in ipairs(pets or {}) do
            pet.isPet = true
            table.insert(collectibles, pet)
        end
        step.collectibles = collectibles
    end
    return collectibles
end

---@param collectible Collectible
---@return FilterCollectibleType
function Util.GetCollectibleType(collectible)
    if collectible.isToy then
        return MRP.FilterCollectibleType.Toy
    end
    if collectible.isPet then
        return MRP.FilterCollectibleType.Pet
    end
    return MRP.FilterCollectibleType.Mount
end

-- Several objects can share a stop, including different presents that both reward pets.
function Util.ObjectRewardsCollectible(object, collectible)
    return object.type == Util.GetCollectibleType(collectible)
        and (not object.collectibleIDs or object.collectibleIDs[collectible.id] == true)
end

local journalPets, pendingPets = {}, {}
local journalToys, pendingToys = {}, {}

--- True when the client can tell which pets are collected.
---@return boolean
function Util.SupportsPets()
    return C_PetJournal ~= nil and C_PetJournal.GetNumCollectedInfo ~= nil
end

local function ReadPetOwnership(id)
    local count = C_PetJournal.GetNumCollectedInfo(id)
    if Util.IsSecret(count) or type(count) ~= "number" then
        pendingPets[id] = true
        return false
    end
    journalPets[id] = count > 0 or nil
    return true
end

function Util.IsPetCollected(id)
    ReadPetOwnership(id)
    return journalPets[id] == true
end

local function ReadToyOwnership(itemId)
    local owned = PlayerHasToy(itemId)
    if Util.IsSecret(owned) or type(owned) ~= "boolean" then
        pendingToys[itemId] = true
        return false
    end
    journalToys[itemId] = owned or nil
    return true
end

function Util.IsToyCollected(itemId)
    if not PlayerHasToy then return false end
    ReadToyOwnership(itemId)
    return journalToys[itemId] == true
end

-- A first read at login can be provisional. Tooltips must leave the route snapshot intact.
local function JournalChanged(filtered, pendingOnly, known, pending, read)
    if not filtered then return false end
    for id in pairs(pending) do
        if filtered[id] == nil then pending[id] = nil end
    end
    for id in pairs(pendingOnly and pending or filtered) do
        if read(id) then
            pending[id] = nil
            if (known[id] == true) ~= filtered[id] then return true end
        end
    end
    return false
end

function Util.PetOwnershipChanged(filteredPets, pendingOnly)
    return Util.SupportsPets() and JournalChanged(filteredPets, pendingOnly, journalPets, pendingPets, ReadPetOwnership)
end

function Util.ToyOwnershipChanged(filteredToys, pendingOnly)
    return PlayerHasToy ~= nil and JournalChanged(filteredToys, pendingOnly, journalToys, pendingToys, ReadToyOwnership)
end

---@param collectible Collectible
---@param recordOwnership boolean?
---@return string name
---@return any icon
---@return boolean isCollected
function Util.GetCollectibleInfo(collectible, recordOwnership)
    if not collectible.isToy and not collectible.isPet then
        return Util.GetMountInfoSafe(collectible, recordOwnership)
    end

    local name = collectible.name or ""
    ---@type any
    local icon = (collectible.icon and collectible.icon ~= 0) and collectible.icon or nil
    if collectible.isPet then
        local isCollected = false
        if Util.SupportsPets() then
            if C_PetJournal.GetPetInfoBySpeciesID then
                local petName, petIcon = C_PetJournal.GetPetInfoBySpeciesID(collectible.id)
                if not Util.IsSecret(petName) and petName then
                    name = petName
                end
                if not Util.IsSecret(petIcon) and petIcon then
                    icon = petIcon
                end
            end
            isCollected = Util.IsPetCollected(collectible.id)
        end
        return name, icon or "Interface\\Icons\\INV_Misc_QuestionMark", isCollected
    end
    if C_ToyBox and C_ToyBox.GetToyInfo then
        local _, toyName, toyIcon = C_ToyBox.GetToyInfo(collectible.itemId)
        if not Util.IsSecret(toyName) and toyName then
            name = toyName
        end
        if not Util.IsSecret(toyIcon) and toyIcon then
            icon = toyIcon
        end
    end

    return name, icon or "Interface\\Icons\\INV_Misc_QuestionMark", Util.IsToyCollected(collectible.itemId)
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
---@alias ConditionType "faction"|"warfront"|"reputation"|"holiday"|"timewalking"|"class"|"level"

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
    local name = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(spellId)
    if Util.IsSecret(name) then return nil end
    if not name and GetSpellInfo then name = GetSpellInfo(spellId) end
    if not Util.IsSecret(name) then return name end
    return nil
end

---@param profession { skillLineId: number, rank: number?, spellId: number }
---@return boolean? known nil when the profession list cannot be read
---@return number? rank
function Util.GetProfessionRank(profession)
    local IsSecret = Util.IsSecret
    if GetProfessions and GetProfessionInfo then
        local indexes = { GetProfessions() }
        local anyIndex, unreadable = false, false
        for i = 1, 5 do
            local index = indexes[i]
            if IsSecret(index) then
                unreadable = true
            elseif index then
                anyIndex = true
                local _, _, skillLevel, _, _, _, skillLine = GetProfessionInfo(index)
                if IsSecret(skillLine) or skillLine == nil then
                    unreadable = true
                elseif skillLine == profession.skillLineId then
                    if IsSecret(skillLevel) then return true end
                    return true, skillLevel
                end
            end
        end
        if unreadable then return nil end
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
        local incomplete = false
        local count = GetNumSkillLines()
        if IsSecret(count) or type(count) ~= "number" then return nil end
        for i = 1, count do
            local skillName, isHeader, isExpanded, skillRank = GetSkillLineInfo(i)
            if IsSecret(skillName) or IsSecret(isHeader) then
                incomplete = true
            elseif isHeader then
                if IsSecret(isExpanded) or not isExpanded then incomplete = true end
            elseif skillName == professionName then
                if IsSecret(skillRank) then return true end
                return true, skillRank
            end
        end
        if incomplete then
            return nil
        end
        return false
    end

    return nil
end

--- Build the list of ALL conditions that apply to a step.
--- Each entry is { type, key, met, message }.
---@param step Step
---@param forAutoSkip boolean?
---@return StepCondition[]
function Util.GetStepConditions(step, forAutoSkip)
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
    if entry.minLevel then
        local level = UnitLevel("player")
        conditions[#conditions + 1] = {
            type = "level",
            key = "minLevel",
            met = not Util.IsSecret(level) and type(level) == "number" and level >= entry.minLevel,
            message = format(ITEM_MIN_LEVEL or "Requires Level %d", entry.minLevel),
        }
    end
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
            met = MRP.Holidays:IsHolidayEventActive(key, step.source.type, forAutoSkip and step or nil)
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
---@param forAutoSkip boolean?
---@return boolean
function Util.AreStepConditionsMet(step, forAutoSkip)
    local conditions = Util.GetStepConditions(step, forAutoSkip)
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
