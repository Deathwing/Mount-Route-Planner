-- MRP_Holidays.lua
-- local _, MRP = ...

local Holidays = {}
MRP.Holidays = Holidays

---@type table<number, table<number, number>>?
local activeHolidays = nil
--- Timestamp when the cache was last built
local holidayCacheTime
--- How long to keep the cache valid (seconds) — refresh every 30 minutes
local HOLIDAY_CACHE_TTL = 1800

-- A cold calendar can return zero events before the server sends the list.
local canRefresh = C_EventUtils and C_EventUtils.IsEventValid("CALENDAR_UPDATE_EVENT_LIST")
local pendingStep
local receivedHolidays = false
if canRefresh then
    local watcher = CreateFrame("Frame")
    watcher:RegisterEvent("CALENDAR_UPDATE_EVENT_LIST")
    watcher:SetScript("OnEvent", function()
        holidayCacheTime = nil
        if MRP.Alert then MRP.Alert:MarkAlertCacheDirty() end
        local step = pendingStep
        pendingStep = nil
        if step and MRP.Filter:GetCurrentStep() == step then
            MRP.Core:CheckCurrentStepComplete(false)
            if MRP.Filter:GetCurrentStep() == step then MRP.UI:UpdateDisplay() end
        end
    end)
end

-- YYYYMMDDHHMM in realm time, independent of the computer's time zone.
local function CalendarMinute(ct)
    local secret = MRP.Util.IsSecret
    if secret(ct) or not ct or secret(ct.year) or secret(ct.month) or secret(ct.monthDay)
        or secret(ct.hour) or secret(ct.minute) or not (ct.year and ct.month and ct.monthDay) then
        return nil
    end
    return ct.year * 100000000 + ct.month * 1000000 + ct.monthDay * 10000 + (ct.hour or 0) * 100 + (ct.minute or 0)
end

---@param holidays table<number, table<number, number>>
---@param offset number
---@return boolean complete
local function ScanCalendarMonth(holidays, offset)
    local secret = MRP.Util.IsSecret
    local month = C_Calendar.GetMonthInfo(offset)
    if secret(month) or not month or secret(month.numDays) or not month.numDays then return false end

    for day = 1, month.numDays do
        local numEvents = C_Calendar.GetNumDayEvents(offset, day)
        if secret(numEvents) or not numEvents then return false end
        for i = 1, numEvents do
            local event = C_Calendar.GetDayEvent(offset, day, i)
            if secret(event) or not event or secret(event.eventID) or secret(event.calendarType) then
                return false
            end
            if event.calendarType == "HOLIDAY" then
                local startMinute = CalendarMinute(event.startTime)
                local endMinute = CalendarMinute(event.endTime)
                if not event.eventID or not startMinute or not endMinute then return false end
                -- The same ID can recur with weeks between appearances of the Darkmoon Faire.
                local periods = holidays[event.eventID] or {}
                periods[startMinute] = endMinute
                holidays[event.eventID] = periods
            end
        end
    end

    return true
end

--- Scan the C_Calendar API for active and upcoming holiday events.
--- Populates `activeHolidays` keyed by eventID; keeps the last scan while calendar data is secret.
local function ScanCalendarHolidays(current)
    if not C_Calendar or not C_Calendar.GetMonthInfo or not C_Calendar.GetNumDayEvents or not C_Calendar.GetDayEvent then return end

    local now = time()
    -- Only rebuild if cache is stale
    if holidayCacheTime and (now - holidayCacheTime) < HOLIDAY_CACHE_TTL then
        return
    end

    -- Calendar events are secret during chat messaging lockdown (dungeons, raids, encounters, PvP).
    if C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() then
        return
    end

    local secret = MRP.Util.IsSecret
    local selected = C_Calendar.GetMonthInfo()
    if secret(selected) or not selected or secret(selected.year) or secret(selected.month)
        or not selected.year or not selected.month then return end

    -- Before the first calendar visit, Retail reports November 2004 with no events.
    if selected.year == 2004 and selected.month == 11 then
        if not C_Calendar.SetAbsMonth or (CalendarFrame and CalendarFrame:IsShown()) then return end
        C_Calendar.SetAbsMonth(current.month, current.year)
        selected = C_Calendar.GetMonthInfo()
        if secret(selected) or not selected or secret(selected.month) or secret(selected.year)
            or selected.month ~= current.month or selected.year ~= current.year then return end
    end

    -- Offsets are relative to the month the player is browsing.
    local offset = (current.year - selected.year) * 12 + current.month - selected.month
    local holidays = {}
    for month = offset - 1, offset + 1 do
        if not ScanCalendarMonth(holidays, month) then return end
    end
    activeHolidays = holidays
    if next(holidays) then receivedHolidays = true end
    holidayCacheTime = now
end

--- Check if a holiday event identified by its condition string is currently active.
--- Uses the mapping table in MRP.HolidayCalendarEventIDs to resolve condition
--- strings like "event_brewfest" into calendar event IDs.
---@param holidayCondition string e.g. "event_brewfest"
---@param sourceType string?
---@param checkingStep Step? Only when deciding whether to skip this step.
---@return boolean
function Holidays:IsHolidayEventActive(holidayCondition, sourceType, checkingStep)
    local treeGift = holidayCondition == "event_winterveil" and sourceType == MRP.FilterSourceType.Treasure
    local current = C_DateAndTime and C_DateAndTime.GetCurrentCalendarTime and C_DateAndTime.GetCurrentCalendarTime()
    local now = CalendarMinute(current)
    if not now then return not (MRP.IS_FOREVER and treeGift) end
    -- Even before the calendar loads, the tree only opens on December 25.
    if treeGift and current.month ~= 1 and (current.month ~= 12 or current.monthDay < 25) then
        return false
    end
    ScanCalendarHolidays(current)
    -- Forever can return an empty calendar. Use its realm dates only when no holiday data is available.
    if MRP.IS_FOREVER and treeGift and (not activeHolidays or not next(activeHolidays)) then
        return (current.month == 12 and current.monthDay >= 25)
            or (current.month == 1 and (current.monthDay == 1 or (current.monthDay == 2 and (current.hour or 0) < 6)))
    end
    if not activeHolidays then
        -- Calendar API not available (e.g. Classic without calendar); allow through
        return true
    end

    local knownIDs = MRP.HolidayCalendarEventIDs[holidayCondition]
    if not knownIDs then
        -- Unknown holiday condition — allow through to be safe
        return true
    end

    -- Keep the selected stop until the first server list arrives. Alerts still require a real event.
    if checkingStep and canRefresh and not receivedHolidays then
        pendingStep = checkingStep
        return true
    end

    for _, eventID in ipairs(knownIDs) do
        local periods = activeHolidays[eventID]
        if periods then
            for startMinute, endMinute in pairs(periods) do
                if now >= startMinute and now < endMinute then return true end
            end
        end
    end

    return false
end
