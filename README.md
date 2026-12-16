# EnhancedChatFilter Forever

Version: `1.5.0` (SemVer) · Author: `Rutenioum` · License: `All Rights Reserved` · Game: World of Warcraft Forever (`Interface 16001`) · Locales: `enUS` / `zhCN` / `zhTW`

Modern standalone chat, keyword, anti-spam, and loot filter for World of Warcraft Forever, with zero AceGUI/AceConfig dependency.

> **官方发布声明 / Official Release Notice**
> - **作者 / Author**：`Rutenioum`
> - **唯一官方发布地址 / Sole Official Channels**：
>   - GitHub：https://github.com/Rutenioum/EnhancedChatFilter
>   - CurseForge：https://www.curseforge.com/wow/addons/enhancedchatfilter-forever
> - **版权声明 / License**：`All Rights Reserved`。未经作者书面授权，禁止任何第三方插件平台、插件管理器或个人爬取、镜像、二次打包或重新分发本插件。 / Unauthorized scraping, mirroring, repackaging, or redistribution by third-party platforms or addon managers is strictly prohibited.

---

## 功能简介 / Features

- **独立现代设置界面 / Standalone Modern UI**：暗黑简约独立窗口（`760×540`），左侧导航 + 右侧内容区，支持标题栏拖动、按 `ESC` 关闭，战斗中亦可安全打开。
- **关键词过滤 / Keyword Management**：统一单条与批量录入（中英文逗号、分号、换行），支持普通词、次级关键词（可配阈值 2–5）与 Lua 模式（正则）、分类筛选、实时搜索、一键删除、独立导入导出弹窗，以及**内置实时规则测试框**。
- **防刷屏与聊天净化 / Anti-Spam & Chat Cleanup**：重复消息过滤（每人比对 30 秒内最近 5 条放行消息 + 公共频道 0.6 秒连发拦截）、忙碌玩家、NPC 重复说话、陌生种族语言、成就合并、团队警报/任务通告与可选额外过滤器。
- **拾取过滤 / Loot Filter**：5 档品质直观选择；支持直接**拖放背包物品**、`Shift+点击` 物品/货币链接、粘贴链接或输入 ID，显示图标与原生悬停提示。
- **实时拦截日志 / Live 500-Entry Log**：标题栏显示本次登录或重载界面以来的累计聊天拦截量。清空日志保留累计数。日志角标显示当前保留的记录数，可浏览最近 500 条被屏蔽记录（职业色、原因分类、搜索、悬停看全文），打开窗口自动实时刷新，支持单词直接停用、多词选择停用，关键词页可恢复。
- **快捷入口 / Quick Access**：小地图盾牌图标左键切换设置窗口，支持收纳插件；聊天命令 `/ecf`（`/ecf kw`、`/ecf loot`、`/ecf log`）。

---

## v1.5.0 使用说明 / Quick guide

- **聊天气泡**。新安装或首次升级至 1.5.0 时，统一设为「仅主城关闭」。之后手动选择的模式会保留。
- **常规过滤**。首页显示已启用的过滤项数、关键词总数和日志入口。聊天净化将团队标记、表情和链接过滤集中排列。陌生人单条消息包含至少 3 个短表情标签或非团队标记贴图时，默认拦截，可调 2–6 个。好友、公会成员及队友豁免。
- **界面语言**。在「常规过滤 → 界面与入口」选择跟随客户端、简体中文、繁體中文或 English，输入 `/reload` 刷新全部界面。中文预设跟随插件语言。
- **关键词编辑**。点击关键词旁的「编辑」修改文本、正则或次级属性。按 Enter 保存，Esc 取消。重命名保留停用状态，切换次级属性会重置命中次数。
- **密语自动回复**。默认关闭。在「屏蔽玩家」填写回复内容并开启后，仅向手动屏蔽的玩家回复密语，每人 60 秒内最多一次。文本上限 180 字节，留空时保持静默。

**New in 1.5.0**. Installation and the first upgrade select city-only chat bubble hiding. Later choices are saved. General shows active filters, keyword count and a log shortcut. The emote filter counts short tags and non-raid textures together, with a default limit of 3 (adjustable from 2 to 6). Friends, guildmates and group members are exempt.

Choose Auto, 简体中文, 繁體中文 or English under General, then type `/reload`. Edit keywords in place with Enter to save or Esc to cancel. Optional whisper replies are off by default. Set a message in Blocked Players to reply to manually blocked senders at most once per minute each. Replies are limited to 180 bytes. Leave the text empty to stay silent.

- **重复消息过滤**。每位玩家独立记录最近 5 条放行消息。相同或相似内容从放行起冷却 30 秒，拦截不延长冷却。相似度按字符计算。开启消息合并后，单人和跨玩家去重都会比较精简后的内容，例如「来奶萨来奶萨」和「来奶萨」视为同一句。
- **Repeat filter**. Checks each player’s last 5 allowed messages. The 30-second cooldown starts when a message is allowed. Blocked repeats do not extend it. Similarity is measured by Unicode characters. With message merging enabled, both repeat filters compare the shortened text.

- **跨玩家去重**。在去重窗口内，其他玩家发送相同内容时触发跨玩家去重。首位玩家复读由「重复消息过滤」处理。可在频道矩阵的「重复」列按频道控制。
- **Cross-player duplicates**. Within the active window, this rule blocks matching messages from other players. The regular repeat filter handles the original sender’s repeats. Use the Repeat column to configure channels.

- **自动学习**。输入 `/ecf learn` 查看评分和剩余拦截时间。默认静默开启第 4 档「刷屏者」，达到 2 分拦截。档位越低越严格，五档阈值依次为 0.02、0.30、1、2、3.30。仅分析公共频道、说、喊、表情和私聊中的陌生人，好友、公会和队友豁免。学习数据按玩家保存频道、消息哈希、时间及行为统计，最多观察 500 人、同时学习 300 人、每人 20 种消息、保留 500 个评分。加入学习白名单会清除该玩家的学习记录，其他过滤规则仍生效。清空学习数据保留白名单。
- **Auto-learning** runs silently at level 4 (Spammer) by default. Open `/ecf learn` to review scores and remaining block times. Lower levels are stricter. Levels 1–5 block at 0.02, 0.30, 1, 2 and 3.30 points. Learning covers strangers in public channels, say, yell, emotes and whispers. Friends, guildmates and group members are exempt. Samples store channel, message hash, timing and activity statistics per player. Whitelisting removes that player's learning history. Other filters still apply. Resetting data keeps the whitelist.

- **短时多行连发过滤** 默认开启。在「常规过滤 → 防刷屏设置」中可单独关闭。按玩家统计最近 1 秒内进入此规则的消息，内容不同也计数，从第 3 条起拦截，日志归入「重复」。公共频道、说话、喊话、表情和密语共用计数，受频道矩阵「重复」列控制。好友、公会成员、队友及小队、团队、副本频道豁免。原有「重复消息过滤」独立生效，公共频道 0.6 秒内的第 2 条发言仍可能被该规则拦截。
- **姓名与菜单**。无限服单位接口分别返回名和姓时，按空格拼接。补充目标、焦点和敌对玩家右键菜单入口。若旧名单中已有误写成「名-姓」的条目，请移除后重新添加。
- **字符识别**。关键词及重复检测将全角小写字母和部分西里尔、希腊同形字还原为拉丁字母。匹配时请留意多语种短词可能出现的误判。
- **异常保护**。聊天过滤处理出错时放行当前消息，连续出错 5 次后自动暂停。点击标题栏恢复按钮或输入 `/ecf pause` 恢复。

**Rapid message bursts** is enabled by default. It blocks the third and subsequent messages from the same stranger in a rolling one-second window, even when the text varies. The existing duplicate filter retains its own 0.6-second public channel rule. The update also handles split character names on Forever, adds target and focus menu entries, and normalizes fullwidth lowercase and selected Cyrillic and Greek lookalikes. A chat filter error lets the message through. After five consecutive errors, use `/ecf pause` to resume filtering.

- **屏蔽玩家**。在聊天框、频道成员列表或玩家头像上右键选择「加入 ECF 屏蔽名单」，也可输入 `/ecf block 名 姓`。名单可搜索、移除和清空。手动屏蔽优先于关系豁免与频道矩阵，覆盖插件已监听的聊天频道，并自动拒绝对方的组队邀请。消息计入拦截日志，自动违规分保持独立。暂停过滤时一并暂停。若客户端没有右键菜单接口，请使用命令或管理页。
- **专业与附魔链接过滤**。默认开启。陌生人单条消息中的配方和专业技能书链接合计达到 3 个时拦截，重复链接也计入，普通法术链接不计。可在「常规过滤 → 聊天净化」独立调整阈值（1–6）。适用频道和豁免与物品链接过滤相同。
- **拾取过滤**。新存档的物品列表默认为空。升级保留已有拾取列表和物品链接阈值。
- **Profession links**. Enabled by default. A stranger's message is blocked at 3 recipe or profession links combined (adjustable from 1 to 6). Repeated links count. Ordinary spell links are ignored. The same channels and exemptions apply as for item links. New profiles start with an empty loot item list. Upgrades preserve saved lists and item link thresholds.

- **物品链接过多过滤**。在「常规过滤 → 聊天净化」调整阈值，范围 2–6 件，默认开启且阈值为 3。公共频道、说话、喊话、表情和密语按原消息中的物品链接数量判定，同一件物品重复粘贴也计数。好友、公会成员和当前队友豁免。小队、团队和副本频道可正常发送装备清单。
- **窗口设置**。拖动标题栏保存位置。在「常规过滤 → 界面设置」以 5% 为步长调节 80%–125% 缩放。「重置窗口」恢复居中和 100% 缩放。
- **中文常用预设**。插件界面选择简体或繁体中文后，可在「关键词管理」底部选择附魔代工、宝箱开锁或常见广告，合计 18 条。按组导入时跳过已存在的词，保留原有类型、计数和停用状态。未手动导入前不会启用预设。
- **FAQ**。查看账号间复制关键词、输入字符限制、Lua 模式说明，以及作者署名与唯一官方发布渠道声明。

Right-click a player or use `/ecf block First Last` to block their chat and group invitations. Manage the list with `/ecf players`. Manual blocks override relationship exemptions and respect pause. General settings include an item link limit (3 by default, adjustable from 2 to 6), window scaling (80%–125%) and a reset button. Drag the title bar to save the window position. Open `/ecf faq` for help.

**合并消息内重复内容** 默认开启，可在「常规过滤 → 防刷屏设置」关闭。公共频道、说话和喊话中，连续重复的短语或相同链接只显示一份。例如 `25H奥杜尔来奶萨来奶萨来奶萨` 显示为 `[简] 25H奥杜尔来奶萨`。纯数字、纯标点和短消息受到保护。可在关键词页的规则测试框预览。

此功能只处理已放行的消息，沿用频道矩阵的「重复」列和关系豁免。自己、GM、开发者的发言保持原样。精简不增加拦截计数。单人重复过滤和消息内合并可以分别开关。

**Collapse repeated text** is on by default under General → Anti-Spam. Adjacent repeated phrases or identical links in a single public channel, Say or Yell message appear once with a `[Trim]` prefix. The feature respects the Repeats column and relationship exemptions. Shortened messages do not count as blocked. Preview the result in the keyword rule tester.

| 入口 | 用途 |
| --- | --- |
| `/ecf learn` | 自动学习、评分与学习白名单 / Auto-learning, scores and whitelist |
| `/ecf players` 或 `/ecf block` | 管理手动屏蔽名单。 |
| `/ecf block 玩家名` | 屏蔽玩家，支持含空格的名字及跨服名称。 |
| `/ecf faq` | 打开常见问题。 |
| `/ecf pause` | 暂停或恢复本次会话的消息过滤、成就合并和陌生人组队拦截。重载界面后恢复过滤。 |
| `/ecf sys` | 管理系统消息和屏幕红字的关键词。默认词表为空，按纯文本匹配，可添加当前语言预设。 |
| `/ecf bubble` | 依次切换不干预、仅主城关闭、全部关闭。离开主城或停止接管时恢复原设置。若始终无法读取原值，仅在成功隐藏过气泡后回退为开启。 |
| `/ecf general` | 分别设置六类频道的关键词和单人重复规则，以及好友、公会、队伍豁免。 |
| `/ecf kw` | 取消勾选可停用关键词，重新勾选即可恢复。重新添加停用词会提示恢复数量，普通与次级类型不变时保留原计数。停用词受自动清理保护，导出时带第四栏 d。 |

首次升级会把旧版组队规则迁移到小队、团队及副本频道。团队标记过多过滤默认开启。陌生人在公共频道、说话、喊话、表情或密语中发送的单条消息，包含至少 2 个团队标记时会被拦截。八种标记合计，重复也算，例如 {rt1}{rt1} 和 {rt2}{rt6}。普通标点不计入，好友、公会成员和当前队友豁免。跨玩家去重默认关闭，启用后在公共频道、说话、喊话间比较归一化内容，默认窗口 15 秒，可调 5–60 秒，每次重复刷新计时。少于 6 字节的内容和“进组”放行。日志记录被过滤的熟人消息及陌生语言，保留最近 500 条。

The header counts all chat blocks since login or UI reload. Clearing the 500-entry log preserves this total.

Use `/ecf pause` to suspend filtering for this session, `/ecf sys` to manage system and error text, and `/ecf bubble` to cycle bubble modes. In General, configure channel rules and exemptions. The raid marker filter defaults to blocking messages from strangers with at least two markers, including repeated markers. Ordinary punctuation does not count. Cross-player duplicate filtering is opt-in. Disable a keyword from the log and re-enable it in Keywords.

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

## 核心指南：次级关键词与正则 / Lesser Keywords & Regex

> 匹配前插件会自动移除聊天中的颜色代码、团队标记、常见标点、空格和全角数字/字母（例如 `①②③`、`ＡＢＣ` 会自动规范化为 `123`、`ABC`），因此普通词和次级词只需直接输入干净词干，无需手写空格或干扰符号。

### 1. 次级关键词（Lesser Keywords）—— 精准拦广告，不误杀正常聊天

很多词（如 `老板`、`包团`、`躺`、`消费`、`效率`、`纯手工`）在正常玩家组队时也可能偶尔出现；直接加进普通黑名单很容易误杀，但刷屏广告往往会在**同一句话里同时堆砌好几个**。

- **怎么工作**：勾选「次级」添加后，单条消息只命中 1~2 个次级词会**放行**；只有同一条消息里命中的次级词数量**达到设定阈值**（默认 `3`，可在关键词页底部 `次级阈值 [-] 3 [+]` 调为 `2–5`）时，才会拦截。
- **使用示例**（假设阈值设为 `3`，次级词包含 `老板`、`包团`、`消费`、`躺`、`纯手工`）：
  - 正常发言：`10人团缺个老板一起打` → 仅命中 `老板`（1/3）→ **放行**
  - 广告发言：`全通包团来老板消费可躺纯手工` → 命中 5 个次级词（5/3）→ **拦截**
- **实用建议**：
  - 明显的纯广告专属词（如工作室名、固定外链）直接放**普通黑名单**，命中即拦。
  - 避免把单个高频常用字（如 `来`、`打`、`团`）设为次级词，容易叠加误伤。
  - 配合关键词页底部的 **「规则测试」** 框粘贴一段聊天文本，可实时看到“命中 X/3 个次级词”或“会被拦截”，调阈值非常直观。

### 2. 正则 / Lua 模式匹配（Regex / Lua Patterns）—— 对付插字、变形与联系方式

勾选「正则」后，可使用魔兽世界内置的 **Lua 模式匹配** 拦截带固定结构或中间插字绕过的刷屏消息。

> ⚠️ **注意两点**：
> 1. WoW 使用的是 **Lua 模式**而非标准 PCRE 正则，**转义符是 `%`（不是 `\`）**，不支持 `|` 或 `(abc)+`。
> 2. Lua 模式按字节匹配，**`[...]` 字符集内只放英文或数字**（如 `[VvWw]`、`[0-9]`），**不要把汉字放进 `[...]` 里**，否则会误匹配其他汉字。

**最常用的 6 个符号：**

| 符号 | 含义 | 示例 |
| --- | --- | --- |
| `%d` / `%d+` | 单个数字 / 连续多位数字 | `%d%d%d%d%d+`（5 位及以上连续数字） |
| `%a` / `%a+` | 单个英文字母 / 连续英文字母 | `[VvWw]%a*%d%d%d%d`（V/W 开头的联系方式） |
| `.+` / `.-` | 中间夹杂 1 个及以上任意字符 / 最短匹配 | `代.+练`（拦截“代你升级练”“代打练”） |
| `^` / `$` | 消息开头 / 消息结尾 | `^出售`（仅拦截以“出售”开头的消息） |
| `[...]` | 括号内任意单个 ASCII 字符 | `[Gg金]` ❌（别放汉字）→ `[Gg]` ✅ |
| `%%` `%.` `%-` | 匹配 `%`、`.`、`-` 字符本身 | `100%%`（匹配 `100%`） |

**可直接抄作业的实用例子：**
- `代.+练`：拦截把“代练”拆开中间塞字的广告。
- `[VvWw][Xx]?%d%d%d%d%d+`：拦截留 `V123456`、`vx88888`、`W12345` 等联系方式的刷屏。
- `包.+毕业`：拦截“包全身毕业”“包你本周毕业”等带中间修饰词的广告。
- **提示**：勾选「正则」批量录入时请**每行写一条**（按换行分隔），且插件会自动校验语法，写错不会破坏聊天过滤；也可以先在 **「规则测试」** 框里验证无误再放心使用。

### Quick Guide (English)
- **Lesser Keywords**: Words that appear occasionally in normal chat (e.g. `boost`, `carry`, `gold`, `fast`, `cheap`) can be added with **Lesser** checked. A message is only blocked once it matches at least the **Threshold** (default `3`, configurable `2–5`) of lesser keywords—stopping stacked spam without false positives.
- **Regex (Lua Patterns)**: Check **Regex** to match flexible patterns using WoW's built-in Lua pattern syntax (`%d+` digits, `%a+` letters, `.+` any chars, `^`/`$` start/end, `%` to escape). Keep character sets `[...]` ASCII-only, put one regex per line when batch-adding, and use the built-in **Rule Test** box to preview matches live before relying on a rule.

---

## 版本规范 / Versioning

自 `1.0.0` 起采用标准语义化版本（SemVer：`MAJOR.MINOR.PATCH`）：
- `MAJOR`：不兼容改动或重大架构升级
- `MINOR`：向下兼容的新功能与界面增强
- `PATCH`：缺陷修复、文案微调或客户端 Interface 适配

---

## Credits / 致谢

行为学习的设计思路受 Acamar 启发，模块独立实现。The independently implemented learning module was inspired by Acamar.

This version is modified from [Rubgrsch's EnhancedChatFilterMODFix](https://github.com/Rubgrsch/EnhancedChatFilterMODFix) and adapted for WoW Forever. Thanks to Rubgrsch for maintaining it, and to the original author eucalyptisch and early Chinese modifier szpunk for their contributions.

本版本基于 [Rubgrsch 的 EnhancedChatFilterMODFix](https://github.com/Rubgrsch/EnhancedChatFilterMODFix) 修改并适配无限服。感谢 Rubgrsch 的维护，以及原作者 eucalyptisch、早期中文修改者 szpunk 的贡献。
