local addon = {}
assert(loadfile("EverXP/XPText.lua"))("EverXP", addon)
assert(loadfile("EverXP/Reputation.lua"))("EverXP", addon)
assert(loadfile("EverXP/TextStyle.lua"))("EverXP", addon)
assert(loadfile("EverXP/Replacement.lua"))("EverXP", addon)
local combat = false
InCombatLockdown = function() return combat end
UIParent = {}
UISpecialFrames = {}
local methods = {}
function methods:SetValue(value)
    self.value = value
    if self.scripts.OnValueChanged then self.scripts.OnValueChanged(self, value) end
end
function methods:SetEnabled(value) self.enabled = value end
function methods:SetScrollChild(child) self.child = child end
function methods:SetColorTexture(...) self.color = {...} end
function methods:SetText(text) self.text = text end
function methods:SetChecked(checked) self.checked = checked end
function methods:GetChecked() return self.checked end
function methods:SetScript(event, callback) self.scripts[event] = callback end
function methods:Show()
    self.shown = true
    if self.scripts.OnShow then self.scripts.OnShow(self) end
end
function methods:IsShown() return self.shown end
function methods:Hide() self.shown = false end
for _, name in ipairs({"SetSize", "SetPoint", "SetFrameStrata", "SetClampedToScreen",
    "SetMovable", "EnableMouse", "RegisterForDrag", "StartMoving", "StopMovingOrSizing",
    "SetWidth", "SetJustifyH", "RegisterEvent", "SetMinMaxValues", "SetValueStep", "SetObeyStepOnDrag", "RegisterForClicks"}) do methods[name] = function() end end
local function Widget()
    return setmetatable({scripts = {}}, {__index = methods})
end
function methods:CreateFontString() return Widget() end
function methods:CreateTexture() return Widget() end
CreateFrame = function(_, _, _, template)
    local frame = Widget()
    frame.template = template
    frame.Text, frame.TitleText = Widget(), Widget()
    frame.Low, frame.High = Widget(), Widget()
    return frame
end
assert(loadfile("EverXP/Settings.lua"))("EverXP", addon)
local db = {mouseoverOnly = false, tall = false}
local applied = 0
local function GetSettings() return db end
local function Apply() applied = applied + 1 end
local window = addon.OpenSettings(GetSettings, Apply)
assert(window.TitleText.text == "EverXP", "Show the renamed addon title")
assert(window.scroll and window.scroll.child == window.content and window.layoutOffset == 40,
    "Controls scroll inside the window when the client has a scroll frame")
assert(window.shown and window.always.checked and not window.mouseover.checked)
for _, key in ipairs({"always", "mouseover", "defaultBar", "replacement", "tall"}) do
    assert(window[key].template == "UICheckButtonTemplate", "Options use checkboxes: " .. key)
end
assert(window.always.Text.text == "Always show" and window.mouseover.Text.text == "On mouseover"
    and window.replacement.Text.text == "Replacement", "Pick-one rows use short option labels")
assert(#UISpecialFrames == 1 and UISpecialFrames[1] == "EverXPSettingsWindow")
window.mouseover.scripts.OnClick(window.mouseover)
assert(db.mouseoverOnly and window.mouseover.checked and not window.always.checked)
window.mouseover.checked = false
window.mouseover.scripts.OnClick(window.mouseover)
assert(window.mouseover.checked, "Selected visibility option cannot be unchecked into no selection")
window.always.scripts.OnClick(window.always)
assert(not db.mouseoverOnly and window.always.checked and not window.mouseover.checked)
combat = true
window.tall.checked = true
window.tall.scripts.OnClick(window.tall)
assert(db.tall and window.notice.text:find("after combat", 1, true))
combat = false
window.scripts.OnEvent(window)
assert(window.notice.text:find("immediately", 1, true))
assert(applied == 4, "Each click applies preferences once")
assert(not window.showRested.checked, "Rested text is off by default")
window.showRested.checked = true
window.showRested.scripts.OnClick(window.showRested)
assert(db.showRested == true and window.showRested.checked and applied == 5, "Rested option saves and applies")
applied = 4
assert(not window.reputation.checked, "Reputation styling is off by default")
window.reputation.checked = true
window.reputation.scripts.OnClick(window.reputation)
assert(db.reputation == true and window.reputation.checked and applied == 5, "Reputation option saves and applies")
assert(window.repColorMode.text:find("Standing color", 1, true), "Standing color is the default mode")
assert(not window.repColor.enabled, "Custom color button waits for custom mode")
window.repColorMode.scripts.OnClick(window.repColorMode, "LeftButton")
assert(db.reputationColorMode == "xp" and window.repColorMode.text:find("Same as XP bar", 1, true))
window.repColorMode.scripts.OnClick(window.repColorMode, "LeftButton")
assert(db.reputationColorMode == "custom" and not window.repColor.enabled, "Needs replacement mode")
db.replacement = true
window:Refresh()
assert(window.repColor.enabled == false, "No color picker in this client stub")
ColorPickerFrame = {}
window:Refresh()
assert(window.repColor.enabled, "Custom mode with replacement enables the color button")
ColorPickerFrame = nil
db = {mouseoverOnly = true, tall = false}
local reopened = addon.OpenSettings(GetSettings, Apply)
assert(reopened == window and #UISpecialFrames == 1, "Reopen reuses window and Escape registration")
assert(window.mouseover.checked and not window.tall.checked, "Reopen reflects current saved preferences")
io.write("EverXP settings tests passed.\n")

-- Without a scroll frame template the controls sit directly on the frame.
methods.SetScrollChild = nil

local function CheckMenu(modern)
    local menuAddon = setmetatable({}, {__index = addon})
    local registered, opened, count
    count = 0
    Settings, InterfaceOptions_AddCategory, InterfaceOptionsFrame_OpenToCategory = nil, nil, nil
    if modern then
        Settings = {
            RegisterCanvasLayoutCategory = function(frame, name)
                assert(name == "EverXP" and frame.name == name)
                registered = frame
                return {GetID = function() return 42 end}
            end,
            RegisterAddOnCategory = function() count = count + 1 end,
            OpenToCategory = function(id) opened = id end,
        }
    else
        InterfaceOptions_AddCategory = function(frame)
            registered = frame
            count = count + 1
        end
        InterfaceOptionsFrame_OpenToCategory = function(frame) opened = frame end
    end
    assert(loadfile("EverXP/Settings.lua"))("EverXP", menuAddon)
    local menu = menuAddon.RegisterSettings(GetSettings, Apply)
    assert(menu == registered and not menu:IsShown(), "Register without opening settings")
    assert(menu.content == nil and menu.layoutOffset == 0, "No scroll template: controls stay on the panel")
    assert(menuAddon.RegisterSettings(GetSettings, Apply) == menu and count == 1,
        "Repeated addon events must not duplicate the menu")
    menu:Show()
    assert(menu.mouseover.checked == db.mouseoverOnly and menu.tall.checked == db.tall)
    local previous = applied
    menu.always.scripts.OnClick(menu.always)
    assert(not db.mouseoverOnly and applied == previous + 1, "Menu applies preferences directly")
    db.mouseoverOnly = true
    menu:Show()
    assert(menu.mouseover.checked, "Reopening reflects current preferences")
    menuAddon.OpenSettings(GetSettings, Apply)
    assert(opened == (modern and 42 or menu), "Shortcut opens the registered menu")
end
CheckMenu(true)
CheckMenu(false)
Settings, InterfaceOptions_AddCategory, InterfaceOptionsFrame_OpenToCategory = nil, nil, nil
local delayedAddon = setmetatable({}, {__index = addon})
assert(loadfile("EverXP/Settings.lua"))("EverXP", delayedAddon)
assert(delayedAddon.RegisterSettings(GetSettings, Apply) == nil, "Unavailable options API is safe")
InterfaceOptions_AddCategory = function() end
assert(delayedAddon.RegisterSettings(GetSettings, Apply), "Retry when options API becomes available")
io.write("EverXP options menu tests passed.\n")

-- Color previews save immediately and cancel restores the opening color.
db.barColor = {0.3, 0.4, 0.5}
ColorPickerFrame = {Hide = function() end,
    GetColorRGB = function() return 0.8, 0.1, 0.2 end,
    SetupColorPickerAndShow = function(self, info) self.info = info end}
window.replacement.scripts.OnClick(window.replacement)
assert(db.replacement and window.color.enabled)
window.color.scripts.OnClick()
ColorPickerFrame.info.swatchFunc()
assert(db.barColor[1] == 0.8 and window.swatch.color[1] == 0.8)
ColorPickerFrame.info.cancelFunc()
assert(db.barColor[1] == 0.3)
window.defaultBar.scripts.OnClick(window.defaultBar)
assert(not db.replacement and not window.color.enabled)
ColorPickerFrame.SetupColorPickerAndShow = nil
ColorPickerFrame.SetColorRGB = function() end
ColorPickerFrame.Show = function() end
window.color.scripts.OnClick()
ColorPickerFrame.func()
assert(db.barColor[1] == 0.8)
ColorPickerFrame.cancelFunc()
assert(db.barColor[1] == 0.3)

local previous = applied
window.height:SetValue(28)
assert(db.replacementHeight == 28 and applied == previous + 1)
assert(window.heightLabel.text:find("28 px", 1, true))
window.height:SetValue(100)
assert(db.replacementHeight == 32)
window.height:SetValue(1)
assert(db.replacementHeight == 8)

-- Text appearance: font/outline cycle, size clamps, custom color previews.
addon.NormalizeTextStyle(db)
window:Refresh()
assert(window.font.text == "Font: Game default" and window.outline.text == "Outline: Thin")
assert(window.sizeLabel.text == "Text size: 12 pt" and not window.textColor.enabled)
previous = applied
window.font.scripts.OnClick(window.font, "LeftButton")
assert(db.textFont == "friz" and window.font.text == "Font: Friz Quadrata" and applied == previous + 1)
window.font.scripts.OnClick(window.font, "RightButton")
window.font.scripts.OnClick(window.font, "RightButton")
assert(db.textFont == addon.TEXT_FONTS[#addon.TEXT_FONTS].key, "Right-click cycles backward")
window.outline.scripts.OnClick(window.outline, "LeftButton")
assert(db.textOutline == "THICKOUTLINE" and window.outline.text == "Outline: Thick")
window.size:SetValue(18)
assert(db.textSize == 18 and window.sizeLabel.text == "Text size: 18 pt")
window.size:SetValue(100)
assert(db.textSize == 24)
window.customColor.checked = true
window.customColor.scripts.OnClick(window.customColor)
assert(db.customTextColor and window.textColor.enabled)
ColorPickerFrame.SetupColorPickerAndShow = function(self, info) self.info = info end
window.textColor.scripts.OnClick()
ColorPickerFrame.info.swatchFunc()
assert(db.textColor[1] == 0.8 and window.textSwatch.color[1] == 0.8)
ColorPickerFrame.info.cancelFunc()
assert(db.textColor[1] == 1 and db.barColor[1] == 0.3, "Cancel restores only the text color")
previous = applied
window.resetText.scripts.OnClick()
assert(db.textFont == "default" and db.textOutline == "OUTLINE" and db.textSize == 12)
assert(not db.customTextColor and not window.customColor.checked and applied == previous + 1)
assert(window.font.text == "Font: Game default" and window.sizeLabel.text == "Text size: 12 pt")
db.replacementHeight, db.tall = 28, true
window.resetBar.scripts.OnClick()
assert(db.barColor[1] == 0.58 and db.replacementHeight == nil and not db.tall)
assert(window.heightLabel.text:find("13 px", 1, true) and window.swatch.color[1] == 0.58)
io.write("EverXP text settings tests passed.\n")

-- Dropdown menus: modern menu API first, then classic UIDropDownMenu.
local function DropdownPanel()
    local dropdownAddon = setmetatable({}, {__index = addon})
    Settings, InterfaceOptionsFrame_OpenToCategory = nil, nil
    InterfaceOptions_AddCategory = function() end
    assert(loadfile("EverXP/Settings.lua"))("EverXP", dropdownAddon)
    local menu = dropdownAddon.RegisterSettings(GetSettings, Apply)
    menu:Show()
    return menu
end
db.textFont, db.textOutline = "default", "OUTLINE"
local baseCreateFrame = CreateFrame
MenuUtil = {}
CreateFrame = function(kind, ...)
    local frame = baseCreateFrame(kind, ...)
    if kind == "DropdownButton" then
        frame.generated = 0
        function frame:SetupMenu(generator) self.generator = generator end
        function frame:GenerateMenu() self.generated = self.generated + 1 end
    end
    return frame
end
local menu = DropdownPanel()
local radios = {}
menu.font.generator(menu.font, {CreateRadio = function(_, text, isSelected, select)
    radios[#radios + 1] = {text = text, isSelected = isSelected, select = select}
end})
assert(#radios == #addon.TEXT_FONTS and radios[1].text == "Game default" and radios[1].isSelected())
assert(menu.font.generated > 0, "Refresh syncs the dropdown selection")
previous = applied
radios[3].select()
assert(db.textFont == "arial" and radios[3].isSelected() and not radios[1].isSelected())
assert(applied == previous + 1)

MenuUtil = nil
CreateFrame = baseCreateFrame
local initializers, buttons, labels = {}, {}, {}
UIDropDownMenu_Initialize = function(frame, init) initializers[frame] = init end
UIDropDownMenu_AddButton = function(info) buttons[#buttons + 1] = info end
UIDropDownMenu_SetText = function(frame, text) labels[frame] = text end
menu = DropdownPanel()
assert(labels[menu.font] == "Arial Narrow" and labels[menu.outline] == "Thin")
initializers[menu.outline](menu.outline, 1)
assert(#buttons == #addon.TEXT_OUTLINES and buttons[2].checked and not buttons[1].checked)
buttons[3].func()
assert(db.textOutline == "THICKOUTLINE" and labels[menu.outline] == "Thick")
UIDropDownMenu_Initialize, UIDropDownMenu_AddButton, UIDropDownMenu_SetText = nil, nil, nil
io.write("EverXP text dropdown tests passed.\n")
