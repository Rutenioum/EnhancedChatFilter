# EnhancedChatFilter Forever

Version: `1.0.0` (SemVer) · Game: World of Warcraft Forever (`Interface 16001`) · Locales: `enUS` / `zhCN` / `zhTW`

Modern standalone chat, keyword, anti-spam, and loot filter for World of Warcraft Forever, with zero AceGUI/AceConfig dependency.

---

## 功能简介 / Features

- **独立现代设置界面 / Standalone Modern UI**：暗黑简约独立窗口（`760×540`），左侧导航 + 右侧内容区，支持标题栏拖动、按 `ESC` 关闭，战斗中亦可安全打开。
- **关键词过滤 / Keyword Management**：统一单条与批量录入（中英文逗号、分号、换行），支持普通词、次级关键词（可配阈值 2–5）与 Lua 模式（正则）、分类筛选、实时搜索、一键删除、独立导入导出弹窗，以及**内置实时规则测试框**。
- **防刷屏与聊天净化 / Anti-Spam & Chat Cleanup**：重复消息过滤（比对最近 30 条发言 + 公共频道 0.6 秒连发拦截）、忙碌玩家、NPC 重复说话、陌生种族语言、成就合并、团队警报/任务通告与可选额外过滤器。
- **拾取过滤 / Loot Filter**：5 档品质直观选择；支持直接**拖放背包物品**、`Shift+点击` 物品/货币链接、粘贴链接或输入 ID，显示图标与原生悬停提示。
- **实时拦截日志 / Live 500-Entry Log**：完整浏览最近 500 条被屏蔽记录（职业色、原因分类、搜索、悬停看全文），打开窗口自动实时刷新，支持误杀关键词一键移出/定位。
- **快捷入口 / Quick Access**：小地图盾牌图标左键切换设置窗口，支持收纳插件；聊天命令 `/ecf`（`/ecf kw`、`/ecf loot`、`/ecf log`）。

---

## 安装与设置 / Installation

1. 解压发布包，得到 `EnhancedChatFilterForever` 文件夹。
2. 放入 `_forever_/Interface/AddOns/`，确认路径为 `_forever_/Interface/AddOns/EnhancedChatFilterForever/EnhancedChatFilterForever.toc`。
   - 若此前安装过旧目录名 `EnhancedChatFilter`，请先使用旧版「导出」备份关键词字符串，删除旧目录后再安装新版并导入。
3. 启动或完全重启客户端进入游戏。

设置入口：
- 左键点击小地图盾牌图标；
- 在聊天框输入 `/ecf`（`/ecf kw` 关键词、`/ecf loot` 拾取、`/ecf log` 拦截日志）；
- 或通过 选项 → 插件 → `EnhancedChatFilter Forever` 点击打开按钮。

---

## 版本规范 / Versioning

自 `1.0.0` 起采用标准语义化版本（SemVer：`MAJOR.MINOR.PATCH`）：
- `MAJOR`：不兼容改动或重大架构升级
- `MINOR`：向下兼容的新功能与界面增强
- `PATCH`：缺陷修复、文案微调或客户端 Interface 适配

---

## 致谢 / Credits

Based on [EnhancedChatFilterMODFix](https://github.com/Rubgrsch/EnhancedChatFilterMODFix) by **Rubgrsch** and the original **EnhancedChatFilter** by **eucalyptisch**, with early Chinese localization contributions by **szpunk** and **EK**. Maintained and adapted for WoW Forever by **Rutenioum**.
