local _, addon = ...

-- Progress within the watched faction's current standing. A capped standing
-- (no span left) shows as a full bar.
function addon.ReputationDetails(name, minimum, maximum, value, reaction)
    local IsNumber = addon.IsNumber
    if not IsNumber(minimum) or not IsNumber(maximum) or not IsNumber(value) then return nil end
    local span = math.floor(maximum - minimum)
    local current = math.floor(value - minimum)
    if span < 1 then span, current = 1, 1 end
    current = math.max(0, math.min(current, span))
    return {name = type(name) == "string" and name or nil, current = current,
        maximum = span, percent = current / span * 100,
        reaction = IsNumber(reaction) and math.floor(reaction) or nil}
end

-- How the reputation replacement is colored. "standing" follows Blizzard's
-- reaction colors (red for hostile through green for exalted).
addon.REPUTATION_COLOR_MODES = {
    {key = "standing", name = "Standing color"},
    {key = "xp", name = "Same as XP bar"},
    {key = "custom", name = "Custom color"},
}
addon.REPUTATION_COLOR_DEFAULT = {0, 0.6, 0.1}

local function ValidMode(key)
    for _, mode in ipairs(addon.REPUTATION_COLOR_MODES) do
        if mode.key == key then return true end
    end
    return false
end

function addon.NormalizeReputationColor(db)
    if not ValidMode(db.reputationColorMode) then db.reputationColorMode = "standing" end
    local color = type(db.reputationColor) == "table" and db.reputationColor or {}
    for i = 1, 3 do
        if not addon.IsNumber(color[i]) then color[i] = addon.REPUTATION_COLOR_DEFAULT[i] end
        color[i] = math.max(0, math.min(1, color[i]))
    end
    db.reputationColor = color
end

function addon.ReputationBarColor(db, data)
    if db.reputationColorMode == "xp" then return db.barColor end
    if db.reputationColorMode == "custom" then return db.reputationColor end
    local colors = FACTION_BAR_COLORS
    local color = type(colors) == "table" and data and data.reaction and colors[data.reaction]
    if type(color) == "table" and addon.IsNumber(color.r) and addon.IsNumber(color.g)
        and addon.IsNumber(color.b) then
        return {color.r, color.g, color.b}
    end
    return addon.REPUTATION_COLOR_DEFAULT
end

local function NativeValues(bar)
    local fill = bar.StatusBar or bar
    if not (fill.GetMinMaxValues and fill.GetValue) then return nil end
    local minimum, maximum = fill:GetMinMaxValues()
    return addon.ReputationDetails(nil, minimum, maximum, fill:GetValue())
end

-- Newer clients first, then the classic API, then the native bar's own values.
function addon.ReadReputation(binding)
    if C_Reputation and C_Reputation.GetWatchedFactionData then
        local data = C_Reputation.GetWatchedFactionData()
        if type(data) == "table" and data.name then
            return addon.ReputationDetails(data.name, data.currentReactionThreshold,
                data.nextReactionThreshold, data.currentStanding, data.reaction)
        end
    end
    if GetWatchedFactionInfo then
        local name, reaction, minimum, maximum, value = GetWatchedFactionInfo()
        if name then return addon.ReputationDetails(name, minimum, maximum, value, reaction) end
        return nil
    end
    return binding and binding.bar and NativeValues(binding.bar) or nil
end

-- Mirror Blizzard's reputation text so friendship and renown wording is kept.
function addon.ReputationText(label, data, plain)
    local text = label and label.GetText and label:GetText()
    if (issecretvalue and issecretvalue(text)) or type(text) ~= "string" or text == "" then
        if not data then return nil end
        text = (data.name and data.name .. " " or "") .. addon.GroupDigits(data.current)
            .. " / " .. addon.GroupDigits(data.maximum)
    end
    if plain then text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "") end
    return text
end
