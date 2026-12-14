local addon = {}
assert(loadfile("EverXP/XPText.lua"))("EverXP", addon)
assert(loadfile("EverXP/TextStyle.lua"))("EverXP", addon)
assert(loadfile("EverXP/Replacement.lua"))("EverXP", addon)
local combat = false
InCombatLockdown = function() return combat end
local methods = {}
local function Widget() return setmetatable({alpha = 1, shown = true}, {__index = methods}) end
function methods:GetAlpha() return self.alpha end
function methods:SetAlpha(value) self.alpha = value end
function methods:IsShown() return self.shown end
function methods:SetShown(value) self.shown = value end
function methods:Hide() self.shown = false end
function methods:GetFrameLevel() return 1 end
function methods:GetParent() return {} end
function methods:GetRegions() return self.border end
function methods:CreateTexture() return Widget() end
function methods:CreateFontString() return Widget() end
function methods:GetFont() return "font", 10 end
function methods:SetFont(font, size, flags) self.font, self.fontSize, self.flags = font, size, flags end
function methods:SetText(text) self.text = text end
function methods:SetHeight(value) self.height = value end
function methods:SetValue(value) self.value = value end
function methods:SetMinMaxValues(low, high) self.maximum = high end
function methods:SetStatusBarColor(...) self.color = {...} end
for _, name in ipairs({"SetPoint", "SetAllPoints", "SetFrameLevel", "EnableMouse",
    "SetColorTexture", "SetStatusBarTexture", "SetShadowColor",
    "SetShadowOffset", "SetWidth"}) do methods[name] = function() end end
CreateFrame = function() return Widget() end
hooksecurefunc = function(object, method, callback)
    local original = object[method]
    object[method] = function(...) original(...); callback(...) end
end
addon.HookXPHover = function(binding, refresh) binding.refresh = refresh end
addon.ShowXPTooltip = function() end
local data = addon.XPDetails(100, 400, 10, 200)
addon.ReadXP = function() return data end
local binding = {bar = Widget(), container = Widget()}
binding.container.border = Widget()
local db = {replacement = false, barColor = {2, -1, "bad"}}
addon.NormalizeColor(db)
addon.NormalizeTextStyle(db)
assert(db.barColor[1] == 1 and db.barColor[2] == 0 and db.barColor[3] == 0.85)
local resetDb = {barColor = {1, 1, 1}, replacementHeight = 30, tall = true, replacement = true}
addon.ResetBarStyle(resetDb)
assert(resetDb.barColor[1] == 0.58 and resetDb.replacementHeight == nil and not resetDb.tall)
assert(resetDb.replacement and addon.ReplacementHeight(resetDb) == 13, "Bar reset keeps the chosen mode")
addon.UpdateReplacement(binding, db)
assert(not binding.replacementFrame, "Default mode creates no replacement")
db.replacement = true
combat = true
addon.UpdateReplacement(binding, db)
assert(not binding.replacementFrame, "Creation defers in combat")
combat = false
addon.UpdateReplacement(binding, db)
local frame = binding.replacementFrame
assert(frame.height == 13)
assert(addon.ReplacementHeight({replacementHeight = 100}) == 32)
assert(addon.ReplacementHeight({replacementHeight = -5}) == 8)
assert(addon.ReplacementHeight({replacementHeight = "bad", tall = true}) == 18)
assert(addon.ReplacementHeight({replacementHeight = 20.7}) == 21)
assert(frame.shown and binding.bar.alpha == 0 and binding.container.border.alpha == 0)
assert(frame.fill.value == 100 and frame.rested.value == 300 and frame.fill.maximum == 400)
assert(frame.text.font == "font" and frame.text.fontSize == 12 and frame.text.flags == "OUTLINE")
assert(frame.text.text:find("|c", 1, true), "Default text keeps its colors")
db.textFont, db.textSize, db.textOutline, db.customTextColor = "friz", 20, "NONE", true
addon.UpdateReplacement(binding, db)
assert(frame.text.font == "Fonts\\FRIZQT__.TTF" and frame.text.fontSize == 20 and frame.text.flags == "")
assert(not frame.text.text:find("|c", 1, true), "Custom color uses plain text")
db.textFont, db.textSize, db.textOutline, db.customTextColor = "default", 12, "OUTLINE", false
binding.bar:SetAlpha(0.6)
assert(binding.bar.alpha == 0, "Native refresh cannot restore the original visual")
data.restedPercent = 50
addon.UpdateReplacement(binding, db)
assert(not frame.text.text:find("rested", 1, true), "Replacement omits rested text by default")
local restedFill = frame.rested.value
db.showRested = true
addon.UpdateReplacement(binding, db)
assert(frame.text.text:find("50.0% rested", 1, true) and frame.rested.value == restedFill,
    "Rested text setting changes only the text")
db.mouseoverOnly = true
addon.UpdateReplacement(binding, db)
assert(not frame.text.shown)
binding.replacementHover.hovered = true
binding.replacementHover.refresh()
assert(frame.text.shown)
combat = true
db.replacementHeight = 30
db.replacement = false
data.current = 250
addon.UpdateReplacement(binding, db)
assert(frame.shown and frame.fill.value == 250 and frame.rested.value == 400)
assert(frame.height == 13, "Height changes defer during combat")
combat = false
addon.UpdateReplacement(binding, db)
assert(frame.height == 30)
assert(not frame.shown and binding.bar.alpha == 0.6 and binding.container.border.alpha == 1)
db.replacement = true
addon.UpdateReplacement(binding, db)
binding.bar.shown = false
addon.UpdateReplacement(binding, db)
assert(not frame.shown and binding.container.border.alpha == 1, "Reputation artwork restored")
binding.bar.shown = true
data = nil
addon.UpdateReplacement(binding, db)
assert(not frame.shown and binding.bar.alpha == 0.6, "Unavailable XP restores native visuals")
io.write("EverXP replacement tests passed.\n")
