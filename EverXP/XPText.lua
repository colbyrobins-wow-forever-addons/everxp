local _, addon = ...

local function IsNumber(value)
    return not (issecretvalue and issecretvalue(value))
        and type(value) == "number" and value == value
        and value > -math.huge and value < math.huge
end

addon.IsNumber = IsNumber

local function GroupDigits(value)
    local digits = string.format("%.0f", value)
    local grouped = digits:reverse():gsub("(%d%d%d)", "%1,"):reverse()
    return (grouped:gsub("^,", ""))
end

addon.GroupDigits = GroupDigits

-- Kill XP arrives as a localized combat XP chat message. Only the named kill
-- format ("%s dies, you gain %d experience.") is matched, so quest and
-- exploration XP never count as a kill. Rested/group suffixes are allowed.
function addon.ParseKillXP(message)
    if (issecretvalue and issecretvalue(message)) or type(message) ~= "string" then
        return nil
    end
    local template = type(COMBATLOG_XPGAIN_FIRSTPERSON) == "string"
        and COMBATLOG_XPGAIN_FIRSTPERSON or "%s dies, you gain %d experience."
    local pattern = template:gsub("%%%d*%$?s", "\001"):gsub("%%%d*%$?d", "\002")
        :gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")
        :gsub("\001", ".+"):gsub("\002", "(%%d+)")
    local xp = tonumber(message:match("^" .. pattern))
    return xp and xp > 0 and xp or nil
end

function addon.XPDetails(current, maximum, level, rested, killXP)
    if not IsNumber(current) or not IsNumber(maximum) or current < 0
        or maximum < 1 then return nil end
    maximum = math.floor(maximum)
    current = math.min(math.floor(current), maximum)
    local remaining = maximum - current
    local hasKill = IsNumber(killXP) and killXP >= 1
    return {current = current, maximum = maximum, remaining = remaining,
        percent = current / maximum * 100,
        nextLevel = IsNumber(level) and level > 0 and math.floor(level) + 1 or nil,
        rested = IsNumber(rested) and math.max(0, math.floor(rested)) or nil,
        restedPercent = IsNumber(rested) and math.max(0, math.floor(rested)) / maximum * 100 or nil,
        killXP = hasKill and math.floor(killXP) or nil,
        kills = hasKill and remaining > 0 and math.ceil(remaining / math.floor(killXP)) or nil}
end

function addon.KillsText(kills)
    return GroupDigits(kills) .. (kills == 1 and " kill" or " kills")
end

-- plain omits color codes so a single custom text color can apply.
-- hideRested omits the rested percentage.
function addon.StyledXP(data, plain, hideRested)
    if not data then return nil end
    local function Color(hex, text)
        return plain and text or "|cff" .. hex .. text .. "|r"
    end
    local target = data.nextLevel and "to level " .. data.nextLevel or "to next level"
    local progress = Color("ffd36a", string.format("%.1f%%", data.percent))
    local remaining = Color("e6e6e6", GroupDigits(data.remaining) .. " " .. target)
    local separator = " " .. Color("888888", "•") .. " "
    local rested = not hideRested and data.restedPercent and data.restedPercent > 0
        and separator .. Color("66bfff", string.format("%.1f%% rested", data.restedPercent)) or ""
    local kills = data.kills and separator .. Color("ff9966", "~" .. addon.KillsText(data.kills)) or ""
    return Color("e6e6e6", GroupDigits(data.current) .. " / "
        .. GroupDigits(data.maximum) .. " XP") .. separator .. progress .. rested .. separator .. remaining .. kills
end

function addon.FormatXP(current, maximum)
    if not IsNumber(current) or not IsNumber(maximum)
        or maximum <= 0 or current < 0 then return nil end
    maximum = math.floor(maximum)
    if maximum == 0 then return nil end
    current = math.min(math.floor(current), maximum)
    return string.format("%s / %s XP -- %.1f%% -- %s XP till level",
        GroupDigits(current), GroupDigits(maximum), current / maximum * 100,
        GroupDigits(maximum - current))
end
