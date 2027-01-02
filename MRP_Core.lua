-- MRP_Core.lua
-- local _, MRP = ...

local L = MRP.L

local Core = {}
MRP.Core = Core

function Core:Reset()
    MRP_CharacterSettings.currentStep = 1
    MRP.UI:UpdateDisplay()
end

function Core:SetCurrentStep(stepIdx)
    if #MRP.Filter.filteredSteps == 0 then
        return
    end

    MRP_CharacterSettings.currentStep = math.max(1, math.min(stepIdx, #MRP.Filter.filteredSteps))

    MRP.UI:UpdateDisplay()
end

function Core:PreviousStep()
    if #MRP.Filter.filteredSteps == 0 then
        return
    end

    if MRP_CharacterSettings.currentStep <= 1 then
        return
    end

    MRP_CharacterSettings.currentStep = MRP_CharacterSettings.currentStep - 1
    MRP.UI:UpdateDisplay()
end

function Core:NextStep()
    if #MRP.Filter.filteredSteps == 0 then
        return
    end

    if MRP_CharacterSettings.currentStep >= #MRP.Filter.filteredSteps then
        return
    end

    repeat
        MRP_CharacterSettings.currentStep = MRP_CharacterSettings.currentStep + 1
        if MRP_CharacterSettings.currentStep > #MRP.Filter.filteredSteps then
            MRP_CharacterSettings.currentStep = #MRP.Filter.filteredSteps
            break
        end
        local step = MRP.Filter:GetCurrentStep()
    until not (MRP_CharacterSettings.autoSkip and step and self:ShouldSkipStep(step, true))

    MRP.UI:UpdateDisplay()
end

---@param difficultyId number
---@return boolean isDungeonDifficulty
function Core:IsDungeonDifficulty(difficultyId)
    return difficultyId == 1 or difficultyId == 2 or difficultyId == 8 or difficultyId == 19 or difficultyId == 23 or difficultyId == 24 or difficultyId == 150 or difficultyId == 205 or difficultyId == 216 or difficultyId == 236 or difficultyId == 232
end

---@param difficultyId number
---@return boolean isLegacyRaidDifficulty
function Core:IsLegacyRaidDifficulty(difficultyId)
    return difficultyId == 3 or difficultyId == 4 or difficultyId == 5 or difficultyId == 6 or difficultyId == 9
end

---@param difficultyId number
---@return boolean isRaidDifficulty
function Core:IsRaidDifficulty(difficultyId)
    return difficultyId == 7 or difficultyId == 14 or difficultyId == 15 or difficultyId == 16 or difficultyId == 17 or difficultyId == 18 or difficultyId == 33 or difficultyId == 151 or difficultyId == 220
end

---@param difficultyId number
---@return boolean isLFRDifficulty
function Core:IsLFRDifficulty(difficultyId)
    return difficultyId == 7 or difficultyId == 17 or difficultyId == 151
end

---@param collectible Collectible
---@return boolean isAllowed
function Core:IsCollectibleFactionAllowed(collectible)
    if not collectible or not collectible.source then
        return false
    end

    local factionMask = collectible.source.factionMask
    if factionMask == nil then
        -- Only on clients whose mount ids are journal ids
        if not collectible.isToy and not collectible.isPet and C_MountJournal and C_MountJournal.GetMountInfoByID and WOW_PROJECT_ID ~= WOW_PROJECT_CLASSIC and WOW_PROJECT_ID ~= WOW_PROJECT_BURNING_CRUSADE_CLASSIC then
            local name, _, _, _, _, _, _, isFactionSpecific, faction = C_MountJournal.GetMountInfoByID(collectible.id)
            if not MRP.Util.IsSecret(name) and name and not MRP.Util.IsSecret(isFactionSpecific) and not MRP.Util.IsSecret(faction) and isFactionSpecific and faction ~= nil then
                return (faction == 0 and "Horde" or "Alliance") == UnitFactionGroup("player")
            end
        end
        return true
    end

    if factionMask == 0 or factionMask == -1 then
        return true
    end

    local factionGroup = UnitFactionGroup("player")
    if factionMask == -2 then
        return factionGroup == "Alliance"
    end

    if factionMask == -3 then
        return factionGroup == "Horde"
    end

    return false
end

---@param collectible Collectible
---@return boolean isAllowed
function Core:IsCollectibleClassAllowed(collectible)
    local mask = collectible.source.classMask
    if not mask or mask <= 0 then
        return true
    end

    local _, _, classId = UnitClass("player")
    if not classId then
        return true
    end

    return bit.band(mask, bit.lshift(1, classId - 1)) ~= 0
end

---@param mask number?
---@return boolean
local function IsPlayerRaceInMask(mask)
    if not mask or mask <= 0 then
        return false
    end

    local _, _, raceId = UnitRace("player")
    if not raceId or raceId > 11 then
        return false
    end

    return bit.band(mask, bit.lshift(1, raceId - 1)) ~= 0
end

---@param collectible Collectible
---@return boolean isAllowed
function Core:IsCollectibleRaceAllowed(collectible)
    local mask = collectible.source.raceMask
    if not mask or mask <= 0 then
        return true
    end

    local _, _, raceId = UnitRace("player")
    if not raceId or raceId > 11 then
        return true
    end

    return bit.band(mask, bit.lshift(1, raceId - 1)) ~= 0
end

--- True when the collectible's type is shown and the character's faction, class and race can use it.
---@param collectible Collectible
---@return boolean isAllowed
function Core:IsCollectibleAllowed(collectible)
    if not collectible or not collectible.source then
        return false
    end

    return MRP.Filter:IsCollectibleTypeShown(collectible)
        and self:IsCollectibleFactionAllowed(collectible) and self:IsCollectibleClassAllowed(collectible) and self:IsCollectibleRaceAllowed(collectible)
end

---@param standing number|string
---@return string
local function GetStandingLabel(standing)
    local standingId = tonumber(standing)
    return (standingId and _G["FACTION_STANDING_LABEL" .. standingId]) or tostring(standing)
end

---@param factionId number
---@param standing number|string
---@param factionName string?
---@return string
local function GetReputationMessage(factionId, standing, factionName)
    if MRP.Util.IsSecret(factionName) or not factionName then
        factionName = MRP.Util.GetFactionStanding(factionId)
    end
    if MRP.Util.IsSecret(factionName) or not factionName then
        factionName = tostring(factionId)
    end
    return format(L["Requires %s reputation with %s."], GetStandingLabel(standing), factionName)
end

---@class CollectibleRequirement
---@field type "reputation"|"profession"
---@field met boolean
---@field message string

---@param collectible Collectible
---@return CollectibleRequirement[]
function Core:GetCollectibleRequirements(collectible)
    local requirements = {}
    local source = collectible and collectible.source
    if not source then
        return requirements
    end

    local function AddReputation(reputation)
        local factionName = MRP.Util.GetFactionStanding(reputation.factionId)
        local met = MRP.Util.IsReputationMet(reputation.factionId, reputation.standing)
        table.insert(requirements, {
            type = "reputation",
            met = met,
            message = GetReputationMessage(reputation.factionId, reputation.standing, factionName),
        })
    end

    local reputation = source.reputation
    if reputation and reputation.factionId and reputation.standing then
        AddReputation(reputation)
    end

    local racialReputation = source.racialReputation
    if racialReputation and racialReputation.factionId and racialReputation.standing
        and not IsPlayerRaceInMask(racialReputation.exemptRaceMask) then
        AddReputation(racialReputation)
    end

    local profession = source.profession
    if profession and profession.skillLineId then
        -- Retail ranks are per expansion
        local requiredRank = WOW_PROJECT_ID ~= WOW_PROJECT_MAINLINE and profession.rank or nil
        local known, rank = MRP.Util.GetProfessionRank(profession)
        local met = known == nil or (known == true and (requiredRank == nil or rank == nil or rank >= requiredRank))
        local professionName = MRP.Util.GetSpellNameOrNil(profession.spellId) or tostring(profession.skillLineId)
        table.insert(requirements, {
            type = "profession",
            met = met,
            message = requiredRank and format(L["Requires %s (%d)."], professionName, requiredRank) or format(L["Requires %s."], professionName),
        })
    end

    return requirements
end

---@param collectible Collectible
---@return boolean
function Core:IsCollectibleObtainableNow(collectible)
    if not self:IsCollectibleAllowed(collectible) then
        return false
    end

    if not collectible.source.reputation and not collectible.source.racialReputation and not collectible.source.profession then
        return true
    end

    for _, requirement in ipairs(self:GetCollectibleRequirements(collectible)) do
        if not requirement.met then
            return false
        end
    end

    return true
end

function Core:IsInPvp()
    local inInstance, instanceType = IsInInstance()
    return inInstance and (instanceType == "pvp" or instanceType == "arena")
end

function Core:IsEntranceOnMap(mapId, instanceId)
    for _, data in pairs(C_EncounterJournal.GetDungeonEntrancesForMap(mapId)) do
        if data.journalInstanceID == instanceId then
            return true
        end
    end
    return false
end

-- A gift turn-in can reach us before the quest log catches up.
local pendingGiftClaims = {}

---@param collectible Collectible
---@param source StepSource
---@param difficultyId number?
---@return boolean defeated
function Core:IsEncounterDefeated(collectible, source, difficultyId)
    if source.type == MRP.FilterSourceType.WorldBoss then
        if collectible.source.journalEncounter then
            local expectedEncounterName = EJ_GetEncounterInfo(collectible.source.journalEncounter.id)
            if expectedEncounterName then
                for i = 1, GetNumSavedWorldBosses() do
                    local encounterName = GetSavedWorldBossInfo(i)
                    if encounterName == expectedEncounterName then
                        return true
                    end
                end
            end
        end

        local worldBoss = MRP.Data.WORLD_BOSSES[source.name]
        if not worldBoss then
            print(string.format(L["|cffff0000[MRP]|r Unknown world boss: %s"], source.name))
            return false
        end

        if worldBoss.questID then
            return C_QuestLog.IsQuestFlaggedCompleted(worldBoss.questID)
        end

        return false
    end

    if MRP.IsOpenWorldSourceType(source.type) then
        local entry = MRP.Data.OPEN_WORLD[source.name]
        if not entry then
            print(string.format(L["|cffff0000[MRP]|r Unknown world boss: %s"], source.name))
            return false
        end

        local questID = entry.questID
        if entry.objects then
            for _, object in pairs(entry.objects) do
                if object.questID and MRP.Util.ObjectRewardsCollectible(object, collectible) then
                    questID = object.questID
                    break
                end
            end
        end
        if questID and questID > 0 and C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then
            local claimed = C_QuestLog.IsQuestFlaggedCompleted(questID)
            if MRP.Util.IsSecret(claimed) then return true end
            if claimed then
                pendingGiftClaims[questID] = nil
                return true
            end
        end

        return pendingGiftClaims[questID] == true
    end

    if source.type == MRP.FilterSourceType.Raid or source.type == MRP.FilterSourceType.Dungeon then
        if collectible.source.dungeonEncounter then
            return C_RaidLocks.IsEncounterComplete(collectible.source.dungeonEncounter.mapId, collectible.source.dungeonEncounter.id, difficultyId)
        end

        if collectible.source.journalEncounter then
            for i = 1, GetNumSavedInstances() do
                local _, _, _, savedDifficultyId, locked, _, _, _, _, _, numEncounters, encounterProgress, _, instanceId = GetSavedInstanceInfo(i)
                if instanceId == collectible.source.mapId and (not difficultyId or savedDifficultyId == difficultyId) then
                    if not locked then
                        return false
                    end

                    if encounterProgress >= numEncounters then
                        return true
                    end

                    local expectedEncounterName = EJ_GetEncounterInfo(collectible.source.journalEncounter.id)
                    if expectedEncounterName then
                        for j = 1, numEncounters do
                            local encounterName, _, isKilled = GetSavedInstanceEncounterInfo(i, j)
                            if encounterName == expectedEncounterName then
                                return isKilled
                            end
                        end
                    end

                    return false
                end
            end
        end

        if collectible.source.specialEncounter then
            for i = 1, GetNumSavedInstances() do
                local _, _, _, savedDifficultyId, locked, _, _, _, _, _, numEncounters, encounterProgress, _, instanceId = GetSavedInstanceInfo(i)
                if instanceId == collectible.source.mapId and (not difficultyId or savedDifficultyId == difficultyId) then
                    if not locked then
                        return false
                    end

                    if encounterProgress >= numEncounters then
                        return true
                    end

                    return false
                end
            end
        end

        return false
    end

    return false
end

---@param collectible Collectible
---@param source StepSource
---@param difficultyId number
---@return boolean defeated
---@return boolean onLegacyRaidDifficulty
function Core:IsEncounterDefeatedWithLegacyRaidCheck(collectible, source, difficultyId)
    local defeated = self:IsEncounterDefeated(collectible, source, difficultyId)
    if defeated then
        return true, false
    end

    if not defeated and self:IsLegacyRaidDifficulty(difficultyId) then
        local legacyDefeated = self:IsEncounterDefeated(collectible, source, nil)
        if legacyDefeated then
            return true, true
        end
    end

    return false, false
end

---@param step Step
---@return number[] difficultyIds
---@return { [number]: number }? mountsPerDifficulty
function Core:GetMostSuitableDifficultyIds(step)
    if not step then
        return {}, nil
    end

    ---@type { [number]: number }
    local mountsPerDifficultyId = {}

    for _, collectible in ipairs(MRP.Util.GetCollectibles(step)) do
        local _, _, isCollected = MRP.Util.GetCollectibleInfo(collectible)
        if not isCollected and self:IsCollectibleObtainableNow(collectible) then
            for _, difficultyId in ipairs(MRP.Core:GetRelevantDifficultyIds(collectible)) do
                local usedDifficultyId = self:IsLegacyRaidDifficulty(difficultyId) and -1 or difficultyId
                if not self:IsEncounterDefeated(collectible, step.source, usedDifficultyId >= 0 and usedDifficultyId or nil) then
                    if not mountsPerDifficultyId[difficultyId] then
                        mountsPerDifficultyId[difficultyId] = 0
                    end
                    mountsPerDifficultyId[difficultyId] = mountsPerDifficultyId[difficultyId] + 1
                end
            end
        end
    end

    local bestDifficultyIds = {}
    local maxMounts = 0

    for difficultyId, mountCount in pairs(mountsPerDifficultyId) do
        if mountCount > maxMounts then
            maxMounts = mountCount
            bestDifficultyIds = { difficultyId }
        elseif mountCount == maxMounts then
            table.insert(bestDifficultyIds, difficultyId)
        end
    end

    return bestDifficultyIds, mountsPerDifficultyId
end

--- Return a human-readable message for an unmet condition.
---@param condition string
---@return string
function Core:GetConditionMessage(condition)
    if condition == "timewalking_any" then
        return L["Requires an active Timewalking event."]
    end

    local timewalkingExpansion = condition:match("^timewalking_(%d+)$")
    if timewalkingExpansion then
        local expansion = tonumber(timewalkingExpansion)
        local expansionName = _G["EXPANSION_NAME" .. expansion] or MRP.FilterExpansionOrder[expansion + 1] or timewalkingExpansion
        return format(L["Requires active %s Timewalking event."], expansionName)
    end

    -- Reputation conditions: rep_<factionId>_<standing>
    local factionId, requiredStanding = condition:match("^rep_(%d+)_(%d+)$")
    if factionId then
        return GetReputationMessage(tonumber(factionId), requiredStanding)
    end

    if condition == "event_darkmoon" then
        return L["Only available during the Darkmoon Faire."]
    end

    local classTokens = condition:match("^class_(.+)$")
    if classTokens then
        local names = {}
        for token in classTokens:gmatch("[^_]+") do
            table.insert(names, LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[token] or token)
        end
        return format(L["Only available to %s."], table.concat(names, ", "))
    end

    return L["condition_" .. condition]
end

---@param step Step
---@param advancing boolean?
---@return boolean shouldSkip
function Core:ShouldSkipStep(step, advancing)
    if not step then
        return false
    end

    -- Skip steps where any condition is unmet (faction, warfront, reputation, holiday, …)
    if not MRP.Util.AreStepConditionsMet(step, advancing) then
        return true
    end

    local bestDifficulties = MRP.Core:GetMostSuitableDifficultyIds(step)
    if #bestDifficulties > 0 then
        return false
    end

    return true
end

---@param force boolean
function Core:CheckCurrentStepComplete(force)
    if #MRP.Filter.filteredSteps == 0 then
        return
    end

    local step = MRP.Filter:GetCurrentStep()
    if step and (force or (MRP_CharacterSettings.autoAdvance and self:ShouldSkipStep(step, true))) then
        self:NextStep()
    end
end

---@param collectible Collectible
function Core:GetRelevantDifficultyIds(collectible)
    if collectible.source.relevantDifficultyIds then
        return collectible.source.relevantDifficultyIds
    end

    local relevantDifficultyIds = {}
    for _, difficultyId in ipairs(collectible.source.allowedDifficultyIds) do
        if not MRP_Settings.ignoreLFRDifficulty or not self:IsLFRDifficulty(difficultyId) then
            table.insert(relevantDifficultyIds, difficultyId)
        end
    end
    collectible.source.relevantDifficultyIds = relevantDifficultyIds

    return relevantDifficultyIds
end

local function TrashItemAt(bag, slot)
    local secret = MRP.Util.IsSecret
    local info = C_Container.GetContainerItemInfo(bag, slot)
    if secret(info) or not info or secret(info.itemID) or not info.itemID or secret(info.isLocked) or info.isLocked
        or secret(info.stackCount) or not info.stackCount or secret(info.quality) or not info.quality
        or info.quality < Enum.ItemQuality.Rare or info.quality > Enum.ItemQuality.Epic then return end
    local item = Item:CreateFromBagAndSlot(bag, slot)
    if not item then return end
    local inventoryType = item:GetInventoryType()
    if secret(inventoryType) or not inventoryType or inventoryType < Enum.InventoryType.IndexHeadType
        or inventoryType > Enum.InventoryType.Index2HweaponType then return end
    local expansion = select(15, C_Item.GetItemInfo(info.itemID))
    if secret(expansion) or not expansion or expansion >= MRP.EXPANSION_LEVEL then return end
    local guid, name = item:GetItemGUID(), item:GetItemName()
    if secret(guid) or not guid or secret(name) or not name then return end
    local icon = not secret(info.iconFileID) and info.iconFileID or "Interface\\Icons\\INV_Misc_QuestionMark"
    return { bag = bag, slot = slot, guid = guid, name = name, icon = icon, count = info.stackCount, quality = info.quality }
end

function Core:GatherTrashItData()
    local itemsToSell = {}
    for bag = 0, NUM_TOTAL_EQUIPPED_BAG_SLOTS do
        local slots = C_Container.GetContainerNumSlots(bag)
        if not MRP.Util.IsSecret(slots) and slots then
            for slot = 1, slots do
                local entry = TrashItemAt(bag, slot)
                if entry then table.insert(itemsToSell, entry) end
            end
        end
    end
    return itemsToSell
end

function Core:CanPossiblyTrashIt()
    if not MerchantFrame or not MerchantFrame:IsShown() then
        return false
    end

    local count = GetMerchantNumItems()
    return not MRP.Util.IsSecret(count) and count and count > 0 or false
end

local activeTrashBatch

function Core:TrashItFromData(itemsToSell)
    local batch = {}
    activeTrashBatch = batch
    if not self:CanPossiblyTrashIt() then
        print(L["|cffffd200[MRP]|r Trashing items is not possible at the moment."])
        C_Timer.After(0.5, function() MRP.UI:UpdateDisplay() end)
        return
    end

    if #itemsToSell == 0 then
        print(L["|cffffd200[MRP]|r No items to trash"])
        C_Timer.After(0.5, function() MRP.UI:UpdateDisplay() end)
        return
    end

    local function SellNext(index)
        if batch ~= activeTrashBatch then return end
        if index > #itemsToSell then
            print(L["|cffffd200[MRP]|r All items trashed."])
            C_Timer.After(0.5, function() MRP.UI:UpdateDisplay() end)
            return
        end

        if not self:CanPossiblyTrashIt() then
            print(L["|cffffd200[MRP]|r Merchant frame is not open. Please open it to trash items."])
            C_Timer.After(0.5, function() MRP.UI:UpdateDisplay() end)
            return
        end

        local data = itemsToSell[index]
        -- Bag sorting can put a different item in this slot between clicks.
        local current = TrashItemAt(data.bag, data.slot)
        if not current or current.guid ~= data.guid or current.count ~= data.count then
            MRP.UI:UpdateDisplay()
            return
        end
        C_Container.UseContainerItem(data.bag, data.slot)
        print(format(L["|cffffd200[MRP]|r Trashed item: %s"], data.name))
        C_Timer.After(0.1, function() SellNext(index + 1) end)
    end

    SellNext(1)
end

function Core:TrashIt(preview)
    local items = MRP.UI.trashPreview
    MRP.UI.trashPreview = nil
    if not preview then items = self:GatherTrashItData() end
    if items then self:TrashItFromData(items) end
end

---@param event string
function Core:CheckRaidInfo(event)
    if not (event == "ENCOUNTER_END") then
        return
    end

    RequestRaidInfo()
end

---@param event string
function Core:CheckForPathfindingWarnings(event)
    if not (event == "BAG_UPDATE_DELAYED" or event == "HEARTHSTONE_BOUND") then
        return
    end

    MRP.UI:ShowPathfindingWarnings()
end

local setupAddonNameColors = {
    ["__MRPData__"] = "|cff6fd3ffMount Route Planner Data|r",
    ["__FarstriderLibData__"] = "|cff8bffb5FarstriderLib Data|r",
    ["__FarstriderLib__"] = "|cffffc56fFarstriderLib|r",
}

---@param text string?
---@return string?
function Core:HighlightSetupAddonNames(text)
    if not text then
        return nil
    end

    for placeholder, coloredName in pairs(setupAddonNameColors) do
        text = text:gsub(placeholder, coloredName)
    end

    return text
end

local addon_issue_checkers = {
    [MRP.RequiredAddon.MRPData] = {
        check = function() return not MRP.Util.HasData() end,
        message = Core:HighlightSetupAddonNames(L["Addon '__MRPData__' or another data source is not installed. Route data is required for MRP to function."]),
    },
    [MRP.RequiredAddon.FarstriderLib] = {
        check = function() return not MRP.Util.HasFarstrider() end,
        message = Core:HighlightSetupAddonNames(L["Addon '__FarstriderLib__' or another farstrider library is not installed. Pathfinding features will be unavailable."]),
    },
    [MRP.RequiredAddon.FarstriderLibData] = {
        check = function() return not MRP.Util.HasFarstriderData() end,
        message = Core:HighlightSetupAddonNames(L["Addon '__FarstriderLibData__' or another farstrider data source is not installed. Pathfinding features will be unavailable."]),
    },
}

---@return { key: string, message: string }[]
function Core:GetSetupIssues()
    local issues = {}

    for key, checker in pairs(addon_issue_checkers) do
        if checker.check() then
            table.insert(issues, { key = key, message = checker.message })
        end
    end

    return issues
end

---@return string
function Core:GetNoStepMessage()
    if addon_issue_checkers[MRP.RequiredAddon.MRPData].check() then
        return addon_issue_checkers[MRP.RequiredAddon.MRPData].message
    end

    return L["No step found.\nAdjust your filter."]
end

---@return string?
function Core:GetNoOptimizedPathMessage()
    if addon_issue_checkers[MRP.RequiredAddon.FarstriderLib].check() then
        return addon_issue_checkers[MRP.RequiredAddon.FarstriderLib].message
    end

    if addon_issue_checkers[MRP.RequiredAddon.FarstriderLibData].check() then
        return addon_issue_checkers[MRP.RequiredAddon.FarstriderLibData].message
    end

    if WOW_PROJECT_ID == WOW_PROJECT_MAINLINE then
        return L["You can't reach this destination.\nFurther advancement in the Campaign might be required."]
    end

    return L["You can't reach this destination."]
end

local setupWarningsShown = false

function Core:PrintSetupWarnings()
    if setupWarningsShown then
        return
    end

    setupWarningsShown = true

    for _, issue in ipairs(self:GetSetupIssues()) do
        print("|cffffcc00[MRP]|r " .. issue.message)
    end
end

local FLIGHT_DATA_HINT_DELAY = 5
local flightDataHintsShown = {}
local flightDataHintTimer = nil

---@param uiMapId number?
local function PrintFlightDataHint(uiMapId)
    local continentId = uiMapId and MRP.Route:GetContinentForMap(uiMapId)
    if not continentId or flightDataHintsShown[continentId] or MRP.Farstrider.DATA.HasFlightData(uiMapId) then
        return
    end

    flightDataHintsShown[continentId] = true
    local mapInfo = C_Map.GetMapInfo(continentId)
    if mapInfo and mapInfo.name then
        print("|cffffcc00[MRP]|r " .. format(L["Talk to a flight master in %s once so your routes can use your flight paths."], mapInfo.name))
    end
end

-- Deferred and debounced so FarstriderLib's graph rebuild settles first
---@param stepMapId number?
function Core:QueueFlightDataHint(stepMapId)
    if not MRP.Farstrider.DATA.HasFlightData then
        return
    end

    if flightDataHintTimer then
        flightDataHintTimer:Cancel()
    end
    flightDataHintTimer = C_Timer.NewTimer(FLIGHT_DATA_HINT_DELAY, function()
        flightDataHintTimer = nil
        PrintFlightDataHint(C_Map.GetBestMapForUnit("player"))
        PrintFlightDataHint(stepMapId)
    end)
end

local collectionEvents = {
    NEW_MOUNT_ADDED = true,
    NEW_TOY_ADDED = true,
    NEW_PET_ADDED = true,
    PET_JOURNAL_PET_DELETED = true,
    PET_JOURNAL_PET_RESTORED = true,
    PET_JOURNAL_PET_REVOKED = true,
}

local collectionRefreshEvents = {
    PET_JOURNAL_LIST_UPDATE = true,
    TOYS_UPDATED = true,
    PLAYER_REGEN_ENABLED = true,
    ADDON_RESTRICTION_STATE_CHANGED = true,
}

---@param event string
function Core:CheckForDisplayUpdate(event)
    local pets, toys = event == "PET_JOURNAL_LIST_UPDATE", event == "TOYS_UPDATED"
    local retryRestricted = (collectionRefreshEvents[event] and not pets and not toys)
        or event == "PLAYER_LEAVE_COMBAT" or event == "ENCOUNTER_END"
        or event == "ZONE_CHANGED_NEW_AREA" or event == "PLAYER_ENTERING_WORLD"
    local pendingOnly = retryRestricted and event ~= "PLAYER_ENTERING_WORLD"
    if collectionEvents[event] or (retryRestricted and self:FilterTimewalkingSteps())
        or MRP.Util.MountOwnershipChanged(event, retryRestricted)
        or ((pets or retryRestricted) and MRP.Util.PetOwnershipChanged(MRP.Filter.filteredPets, pendingOnly))
        or ((toys or retryRestricted) and MRP.Util.ToyOwnershipChanged(MRP.Filter.filteredToys, pendingOnly)) then
        MRP.Filter:Apply()
        return
    end

    if event == "PLAYER_CONTROL_LOST" then
        if UnitOnTaxi("player") then
            MRP.Map.replanAfterFlight = true
        end
        return
    end

    -- Control also returns when fear, charm or possess ends; only a landing needs a new route
    if event == "PLAYER_CONTROL_GAINED" then
        if MRP.Map.replanAfterFlight then
            -- Deferred so UnitOnTaxi has settled after landing
            C_Timer.After(0.5, function()
                MRP.Map.replanAfterFlight = false
                MRP.UI:UpdateDisplay()
            end)
        end
        return
    end

    if not (event == "MERCHANT_CLOSED" or event == "UPDATE_INSTANCE_INFO" or event == "PLAYER_DIFFICULTY_CHANGED" or event == "ZONE_CHANGED" or event == "ZONE_CHANGED_INDOORS" or event == "ZONE_CHANGED_NEW_AREA") then
        return
    end

    MRP.UI:UpdateDisplay()
end

local replanPending = false

-- FarstriderLib rebuilds its graph when flight paths are learned, on level-ups and after data changes
function Core:OnTravelGraphRebuilt()
    if replanPending then
        return
    end

    replanPending = true
    C_Timer.After(0.5, function()
        replanPending = false
        MRP.UI:UpdateDisplay()
    end)
end

---@param event string
function Core:CheckForTrashItInfo(event)
    if event == "MERCHANT_CLOSED" then
        activeTrashBatch = nil
        MRP.UI.trashPreview = nil
    elseif event == "MERCHANT_SHOW" then
        MRP.UI:ShowActionTrashIt()
    end
end

---@param event string
function Core:CheckDifficultyWarning(event)
    if not (event == "PLAYER_ENTERING_WORLD") then
        return
    end

    if not MRP_Settings.showDifficultyWarning or not IsInInstance() then
        MRP.UI:HideDifficultyWarning()
        return
    end

    local step = MRP.Filter:GetCurrentStep()
    if not step or step.source.type == MRP.FilterSourceType.WorldBoss or MRP.IsOpenWorldSourceType(step.source.type) then
        MRP.UI:HideDifficultyWarning()
        return
    end

    local difficultyId, _, _, _, _, instanceId = select(3, GetInstanceInfo())
    local anyCollectibleWithinMap = false
    for _, collectible in ipairs(MRP.Util.GetCollectibles(step)) do
        if collectible.source.mapId == instanceId then
            anyCollectibleWithinMap = true
            break
        end
    end

    if not anyCollectibleWithinMap or not self:IsLegacyRaidDifficulty(difficultyId) then
        MRP.UI:HideDifficultyWarning()
        return
    end

    local mostSuitableDifficultyIds = self:GetMostSuitableDifficultyIds(step)
    if #mostSuitableDifficultyIds > 0 and not tContains(mostSuitableDifficultyIds, difficultyId) then
        MRP.UI:ShowDifficultyWarning(mostSuitableDifficultyIds)
    else
        MRP.UI:HideDifficultyWarning()
    end
end

---@type { expansion: FilterExpansion, spellId: number }[]
local timewalkingSpellIds = {
    { expansion = MRP.FilterExpansion.Classic,            spellId = 452307 },
    { expansion = MRP.FilterExpansion.TheBurningCrusade,  spellId = 335148 },
    { expansion = MRP.FilterExpansion.WrathOfTheLichKing, spellId = 335149 },
    { expansion = MRP.FilterExpansion.Cataclysm,          spellId = 335150 },
    { expansion = MRP.FilterExpansion.MistsOfPandaria,    spellId = 335151 },
    { expansion = MRP.FilterExpansion.WarlordsOfDraenor,  spellId = 335152 },
    { expansion = MRP.FilterExpansion.Legion,             spellId = 359082 },
    { expansion = MRP.FilterExpansion.BattleForAzeroth,   spellId = 1223878 },
    { expansion = MRP.FilterExpansion.Shadowlands,        spellId = 1256081 },
    { expansion = MRP.FilterExpansion.Dragonflight,       spellId = 1305981 },
}

local activeTimewalkingMap = {}
local timewalkingDifficulties

---@return { [number]: boolean }
function Core:GetActiveTimewalkingMap()
    return activeTimewalkingMap
end

-- Keep both lists so a late aura or a weekly reset can restore the original difficulties.
local function IndexTimewalkingDifficulties()
    local entries = {}
    local function add(owner, key, expansion)
        local all = owner[key]
        for _, difficulty in ipairs(all) do
            if difficulty == 24 or difficulty == 33 then
                local regular = {}
                for _, id in ipairs(all) do
                    if id ~= 24 and id ~= 33 then table.insert(regular, id) end
                end
                table.insert(entries, { owner = owner, key = key, expansion = expansion, all = all, regular = regular })
                break
            end
        end
    end

    for _, step in ipairs(MRP.Data.STEPS) do
        for _, collectible in ipairs(MRP.Util.GetCollectibles(step)) do
            add(collectible.source, "allowedDifficultyIds", step.expansion)
        end
    end
    for _, instances in ipairs({ MRP.Data.DUNGEONS, MRP.Data.RAIDS }) do
        for _, instance in pairs(instances) do
            add(instance, "availableDifficultyIds", instance.expansionLevel)
        end
    end
    return entries
end

---@return boolean changed
function Core:FilterTimewalkingSteps()
    if WOW_PROJECT_ID ~= WOW_PROJECT_MAINLINE or not (C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID) then
        return false
    end

    local active = {}
    local changed = not timewalkingDifficulties
    for _, data in ipairs(timewalkingSpellIds) do
        if C_Secrets and C_Secrets.ShouldSpellAuraBeSecret and C_Secrets.ShouldSpellAuraBeSecret(data.spellId) then
            return false
        end
        local aura = C_UnitAuras.GetPlayerAuraBySpellID(data.spellId)
        if MRP.Util.IsSecret(aura) then return false end
        if aura then active[data.expansion] = true end
        if active[data.expansion] ~= activeTimewalkingMap[data.expansion] then changed = true end
    end
    if not changed then return false end

    activeTimewalkingMap = active
    timewalkingDifficulties = timewalkingDifficulties or IndexTimewalkingDifficulties()
    for _, entry in ipairs(timewalkingDifficulties) do
        entry.owner[entry.key] = active[entry.expansion] and entry.all or entry.regular
        entry.owner.relevantDifficultyIds = nil
    end
    return true
end

function Core:InitializeSettings()
    if not MRP_Settings then
        MRP_Settings = {}
    end

    if MRP_Settings.waypointSystem == nil then
        -- Migrate from legacy useTomTom boolean.
        if MRP_Settings.useTomTom == true then
            MRP_Settings.waypointSystem = MRP.WaypointSystem.TomTom
        elseif MRP_Settings.useTomTom == false then
            MRP_Settings.waypointSystem = MRP.WaypointSystem.Waypoint
        elseif MRP.Util.IsTomTomNavigationSupported() then
            MRP_Settings.waypointSystem = MRP.WaypointSystem.TomTom
        elseif MRP.Util.IsWaypointNavigationSupported() then
            MRP_Settings.waypointSystem = MRP.WaypointSystem.Waypoint
        else
            MRP_Settings.waypointSystem = MRP.WaypointSystem.None
        end
    end
    MRP_Settings.useTomTom = nil

    if MRP_Settings.showDifficultyWarning == nil then
        MRP_Settings.showDifficultyWarning = true
    end

    if MRP_Settings.ignoreLFRDifficulty == nil then
        MRP_Settings.ignoreLFRDifficulty = false
    end

    if MRP_Settings.showRareAlert == nil then
        MRP_Settings.showRareAlert = true
    end

    if MRP_Settings.alertPopupPoint == nil then
        MRP_Settings.alertPopupPoint = "TOP"
    end

    if MRP_Settings.alertPopupRelativePoint == nil then
        MRP_Settings.alertPopupRelativePoint = "TOP"
    end

    if MRP_Settings.alertPopupOffsetX == nil then
        MRP_Settings.alertPopupOffsetX = 0
    end

    if MRP_Settings.alertPopupOffsetY == nil then
        MRP_Settings.alertPopupOffsetY = -80
    end

    if MRP_Settings.showRouteOnMap == nil then
        MRP_Settings.showRouteOnMap = true
    end

    if MRP_Settings.showRouteConnectionsOnMap == nil then
        MRP_Settings.showRouteConnectionsOnMap = false
    end

    if MRP_Settings.showPathfindingLinesOnMap == nil then
        MRP_Settings.showPathfindingLinesOnMap = true
    end

    if MRP_Settings.showOpenWorldOverlayOnMap == nil then
        MRP_Settings.showOpenWorldOverlayOnMap = true
    end

    if MRP_Settings.maxStepsAhead == nil then
        MRP_Settings.maxStepsAhead = 5
    end

    if MRP_Settings.unlimitedStepsAhead == nil then
        MRP_Settings.unlimitedStepsAhead = false
    end

    if MRP_Settings.maxStepsBehind == nil then
        MRP_Settings.maxStepsBehind = 1
    end

    if MRP_Settings.unlimitedStepsBehind == nil then
        MRP_Settings.unlimitedStepsBehind = false
    end

    if MRP_Settings.hideMinimapButton == nil then
        MRP_Settings.hideMinimapButton = false
    end

    if not MRP_CharacterSettings then
        MRP_CharacterSettings = {}
    end

    if MRP_CharacterSettings.autoSkip == nil then
        MRP_CharacterSettings.autoSkip = true
    end

    if MRP_CharacterSettings.autoAdvance == nil then
        MRP_CharacterSettings.autoAdvance = true
    end

    if MRP_CharacterSettings.currentStep == nil then
        MRP_CharacterSettings.currentStep = 1
    end

    if MRP_CharacterSettings.filter == nil then
        MRP_CharacterSettings.filter = {
            expansions = {},
            sourceTypes = {},
            collectedStates = {},
            factions = {},
            holidays = {}
        }
    end

    for _, expansionKey in ipairs(MRP.FilterExpansionOrder) do
        local expansion = MRP.FilterExpansion[expansionKey]
        if MRP_CharacterSettings.filter.expansions[expansion] == nil then
            MRP_CharacterSettings.filter.expansions[expansion] = true
        end
    end

    for _, sourceTypeKey in ipairs(MRP.FilterSourceTypeOrder) do
        local sourceType = MRP.FilterSourceType[sourceTypeKey]
        if MRP_CharacterSettings.filter.sourceTypes[sourceType] == nil then
            MRP_CharacterSettings.filter.sourceTypes[sourceType] = true
        end
    end

    for _, collectedStateKey in ipairs(MRP.FilterCollectedStateOrder) do
        local collectedState = MRP.FilterCollectedState[collectedStateKey]
        if MRP_CharacterSettings.filter.collectedStates[collectedState] == nil then
            ---@diagnostic disable-next-line: need-check-nil
            MRP_CharacterSettings.filter.collectedStates[collectedState] = not collectedState
        end
    end

    if MRP_CharacterSettings.filter.collectibleTypes == nil then
        MRP_CharacterSettings.filter.collectibleTypes = {}
    end

    for _, collectibleTypeKey in ipairs(MRP.FilterCollectibleTypeOrder) do
        local collectibleType = MRP.FilterCollectibleType[collectibleTypeKey]
        if MRP_CharacterSettings.filter.collectibleTypes[collectibleType] == nil then
            MRP_CharacterSettings.filter.collectibleTypes[collectibleType] = true
        end
    end

    if MRP_CharacterSettings.filter.factions == nil then
        MRP_CharacterSettings.filter.factions = {}
    end

    for _, factionKey in ipairs(MRP.FilterFactionOrder) do
        local faction = MRP.FilterFaction[factionKey]
        if MRP_CharacterSettings.filter.factions[faction] == nil then
            local playerFaction = UnitFactionGroup("player")
            MRP_CharacterSettings.filter.factions[faction] = playerFaction == "Neutral" or factionKey == "Neutral" or factionKey == playerFaction
        end
    end

    if MRP_CharacterSettings.filter.holidays == nil then
        MRP_CharacterSettings.filter.holidays = {}
    end

    for _, holidayKey in ipairs(MRP.FilterHolidayOrder) do
        local holiday = MRP.FilterHoliday[holidayKey]
        if MRP_CharacterSettings.filter.holidays[holiday] == nil then
            MRP_CharacterSettings.filter.holidays[holiday] = true
        end
    end

    if MRP_CharacterSettings.ignoredHelpfulItems == nil then
        MRP_CharacterSettings.ignoredHelpfulItems = {}
    end
end

function Core:Rebuild()
    MRP.Farstrider.Rebuild()
    MRP.Filter:Apply(true)
    MRP.Route:Calculate()
    if MRP.Alert and MRP_Settings.showRareAlert then
        MRP.Alert:Enable()
    end
    if MRP.UI then
        MRP.UI:UpdateDisplay()
    end
end

local function HasGiftQuest(entry, questID)
    if not entry or not entry.objects then return false end
    for _, object in pairs(entry.objects) do
        if (object.questID or entry.questID) == questID then return true end
    end
    return false
end

-- A gift quest is complete before the player learns its reward.
function Core:OnGiftQuestTurnedIn(questID)
    if MRP.Util.IsSecret(questID) or type(questID) ~= "number" or questID <= 0 or pendingGiftClaims[questID] then return end
    for _, entry in pairs(MRP.Data.OPEN_WORLD) do
        if HasGiftQuest(entry, questID) then
            pendingGiftClaims[questID] = true
            if MRP.Alert then MRP.Alert:MarkAlertCacheDirty() end
            local step = MRP.Filter:GetCurrentStep()
            local atGift = step and HasGiftQuest(MRP.Util.GetStepEntry(step), questID)
            C_Timer.After(0, function()
                MRP.Filter:Apply()
                if atGift and MRP.Filter:GetCurrentStep() == step then
                    Core:CheckCurrentStepComplete(false)
                end
            end)
            return
        end
    end
end

-- A single acquisition can remove a stop and send several events.
local function ShouldCheckAfterRefresh(step, event, mounts, pets, toys, initialLogin, reload)
    if not step then return true end
    if MRP.Filter:GetCurrentStep() ~= step then return MRP_CharacterSettings.autoSkip end
    if event == "MERCHANT_SHOW" or event == "MERCHANT_CLOSED" then return false end
    -- PLAYER_LOGIN already checked the selected stop before the first world entry.
    if not collectionEvents[event] and not collectionRefreshEvents[event]
        and not (event == "PLAYER_ENTERING_WORLD" and (initialLogin or reload))
        and event ~= "BAG_UPDATE_DELAYED" and event ~= "SPELLS_CHANGED" then return true end
    for _, mount in ipairs(step.mounts or {}) do
        if MRP.Filter.filteredMounts[mount] and not mounts[mount] then return true end
    end
    for _, pet in ipairs(step.pets or {}) do
        if MRP.Filter.filteredPets[pet.id] and not pets[pet.id] then return true end
    end
    for _, toy in ipairs(step.toys or {}) do
        if MRP.Filter.filteredToys[toy.itemId] and not toys[toy.itemId] then return true end
    end
    return false
end

-- A journal refresh can remove the selected stop or complete a retained one.
local function RefreshJournal(event)
    if IsLoggedIn and not IsLoggedIn() then return end
    local step = MRP.Filter:GetCurrentStep()
    local mounts, pets, toys = MRP.Filter.filteredMounts, MRP.Filter.filteredPets, MRP.Filter.filteredToys
    Core:CheckForDisplayUpdate(event)
    if step and mounts ~= MRP.Filter.filteredMounts and ShouldCheckAfterRefresh(step, event, mounts, pets, toys) then
        Core:CheckCurrentStepComplete(false)
    end
end

local watcher = CreateFrame("Frame")
watcher:RegisterEvent("QUEST_TURNED_IN")
watcher:RegisterEvent("BAG_UPDATE_DELAYED")
if MRP.Util.UsesMountFallback() then
    watcher:RegisterEvent("SPELLS_CHANGED")
end
watcher:RegisterEvent("ENCOUNTER_END")
watcher:RegisterEvent("HEARTHSTONE_BOUND")
watcher:RegisterEvent("MERCHANT_CLOSED")
watcher:RegisterEvent("MERCHANT_SHOW")
for event in pairs(collectionEvents) do
    if event == "NEW_MOUNT_ADDED" or (C_EventUtils and C_EventUtils.IsEventValid(event)) then
        watcher:RegisterEvent(event)
    end
end
if MRP.Util.SupportsPets() or PlayerHasToy or MRP.Util.UsesMountFallback() then
    for event in pairs(collectionRefreshEvents) do
        if event == "PLAYER_REGEN_ENABLED" or (C_EventUtils and C_EventUtils.IsEventValid(event)) then
            watcher:RegisterEvent(event)
        end
    end
end
watcher:RegisterEvent("PLAYER_CONTROL_GAINED")
watcher:RegisterEvent("PLAYER_CONTROL_LOST")
watcher:RegisterEvent("PLAYER_DIFFICULTY_CHANGED")
watcher:RegisterEvent("PLAYER_ENTERING_WORLD")
watcher:RegisterEvent("PLAYER_LEAVE_COMBAT")
watcher:RegisterEvent("UPDATE_INSTANCE_INFO")
watcher:RegisterEvent("ZONE_CHANGED")
watcher:RegisterEvent("ZONE_CHANGED_INDOORS")
watcher:RegisterEvent("ZONE_CHANGED_NEW_AREA")
watcher:SetScript("OnEvent", function(_, event, ...)
    if event == "QUEST_TURNED_IN" then
        Core:OnGiftQuestTurnedIn(...)
        return
    end
    if collectionRefreshEvents[event] then return RefreshJournal(event) end
    Core:CheckForPathfindingWarnings(event)
    Core:CheckRaidInfo(event)
    local previous = not MRP_CharacterSettings.autoSkip and MRP.Filter:GetCurrentStep()
    local mounts, pets, toys = MRP.Filter.filteredMounts, MRP.Filter.filteredPets, MRP.Filter.filteredToys
    Core:CheckForDisplayUpdate(event)
    if event == "NEW_MOUNT_ADDED" then
        local mountID = ...
        MRP.Util.RetryMountJournal(mountID, function() RefreshJournal("NEW_MOUNT_ADDED") end)
    end
    Core:CheckForTrashItInfo(event) -- REMOVE_LINE
    Core:CheckDifficultyWarning(event)
    if ShouldCheckAfterRefresh(previous, event, mounts, pets, toys, ...) then
        Core:CheckCurrentStepComplete(false)
    end

    if (event == "ZONE_CHANGED" or event == "ZONE_CHANGED_NEW_AREA") and MRP.Alert then
        MRP.Alert:OnZoneChanged()
    end
end)

-- Faction gates and faction portals were evaluated while the Pandaren was still Neutral
function Core:OnNeutralFactionSelected()
    local faction = UnitFactionGroup("player")
    if faction ~= MRP.FilterFaction.Alliance and faction ~= MRP.FilterFaction.Horde then
        return
    end

    MRP.Farstrider.Rebuild()
    MRP.Filter:Apply()
end

if C_EventUtils and C_EventUtils.IsEventValid("NEUTRAL_FACTION_SELECT_RESULT") then
    local factionWatcher = CreateFrame("Frame")
    factionWatcher:RegisterEvent("NEUTRAL_FACTION_SELECT_RESULT")
    factionWatcher:SetScript("OnEvent", function(_, _, success)
        if success then
            Core:OnNeutralFactionSelected()
        end
    end)
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
    Core:InitializeSettings()
    Core:FilterTimewalkingSteps()
    if WOW_PROJECT_ID == WOW_PROJECT_MAINLINE then
        C_Timer.NewTicker(60, function()
            if Core:FilterTimewalkingSteps() then MRP.Filter:Apply() end
        end)
    end
    MRP.Filter:Apply(true)

    if MRP.Minimap then
        MRP.Minimap:Refresh()
    end

    if not MRP.Route:IsRouteValid() then
        MRP.Route:Calculate()
    end

    Core:CheckCurrentStepComplete(false)
    MRP.Options:InitializeIgnoredHelpfulItems()
    Core:PrintSetupWarnings()
    MRP.Farstrider.RegisterRebuildCallback(function() Core:OnTravelGraphRebuilt() end)

    if MRP.Alert and MRP_Settings.showRareAlert then
        MRP.Alert:Enable()
    end

    if WOW_PROJECT_ID == WOW_PROJECT_MAINLINE then
        if C_Housing then
            C_Housing.GetPlayerOwnedHouses()
        end
    end

    if MRP.Changelog then
        MRP.Changelog:CheckShowOnLogin()
    end

    if DevTool then                                                     -- REMOVE_LINE
        DevTool:AddData(MRP, "MRP")                                     -- REMOVE_LINE
        DevTool:AddData(MRP_Settings, "MRP_Settings")                   -- REMOVE_LINE
        DevTool:AddData(MRP_CharacterSettings, "MRP_CharacterSettings") -- REMOVE_LINE
    end                                                                 -- REMOVE_LINE
end)

local waypointKeys = {}
for key, value in pairs(MRP.WaypointSystem) do
    waypointKeys[value] = key
end

function Core:HandleSlashCommand(msg)
    local args = {}
    for word in msg:gmatch("%S+") do
        table.insert(args, word:lower())
    end

    local cmd = args[1]
    local arg1 = args[2]

    if not cmd or cmd == "" then
        MRP.UI:Toogle()
    elseif cmd == "reset" then
        Core:Reset()
    elseif cmd == "settings" then
        if InCombatLockdown() then
            print(ERR_NOT_IN_COMBAT)
            return
        end
        MRP.Options:Show()
    elseif cmd == "tomtom" and (arg1 == "on" or arg1 == "off") then
        print(L["|cffffcc00[MRP]|r /mrp tomtom is deprecated. Use /mrp waypoint none|waypoint|tomtom instead."])
        MRP_Settings.waypointSystem = (arg1 == "on") and MRP.WaypointSystem.TomTom or MRP.WaypointSystem.Waypoint
        print(string.format(L["|cff00ff00[MRP]|r Waypoint system is now: %s"], L["WaypointSystem_" .. (arg1 == "on" and "TomTom" or "Waypoint")]))
    elseif cmd == "waypoint" and waypointKeys[arg1] then
        local key = waypointKeys[arg1]
        MRP_Settings.waypointSystem = MRP.WaypointSystem[key]
        print(string.format(L["|cff00ff00[MRP]|r Waypoint system is now: %s"], L["WaypointSystem_" .. key]))
    elseif cmd == "changelog" then
        if MRP.Changelog then
            MRP.Changelog:Show()
        end
    elseif cmd == "update" or cmd == "updates" then
        MRP.Update:Show()
    elseif cmd == "version" or cmd == "versions" then
        MRP.Update:PrintVersions()
    elseif cmd == "trashit" then -- REMOVE_LINE
        Core:TrashIt(arg1 == "preview") -- REMOVE_LINE
    elseif cmd == "route" then
        MRP.Route:Calculate()
        print(L["|cff00ff00[MRP]|r Route recalculated."])
    elseif cmd == "updatedisplaydelayed" then
        C_Timer.After(tonumber(arg1) or 0.25, function() MRP.UI:UpdateDisplay() end)
    else
        print(L["|cffffd200Usage:|r"])
        print(L[" - /mrp → Toggle Mount Route Planner UI"])
        print(L[" - /mrp reset → Return to the first step"])
        print(L[" - /mrp settings → Open addon settings"])
        print(L[" - /mrp waypoint none|waypoint|tomtom → Choose the waypoint system"])
        print(L[" - /mrp tomtom on|off → (Deprecated) Use /mrp waypoint instead"])
        print(L[" - /mrp changelog → Open the latest changelog popup"])
        print(L[" - /mrp update → Show official download sources"])
        print(L[" - /mrp versions → Print addon and library versions"])
        print(L[" - /mrp route → Recalculate the optimized route"])
        print(L[" - /mrp updatedisplaydelayed <number> → Force update of the display after a delay (default: 0.25 seconds)"])
    end
end

SLASH_MOUNTROUTEPLANNER1 = "/mrp"
SlashCmdList["MOUNTROUTEPLANNER"] = function(msg)
    Core:HandleSlashCommand(msg)
end
