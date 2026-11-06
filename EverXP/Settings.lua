local _, addon = ...
local window
local panel, category

local function PickColor(window)
    local picker = ColorPickerFrame
    if not picker then return end
    picker:Hide()
    local db = window.getSettings()
    local original = {unpack(db.barColor)}
    local function ApplyColor(r, g, b)
        db.barColor = {r, g, b}
        window.apply()
        window:Refresh()
    end
    local info = {r = original[1], g = original[2], b = original[3], hasOpacity = false,
        swatchFunc = function() ApplyColor(picker:GetColorRGB()) end,
        cancelFunc = function() ApplyColor(unpack(original)) end}
    if picker.SetupColorPickerAndShow then
        picker:SetupColorPickerAndShow(info)
    else
        picker.func = nil
        picker.hasOpacity = false
        picker:SetColorRGB(info.r, info.g, info.b)
        picker.func, picker.cancelFunc = info.swatchFunc, info.cancelFunc
        picker:Show()
    end
end

local function BuildControls(window)
    local function Text(text, y, font)
        local label = window:CreateFontString(nil, "OVERLAY", font or "GameFontHighlightSmall")
        label:SetPoint("TOPLEFT", 24, y)
        label:SetWidth(392)
        label:SetJustifyH("LEFT")
        label:SetText(text)
        return label
    end
    Text("XP text visibility", -48, "GameFontNormal")
    local function Check(text, y, change)
        local control = CreateFrame("CheckButton", nil, window, "UICheckButtonTemplate")
        control:SetPoint("TOPLEFT", 20, y)
        control.Text:SetText(text)
        control:SetScript("OnClick", function(self)
            change(window.getSettings(), self:GetChecked() == true)
            window.apply()
            window:Refresh()
        end)
        return control
    end
    window.always = Check("Always show XP text", -70, function(db) db.mouseoverOnly = false end)
    window.mouseover = Check("Show XP text only on mouseover", -102, function(db) db.mouseoverOnly = true end)
    Text("Bar appearance", -154, "GameFontNormal")
    window.tall = Check("Use a taller default XP bar", -176, function(db, checked) db.tall = checked end)
    window.defaultBar = Check("Use Blizzard's default bar", -214, function(db) db.replacement = false end)
    window.replacement = Check("Use a solid replacement bar", -246, function(db) db.replacement = true end)
    window.color = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
    window.color:SetPoint("TOPLEFT", 24, -286)
    window.color:SetSize(190, 24)
    window.color:SetText("Choose replacement color")
    window.color:SetScript("OnClick", function() PickColor(window) end)
    window.swatch = window.color:CreateTexture(nil, "OVERLAY")
    window.swatch:SetPoint("LEFT", window.color, "RIGHT", 12, 0)
    window.swatch:SetSize(24, 24)
    Text("The lighter area previews rested XP in your chosen color.", -326)
    window.heightLabel = Text("", -358, "GameFontNormal")
    window.height = CreateFrame("Slider", nil, window, "OptionsSliderTemplate")
    window.height:SetPoint("TOPLEFT", 28, -386)
    window.height:SetSize(340, 16)
    window.height:SetMinMaxValues(8, 32)
    window.height:SetValueStep(1)
    window.height:SetObeyStepOnDrag(true)
    window.height.Low:SetText("8 px")
    window.height.High:SetText("32 px (maximum)")
    window.height:SetScript("OnValueChanged", function(_, value)
        if window.refreshing then return end
        local db = window.getSettings()
        db.replacementHeight = math.max(8, math.min(32, math.floor(value + 0.5)))
        window.apply()
        window:Refresh()
    end)
    window.notice = Text("", -432)
    function window:Refresh()
        local db = self.getSettings()
        self.always:SetChecked(not db.mouseoverOnly)
        self.mouseover:SetChecked(db.mouseoverOnly)
        self.tall:SetChecked(db.tall)
        self.defaultBar:SetChecked(not db.replacement)
        self.replacement:SetChecked(db.replacement)
        local color = db.barColor or {0.58, 0.2, 0.85}
        self.swatch:SetColorTexture(color[1], color[2], color[3], 1)
        self.color:SetEnabled(db.replacement and ColorPickerFrame ~= nil)
        local height = addon.ReplacementHeight(db)
        self.heightLabel:SetText("Replacement bar height: " .. height .. " px")
        self.refreshing = true
        self.height:SetValue(height)
        self.refreshing = false
        self.height:SetEnabled(db.replacement == true)
        self.notice:SetText(InCombatLockdown and InCombatLockdown()
            and "Saved. Bar mode and height changes apply after combat." or "Changes apply immediately and are saved automatically.")
    end
    window:SetScript("OnShow", function(self) self:Refresh() end)
    window:RegisterEvent("PLAYER_REGEN_ENABLED")
    window:RegisterEvent("PLAYER_REGEN_DISABLED")
    window:SetScript("OnEvent", function(self) if self:IsShown() then self:Refresh() end end)
end

function addon.OpenSettings(getSettings, apply)
    addon.RegisterSettings(getSettings, apply)
    if category and Settings and type(Settings.OpenToCategory) == "function" then
        Settings.OpenToCategory(category:GetID())
        return panel
    elseif panel and type(InterfaceOptionsFrame_OpenToCategory) == "function" then
        InterfaceOptionsFrame_OpenToCategory(panel)
        return panel
    end
    if not window then
        window = CreateFrame("Frame", "EverXPSettingsWindow", UIParent, "BasicFrameTemplateWithInset")
        window:SetSize(440, 480)
        window:SetPoint("CENTER")
        window:SetFrameStrata("DIALOG")
        window:SetClampedToScreen(true)
        window:SetMovable(true)
        window:EnableMouse(true)
        window:RegisterForDrag("LeftButton")
        window:SetScript("OnDragStart", window.StartMoving)
        window:SetScript("OnDragStop", window.StopMovingOrSizing)
        window.TitleText:SetText("EverXP")
        UISpecialFrames[#UISpecialFrames + 1] = "EverXPSettingsWindow"

        BuildControls(window)
    end
    window.getSettings, window.apply = getSettings, apply
    window:Refresh()
    window:Show()
    return window
end

function addon.RegisterSettings(getSettings, apply)
    if panel then return panel end
    local modern = Settings and type(Settings.RegisterCanvasLayoutCategory) == "function"
        and type(Settings.RegisterAddOnCategory) == "function"
    if not modern and type(InterfaceOptions_AddCategory) ~= "function" then return end
    panel = CreateFrame("Frame")
    panel.name = "EverXP"
    panel.getSettings, panel.apply = getSettings, apply
    panel:Hide()
    local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 24, -16)
    title:SetText("EverXP")
    BuildControls(panel)
    if modern then
        category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
        Settings.RegisterAddOnCategory(category)
    else
        InterfaceOptions_AddCategory(panel)
    end
    return panel
end
