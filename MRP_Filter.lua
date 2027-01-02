-- MRP_Filter.lua
-- local _, MRP = ...

---@class FilterSettings
---@field expansions { [FilterExpansion] : boolean } The expansion levels that are shown.
---@field sourceTypes { [FilterSourceType] : boolean } The sources types that are shown.
---@field collectedStates { [FilterCollectedState] : boolean } The collected states that are shown.
---@field collectibleTypes { [FilterCollectibleType] : boolean } The collectible types that are shown.
---@field factions { [FilterFaction] : boolean } The factions that are shown.
---@field holidays { [FilterHoliday] : boolean } The holidays that are shown.

local Filter = {
    ---@type Step[]
    filteredSteps = {}
}

MRP.Filter = Filter

---@return Step? currentStep
function Filter:GetCurrentStep()
    if MRP_CharacterSettings.currentStep < 1 or MRP_CharacterSettings.currentStep > #self.filteredSteps then
        return nil
    end

    return self.filteredSteps[MRP_CharacterSettings.currentStep]
end

---@param expansion FilterExpansion
---@param value boolean
function Filter:SetExpansion(expansion, value)
    if value then
        if not MRP_CharacterSettings.filter.expansions[expansion] then
            MRP_CharacterSettings.filter.expansions[expansion] = true
            self:Apply()
        end
    else
        if MRP_CharacterSettings.filter.expansions[expansion] then
            MRP_CharacterSettings.filter.expansions[expansion] = false
            self:Apply()
        end
    end
end

---@param sourceType FilterSourceType
---@param value boolean
function Filter:SetSourceType(sourceType, value)
    if value then
        if not MRP_CharacterSettings.filter.sourceTypes[sourceType] then
            MRP_CharacterSettings.filter.sourceTypes[sourceType] = true
            self:Apply()
        end
    else
        if MRP_CharacterSettings.filter.sourceTypes[sourceType] then
            MRP_CharacterSettings.filter.sourceTypes[sourceType] = false
            self:Apply()
        end
    end
end

---@param collectedState FilterCollectedState
---@param value boolean
function Filter:SetCollectedState(collectedState, value)
    if value then
        if not MRP_CharacterSettings.filter.collectedStates[collectedState] then
            MRP_CharacterSettings.filter.collectedStates[collectedState] = true
            self:Apply()
        end
    else
        if MRP_CharacterSettings.filter.collectedStates[collectedState] then
            MRP_CharacterSettings.filter.collectedStates[collectedState] = false
            self:Apply()
        end
    end
end

---@param collectibleType FilterCollectibleType
---@param value boolean
function Filter:SetCollectibleType(collectibleType, value)
    local collectibleTypes = MRP_CharacterSettings.filter.collectibleTypes
    if (collectibleTypes[collectibleType] == true) ~= (value == true) then
        collectibleTypes[collectibleType] = value == true
        self:Apply()
    end
end

---@param collectible Collectible
---@return boolean
function Filter:IsCollectibleTypeShown(collectible)
    local collectibleTypes = MRP_CharacterSettings.filter.collectibleTypes
    if not collectibleTypes then
        return not collectible.isToy and not collectible.isPet
    end
    return collectibleTypes[MRP.Util.GetCollectibleType(collectible)] == true
end

function Filter:SetFaction(faction, value)
    if value then
        if not MRP_CharacterSettings.filter.factions[faction] then
            MRP_CharacterSettings.filter.factions[faction] = true
            self:Apply()
        end
    else
        if MRP_CharacterSettings.filter.factions[faction] then
            MRP_CharacterSettings.filter.factions[faction] = false
            self:Apply()
        end
    end
end

function Filter:SetHoliday(holiday, value)
    if value then
        if not MRP_CharacterSettings.filter.holidays[holiday] then
            MRP_CharacterSettings.filter.holidays[holiday] = true
            self:Apply()
        end
    else
        if MRP_CharacterSettings.filter.holidays[holiday] then
            MRP_CharacterSettings.filter.holidays[holiday] = false
            self:Apply()
        end
    end
end

---Gets the faction for a step based on its conditions, defaulting to Neutral if no faction-specific conditions are found.
---@param step Step
---@return FilterFaction
function Filter:GetStepFaction(step)
    local entry = MRP.Util.GetStepEntry(step)
    if entry and entry.conditions then
        for _, key in ipairs(entry.conditions) do
            if key == "horde_only" then
                return MRP.FilterFaction.Horde
            elseif key == "alliance_only" then
                return MRP.FilterFaction.Alliance
            end
        end
    end
    return MRP.FilterFaction.Neutral
end

---Gets the holiday condition key for a step based on its conditions, defaulting to None if no holiday conditions are found.
---@param step Step
---@return FilterHoliday
function Filter:GetStepHoliday(step)
    local entry = MRP.Util.GetStepEntry(step)
    if entry and entry.conditions then
        for _, key in ipairs(entry.conditions) do
            if key:find("^event_") then return key end
        end
    end
    return MRP.FilterHoliday.None
end

---@param step Step
---@return string? timewalking
function Filter:GetStepTimewalking(step)
    local entry = MRP.Util.GetStepEntry(step)
    if entry and entry.conditions then
        for _, key in ipairs(entry.conditions) do
            if key == "timewalking_any" or key:find("^timewalking_") then return key end
        end
    end
    return nil
end

---@param timewalking string?
---@return boolean
function Filter:FilterTimewalking(timewalking)
    if not timewalking then
        return true
    end

    if timewalking == "timewalking_any" then
        return next(MRP.Core:GetActiveTimewalkingMap()) ~= nil
    end

    local expansion = tonumber(timewalking:match("^timewalking_(%d+)$"))
    return expansion ~= nil and MRP.Core:GetActiveTimewalkingMap()[expansion] or false
end

function Filter:BuildAvailability()
    self.availableExpansions = {}
    self.availableSourceTypes = {}
    self.availableFactions = {}
    self.availableHolidays = {}
    self.availableCollectibleTypes = {}

    for _, step in ipairs(MRP.Data.STEPS) do
        local collectibles = step.mounts and MRP.Util.GetCollectibles(step)
        if collectibles and #collectibles > 0 then
            for _, collectible in ipairs(collectibles) do
                self.availableCollectibleTypes[MRP.Util.GetCollectibleType(collectible)] = true
            end
            if step.expansion then
                self.availableExpansions[step.expansion] = true
            end
            if step.source and step.source.type then
                self.availableSourceTypes[step.source.type] = true
            end
            self.availableFactions[self:GetStepFaction(step)] = true
            self.availableHolidays[self:GetStepHoliday(step)] = true
        end
    end
end

-- Later rewards at the same stop still need a snapshot for journal, bag and spellbook updates.
local function MatchesCollection(filter, step, canCheckGates)
    local matches = false
    for _, collectible in ipairs(MRP.Util.GetCollectibles(step)) do
        if not matches or not MRP_CharacterSettings.autoSkip or MRP_CharacterSettings.filter.collectedStates[true]
            or collectible.isPet or collectible.isToy or MRP.Util.UsesMountFallback() then
            local allowed
            if canCheckGates then
                allowed = MRP.Core:IsCollectibleAllowed(collectible)
            else
                allowed = filter:IsCollectibleTypeShown(collectible)
            end
            if allowed then
                local collected
                if collectible.isPet or collectible.isToy then
                    local id = collectible.isPet and collectible.id or collectible.itemId
                    local snapshot = collectible.isPet and filter.filteredPets or filter.filteredToys
                    collected = snapshot[id]
                    if collected == nil then
                        local lookup = collectible.isPet and MRP.Util.IsPetCollected or MRP.Util.IsToyCollected
                        collected = lookup(id)
                        snapshot[id] = collected
                    end
                else
                    collected = select(3, MRP.Util.GetCollectibleInfo(collectible, true))
                    filter.filteredMounts[collectible] = collected
                end
                if MRP_CharacterSettings.filter.collectedStates[collected] then matches = true end
            end
        end
    end
    return matches
end

function Filter:UpdateFilteredSteps()
    self.filteredSteps = {}
    self.filteredMounts = {}
    self.filteredPets = {}
    self.filteredToys = {}
    MRP.Util.BeginMountScan()

    -- MRP.Core loads after this file; the load-time Apply runs without the faction, class and race gates
    local canCheckGates = MRP.Core and MRP.Core.IsCollectibleAllowed

    for _, step in ipairs(MRP.Data.STEPS) do
        if step.expansion and MRP_CharacterSettings.filter.expansions[step.expansion] then
            if step.source.type and MRP_CharacterSettings.filter.sourceTypes[step.source.type] then
                if MRP_CharacterSettings.filter.factions[self:GetStepFaction(step)] then
                    if MRP_CharacterSettings.filter.holidays[self:GetStepHoliday(step)] then
                        if self:FilterTimewalking(self:GetStepTimewalking(step)) and MatchesCollection(self, step, canCheckGates) then
                            table.insert(self.filteredSteps, step)
                        end
                    end
                end
            end
        end
    end

    -- Apply saved baseline route order if available
    if MRP.Route then
        MRP.Route:ApplyToFilteredSteps()
    end
end

function Filter:EnsureInBounds()
    if MRP_CharacterSettings.currentStep < 1 then
        MRP_CharacterSettings.currentStep = 1
    elseif MRP_CharacterSettings.currentStep > #self.filteredSteps then
        MRP_CharacterSettings.currentStep = #self.filteredSteps
    end
end

-- A late bag or journal update can complete several stops in one event.
local function RetainStep(previous, index, steps)
    local current = previous[index]
    for i, step in ipairs(steps) do
        if step == current then return i end
    end

    local positions = {}
    for i, step in ipairs(steps) do positions[step] = i end
    for i = index + 1, #previous do
        local nextIndex = positions[previous[i]]
        if nextIndex then return nextIndex end
    end
    for i = index - 1, 1, -1 do
        local previousIndex = positions[previous[i]]
        if previousIndex then return previousIndex end
    end
    return index
end

---@param onLoad boolean?
function Filter:Apply(onLoad)
    if onLoad then
        self:BuildAvailability()
        self:UpdateFilteredSteps()
        self:EnsureInBounds()

        if MRP.UI then
            MRP.UI:UpdateDisplay()
        end
        return
    end

    local previous = self.filteredSteps
    local oldStepLength = #previous
    local oldStepNumber = MRP_CharacterSettings.currentStep
    local oldStep = self:GetCurrentStep()

    self:UpdateFilteredSteps()

    if oldStep then
        MRP_CharacterSettings.currentStep = RetainStep(previous, oldStepNumber, self.filteredSteps)
    else
        if #self.filteredSteps > 0 and oldStepLength > 0 then
            MRP_CharacterSettings.currentStep = math.ceil((oldStepNumber / oldStepLength) * #self.filteredSteps)
        else
            MRP_CharacterSettings.currentStep = 1
        end
    end

    self:EnsureInBounds()

    if MRP.UI then
        MRP.UI:UpdateDisplay()
    end
end

Filter:Apply()
