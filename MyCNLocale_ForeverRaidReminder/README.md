# 无限团本提醒简中补丁

`MyCNLocale_ForeverRaidReminder` 与 `ForeverRaidReminder` 分开安装。补丁提供简中界面、就位提示和团队报告，保留主插件的消耗品统计。输入 `/frr` 打开设置和购物清单，输入 `/frr raid` 打开团队检查。

已验证主插件 2.10.4。主插件的翻译函数在插件内部，因此要用本地 `ForeverRaidReminder_Forever.toc` 将补丁接入原版加载顺序。该文件由 `install_bridge.py` 生成，翻译代码保存在独立目录。游戏插件列表可单独关闭「无限团本提醒 · 简体中文」。

## 安装简中

1. 从 [Corny Flakes 的发布页](https://www.curseforge.com/wow/addons/forever-raid-reminder/files/10329923) 安装 Forever Raid Reminder 2.10.4。
2. 将 ZIP 解压，把 `MyCNLocale_ForeverRaidReminder` 整个目录放入无限客户端的 `Interface/AddOns`。本包为单独的简中补丁，主插件需另行安装。
3. 使用 Python 3 运行补丁目录里的脚本。将 `<无限客户端目录>` 换成包含 `Interface` 的目录，常见名称是 `_forever_`。

```sh
python3 "<无限客户端目录>/Interface/AddOns/MyCNLocale_ForeverRaidReminder/install_bridge.py" --game "<无限客户端目录>"
```

Windows 的 Python Launcher 可用 `py -3` 替代 `python3`。重新进入角色后，输入 `/frr` 或 `/frr raid`。已在 macOS 的无限客户端 1.60.1 上验证。

## 随主插件升级

优先使用作者的完整发行包替换 `ForeverRaidReminder` 目录。完整替换会移除旧的本地加载清单，独立翻译目录会保留。

如果插件管理器选择覆盖合并文件，先在仓库目录运行以下命令撤下本地清单，再升级主插件：

```sh
python3 MyCNLocale_ForeverRaidReminder/install_bridge.py --remove
```

升级后运行下面的命令核对已装主插件：

```sh
python3 MyCNLocale_ForeverRaidReminder/install_bridge.py
```

仓库的 `install.sh` 也会运行这项检查。若遇到未验证的新版本、不同的加载顺序或作者自带的分支清单，检查会撤下本项目的旧清单，主插件随即使用原版语言。新版本通过检查并更新支持清单之后，再重新接入简中。外部插件管理器升级时通常不会自动运行此脚本。
