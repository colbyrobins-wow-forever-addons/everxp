local _, addon = ...
local events = CreateFrame("Frame")
local bindings = {}
local warned = false

local function Settings()
    if type(EverXPDB) ~= "table" then EverXPDB = {} end
    EverXPDB.mode = nil -- Retire the previous compact/full preference.
    EverXPDB.tall = EverXPDB.tall == true
    EverXPDB.mouseoverOnly = EverXPDB.mouseoverOnly == true
    EverXPDB.showRested = EverXPDB.showRested == true
    EverXPDB.replacement = EverXPDB.replacement == true
    EverXPDB.reputation = EverXPDB.reputation == true
    addon.NormalizeColor(EverXPDB)
    addon.NormalizeReputationColor(EverXPDB)
    addon.NormalizeTextStyle(EverXPDB)
    return EverXPDB
end

local function Styled(binding)
    return binding.kind ~= "reputation" or Settings().reputation
end

local function StyleBinding(binding)
    if Styled(binding) then addon.StyleXP(binding, Settings()) else addon.UnstyleXP(binding) end
end

local function StyleAll()
    for _, binding in pairs(bindings) do StyleBinding(binding) end
end

-- While the reputation option is on, EverXP writes the detailed reputation text
-- and controls its visibility; turning it off hands both back to Blizzard.
local function UpdateReputation(binding)
    local label, settings = binding.label, Settings()
    binding.updating = true
    if settings.reputation then
        binding.managed = true
        local styled = addon.StyledReputation(addon.ReadReputation(binding), settings.customTextColor)
        -- Without readable data, show Blizzard's own latest text.
        label:SetText(styled or binding.nativeText or "")
        local text = label.GetText and label:GetText()
        if text and text ~= "" and binding.bar:IsShown()
            and (not settings.mouseoverOnly or binding.hovered) then
            label:Show()
        else label:Hide() end
    elseif binding.managed then
        binding.managed = false
        if binding.nativeText ~= nil then label:SetText(binding.nativeText) end
        if binding.nativeShown then label:Show() else label:Hide() end
    end
    binding.updating = false
end

local function UpdateBinding(binding)
    if binding.updating then return end
    addon.UpdateReplacement(binding, Settings())
    if binding.kind == "reputation" then return UpdateReputation(binding) end
    local bar, label = binding.bar, binding.label
    local text = addon.StyledXP(addon.ReadXP(), Settings().customTextColor, not Settings().showRested)
    binding.updating = true
    -- Hidden/zero-XP bars must not leave floating text.
    label:SetText(text or "")
    if text and bar:IsShown() and (not Settings().mouseoverOnly or binding.hovered) then
        label:Show()
    else label:Hide() end
    binding.updating = false
    if binding.hovered and GameTooltip
        and GameTooltip:IsOwned(binding.hoverTarget or binding.bar) then
        addon.ShowXPTooltip(binding)
    end
end

local function Update()
    for _, binding in pairs(bindings) do UpdateBinding(binding) end
end

local function HasXPBar()
    for _, binding in pairs(bindings) do
        if binding.kind == "xp" then return true end
    end
    return false
end

local function AttachBar(bar, label, container, kind)
    if not bar or not label or bindings[bar] then return end
    local binding = {bar = bar, label = label, container = container, kind = kind or "xp"}
    bindings[bar] = binding
    addon.CaptureHeights(binding)
    local function Refresh()
        UpdateBinding(binding)
    end
    if binding.kind == "reputation" then
        addon.FixStandingColor(bar)
        -- Remember Blizzard's own visibility choice so it can be handed back.
        binding.nativeShown = not label.IsShown or label:IsShown()
        local function Track(shown)
            return function(_, value)
                if not binding.updating then
                    if shown == nil then binding.nativeShown = value and true or false
                    else binding.nativeShown = shown end
                end
            end
        end
        -- Remember Blizzard's latest text too; these run before Refresh rewrites it.
        binding.nativeText = label.GetText and label:GetText()
        local function TrackText(self)
            if not binding.updating then binding.nativeText = self:GetText() end
        end
        hooksecurefunc(label, "SetText", TrackText)
        hooksecurefunc(label, "SetFormattedText", TrackText)
        hooksecurefunc(label, "Show", Track(true))
        hooksecurefunc(label, "Hide", Track(false))
        if label.SetShown then hooksecurefunc(label, "SetShown", Track(nil)) end
    end
    -- Post-hooks preserve Blizzard's handlers and restore our text after its
    -- XP updates, hover text, and text-visibility settings run.
    hooksecurefunc(label, "SetText", Refresh)
    hooksecurefunc(label, "SetFormattedText", Refresh)
    hooksecurefunc(label, "Show", Refresh)
    hooksecurefunc(label, "Hide", Refresh)
    if label.SetShown then hooksecurefunc(label, "SetShown", Refresh) end
    -- Bars sharing a container can want different heights, so fit it to each one shown.
    bar:HookScript("OnShow", function() StyleBinding(binding) end)
    bar:HookScript("OnShow", Refresh)
    bar:HookScript("OnHide", Refresh)
    addon.HookXPHover(binding, Refresh)
    StyleBinding(binding)
end

local function BarLabel(bar)
    return bar.OverlayFrame and bar.OverlayFrame.Text or bar.StatusBar and bar.StatusBar.TextString
end

local function Attach()
    if InCombatLockdown and InCombatLockdown() then return HasXPBar() end
    -- Forever's newer UI keeps one XP bar per tracking container. Bind all
    -- copies so tracking reputation or rearranging bars cannot lose the text.
    local enum = StatusTrackingBarInfo and StatusTrackingBarInfo.BarsEnum
    if enum and StatusTrackingBarManager then
        for _, container in ipairs(StatusTrackingBarManager.barContainers or {}) do
            local bars = container.bars or {}
            local bar = enum.Experience and bars[enum.Experience]
            if bar then AttachBar(bar, BarLabel(bar), container) end
            bar = enum.Reputation and bars[enum.Reputation]
            if bar then AttachBar(bar, BarLabel(bar), container, "reputation") end
        end
    end
    if MainMenuExpBar then
        AttachBar(MainMenuExpBar, MainMenuExpBar.TextString or MainMenuBarExpText)
    end
    if ReputationWatchBar then
        AttachBar(ReputationWatchBar, BarLabel(ReputationWatchBar) or ReputationWatchStatusBarText,
            nil, "reputation")
    end
    return HasXPBar()
end

local function ApplySettings()
    Attach()
    StyleAll()
    Update()
end

SLASH_EVERXP1 = "/everxp"
SlashCmdList.EVERXP = function(input)
    local command = (input or ""):lower():match("^%s*(.-)%s*$")
    if command == "" or command == "settings" then
        addon.OpenSettings(Settings, ApplySettings)
        return
    end
    local settings = Settings()
    if command == "tall" then settings.tall = true
    elseif command == "normal" then settings.tall = false
    elseif command == "always" then settings.mouseoverOnly = false
    elseif command == "mouseover" then settings.mouseoverOnly = true
    elseif command ~= "status" then
        DEFAULT_CHAT_FRAME:AddMessage("EverXP: /everxp settings | status | always | mouseover | tall | normal")
        return
    end
    Attach()
    StyleAll()
    Update()
    if command ~= "status" then
        DEFAULT_CHAT_FRAME:AddMessage("EverXP: "
            .. (settings.mouseoverOnly and "text on mouseover, " or "text always visible, ")
            .. (settings.tall and "taller" or "normal") .. " bar."
            .. ((InCombatLockdown and InCombatLockdown()) and " Layout applies after combat." or ""))
        return
    end
    local count, visible = 0, 0
    for bar, binding in pairs(bindings) do
        if binding.kind == "xp" then
            count = count + 1
            if bar:IsShown() then visible = visible + 1 end
        end
    end
    DEFAULT_CHAT_FRAME:AddMessage(string.format(
        "EverXP: %d XP bars attached, %d shown. %s", count, visible,
        addon.FormatXP(UnitXP("player"), UnitXPMax("player")) or "XP unavailable."))
    if C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded("XPForever") then
        DEFAULT_CHAT_FRAME:AddMessage("EverXP: XPForever is loaded and can hide Blizzard's XP bar. "
            .. "Disable XPForever and reload to use Blizzard's bar.")
    end
end

events:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" or event == "PLAYER_ENTERING_WORLD" then
        addon.RegisterSettings(Settings, ApplySettings)
    end
    if event == "PLAYER_XP_UPDATE" and arg1 and arg1 ~= "player" then return end
    if event == "CHAT_MSG_COMBAT_XP_GAIN" then
        -- Session-only estimate from the most recent kill's XP.
        local xp = addon.ParseKillXP(arg1)
        if not xp then return end
        addon.lastKillXP = xp
    end
    if Attach() then
        if event == "ADDON_LOADED" or event == "PLAYER_REGEN_ENABLED"
            or event == "PLAYER_ENTERING_WORLD" then StyleAll() end
        Update()
    elseif event == "PLAYER_ENTERING_WORLD" and not warned
        and not (InCombatLockdown and InCombatLockdown()) then
        warned = true
        DEFAULT_CHAT_FRAME:AddMessage("|cffffd36aEverXP:|r Blizzard's XP bar was not found. "
            .. "Run /everxp status for attachment status.")
    end
end)

for _, event in ipairs({"ADDON_LOADED", "PLAYER_ENTERING_WORLD",
    "PLAYER_XP_UPDATE", "PLAYER_LEVEL_UP", "PLAYER_REGEN_ENABLED", "CVAR_UPDATE",
    "UPDATE_FACTION", "UPDATE_EXHAUSTION", "PLAYER_UPDATE_RESTING",
    "CHAT_MSG_COMBAT_XP_GAIN"}) do
    events:RegisterEvent(event)
end
if Attach() then Update() end
