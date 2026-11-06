local addon = {}
assert(loadfile("EverXP/XPText.lua"))("EverXP", addon)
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
    "SetWidth", "SetJustifyH", "RegisterEvent", "SetMinMaxValues", "SetValueStep", "SetObeyStepOnDrag"}) do methods[name] = function() end end
local function Widget()
    return setmetatable({scripts = {}}, {__index = methods})
end
function methods:CreateFontString() return Widget() end
function methods:CreateTexture() return Widget() end
CreateFrame = function()
    local frame = Widget()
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
assert(window.shown and window.always.checked and not window.mouseover.checked)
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
db = {mouseoverOnly = true, tall = false}
local reopened = addon.OpenSettings(GetSettings, Apply)
assert(reopened == window and #UISpecialFrames == 1, "Reopen reuses window and Escape registration")
assert(window.mouseover.checked and not window.tall.checked, "Reopen reflects current saved preferences")
io.write("EverXP settings tests passed.\n")

local function CheckMenu(modern)
    local menuAddon = {ReplacementHeight = addon.ReplacementHeight}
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
local delayedAddon = {ReplacementHeight = addon.ReplacementHeight}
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
