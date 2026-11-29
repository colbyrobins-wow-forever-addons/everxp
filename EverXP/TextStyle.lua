local addonName, addon = ...
local bundled = "Interface\\AddOns\\" .. (addonName or "EverXP") .. "\\Fonts\\"

-- "default" keeps the bar's own font. Client fonts vary by locale and build,
-- so the menu lists only those that load. Bundled fonts are SIL OFL 1.1.
addon.TEXT_FONTS = {
    {key = "default", name = "Game default"},
    {key = "friz", name = "Friz Quadrata", path = "Fonts\\FRIZQT__.TTF"},
    {key = "arial", name = "Arial Narrow", path = "Fonts\\ARIALN.TTF"},
    {key = "skurri", name = "Skurri", path = "Fonts\\skurri.ttf"},
    {key = "morpheus", name = "Morpheus", path = "Fonts\\MORPHEUS.ttf"},
    {key = "frizcyr", name = "Friz Quadrata (Cyrillic)", path = "Fonts\\FRIZQT___CYR.TTF"},
    {key = "nimrod", name = "Nimrod", path = "Fonts\\NIM_____.ttf"},
    {key = "kdamage", name = "Combat Damage", path = "Fonts\\K_Damage.ttf"},
    {key = "kpagetext", name = "Page Text", path = "Fonts\\K_Pagetext.ttf"},
    {key = "2002", name = "2002", path = "Fonts\\2002.ttf"},
    {key = "2002b", name = "2002 Bold", path = "Fonts\\2002B.ttf"},
    {key = "arhei", name = "AR Hei", path = "Fonts\\ARHei.ttf"},
    {key = "arkai", name = "AR Kai", path = "Fonts\\ARKai_T.ttf"},
    {key = "bebas", name = "Bebas Neue", path = bundled .. "BebasNeue-Regular.ttf"},
    {key = "fjalla", name = "Fjalla One", path = bundled .. "FjallaOne-Regular.ttf"},
    {key = "russo", name = "Russo One", path = bundled .. "RussoOne-Regular.ttf"},
    {key = "bangers", name = "Bangers", path = bundled .. "Bangers-Regular.ttf"},
    {key = "medieval", name = "MedievalSharp", path = bundled .. "MedievalSharp.ttf"},
    {key = "pixel", name = "Press Start 2P", path = bundled .. "PressStart2P-Regular.ttf"},
}

addon.TEXT_OUTLINES = {
    {key = "NONE", name = "None", flags = ""},
    {key = "OUTLINE", name = "Thin", flags = "OUTLINE"},
    {key = "THICKOUTLINE", name = "Thick", flags = "THICKOUTLINE"},
}

addon.TEXT_SIZE_MIN, addon.TEXT_SIZE_MAX, addon.TEXT_SIZE_DEFAULT = 8, 24, 12

local function Find(list, key)
    for index, option in ipairs(list) do
        if option.key == key then return option, index end
    end
end

function addon.TextOption(list, key)
    return Find(list, key) or list[1]
end

function addon.CycleTextOption(list, key, step)
    local _, index = Find(list, key)
    index = ((index or 1) - 1 + (step or 1)) % #list + 1
    return list[index].key
end

local function SamePath(path)
    return (path:gsub("/", "\\"):lower())
end

-- Probe each font once with a hidden font string. SetFont returns false for a
-- missing file on newer clients; older ones keep the previous font instead.
local probe, available = nil, {}
function addon.FontAvailable(path)
    if not path then return true end
    if available[path] == nil then
        if not probe then
            if not (UIParent and UIParent.CreateFontString) then return true end
            probe = UIParent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            probe:Hide()
        end
        local ok = probe:SetFont(path, 12, "")
        local current = probe:GetFont()
        available[path] = ok == true or (ok ~= false and type(current) == "string"
            and SamePath(current) == SamePath(path))
    end
    return available[path]
end

-- Optional LibSharedMedia support: fonts from SharedMedia, ElvUI, and so on.
local function SharedMedia()
    if type(LibStub) ~= "table" or type(LibStub.GetLibrary) ~= "function" then return nil end
    return LibStub:GetLibrary("LibSharedMedia-3.0", true)
end

local function IsSharedKey(key)
    return type(key) == "string" and key:match("^lsm:.") ~= nil
end

function addon.TextFonts()
    local fonts, seen = {}, {}
    for _, font in ipairs(addon.TEXT_FONTS) do
        if addon.FontAvailable(font.path) then
            fonts[#fonts + 1] = font
            if font.path then seen[SamePath(font.path)] = true end
        end
    end
    local media = SharedMedia()
    if media then
        local paths = media:HashTable("font") or {}
        for _, name in ipairs(media:List("font") or {}) do
            local path = paths[name]
            if type(path) == "string" and not seen[SamePath(path)] and addon.FontAvailable(path) then
                seen[SamePath(path)] = true
                fonts[#fonts + 1] = {key = "lsm:" .. name, name = name, path = path}
            end
        end
    end
    return fonts
end

-- A SharedMedia font keeps its saved choice even if that addon is not loaded
-- yet; it shows the original font until the font is registered.
function addon.FontOption(key)
    local font = Find(addon.TEXT_FONTS, key)
    if font then return font end
    if IsSharedKey(key) then
        local name = key:sub(5)
        local media = SharedMedia()
        local path = media and (media:HashTable("font") or {})[name]
        return {key = key, name = name, path = type(path) == "string" and path or nil}
    end
    return addon.TEXT_FONTS[1]
end

function addon.TextSize(value)
    if not addon.IsNumber(value) then return addon.TEXT_SIZE_DEFAULT end
    return math.max(addon.TEXT_SIZE_MIN, math.min(addon.TEXT_SIZE_MAX, math.floor(value + 0.5)))
end

function addon.NormalizeTextStyle(db)
    if not Find(addon.TEXT_FONTS, db.textFont) and not IsSharedKey(db.textFont) then
        db.textFont = "default"
    end
    if not Find(addon.TEXT_OUTLINES, db.textOutline) then db.textOutline = "OUTLINE" end
    db.textSize = addon.TextSize(db.textSize)
    db.customTextColor = db.customTextColor == true
    local color = type(db.textColor) == "table" and db.textColor or {}
    for i = 1, 3 do
        if not addon.IsNumber(color[i]) then color[i] = 1 end
        color[i] = math.max(0, math.min(1, color[i]))
    end
    db.textColor = color
end

function addon.ResetTextStyle(db)
    db.textFont, db.textOutline, db.textSize = nil, nil, nil
    db.customTextColor, db.textColor = nil, nil
    addon.NormalizeTextStyle(db)
end

-- Remember a font string's original font and color so "Game default" and
-- turning off the custom color restore what Blizzard set up.
function addon.CaptureTextBase(fontString)
    local font, size, flags
    if fontString.GetFont then font, size, flags = fontString:GetFont() end
    local base = {font = font, size = size, flags = flags}
    if fontString.GetTextColor then base.color = {fontString:GetTextColor()} end
    return base
end

-- Put back exactly what CaptureTextBase saw.
function addon.RestoreTextStyle(fontString, base)
    if base.font and addon.IsNumber(base.size) and fontString.SetFont then
        fontString:SetFont(base.font, base.size, base.flags or "")
    end
    if base.color and base.color[1] and fontString.SetTextColor then
        fontString:SetTextColor(unpack(base.color))
    end
end

function addon.ApplyTextStyle(fontString, db, base)
    if not fontString.SetFont then return end
    local flags = addon.TextOption(addon.TEXT_OUTLINES, db.textOutline).flags
    local size = addon.TextSize(db.textSize)
    local path = addon.FontOption(db.textFont).path
    if path and not addon.FontAvailable(path) then path = nil end
    -- Fall back to the original font if the chosen one fails to load.
    if not path or fontString:SetFont(path, size, flags) == false then
        if base.font then fontString:SetFont(base.font, size, flags) end
    end
    if not fontString.SetTextColor then return end
    if db.customTextColor and type(db.textColor) == "table" then
        fontString:SetTextColor(db.textColor[1], db.textColor[2], db.textColor[3], 1)
    elseif base.color and base.color[1] then
        fontString:SetTextColor(unpack(base.color))
    end
end
