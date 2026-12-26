local _, ns = ...
if not ns.FRRChinese then return end

local title = "无限团本提醒"
local hooked = setmetatable({}, { __mode = "k" })
local secret = issecretvalue

local function LocalizeSetText(font, translate)
    if not font or hooked[font] then return end
    hooked[font] = true
    local function Apply(self, value)
        if (secret and secret(value)) or type(value) ~= "string" then return end
        local translated = translate(value)
        if translated ~= value then self:SetText(translated) end
    end
    hooksecurefunc(font, "SetText", Apply)
    Apply(font, font:GetText())
end

local baseText = ns.UI.Text
function ns.UI.Text(parent, label, ...)
    if label == "Forever Raid Reminder" then label = title end
    if label == "OK" then label = "确定" end
    local font = baseText(parent, label, ...)
    if parent.title and parent.title:GetText() == "为什么没有提醒？" then
        LocalizeSetText(font, function(value)
            return (value:gsub("^|cff40ff40%[ok%]|r", "|cff40ff40[通过]|r"))
        end)
    end
    return font
end

function ns.Print(message)
    print("|cffffd100" .. title .. "|r：" .. message)
end

local tagStates = { missing = "缺少", expiring = "将到期", low = "库存低" }
local tagKinds = { flask = "合剂", elixir = "药剂", food = "食物", weapon = "武器",
    scroll = "卷轴", potion = "药水", rune = "符文" }
local originalTag = ns.Logic.Tag
function ns.Logic.Tag(entry)
    local _, state = originalTag(entry)
    local category = not entry.custom and entry.slot and entry.slot.cat
    return tagStates[state] .. "\n" .. (tagKinds[category] or "增益"), state
end

local originalFmt = ns.CharPanel.Fmt
local function LocalizeTime(text)
    text = text:gsub("(%d+)h (%d+)m", "%1 小时 %2 分")
    return (text:gsub("(%d+)m(|r)$", "%1分%2"))
end
function ns.CharPanel.Fmt(seconds)
    return LocalizeTime(originalFmt(seconds))
end

local welcome = ns.Welcome
welcome.TEXT.zhCN = [[用 /frr 打开购物清单，按职责查看该带的合剂、药剂、食物、武器油和药水。清单显示背包数量和计划数量，低等级同类物品也会计入。

打开角色面板，下方会显示「我的团本增益」。绿色表示已生效，黄色表示即将到期，红色表示缺少。图标角上的数字是背包数量。脱战后点击一项可使用背包里合适的物品。

想在屏幕上常驻提醒，可在「外观」里启用图标条。这里也能测试、移动、缩放，并调整到期提醒。

用 /frr raid 或右键小地图按钮打开团队检查。点列标题可查看谁缺少增益。就位确认、开怪倒计时和团队报告都由你手动点击。]]
function welcome.LangFor()
    return "zhCN"
end
hooksecurefunc(welcome, "Show", function(version)
    local frame = _G.ForeverRaidReminderWelcome
    if frame and frame.title then frame.title:SetText(title .. " " .. (version or "")) end
end)

local function LocalizeTooltipTitle(tooltip)
    local name = tooltip and tooltip:GetName()
    local line = name and _G[name .. "TextLeft1"]
    if line and line:GetText() == "Forever Raid Reminder" then line:SetText(title) end
end

hooksecurefunc(ns.Minimap, "Create", function()
    local broker = LibStub and LibStub("LibDataBroker-1.1", true)
    local icon = broker and broker:GetDataObjectByName("ForeverRaidReminder")
    if icon and not hooked[icon] then
        hooked[icon] = true
        icon.text = title
        local onTooltip = icon.OnTooltipShow
        icon.OnTooltipShow = function(tooltip, ...)
            onTooltip(tooltip, ...)
            LocalizeTooltipTitle(tooltip)
        end
    end
end)

local function LocalizeSpellFallback(text)
    return (text:gsub("^Spell (%d+)$", "法术 %1"))
end

local function AttachCharacterPanel()
    local panel = _G.ForeverRaidReminderCharPanel
    if not panel then return end
    for _, child in ipairs({ panel:GetChildren() }) do
        if child.time then
            LocalizeSetText(child.time, LocalizeTime)
            LocalizeSetText(child.name, LocalizeSpellFallback)
        end
        if child.GetNormalTexture and child:GetNormalTexture() and not hooked[child] and child:GetScript("OnEnter") then
            hooked[child] = true
            child:HookScript("OnEnter", function(frame)
                if GameTooltip:GetOwner() == frame then LocalizeTooltipTitle(GameTooltip) end
            end)
        end
    end
end
hooksecurefunc(ns.CharPanel, "Apply", AttachCharacterPanel)
hooksecurefunc(ns.CharPanel, "Update", AttachCharacterPanel)

local function AttachReminder()
    local frame = _G.ForeverRaidReminderReminder
    if not frame or InCombatLockdown() then return end
    for _, button in ipairs({ frame:GetChildren() }) do
        LocalizeSetText(button.timer, LocalizeTime)
        if type(button.name) == "string" then button.name = LocalizeSpellFallback(button.name) end
    end
end
for _, method in ipairs({ "Show", "SetTest", "SetMovable" }) do
    hooksecurefunc(ns.Reminder, method, AttachReminder)
end

local function LocalizeAFK(text)
    return (text:gsub(" |cff999999AFK|r$", " |cff999999暂离|r"))
end
hooksecurefunc(ns.Raid, "Open", function()
    local frame = _G.ForeverRaidReminderRaid
    if not frame then return end
    for _, row in ipairs({ frame:GetChildren() }) do
        if row.cells then LocalizeSetText(row.name, LocalizeAFK) end
    end
end)

local originalSlash = SlashCmdList.FOREVERRAIDREMINDER
SlashCmdList.FOREVERRAIDREMINDER = function(message)
    if (message or ""):lower():match("^%s*(%S*)") == "help" then
        ns.Print("/frr 打开设置 · /frr raid 团队检查 · /frr check 检查自己 · /frr info 使用说明")
        ns.Print("/frr move 移动提醒条 · /frr test 预览 · /frr snooze 暂停或恢复 · /frr reset 重置位置 · /frr minimap 重置小地图按钮")
    else
        originalSlash(message)
    end
end

_G.ForeverRaidReminderChineseActive = true
