-- Lint addon code; tests intentionally stub the client API.
std = "lua51"
max_line_length = false
ignore = { "212/self", "431" }
globals = { "EverXPDB", "SLASH_EVERXP1", "SlashCmdList", "UISpecialFrames", "ColorPickerFrame" }
read_globals = {
    "CreateFrame", "GameTooltip", "hooksecurefunc", "InCombatLockdown",
    "StatusTrackingBarInfo", "StatusTrackingBarManager", "MainMenuExpBar",
    "MainMenuBarExpText", "DEFAULT_CHAT_FRAME", "UnitXP", "UnitXPMax",
    "C_AddOns", "UnitLevel", "GetXPExhaustion", "GameTooltip_SetDefaultAnchor",
    "Settings", "InterfaceOptionsFrame_OpenToCategory",
    "UIParent", "InterfaceOptions_AddCategory", "issecretvalue",
    "COMBATLOG_XPGAIN_FIRSTPERSON", "LibStub", "MenuUtil", "UIDropDownMenu_Initialize",
    "UIDropDownMenu_AddButton", "UIDropDownMenu_CreateInfo", "UIDropDownMenu_SetWidth",
    "UIDropDownMenu_SetText", "C_Reputation", "GetWatchedFactionInfo", "ReputationWatchBar",
    "ReputationWatchStatusBarText", "FACTION_BAR_COLORS",
}
