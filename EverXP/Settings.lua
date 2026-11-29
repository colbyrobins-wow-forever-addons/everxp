local _, addon = ...
local window
local panel, category

local function PickColor(window, key, default)
    local picker = ColorPickerFrame
    if not picker then return end
    picker:Hide()
    local db = window.getSettings()
    local original = {unpack(db[key] or default)}
    local function ApplyColor(r, g, b)
        db[key] = {r, g, b}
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

local dropdowns = 0

-- Use the modern menu dropdown when the client has it, then the classic
-- UIDropDownMenu, and finally a button that cycles through the options.
-- options() returns the current choices; lookup(key) resolves the saved one.
local function Dropdown(window, x, y, options, lookup, key, label)
    local function Selected() return lookup(window.getSettings()[key]) end
    local function Select(value)
        window.getSettings()[key] = value
        window.apply()
        window:Refresh()
    end
    if type(MenuUtil) == "table" then
        local ok, control = pcall(CreateFrame, "DropdownButton", nil, window, "WowStyle1DropdownTemplate")
        if ok and control and control.SetupMenu then
            control:SetPoint("TOPLEFT", x, y)
            control:SetWidth(180)
            control:SetupMenu(function(_, root)
                if root.SetScrollMode then root:SetScrollMode(400) end
                for _, option in ipairs(options()) do
                    root:CreateRadio(option.name, function() return Selected().key == option.key end,
                        function() Select(option.key) end)
                end
            end)
            control.update = function() control:GenerateMenu() end
            return control
        end
    end
    if type(UIDropDownMenu_Initialize) == "function" and type(UIDropDownMenu_AddButton) == "function" then
        -- Classic dropdowns look up child regions by global name.
        dropdowns = dropdowns + 1
        local control = CreateFrame("Frame", "EverXPDropdown" .. dropdowns, window, "UIDropDownMenuTemplate")
        control:SetPoint("TOPLEFT", x - 16, y + 2)
        if UIDropDownMenu_SetWidth then UIDropDownMenu_SetWidth(control, 160) end
        UIDropDownMenu_Initialize(control, function(_, level)
            for _, option in ipairs(options()) do
                local info = UIDropDownMenu_CreateInfo and UIDropDownMenu_CreateInfo() or {}
                info.text, info.value = option.name, option.key
                info.checked = Selected().key == option.key
                info.func = function() Select(option.key) end
                UIDropDownMenu_AddButton(info, level)
            end
        end)
        control.update = function()
            if UIDropDownMenu_SetText then UIDropDownMenu_SetText(control, Selected().name) end
        end
        return control
    end
    -- Left-click cycles forward, right-click backward.
    local control = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
    control:SetPoint("TOPLEFT", x, y)
    control:SetSize(190, 24)
    control:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    control:SetScript("OnClick", function(_, button)
        Select(addon.CycleTextOption(options(), Selected().key, button == "RightButton" and -1 or 1))
    end)
    control.update = function() control:SetText(label .. ": " .. Selected().name) end
    return control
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
    local function Reset(y, reset)
        local control = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
        control:SetPoint("TOPLEFT", 296, y + 4)
        control:SetSize(120, 22)
        control:SetText("Reset to default")
        control:SetScript("OnClick", function()
            reset(window.getSettings())
            window.apply()
            window:Refresh()
        end)
        return control
    end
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
    window.reputation = Check("Apply these settings to the reputation bar too", -134,
        function(db, checked) db.reputation = checked end)
    Text("Bar appearance", -186, "GameFontNormal")
    window.resetBar = Reset(-186, addon.ResetBarStyle)
    window.tall = Check("Use a taller default XP bar", -208, function(db, checked) db.tall = checked end)
    window.defaultBar = Check("Use Blizzard's default bar", -246, function(db) db.replacement = false end)
    window.replacement = Check("Use a solid replacement bar", -278, function(db) db.replacement = true end)
    window.color = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
    window.color:SetPoint("TOPLEFT", 24, -318)
    window.color:SetSize(190, 24)
    window.color:SetText("Choose replacement color")
    window.color:SetScript("OnClick", function() PickColor(window, "barColor", {0.58, 0.2, 0.85}) end)
    window.swatch = window.color:CreateTexture(nil, "OVERLAY")
    window.swatch:SetPoint("LEFT", window.color, "RIGHT", 12, 0)
    window.swatch:SetSize(24, 24)
    Text("The lighter area previews rested XP in your chosen color.", -358)
    window.heightLabel = Text("", -390, "GameFontNormal")
    window.height = CreateFrame("Slider", nil, window, "OptionsSliderTemplate")
    window.height:SetPoint("TOPLEFT", 28, -418)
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
    Text("XP text appearance", -468, "GameFontNormal")
    window.resetText = Reset(-468, addon.ResetTextStyle)
    local function Caption(text, x)
        local caption = window:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        caption:SetPoint("TOPLEFT", x, -492)
        caption:SetText(text)
    end
    Caption("Font", 24)
    Caption("Outline", 226)
    window.font = Dropdown(window, 24, -508, addon.TextFonts, addon.FontOption, "textFont", "Font")
    window.outline = Dropdown(window, 226, -508, function() return addon.TEXT_OUTLINES end,
        function(value) return addon.TextOption(addon.TEXT_OUTLINES, value) end, "textOutline", "Outline")
    window.sizeLabel = Text("", -548, "GameFontNormal")
    window.size = CreateFrame("Slider", nil, window, "OptionsSliderTemplate")
    window.size:SetPoint("TOPLEFT", 28, -576)
    window.size:SetSize(340, 16)
    window.size:SetMinMaxValues(addon.TEXT_SIZE_MIN, addon.TEXT_SIZE_MAX)
    window.size:SetValueStep(1)
    window.size:SetObeyStepOnDrag(true)
    window.size.Low:SetText(addon.TEXT_SIZE_MIN .. " pt")
    window.size.High:SetText(addon.TEXT_SIZE_MAX .. " pt")
    window.size:SetScript("OnValueChanged", function(_, value)
        if window.refreshing then return end
        window.getSettings().textSize = addon.TextSize(value)
        window.apply()
        window:Refresh()
    end)
    window.customColor = Check("Custom text color", -614, function(db, checked) db.customTextColor = checked end)
    window.textColor = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
    window.textColor:SetPoint("TOPLEFT", 226, -616)
    window.textColor:SetSize(150, 24)
    window.textColor:SetText("Choose text color")
    window.textColor:SetScript("OnClick", function() PickColor(window, "textColor", {1, 1, 1}) end)
    window.textSwatch = window.textColor:CreateTexture(nil, "OVERLAY")
    window.textSwatch:SetPoint("LEFT", window.textColor, "RIGHT", 12, 0)
    window.textSwatch:SetSize(24, 24)
    window.notice = Text("", -656)
    function window:Refresh()
        local db = self.getSettings()
        self.font.update()
        self.outline.update()
        local size = addon.TextSize(db.textSize)
        self.sizeLabel:SetText("Text size: " .. size .. " pt")
        self.refreshing = true
        self.size:SetValue(size)
        self.refreshing = false
        self.customColor:SetChecked(db.customTextColor == true)
        local textColor = db.textColor or {1, 1, 1}
        self.textSwatch:SetColorTexture(textColor[1], textColor[2], textColor[3], 1)
        self.textColor:SetEnabled(db.customTextColor == true and ColorPickerFrame ~= nil)
        self.always:SetChecked(not db.mouseoverOnly)
        self.mouseover:SetChecked(db.mouseoverOnly)
        self.reputation:SetChecked(db.reputation == true)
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
        window:SetSize(440, 692)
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
