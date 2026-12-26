if GetLocale() ~= "zhCN" then return end
if not ForeverRaidReminderChineseActive and AddonDebugBoardLog then
    AddonDebugBoardLog("MyCNLocale_ForeverRaidReminder", "简中加载清单未生效，请核对受支持的主插件版本。")
end
