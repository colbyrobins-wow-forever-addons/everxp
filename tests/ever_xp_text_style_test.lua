local addon = {}
assert(loadfile("EverXP/XPText.lua"))("EverXP", addon)
assert(loadfile("EverXP/TextStyle.lua"))("EverXP", addon)

-- Defaults match the previous fixed style: game font, 12 pt, thin outline.
local db = {}
addon.NormalizeTextStyle(db)
assert(db.textFont == "default" and db.textOutline == "OUTLINE" and db.textSize == 12)
assert(db.customTextColor == false and db.textColor[1] == 1 and db.textColor[3] == 1)

-- Invalid saved values are repaired and clamped.
db = {textFont = "missing", textOutline = 5, textSize = 99, customTextColor = "yes",
    textColor = {2, -1, "bad"}}
addon.NormalizeTextStyle(db)
assert(db.textFont == "default" and db.textOutline == "OUTLINE" and db.textSize == 24)
assert(db.customTextColor == false)
assert(db.textColor[1] == 1 and db.textColor[2] == 0 and db.textColor[3] == 1)
assert(addon.TextSize(1) == 8 and addon.TextSize(14.6) == 15 and addon.TextSize(0 / 0) == 12)

-- Cycling wraps in both directions.
local fonts = addon.TEXT_FONTS
assert(addon.CycleTextOption(fonts, "default", 1) == "friz")
assert(addon.CycleTextOption(fonts, "default", -1) == fonts[#fonts].key)
assert(addon.CycleTextOption(fonts, fonts[#fonts].key, 1) == "default")
assert(addon.CycleTextOption(addon.TEXT_OUTLINES, "THICKOUTLINE", 1) == "NONE")
assert(addon.TextOption(fonts, "nope").key == "default")

local function FontString(setFontResult)
    local text = {calls = 0}
    function text:GetFont() return "base-font", 10, "" end
    function text:GetTextColor() return 0.9, 0.8, 0.7, 1 end
    function text:SetFont(font, size, flags)
        self.calls = self.calls + 1
        self.font, self.size, self.flags = font, size, flags
        if font ~= "base-font" then return setFontResult end
    end
    function text:SetTextColor(...) self.color = {...} end
    return text
end

local text = FontString(true)
local base = addon.CaptureTextBase(text)
assert(base.font == "base-font" and base.color[1] == 0.9)
db = {textFont = "default", textOutline = "OUTLINE", textSize = 12}
addon.NormalizeTextStyle(db)
addon.ApplyTextStyle(text, db, base)
assert(text.font == "base-font" and text.size == 12 and text.flags == "OUTLINE")
assert(text.color[1] == 0.9, "Default color restores the original")

db.textFont, db.textOutline, db.textSize = "arial", "NONE", 18
db.customTextColor, db.textColor = true, {0.2, 0.4, 0.6}
addon.ApplyTextStyle(text, db, base)
assert(text.font == "Fonts\\ARIALN.TTF" and text.size == 18 and text.flags == "")
assert(text.color[1] == 0.2 and text.color[3] == 0.6)
db.customTextColor = false
addon.ApplyTextStyle(text, db, base)
assert(text.color[1] == 0.9, "Turning off the custom color restores the original")

-- A missing font file falls back to the original font.
text = FontString(false)
db.textFont = "morpheus"
addon.ApplyTextStyle(text, db, addon.CaptureTextBase(text))
assert(text.font == "base-font" and text.size == 18 and text.calls == 2)

-- Plain text drops color codes but keeps the same content.
local data = addon.XPDetails(100, 400, 21, 0, 120)
local plain = addon.StyledXP(data, true)
assert(not plain:find("|c", 1, true) and not plain:find("|r", 1, true))
assert(plain == addon.StyledXP(data):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
assert(plain:find("100 / 400 XP", 1, true) and plain:find("~3 kills", 1, true))
-- Saved SharedMedia choices survive normalization; unknown keys do not.
db = {textFont = "lsm:Expressway"}
addon.NormalizeTextStyle(db)
assert(db.textFont == "lsm:Expressway")
db.textFont = "lsm:"
addon.NormalizeTextStyle(db)
assert(db.textFont == "default")

-- Reset restores every text default.
db = {textFont = "bebas", textOutline = "NONE", textSize = 20, customTextColor = true,
    textColor = {0.1, 0.2, 0.3}, barColor = {0.5, 0.5, 0.5}}
addon.ResetTextStyle(db)
assert(db.textFont == "default" and db.textOutline == "OUTLINE" and db.textSize == 12)
assert(not db.customTextColor and db.textColor[1] == 1 and db.barColor[1] == 0.5,
    "Text reset leaves bar settings alone")

-- Bundled fonts resolve inside the addon folder.
assert(addon.FontOption("bebas").path == "Interface\\AddOns\\EverXP\\Fonts\\BebasNeue-Regular.ttf")
assert(addon.FontOption("nope").key == "default")

-- Missing client fonts are hidden: new clients return false, old ones keep
-- the previous font; paths compare case- and slash-insensitively.
local missing = {["Fonts\\ARHei.ttf"] = false, ["Fonts\\ARKai_T.ttf"] = "keep",
    ["Fonts\\2002.ttf"] = false, ["Fonts\\2002B.ttf"] = false}
local probes = 0
UIParent = {CreateFontString = function()
    probes = probes + 1
    local probe = {font = "base"}
    function probe:Hide() end
    function probe:SetFont(path)
        if missing[path] == false then return false end
        if missing[path] == "keep" then return nil end
        self.font = path:upper():gsub("\\", "/")
    end
    function probe:GetFont() return self.font end
    return probe
end}
local listed = {}
for _, font in ipairs(addon.TextFonts()) do listed[font.key] = true end
assert(listed.default and listed.friz and listed.bebas and listed.pixel and listed.kdamage)
assert(not listed.arhei and not listed.arkai and not listed["2002"], "Missing fonts are not offered")
addon.TextFonts()
assert(probes == 1 and addon.FontAvailable("Fonts\\ARHei.ttf") == false, "Probe results are cached")

-- A saved font that is missing on this client shows the original font.
text = FontString(true)
db = {textFont = "arhei"}
addon.NormalizeTextStyle(db)
addon.ApplyTextStyle(text, db, addon.CaptureTextBase(text))
assert(text.font == "base-font" and text.calls == 1)

-- LibSharedMedia fonts are added after built-ins, skipping duplicate paths.
local media = {fonts = {Expressway = "Interface\\AddOns\\SharedMedia\\Expressway.ttf",
    ["Friz Quadrata TT"] = "fonts/frizqt__.ttf"}}
function media:HashTable() return self.fonts end
function media:List() return {"Expressway", "Friz Quadrata TT"} end
LibStub = {GetLibrary = function(_, name, silent)
    assert(name == "LibSharedMedia-3.0" and silent)
    return media
end}
local fonts = addon.TextFonts()
assert(fonts[#fonts].key == "lsm:Expressway" and fonts[#fonts].name == "Expressway")
for _, font in ipairs(fonts) do assert(font.name ~= "Friz Quadrata TT", "Duplicate path skipped") end
assert(addon.FontOption("lsm:Expressway").path == media.fonts.Expressway)
text = FontString(true)
db = {textFont = "lsm:Expressway"}
addon.NormalizeTextStyle(db)
addon.ApplyTextStyle(text, db, addon.CaptureTextBase(text))
assert(text.font == media.fonts.Expressway)
LibStub = nil
assert(addon.FontOption("lsm:Expressway").path == nil, "Unregistered SharedMedia font falls back")
UIParent = nil
io.write("EverXP text style tests passed.\n")
