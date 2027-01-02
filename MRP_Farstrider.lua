-- MRP_Farstrider.lua
-- local _, MRP = ...

---@type FarstriderLibAPI
local defaults = {
    VERSION = 0,
    DATA = {
        VERSION = 0,
        WAYPOINTS = {},
        CONFIG = {
            ElevationOverrides = {},
            MapTypeOverrides = {},
            ContinentMapOverrides = {},
            IsolatedAreas = {},
            IsolatedContinents = {},
        },
        GetLocalizedString = function() return nil end,
        IsBindLocationSupported = function() return false end,
        GetHousingData = function() return nil end,
        UpdateHousingExitLocation = function() end,
        GetHelpfulItems = function() return {} end,
    },
    Rebuild = function() end,
    RegisterRebuildCallback = function() end,
    FindTrail = function() return nil, nil, nil end,
    FindTrailTo = function() return nil, nil, nil end,
}

---@type FarstriderLibAPI
MRP.Farstrider = setmetatable({}, {
    __index = function(_, k)
        local api = FarstriderLib_API
        if api and api[k] ~= nil then return api[k] end
        return defaults[k]
    end,
    __newindex = function(_, k, v)
        if not FarstriderLib_API then FarstriderLib_API = {} end
        FarstriderLib_API[k] = v
    end,
})

-- Either data package can win an update. Both save flight scans for this character.
local isLoaded = C_AddOns and C_AddOns.IsAddOnLoaded or IsAddOnLoaded
local metadata = C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata
if MRP.EXPANSION_LEVEL <= MRP.FilterExpansion.TheBurningCrusade and isLoaded and metadata and isLoaded("FarstriderLibData")
    and (metadata("MountRoutePlanner", "X-Embeds") or ""):find("FarstriderLibData", 1, true) then
    local f = CreateFrame("Frame")
    f:RegisterEvent("ADDON_LOADED")
    f:SetScript("OnEvent", function(self, _, name)
        if name ~= "MountRoutePlanner" then return end
        self:UnregisterEvent("ADDON_LOADED")
        local standalone = FarstriderLibData_CharacterSettings or {}
        local embedded = MountRoutePlanner_FarstriderLibData_CharacterSettings or {}
        local known = {}
        for _, settings in ipairs({ standalone, embedded }) do
            if type(settings) ~= "table" then return end
            if type(settings.knownTaxiNodes) == "table" then
                for id, reachable in pairs(settings.knownTaxiNodes) do
                    if type(id) == "number" and type(reachable) == "boolean" then
                        known[id] = known[id] or reachable
                    end
                end
            end
        end
        standalone.knownTaxiNodes, embedded.knownTaxiNodes = known, known
        FarstriderLibData_CharacterSettings = standalone
        MountRoutePlanner_FarstriderLibData_CharacterSettings = embedded
    end)
end
