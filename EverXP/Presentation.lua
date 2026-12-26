local _, addon = ...
local tooltipUpdating = false
local hovered

function addon.ReadXP()
    return addon.XPDetails(UnitXP("player"), UnitXPMax("player"),
        UnitLevel("player"), GetXPExhaustion(), addon.lastKillXP)
end

function addon.ShowXPTooltip(binding)
    if tooltipUpdating or not GameTooltip or not binding.hovered then return end
    local data = addon.ReadXP()
    if not data then
        if GameTooltip:IsOwned(binding.hoverTarget or binding.bar) then GameTooltip:Hide() end
        return
    end
    tooltipUpdating = true
    GameTooltip_SetDefaultAnchor(GameTooltip, binding.hoverTarget or binding.bar)
    GameTooltip:ClearLines()
    GameTooltip:SetText("Experience", 1, 0.83, 0.42)
    GameTooltip:AddDoubleLine("Current XP", addon.GroupDigits(data.current) .. " / "
        .. addon.GroupDigits(data.maximum), 0.9, 0.9, 0.9, 1, 1, 1)
    GameTooltip:AddDoubleLine("Level progress", string.format("%.1f%%", data.percent),
        0.9, 0.9, 0.9, 1, 0.83, 0.42)
    GameTooltip:AddDoubleLine(data.nextLevel and "XP to level " .. data.nextLevel or "XP to next level",
        addon.GroupDigits(data.remaining), 0.9, 0.9, 0.9, 1, 1, 1)
    if data.kills then
        GameTooltip:AddDoubleLine("Kills to level (est.)", "~" .. addon.KillsText(data.kills)
            .. " at " .. addon.GroupDigits(data.killXP) .. " XP", 0.9, 0.9, 0.9, 1, 0.6, 0.4)
    end
    GameTooltip:AddDoubleLine("Rested bonus XP", data.rested and addon.GroupDigits(data.rested) or "None",
        0.9, 0.9, 0.9, 0.4, 0.75, 1)
    GameTooltip:AddLine("Rested XP grants bonus experience from eligible kills.", 0.4, 0.75, 1, true)
    GameTooltip:Show()
    tooltipUpdating = false
end

local TALL_HEIGHT = 18
-- Blizzard's own heights for container artwork, which its XP and reputation
-- bars share.
local containerHeights = setmetatable({}, {__mode = "k"})

local function Grow(region, extra)
    if not region or not region.GetHeight or not region.SetHeight then return end
    if not containerHeights[region] then
        local height = region:GetHeight()
        if not addon.IsNumber(height) then return end
        containerHeights[region] = height
    end
    region:SetHeight(containerHeights[region] + extra)
end

-- Remember native heights before anything grows. Blizzard sizes every bar in a
-- container from the container's height, so a later capture could be too tall.
function addon.CaptureHeights(binding)
    binding.heights = binding.heights or {}
    for _, region in pairs({bar = binding.bar, fill = binding.bar.StatusBar,
        rested = binding.bar.ExhaustionLevelFillBar, tick = binding.bar.ExhaustionTick}) do
        if not binding.heights[region] and region.GetHeight and region.SetHeight then
            local height = region:GetHeight()
            if addon.IsNumber(height) then binding.heights[region] = height end
        end
    end
end

-- The frame artwork fills the container, so the container grows by the same
-- amount as its shown bar. The segment dividers have their own fixed height.
local function LayoutBar(binding, tall, replaced)
    addon.CaptureHeights(binding)
    for region, height in pairs(binding.heights) do
        region:SetHeight(tall and math.max(height, TALL_HEIGHT) or height)
    end
    local container, height = binding.container, binding.heights[binding.bar]
    if not container or not height or not binding.bar:IsShown() then return end
    local extra = tall and not replaced and math.max(TALL_HEIGHT - height, 0) or 0
    Grow(container, extra)
    local dividers = container.HorizontalDividersPool
    if dividers and dividers.EnumerateActive then
        for divider in dividers:EnumerateActive() do Grow(divider, extra) end
    end
end

-- Blizzard anchors its bar text one pixel above center. At the normal height its
-- frame art also sits half a pixel below the bar's center, so follow the art;
-- this matches the replacement bar's text position at both heights.
local function CenterText(binding)
    local label = binding.label
    if not binding.textPoint then
        if not label.GetPoint then return end
        local point, relativeTo, relativePoint, x, y = label:GetPoint(1)
        if point ~= "CENTER" or relativePoint ~= "CENTER" or not addon.IsNumber(y) then return end
        binding.textPoint = {point, relativeTo, relativePoint, x, y}
    end
    -- Use the current height, since a height change may be waiting for combat to end.
    local height = binding.container and binding.bar.GetHeight and binding.bar:GetHeight()
    local offset = addon.IsNumber(height) and height < TALL_HEIGHT and -0.5 or 0
    local point, relativeTo, relativePoint, x = unpack(binding.textPoint, 1, 4)
    label:SetPoint(point, relativeTo, relativePoint, x, offset)
end

function addon.StyleXP(binding, settings)
    -- Font changes are safe in combat; bar heights below are deferred.
    local label = binding.label
    if label.GetFont then
        binding.textBase = binding.textBase or addon.CaptureTextBase(label)
        addon.ApplyTextStyle(label, settings, binding.textBase)
        label:SetShadowColor(0, 0, 0, 0.8)
        label:SetShadowOffset(1, -1)
        label:SetJustifyH("CENTER")
    end
    binding.styled = true
    if not (InCombatLockdown and InCombatLockdown()) then
        LayoutBar(binding, settings.tall, settings.replacement)
    end
    CenterText(binding)
end

-- Undo StyleXP when reputation styling is turned off. Heights wait for combat to
-- end. An unstyled bar still needs its container back at Blizzard's height.
function addon.UnstyleXP(binding)
    if binding.styled then
        if binding.textBase then addon.RestoreTextStyle(binding.label, binding.textBase) end
        if binding.textPoint then
            binding.label:SetPoint(unpack(binding.textPoint, 1, 5))
            binding.textPoint = nil
        end
    end
    if InCombatLockdown and InCombatLockdown() then return end
    LayoutBar(binding, false)
    binding.styled = false
end

-- Reputation bars track hover for text visibility only; Blizzard's reputation
-- bar has no tooltip, and EverXP does not add one.
function addon.HookXPHover(binding, refresh)
    local xp = binding.kind ~= "reputation"
    local function Enter(target)
        binding.hovered, binding.hoverTarget = true, target
        if xp then hovered = binding end
        refresh()
        if xp then addon.ShowXPTooltip(binding) end
    end
    local function Leave()
        binding.hovered = false
        if hovered == binding then hovered = nil end
        refresh()
        if xp and GameTooltip and GameTooltip:IsOwned(binding.hoverTarget or binding.bar) then
            GameTooltip:Hide()
        end
    end
    binding.bar:HookScript("OnEnter", Enter)
    binding.bar:HookScript("OnLeave", Leave)
    binding.bar:HookScript("OnHide", Leave)
    if binding.bar.ExhaustionTick then
        binding.bar.ExhaustionTick:HookScript("OnEnter", Enter)
        binding.bar.ExhaustionTick:HookScript("OnLeave", Leave)
    end
end

-- Blizzard can refresh rested tooltip text after OnEnter. Restore our details
-- only while the tooltip is still owned by the hovered XP bar or rested tick.
if GameTooltip then
    hooksecurefunc(GameTooltip, "SetText", function()
        if hovered and not tooltipUpdating
            and GameTooltip:IsOwned(hovered.hoverTarget or hovered.bar) then
            addon.ShowXPTooltip(hovered)
        end
    end)
end
