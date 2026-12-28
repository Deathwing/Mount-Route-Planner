-- MRP_Minimap.lua
-- local _, MRP = ...

local L = MRP.L

MRP.Minimap = {}

local minimapButton = CreateFrame("Button", nil, Minimap)
minimapButton:SetSize(28, 28)
minimapButton:SetFrameStrata("HIGH")
minimapButton:SetPoint("TOPLEFT", Minimap, "TOPLEFT", 0, 0)

minimapButton:SetNormalTexture("Interface\\AddOns\\MountRoutePlanner\\Assets\\Icon.tga")
minimapButton:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

minimapButton:SetMovable(true)
minimapButton:SetClampedToScreen(true)
minimapButton:EnableMouse(true)
minimapButton:RegisterForDrag("LeftButton")
minimapButton:RegisterForClicks("LeftButtonUp", "RightButtonUp")

minimapButton:SetScript("OnDragStart", function(self)
    self:StartMoving()
end)
minimapButton:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local left, top = self:GetLeft(), self:GetTop()
    local mapLeft, mapTop = Minimap:GetLeft(), Minimap:GetTop()
    if MRP_Settings and left and top and mapLeft and mapTop then
        MRP_Settings.minimapOffsetX = left - mapLeft
        MRP_Settings.minimapOffsetY = top - mapTop
        MRP.Minimap:Refresh()
    end
end)

minimapButton:SetScript("OnClick", function(_, button)
    if button == "RightButton" then
        MRP.Options:Show()
    elseif button == "LeftButton" then
        MRP.UI:Toogle()
    end
end)

minimapButton:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine(L["Mount Route Planner"])
    GameTooltip:AddLine(L["Left-Click: Toggle Panel"])
    GameTooltip:AddLine(L["Right-Click: Open Settings"])
    GameTooltip:AddLine(L["Drag: Move Button"])
    GameTooltip:Show()
end)

minimapButton:SetScript("OnLeave", function()
    GameTooltip:Hide()
end)

local routeWatcher = CreateFrame("Frame", nil, UIParent)
routeWatcher:SetScript("OnUpdate", function()
    if MRP.UI then
        MRP.UI:CheckCurrentPathfindingStep()
    end
end)

function MRP.Minimap:Refresh()
    local x = MRP_Settings and MRP_Settings.minimapOffsetX
    local y = MRP_Settings and MRP_Settings.minimapOffsetY
    minimapButton:ClearAllPoints()
    minimapButton:SetPoint("TOPLEFT", Minimap, "TOPLEFT",
        type(x) == "number" and math.abs(x) < 10000 and x or 0,
        type(y) == "number" and math.abs(y) < 10000 and y or 0)
    if MRP_Settings and MRP_Settings.hideMinimapButton then
        minimapButton:Hide()
    else
        minimapButton:Show()
    end
end
