std = "lua51"
max_line_length = false
-- Library data files hold long prose; only Lua files in the add-on are checked.
exclude_files = { ".release/", "scripts/" }

-- Globals the add-on writes.
globals = {
    "BrokenCompassCampfireBridge",
    "CampfireTalesDB",
    "SLASH_CAMPFIRETALES1",
    "SLASH_CAMPFIRETALES2",
    "SlashCmdList",
    "StaticPopupDialogs",
    "UISpecialFrames",
    "BrokenCompassPhaseWindows",
    "SLASH_BCFOLKLORE1",
}

-- WoW API and other add-ons the add-on reads. Gathered from the source;
-- add new names here when the code starts using them.
read_globals = {
    "BrokenCompassQuillBridge",
    "RegisterAddonMessagePrefix", "IsAddonMessagePrefixRegistered", "SendAddonMessage",
    "C_AddOns",
    "C_ChatInfo",
    "CreateFrame",
    "DEFAULT_CHAT_FRAME",
    "GameTooltip",
    "GetAddOnMetadata",
    "GetCursorPosition",
    "GetMinimapShape",
    "GetNormalizedRealmName",
    "GetTime",
    "GetZoneText",
    "IsControlKeyDown",
    "IsInGroup",
    "IsInGuild",
    "IsInRaid",
    "IsShiftKeyDown",
    "ItemTextGetCreator",
    "ItemTextGetItem",
    "ItemTextGetPage",
    "ItemTextGetText",
    "ItemTextHasNextPage",
    "Minimap",
    "SendChatMessage",
    "StaticPopup_Show",
    "TRP3_API",
    "UIParent",
    "UnitFullName",
    "UnitIsPlayer",
    "UnitIsUnit",
    "issecretvalue",
    "time",
    "BrokenCompassConnected",
    "C_NamePlate",
    "CampfireTalesJournal",
    "ChatEdit_GetActiveWindow",
    "GetCVarBool",
    "GetCurrentKeyBoardFocus",
    "GetUnitName",
    "InCombatLockdown",
    "IsLoggedIn",
    "IsMouseButtonDown",
    "QuietHorizonRPBridge",
    "date",
}
