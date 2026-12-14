local _, addon = ...

function addon.ReplacementHeight(db)
    local height = db.replacementHeight
    if not addon.IsNumber(height) then height = db.tall and 18 or 13 end
    return math.max(8, math.min(32, math.floor(height + 0.5)))
end

function addon.NormalizeColor(db)
    local color = type(db.barColor) == "table" and db.barColor or {}
    local defaults = {0.58, 0.2, 0.85}
    for i = 1, 3 do
        if not addon.IsNumber(color[i]) then color[i] = defaults[i] end
        color[i] = math.max(0, math.min(1, color[i]))
    end
    db.barColor = color
end

-- Resets color and heights; keeps the chosen bar mode.
function addon.ResetBarStyle(db)
    db.barColor, db.replacementHeight, db.tall = nil, nil, false
    addon.NormalizeColor(db)
    if addon.NormalizeReputationColor then
        db.reputationColorMode, db.reputationColor = nil, nil
        addon.NormalizeReputationColor(db)
    end
end

-- Suppress visual regions, leaving Blizzard's layout and visibility logic running.
-- XP and reputation bars can share a container, so a region stays hidden while
-- any active replacement owns it.
local suppressed = {}

local function ApplyAlpha(region, state)
    state.updating = true
    region:SetAlpha(next(state.owners) and 0 or state.alpha)
    state.updating = false
end

local function Suppress(binding, region)
    if not region or not region.SetAlpha or binding.nativeAlphas[region] then return end
    local state = suppressed[region]
    if not state then
        state = {alpha = region:GetAlpha(), owners = {}}
        suppressed[region] = state
        hooksecurefunc(region, "SetAlpha", function(_, alpha)
            if state.updating then return end
            state.alpha = alpha
            if next(state.owners) then ApplyAlpha(region, state) end
        end)
    end
    binding.nativeAlphas[region] = state
end

local function CreateReplacement(binding)
    local native = binding.bar
    local frame = CreateFrame("Frame", nil, binding.container or native:GetParent())
    frame:Hide()
    frame:SetPoint("BOTTOMLEFT", native, "BOTTOMLEFT")
    frame:SetPoint("BOTTOMRIGHT", native, "BOTTOMRIGHT")
    frame:SetFrameLevel(native:GetFrameLevel() + 5)
    -- The reputation replacement lets hover reach Blizzard's bar, which shows its text.
    local reputation = binding.kind == "reputation"
    frame:EnableMouse(not reputation)
    local background = frame:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints()
    background:SetColorTexture(0.04, 0.04, 0.04, 1)
    local function Fill(level)
        local fill = CreateFrame("StatusBar", nil, frame)
        fill:SetAllPoints()
        fill:SetFrameLevel(frame:GetFrameLevel() + level)
        fill:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
        fill:EnableMouse(false)
        return fill
    end
    frame.rested = Fill(1)
    frame.fill = Fill(2)
    -- Anchor the outline to the full frame, independent of XP/rested fill values.
    frame.border = {}
    for _, side in ipairs({"TOP", "BOTTOM", "LEFT", "RIGHT"}) do
        local edge = frame.fill:CreateTexture(nil, "OVERLAY")
        edge:SetColorTexture(0.65, 0.65, 0.65, 1)
        if side == "TOP" or side == "BOTTOM" then
            local offset = side == "TOP" and 1 or -1
            edge:SetPoint(side .. "LEFT", frame, side .. "LEFT", -1, offset)
            edge:SetPoint(side .. "RIGHT", frame, side .. "RIGHT", 1, offset)
            edge:SetHeight(1)
        else
            local offset = side == "LEFT" and -1 or 1
            edge:SetPoint("TOP" .. side, frame, "TOP" .. side, offset, 0)
            edge:SetPoint("BOTTOM" .. side, frame, "BOTTOM" .. side, offset, 0)
            edge:SetWidth(1)
        end
        frame.border[side] = edge
    end
    frame.text = frame.fill:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    frame.text:SetPoint("CENTER")
    frame.textBase = addon.CaptureTextBase(frame.text)
    frame.text:SetShadowColor(0, 0, 0, 0.8)
    frame.text:SetShadowOffset(1, -1)
    if not reputation then
        local hover = {bar = frame, label = frame.text}
        addon.HookXPHover(hover, function() addon.UpdateReplacement(binding, binding.settings) end)
        binding.replacementHover = hover
    end
    binding.replacementFrame = frame
    binding.nativeAlphas = {}
    Suppress(binding, native)
    Suppress(binding, binding.label)
    if binding.container and binding.container.GetRegions then
        for _, region in ipairs({binding.container:GetRegions()}) do Suppress(binding, region) end
    end
end

function addon.UpdateReplacement(binding, settings)
    binding.settings = settings
    local reputation = binding.kind == "reputation"
    local wanted = settings.replacement and (not reputation or settings.reputation)
    local combat = InCombatLockdown and InCombatLockdown()
    if wanted and not binding.replacementFrame and not combat then
        CreateReplacement(binding)
    end
    local frame = binding.replacementFrame
    if not frame then return end
    -- Defer switching modes during combat, but continue updating values and color.
    if not combat then
        binding.useReplacement = wanted
        frame:SetHeight(addon.ReplacementHeight(settings))
    end
    local data
    if reputation then data = addon.ReadReputation(binding) else data = addon.ReadXP() end
    binding.replacementActive = binding.useReplacement and binding.bar:IsShown() and data ~= nil
    for region, state in pairs(binding.nativeAlphas) do
        state.owners[binding] = binding.replacementActive or nil
        ApplyAlpha(region, state)
    end
    frame:SetShown(binding.replacementActive)
    if not binding.replacementActive then return end
    local color = settings.barColor
    if reputation and addon.ReputationBarColor then color = addon.ReputationBarColor(settings, data) end
    frame.fill:SetStatusBarColor(color[1], color[2], color[3], 1)
    frame.fill:SetMinMaxValues(0, data.maximum)
    frame.fill:SetValue(data.current)
    frame.rested:SetStatusBarColor(color[1], color[2], color[3], 0.35)
    frame.rested:SetMinMaxValues(0, data.maximum)
    frame.rested:SetValue(math.min(data.maximum, data.current + (data.rested or 0)))
    addon.ApplyTextStyle(frame.text, settings, frame.textBase)
    local hover = binding.replacementHover
    if reputation then
        frame.text:SetText(addon.StyledReputation(data, settings.customTextColor)
            or addon.ReputationText(binding.label, data, settings.customTextColor) or "")
    else
        frame.text:SetText(addon.StyledXP(data, settings.customTextColor, not settings.showRested))
    end
    local hovered
    if hover then hovered = hover.hovered else hovered = binding.hovered end
    frame.text:SetShown(not settings.mouseoverOnly or hovered == true)
    if hover and hover.hovered then addon.ShowXPTooltip(hover) end
end
