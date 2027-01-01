local addon = {}
assert(loadfile("EverXP/XPText.lua"))("EverXP", addon)
assert(loadfile("EverXP/Reputation.lua"))("EverXP", addon)
assert(loadfile("EverXP/TextStyle.lua"))("EverXP", addon)

-- Standing progress.
local details = addon.ReputationDetails("Stormwind", 3000, 9000, 4500)
assert(details.name == "Stormwind" and details.current == 1500 and details.maximum == 6000)
assert(details.percent == 25)
local capped = addon.ReputationDetails("Darnassus", 42000, 42000, 42999)
assert(capped.current == 1 and capped.maximum == 1, "Capped standing shows a full bar")
assert(addon.ReputationDetails("x", 0, 100, 150).current == 100, "Value is clamped to the standing")
assert(addon.ReputationDetails("x", nil, 100, 5) == nil and addon.ReputationDetails("x", 0, 100, 0 / 0) == nil)

-- Detailed text: progress, percent, and what is left to the next standing.
local friendly = addon.ReputationDetails("Stormwind", 3000, 9000, 4500, 4)
assert(friendly.remaining == 4500 and not friendly.capped)
assert(addon.StyledReputation(friendly, true) == "Stormwind 1,500 / 6,000 • 25.0% • 4,500 to Friendly",
    addon.StyledReputation(friendly, true))
local colored = addon.StyledReputation(friendly)
assert(colored:find("|cffffd36a25.0%|r", 1, true) and colored:find("|cff888888•|r", 1, true),
    "Colors match the XP text")
FACTION_STANDING_LABEL6 = "Respecté"
assert(addon.StyledReputation(addon.ReputationDetails("Darnassus", 9000, 21000, 9000, 5), true)
    == "Darnassus 0 / 12,000 • 0.0% • 12,000 to Respecté", "The client's localized standing names are used")
FACTION_STANDING_LABEL6 = nil
assert(addon.StyledReputation(addon.ReputationDetails("Argent Dawn", 42000, 42000, 42999, 8), true)
    == "Argent Dawn • Exalted", "A finished standing names it instead of a target")
assert(addon.StyledReputation(addon.ReputationDetails("Mystery", 0, 100, 40), true)
    == "Mystery 40 / 100 • 40.0% • 60 to next standing", "Unknown standing still reads sensibly")
assert(addon.StyledReputation(nil) == nil)
-- Classic reports Exalted as a real 1,000-point range; it is still finished.
local exalted = addon.ReputationDetails("Argent Dawn", 42000, 43000, 42999, 8)
assert(exalted.capped and exalted.current == 1 and exalted.maximum == 1, "Exalted shows a full bar")
assert(addon.StyledReputation(exalted, true) == "Argent Dawn • Exalted", "Exalted never reads as 1 to go")
assert(addon.StyledReputation(addon.ReputationDetails(nil, 42000, 43000, 42999, 8), true) == "Exalted")
-- Nothing to name: callers fall back instead of showing an empty string.
assert(addon.StyledReputation(addon.ReputationDetails(nil, 0, 0, 0)) == nil, "Empty capped text falls back")

-- Data sources: modern API, then classic, then the native bar.
C_Reputation = {GetWatchedFactionData = function()
    return {name = "Ironforge", currentReactionThreshold = 0, nextReactionThreshold = 3000,
        currentStanding = 750}
end}
GetWatchedFactionInfo = function() error("Classic API is not used when the modern one answers") end
assert(addon.ReadReputation().name == "Ironforge" and addon.ReadReputation().current == 750)
C_Reputation = {GetWatchedFactionData = function() return nil end}
GetWatchedFactionInfo = function() return "Gnomeregan", 4, 3000, 9000, 6000 end
assert(addon.ReadReputation().name == "Gnomeregan" and addon.ReadReputation().current == 3000)
GetWatchedFactionInfo = function() return nil end
assert(addon.ReadReputation() == nil, "No watched faction")
C_Reputation, GetWatchedFactionInfo = nil, nil
local nativeFill = {GetMinMaxValues = function() return 0, 200 end, GetValue = function() return 50 end}
assert(addon.ReadReputation({bar = {StatusBar = nativeFill}}).current == 50, "Native bar fallback")

-- Text mirrors Blizzard's label, falling back to our own format.
local label = {GetText = function() return "|cff00ff00Ironforge|r 750 / 3000" end}
assert(addon.ReputationText(label, details) == "|cff00ff00Ironforge|r 750 / 3000")
assert(addon.ReputationText(label, details, true) == "Ironforge 750 / 3000", "Custom color strips codes")
assert(addon.ReputationText({GetText = function() return "" end}, details) == "Stormwind 1,500 / 6,000")
assert(addon.ReputationText(nil, nil) == nil)

-- Reputation bar color modes.
local colorDb = {reputationColorMode = "bogus", reputationColor = {2, "x"}, barColor = {0.1, 0.2, 0.3}}
addon.NormalizeReputationColor(colorDb)
assert(colorDb.reputationColorMode == "standing", "Unknown mode falls back to standing color")
assert(colorDb.reputationColor[1] == 1 and colorDb.reputationColor[2] == 0.6 and colorDb.reputationColor[3] == 0.1)
FACTION_BAR_COLORS = {[2] = {r = 0.8, g = 0.3, b = 0.22}}
local hostile = addon.ReputationBarColor(colorDb, {reaction = 2})
assert(hostile[1] == 0.8 and hostile[3] == 0.22, "Standing mode uses Blizzard reaction colors")
assert(addon.ReputationBarColor(colorDb, {reaction = 9}) == addon.REPUTATION_COLOR_DEFAULT,
    "Unknown reaction uses the default color")
assert(addon.ReputationBarColor(colorDb, nil) == addon.REPUTATION_COLOR_DEFAULT)
colorDb.reputationColorMode = "xp"
assert(addon.ReputationBarColor(colorDb, {reaction = 2}) == colorDb.barColor)
colorDb.reputationColorMode = "custom"
assert(addon.ReputationBarColor(colorDb, {reaction = 2}) == colorDb.reputationColor)
FACTION_BAR_COLORS = nil
GetWatchedFactionInfo = function() return "Orgrimmar", 7, 21000, 42000, 30000 end
assert(addon.ReadReputation().reaction == 7, "Classic standing is the reaction")
GetWatchedFactionInfo = nil

-- Restoring a captured font puts back size and flags too.
local restored = {}
function restored:SetFont(...) self.font = {...} end
function restored:SetTextColor(...) self.color = {...} end
addon.RestoreTextStyle(restored, {font = "base", size = 11, flags = "OUTLINE", color = {1, 0.8, 0}})
assert(restored.font[1] == "base" and restored.font[2] == 11 and restored.font[3] == "OUTLINE")
assert(restored.color[2] == 0.8)

-- Full addon: one container holding both an XP bar and a reputation bar.
local combat = false
InCombatLockdown = function() return combat end
local handler
local methods = {}
local function Widget(fields)
    local widget = setmetatable(fields or {}, {__index = methods})
    widget.alpha, widget.scripts = widget.alpha or 1, {}
    if widget.shown == nil then widget.shown = true end
    return widget
end
function methods:GetAlpha() return self.alpha end
function methods:SetAlpha(value) self.alpha = value end
function methods:IsShown() return self.shown end
function methods:Show() self.shown = true end
function methods:Hide() self.shown = false end
function methods:SetShown(value) self.shown = value end
function methods:GetFrameLevel() return 1 end
function methods:GetParent() return {} end
function methods:GetRegions() return unpack(self.regions or {}) end
function methods:CreateTexture() return Widget() end
local fontStrings = {}
function methods:CreateFontString()
    local fontString = Widget()
    fontStrings[#fontStrings + 1] = fontString
    return fontString
end
-- The replacement's text is the only font string EverXP creates here.
local function ReplacementText()
    for _, fontString in ipairs(fontStrings) do
        if fontString.text then return fontString.text end
    end
end
function methods:GetFont() return self.fontPath or "font", self.fontSize or 10, self.flags or "" end
function methods:SetFont(font, size, flags) self.fontPath, self.fontSize, self.flags = font, size, flags end
function methods:GetText() return self.text end
function methods:SetText(text) self.text = text end
function methods:SetFormattedText(format, ...) self.text = string.format(format, ...) end
function methods:GetHeight() return self.height or 13 end
function methods:SetHeight(value) assert(not combat); self.height = value end
function methods:GetPoint() if self.point then return unpack(self.point) end end
function methods:SetPoint(...) self.point = {...} end
function methods:SetValue(value) self.value = value end
function methods:SetMinMaxValues(_, high) self.maximum = high end
function methods:SetStatusBarColor(...) self.color = {...} end
function methods:HookScript(event, callback)
    local previous = self.scripts[event]
    self.scripts[event] = function(...)
        if previous then previous(...) end
        callback(...)
    end
end
function methods:RegisterEvent() end
function methods:SetScript(event, callback) if event == "OnEvent" then handler = callback end end
for _, name in ipairs({"SetAllPoints", "SetFrameLevel", "EnableMouse",
    "SetColorTexture", "SetStatusBarTexture", "SetShadowColor", "SetShadowOffset",
    "SetWidth", "SetJustifyH"}) do methods[name] = function() end end
local statusBars = {}
CreateFrame = function(kind)
    local frame = Widget({shown = false})
    if kind == "StatusBar" then statusBars[#statusBars + 1] = frame end
    return frame
end
local function BarColored(r, g, b)
    for _, fill in ipairs(statusBars) do
        local c = fill.color
        if c and c[1] == r and c[2] == g and c[3] == b and c[4] == 1 then return true end
    end
    return false
end
hooksecurefunc = function(object, method, callback)
    local original = assert(object[method])
    object[method] = function(...) original(...); callback(...) end
end
GameTooltip = nil
UnitXP = function() return 100 end
UnitXPMax = function() return 400 end
UnitLevel = function() return 10 end
GetXPExhaustion = function() return 0 end
GetWatchedFactionInfo = function() return "Stormwind", 4, 3000, 9000, 4500 end
SlashCmdList, DEFAULT_CHAT_FRAME = {}, {AddMessage = function() end}
MainMenuExpBar, ReputationWatchBar = nil, nil
addon.RegisterSettings = function() end

local artwork = Widget()
local xpText, repText = Widget({shown = false}), Widget({shown = false, text = "Stormwind 1500 / 6000"})
local xpBar = Widget({OverlayFrame = {Text = xpText}})
local repBar = Widget({OverlayFrame = {Text = repText}, shown = false})
local container = Widget({regions = {artwork}, bars = {[1] = xpBar, [2] = repBar}})
StatusTrackingBarInfo = {BarsEnum = {Experience = 1, Reputation = 2}}
StatusTrackingBarManager = {barContainers = {container}}
EverXPDB = {}
assert(loadfile("EverXP/Presentation.lua"))("EverXP", addon)
assert(loadfile("EverXP/Replacement.lua"))("EverXP", addon)
assert(loadfile("EverXP/EverXP.lua"))("EverXP", addon)

-- Off by default: Blizzard's reputation text, font, and visibility are untouched.
assert(EverXPDB.reputation == false)
assert(repText.fontSize == nil and repText.text == "Stormwind 1500 / 6000")
repBar.shown = true
repBar.scripts.OnShow()
repText:Hide()
assert(not repText.shown, "Blizzard's hover-only reputation text keeps working")
repText:Show()
assert(repText.shown)

-- On: same text style and visibility as the XP bar, with the detailed text.
EverXPDB.reputation, EverXPDB.textSize, EverXPDB.textFont = true, 16, "friz"
SlashCmdList.EVERXP("mouseover")
assert(repText.fontSize == 16 and repText.fontPath == "Fonts\\FRIZQT__.TTF")
assert(repText.text:find("1,500 / 6,000", 1, true) and repText.text:find("4,500 to Friendly", 1, true),
    "The reputation bar shows the detailed text")
repText:SetText("Stormwind 1600 / 6000")
assert(repText.text:find("to Friendly", 1, true), "Blizzard's updates are replaced with the detailed text")
local watched = GetWatchedFactionInfo
GetWatchedFactionInfo = function() return nil end
SlashCmdList.EVERXP("mouseover")
assert(repText.text == "Stormwind 1600 / 6000", "Unreadable data shows Blizzard's text, not stale detail")
GetWatchedFactionInfo = watched
SlashCmdList.EVERXP("mouseover")
assert(repText.text:find("to Friendly", 1, true))
assert(not repText.shown, "Mouseover-only hides reputation text")
repText:Show()
assert(not repText.shown, "Blizzard cannot override mouseover-only")
repBar.scripts.OnEnter(repBar)
assert(repText.shown, "Hover shows reputation text")
repBar.scripts.OnLeave()
assert(not repText.shown)
SlashCmdList.EVERXP("always")
assert(repText.shown, "Always mode shows reputation text")
SlashCmdList.EVERXP("tall")
assert(repBar.height == 18, "Taller bar applies to reputation")

-- Replacement mode: the reputation bar gets its own replacement.
EverXPDB.replacement = true
xpBar.shown = false
xpBar.scripts.OnHide()
handler(nil, "UPDATE_FACTION")
assert(artwork.alpha == 0 and repBar.alpha == 0, "Reputation replacement hides native artwork")
-- XP bar is hidden in the same container: it must not restore the shared artwork.
handler(nil, "PLAYER_XP_UPDATE", "player")
assert(artwork.alpha == 0, "Inactive XP replacement does not un-hide shared artwork")
artwork:SetAlpha(0.7)
assert(artwork.alpha == 0, "Native alpha refreshes stay suppressed")

-- Reputation colors: standing by default, then the XP color, then a custom one.
FACTION_BAR_COLORS = {[4] = {r = 0.9, g = 0.7, b = 0}}
handler(nil, "UPDATE_FACTION")
assert(EverXPDB.reputationColorMode == "standing" and BarColored(0.9, 0.7, 0),
    "Reputation replacement uses the standing color")
EverXPDB.reputationColorMode = "xp"
handler(nil, "UPDATE_FACTION")
local xpColor = EverXPDB.barColor
assert(BarColored(xpColor[1], xpColor[2], xpColor[3]), "Same as XP bar")
EverXPDB.reputationColorMode, EverXPDB.reputationColor = "custom", {0.1, 0.4, 0.9}
handler(nil, "UPDATE_FACTION")
assert(BarColored(0.1, 0.4, 0.9), "Custom reputation color")
assert(ReplacementText():find("4,500 to Friendly", 1, true), "Replacement shows the detailed text")

-- Off again: everything goes back to Blizzard.
EverXPDB.reputation = false
SlashCmdList.EVERXP("status")
assert(artwork.alpha == 0.7 and repBar.alpha == 1, "Native artwork restored with its latest alpha")
assert(repText.fontPath == "font" and repText.fontSize == 10 and repText.flags == "",
    "Original reputation font restored")
assert(repBar.height == 13, "Original reputation height restored")
assert(repText.text == "Stormwind 1600 / 6000", "Blizzard's latest reputation text is restored")
repText:Hide()
assert(not repText.shown, "Visibility handed back to Blizzard")

-- With both options on and the XP bar shown, the XP replacement keeps the artwork hidden.
EverXPDB.reputation = true
xpBar.shown, repBar.shown = true, false
xpBar.scripts.OnShow()
repBar.scripts.OnHide()
assert(artwork.alpha == 0 and xpBar.alpha == 0, "XP replacement owns the shared artwork")
local resetDb = {reputationColorMode = "custom", reputationColor = {1, 1, 1}}
addon.ResetBarStyle(resetDb)
assert(resetDb.reputationColorMode == "standing" and resetDb.reputationColor[2] == 0.6,
    "Bar reset includes the reputation color")

-- Blizzard's Forever layout: a 17 px container whose artwork fills it, 14 px
-- bars sized from the container, and a label anchored one pixel above center.
combat = false
local function Bar(shown, tick)
    local bar = Widget({shown = shown, height = 14, StatusBar = Widget({height = 14})})
    bar.ExhaustionTick = tick
    bar.OverlayFrame = {Text = Widget({shown = false, text = ""})}
    bar.OverlayFrame.Text.point = {"CENTER", bar.OverlayFrame, "CENTER", 0, 1}
    return bar
end
local tick = Widget({height = 14})
local xp, rep = Bar(true, tick), Bar(false)
local divider = Widget({height = 10})
local tracking = Widget({height = 17, bars = {[1] = xp, [2] = rep}, HorizontalDividersPool = {
    EnumerateActive = function() return pairs({[divider] = true}) end}})
local function BlizzardLayout()
    for _, bar in ipairs(tracking.bars) do
        bar.height, bar.StatusBar.height = tracking.height - 3, tracking.height - 3
    end
end
local function Show(shown, hidden)
    hidden.shown = false
    hidden.scripts.OnHide()
    shown.shown = true
    shown.scripts.OnShow()
    BlizzardLayout()
end
local function Heights(bar, containerHeight, barHeight, message)
    assert(tracking.height == containerHeight and bar.height == barHeight
        and bar.StatusBar.height == barHeight, message)
end
StatusTrackingBarManager.barContainers = {tracking}
EverXPDB = {tall = true}
assert(loadfile("EverXP/EverXP.lua"))("EverXP", addon)
handler(nil, "PLAYER_ENTERING_WORLD")
local xpPoint, repPoint = xp.OverlayFrame.Text, rep.OverlayFrame.Text
assert(xpPoint.point[5] == 0 and xpPoint.point[2] == xp.OverlayFrame, "XP text is vertically centered")
assert(repPoint.point[5] == 1, "Unstyled reputation text keeps Blizzard's anchor")
Heights(xp, 21, 18, "The frame grows with the taller bar")
assert(divider.height == 14 and tick.height == 18, "Dividers and rested marker grow too")
BlizzardLayout()
Heights(xp, 21, 18, "Blizzard's layout pass keeps the taller bar")
handler(nil, "PLAYER_REGEN_ENABLED")
Heights(xp, 21, 18, "Reapplying does not keep growing the frame")

Show(rep, xp)
Heights(rep, 17, 14, "An unstyled reputation bar gets Blizzard's frame back")
assert(divider.height == 10)
EverXPDB.reputation = true
SlashCmdList.EVERXP("tall")
Heights(rep, 21, 18, "A styled reputation bar grows the shared frame")
assert(repPoint.point[5] == 0, "Styled reputation text is centered")
EverXPDB.reputation = false
SlashCmdList.EVERXP("tall")
Heights(rep, 17, 14, "Turning reputation styling off restores the frame")
assert(repPoint.point[5] == 1, "Blizzard's text anchor is restored")
Show(xp, rep)
Heights(xp, 21, 18, "The XP bar grows the frame again when shown")

EverXPDB.replacement = true
SlashCmdList.EVERXP("tall")
assert(tracking.height == 17, "Replacement mode leaves the container alone")
EverXPDB.replacement = false
combat = true
SlashCmdList.EVERXP("tall")
assert(tracking.height == 17, "Frame height waits for combat to end")
combat = false
handler(nil, "PLAYER_REGEN_ENABLED")
Heights(xp, 21, 18, "Deferred frame height applies after combat")
SlashCmdList.EVERXP("normal")
Heights(xp, 17, 14, "Normal mode restores the frame")
assert(xpPoint.point[5] == -0.5, "Normal-height text matches the replacement bar's position")
combat = true
SlashCmdList.EVERXP("tall")
assert(xpPoint.point[5] == -0.5, "Text stays fitted to the current height in combat")
combat = false
handler(nil, "PLAYER_REGEN_ENABLED")
assert(xpPoint.point[5] == 0, "Text moves with the deferred height")
SlashCmdList.EVERXP("normal")
assert(divider.height == 10 and tick.height == 14)

-- Blizzard's Forever reputation bar only queues its new color at a standing
-- change, and never applies the queue while the same faction stays watched.
local function ColorBar(supportsAnimation)
    local bar = Bar(true)
    bar.supportsAnimation = supportsAnimation
    function bar.StatusBar:SetStatusBarTexture(texture) self.texture = texture end
    bar.StatusBar.texture = "Yellow"
    function bar:Update(texture)
        self.OverlayFrame.Text:SetText("Stormwind 0 / 6000")
        self.StatusBar.pendingBarTexture = texture
    end
    return bar
end
local colorBar, animatedBar = ColorBar(), ColorBar(true)
StatusTrackingBarManager.barContainers = {
    Widget({height = 17, bars = {[1] = Bar(true), [2] = colorBar}}),
    Widget({height = 17, bars = {[2] = animatedBar}}),
}
EverXPDB = {}
assert(loadfile("EverXP/EverXP.lua"))("EverXP", addon)
colorBar:Update("Green")
assert(colorBar.StatusBar.texture == "Green", "A new standing recolors Blizzard's bar right away")
assert(colorBar.StatusBar.pendingBarTexture == "Green", "Blizzard's own fields are only read")
colorBar:Update(nil)
assert(colorBar.StatusBar.texture == "Green", "Nothing queued leaves the color alone")
animatedBar:Update("Green")
assert(animatedBar.StatusBar.texture == "Yellow", "An animated bar changes color itself")
io.write("EverXP reputation tests passed.\n")
