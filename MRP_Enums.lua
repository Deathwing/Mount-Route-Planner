-- MRP_Enums.lua
-- local _, MRP = ...

MRP.IS_FOREVER = WOW_PROJECT_ID == WOW_PROJECT_CAMELOT
MRP.MAINLINE_API = MRP.IS_FOREVER or WOW_PROJECT_ID == WOW_PROJECT_MAINLINE
MRP.EXPANSION_LEVEL = MRP.IS_FOREVER and 0 or GetExpansionLevel()

---@enum FilterExpansion
MRP.FilterExpansion = {
    Classic = 0,
    TheBurningCrusade = 1,
    WrathOfTheLichKing = 2,
    Cataclysm = 3,
    MistsOfPandaria = 4,
    WarlordsOfDraenor = 5,
    Legion = 6,
    BattleForAzeroth = 7,
    Shadowlands = 8,
    Dragonflight = 9,
    TheWarWithin = 10,
    Midnight = 11,
}

MRP.FilterExpansionOrder = {
    "Classic",
    "TheBurningCrusade",
    "WrathOfTheLichKing",
    "Cataclysm",
    "MistsOfPandaria",
    "WarlordsOfDraenor",
    "Legion",
    "BattleForAzeroth",
    "Shadowlands",
    "Dragonflight",
    "TheWarWithin",
    "Midnight"
}

---@enum FilterSourceType
MRP.FilterSourceType = {
    Dungeon = "Dungeon",
    Raid = "Raid",
    WorldBoss = "WorldBoss",
    OpenWorld = "OpenWorld",
    Quest = "Quest",
    Treasure = "Treasure",
    Vendor = "Vendor",
    Profession = "Profession",
    PetBattle = "PetBattle",
}

MRP.FilterSourceTypeOrder = {
    "Dungeon",
    "Raid",
    "WorldBoss",
    "OpenWorld",
    "Quest",
    "Treasure",
    "Vendor",
    "Profession",
    "PetBattle"
}

local openWorldSourceTypes = {
    [MRP.FilterSourceType.OpenWorld] = true,
    [MRP.FilterSourceType.Quest] = true,
    [MRP.FilterSourceType.Treasure] = true,
    [MRP.FilterSourceType.Vendor] = true,
    [MRP.FilterSourceType.Profession] = true,
    [MRP.FilterSourceType.PetBattle] = true,
}

--- Whether steps of this source type keep their entry in OPEN_WORLD.
---@param sourceType string?
---@return boolean
function MRP.IsOpenWorldSourceType(sourceType)
    return sourceType ~= nil and openWorldSourceTypes[sourceType] == true
end

---@enum FilterCollectedState
MRP.FilterCollectedState = {
    Collected = true,
    NotCollected = false,
}

MRP.FilterCollectedStateOrder = {
    "Collected",
    "NotCollected"
}

---@enum FilterCollectibleType
MRP.FilterCollectibleType = {
    Mount = "Mount",
    Toy = "Toy",
    Pet = "Pet",
}

MRP.FilterCollectibleTypeOrder = {
    "Mount",
    "Toy",
    "Pet"
}

---@enum FilterFaction
MRP.FilterFaction = {
    Neutral = "Neutral",
    Alliance = "Alliance",
    Horde = "Horde",
}

MRP.FilterFactionOrder = {
    "Neutral",
    "Alliance",
    "Horde"
}

---@enum FilterHoliday
MRP.FilterHoliday = {
    None = "none",
    LunarFestival = "event_lunar",
    LoveIsInTheAir = "event_love",
    Noblegarden = "event_noblegarden",
    ChildrensWeek = "event_childrens",
    MidsummerFireFestival = "event_midsummer",
    Brewfest = "event_brewfest",
    HallowsEnd = "event_hallows",
    DayOfTheDead = "event_dead",
    PilgrimsBounty = "event_pilgrims",
    FeastOfWinterVeil = "event_winterveil",
    PiratesDay = "event_pirates",
    DarkmoonFaire = "event_darkmoon",
    WoWAnniversary = "event_anniversary",
}

MRP.FilterHolidayOrder = {
    "None",
    "LunarFestival",
    "LoveIsInTheAir",
    "Noblegarden",
    "ChildrensWeek",
    "MidsummerFireFestival",
    "Brewfest",
    "HallowsEnd",
    "DayOfTheDead",
    "PilgrimsBounty",
    "FeastOfWinterVeil",
    "PiratesDay",
    "DarkmoonFaire",
    "WoWAnniversary",
}

--- Map from FilterHoliday condition strings to known calendar event IDs.
--- Used by the runtime calendar scanner to match active events.
MRP.HolidayCalendarEventIDs = {
    ["event_lunar"] = { 327 },                    -- Lunar Festival
    ["event_love"] = { 335, 423 },                -- Love is in the Air
    ["event_noblegarden"] = { 181 },              -- Noblegarden
    ["event_childrens"] = { 201 },                -- Children's Week
    ["event_midsummer"] = { 341 },                -- Midsummer Fire Festival
    ["event_brewfest"] = { 372 },                 -- Brewfest
    ["event_hallows"] = { 324 },                  -- Hallow's End
    ["event_dead"] = { 409 },                     -- Day of the Dead
    ["event_pilgrims"] = { 404 },                 -- Pilgrim's Bounty
    ["event_winterveil"] = { 141 },               -- Feast of Winter Veil
    ["event_pirates"] = { 398 },                  -- Pirates' Day
    ["event_darkmoon"] = { 479, 374, 375, 376, 263, 264 }, -- Darkmoon Faire
    -- Each anniversary year gets a new holiday id
    ["event_anniversary"] = { 1808, 1501, 1500, 1592, 1593, 1594, 1595, 1397, 1262 }, -- WoW's Anniversary
}

---@enum RequiredAddon
MRP.RequiredAddon = {
    MRPData = "Mount Route Planner Data",
    FarstriderLib = "FarstriderLib",
    FarstriderLibData = "FarstriderLib Data",
}

---@enum WaypointSystem
MRP.WaypointSystem = {
    None = "none",
    Waypoint = "waypoint",
    TomTom = "tomtom",
}

MRP.WaypointSystemOrder = {
    "None",
    "Waypoint",
    "TomTom",
}
