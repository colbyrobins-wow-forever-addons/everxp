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
end

-- Suppress visual regions, leaving Blizzard's layout and visibility logic running.
local function Suppress(binding, region)
    if not region or not region.SetAlpha or binding.nativeAlphas[region] then return end
    local state = {alpha = region:GetAlpha()}
    binding.nativeAlphas[region] = state
    hooksecurefunc(region, "SetAlpha", function(_, alpha)
        if state.updating then return end
        state.alpha = alpha
        if binding.replacementActive then
            state.updating = true
            region:SetAlpha(0)
            state.updating = false
        end
    end)
end

local function CreateReplacement(binding)
    local native = binding.bar
    local frame = CreateFrame("Frame", nil, binding.container or native:GetParent())
    frame:Hide()
    frame:SetPoint("BOTTOMLEFT", native, "BOTTOMLEFT")
    frame:SetPoint("BOTTOMRIGHT", native, "BOTTOMRIGHT")
    frame:SetFrameLevel(native:GetFrameLevel() + 5)
    frame:EnableMouse(true)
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
    local hover = {bar = frame, label = frame.text}
    addon.HookXPHover(hover, function() addon.UpdateReplacement(binding, binding.settings) end)
    binding.replacementFrame, binding.replacementHover = frame, hover
    binding.nativeAlphas = {}
    Suppress(binding, native)
    Suppress(binding, binding.label)
    if binding.container and binding.container.GetRegions then
        for _, region in ipairs({binding.container:GetRegions()}) do Suppress(binding, region) end
    end
end

function addon.UpdateReplacement(binding, settings)
    binding.settings = settings
    local combat = InCombatLockdown and InCombatLockdown()
    if settings.replacement and not binding.replacementFrame and not combat then
        CreateReplacement(binding)
    end
    local frame = binding.replacementFrame
    if not frame then return end
    -- Defer switching modes during combat, but continue updating XP and color.
    if not combat then
        binding.useReplacement = settings.replacement
        frame:SetHeight(addon.ReplacementHeight(settings))
    end
    local data = addon.ReadXP()
    binding.replacementActive = binding.useReplacement and binding.bar:IsShown() and data ~= nil
    for region, state in pairs(binding.nativeAlphas) do
        state.updating = true
        region:SetAlpha(binding.replacementActive and 0 or state.alpha)
        state.updating = false
    end
    frame:SetShown(binding.replacementActive)
    if not binding.replacementActive then return end
    local color = settings.barColor
    frame.fill:SetStatusBarColor(color[1], color[2], color[3], 1)
    frame.fill:SetMinMaxValues(0, data.maximum)
    frame.fill:SetValue(data.current)
    frame.rested:SetStatusBarColor(color[1], color[2], color[3], 0.35)
    frame.rested:SetMinMaxValues(0, data.maximum)
    frame.rested:SetValue(math.min(data.maximum, data.current + (data.rested or 0)))
    addon.ApplyTextStyle(frame.text, settings, frame.textBase)
    frame.text:SetText(addon.StyledXP(data, settings.customTextColor))
    frame.text:SetShown(not settings.mouseoverOnly or binding.replacementHover.hovered)
    if binding.replacementHover.hovered then addon.ShowXPTooltip(binding.replacementHover) end
end
