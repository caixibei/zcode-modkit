# zcode-modkit

![Platform](https://img.shields.io/badge/platform-Windows%2010%20%7C%2011-0078D4?logo=windows11&logoColor=white)
![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-5391FE?logo=powershell&logoColor=white)
![GitHub top language](https://img.shields.io/github/languages/top/caixibei/zcode-modkit)

![GitHub stars](https://img.shields.io/github/stars/caixibei/zcode-modkit?style=social)
![GitHub forks](https://img.shields.io/github/forks/caixibei/zcode-modkit?style=social)
![GitHub watchers](https://img.shields.io/github/watchers/caixibei/zcode-modkit?style=social)
![GitHub contributors](https://img.shields.io/github/contributors/caixibei/zcode-modkit)

![GitHub issues](https://img.shields.io/github/issues/caixibei/zcode-modkit)
![GitHub closed issues](https://img.shields.io/github/issues-closed/caixibei/zcode-modkit?color=success)
![GitHub PRs](https://img.shields.io/github/issues-pr/caixibei/zcode-modkit)
![GitHub closed PRs](https://img.shields.io/github/issues-pr-closed/caixibei/zcode-modkit?color=success)

![GitHub last commit](https://img.shields.io/github/last-commit/caixibei/zcode-modkit)
![GitHub commit activity](https://img.shields.io/github/commit-activity/m/caixibei/zcode-modkit)
![GitHub repo size](https://img.shields.io/github/repo-size/caixibei/zcode-modkit)
![GitHub code size](https://img.shields.io/github/languages/code-size/caixibei/zcode-modkit)
![GitHub file count](https://img.shields.io/github/directory-file-count/caixibei/zcode-modkit)

ZCode 桌面客户端补丁工具包，包含十一个工具箱补丁与一个统一工具箱入口。**当前适配 ZCode 4.2.0**（同时保留 4.1.2 / 4.0.0 / 3.18.2 支持；4.1.2 的脚本快照见 GitHub Release `zcode-4.1.2`，3.18.2 快照见 `zcode-3.18.2`）：

1. **UI 字体美化补丁**（`patch-zcode-font`）——替换界面字体栈
2. **会话标题自动生成修复补丁**（`patch-zcode-title-lastturn`，v13）——在官方标题生成（3.14.3 起内置 `generateTitleCandidate`）之上保留本项目的标题规则：标题统一为 `时间戳_意图摘要`（`YYYYMMDD` 本地日期 + `_` + 用户此会话真实意图，摘要不超过 20 个汉字），素材按「最后三轮用户消息为主、整个会话上下文校正」提炼，并内置每 N 个成功轮次持续重提炼（默认 3）。**v13 同时支持 ZCode 3.18.2、4.0.0、4.1.2 与 4.2.0**，按运行文件自动选择锚点组
3. **桌面壁纸补丁**（`patch-zcode-wallpaper`）——把窗口根背景换成自选照片（半透明主题色纱罩保证可读性）
4. **更新检查禁用补丁**（`patch-zcode-updates`）——彻底关闭自动更新检测，侧边栏不再出现绿色「更新」徽标；想升级时自行下载安装包
5. **定时任务时区修复补丁**（`patch-zcode-timezone`）——让 ZCode 的 cron 定时任务按上海时间（UTC+8）触发，修复系统级 `TZ=UTC` 环境变量造成的 8 小时偏差
6. **用量历史保留补丁**（`patch-zcode-usage`）——停用用量统计的 30 天滚动清理，「累计 Token 数」跨月持续累加不再缩水。**3.18.2 已由官方移除 30 天清理，本补丁在新版上自动判定为「无需打补丁」并非报错**
7. **挡位壁纸补丁**（`patch-zcode-wallpaper-gear`）——壁纸跟随输入框「思考级别」自动切换，纯 CSS 实现，切档即时换图（「关闭思考」不配图，M1–M4 覆盖其余全部档位，详见第七章映射表）
8. **开机动画补丁**（`patch-zcode-boot-animation`）——每次启动 ZCode 播放一段铺满窗口的片头视频，点任意处或按 Esc 跳过，播完自动淡出；片源放 `boot-animation/` 目录（参考 dsh-boot-animation 的播放规则实现，详见第八章）
9. **输入框水印文字补丁**（`patch-zcode-draft-logo`）——把新建任务页那个大 Z 水印换成自定义文字水印（默认 `DeepSeek Harness`），纯 CSS 覆盖，不动 JS，详见第九章
10. **应用图标补丁**（`patch-zcode-icon`）——把托盘 / 任务栏 / 「关于」/ 侧边栏 logo / 开始菜单图标一起换成自定义图标（内置蓝色、黑色两套，运行时可选），不修改 `ZCode.exe`、不破坏签名，详见第十章
11. **渲染增强补丁**（`patch-zcode-render` / `restore-zcode-render`，工具箱 `[11]` / `[12]`）——向主进程注入三个 Chromium 开关：`--disable-lcd-text`（关闭次像素 LCD 抗锯齿，即灰度抗锯齿）、`--enable-gpu-rasterization` 与 `--ignore-gpu-blocklist`（GPU 光栅化）。详见第十一章。

> 编号调整：加入渲染增强后任务表扩为「补丁 1–11、还原 12–22」，两段仍连续；原还原段（字体…图标）整体后移一位，`[12]→[14]`、`[13]→[15]` … `[20]→[22]`。

**统一工具箱**（`zcode-toolbox.bat`）：把 11 个补丁 + 11 个还原做成一张任务清单，支持一次输入多个任务编号（如 `1 3` 或 `1,3,4`）按序执行；ZCode 退出检查只做一次，全部完成后统一重启一次。七个 asar 补丁（字体 / 壁纸 / 挡位壁纸 / 禁更新 / 开机动画 / 水印文字 / 渲染增强）全部基于**当前 asar 原位操作**，打/还原/换图/换字互不影响（详见「互不影响保证」）；两个 `zcode.cjs` 补丁（标题 v13+refresh / 用量保留）同样基于**当前文件原位操作**，互不覆盖；时区补丁不改动 ZCode 程序文件，只调整用户环境变量（见「五、定时任务时区修复补丁」）；图标补丁只改 `resources` 下的两个图片文件与 `.lnk` 的图标指向，与 asar 完全无关（见第十章）。

---

## 〇、工具箱统一入口

1. 完全退出 ZCode（托盘图标右键 → Quit）
2. 双击 `zcode-toolbox.bat`
3. 在菜单里输入任务编号（可多选，空格或逗号分隔）：
   - `[1]` 字体补丁 `[2]` 标题修复+持续重提炼 `[3]` 壁纸补丁 `[4]` 禁用更新检查 `[5]` 时区修复 `[6]` 用量历史保留 `[7]` 挡位壁纸 `[8]` 开机动画 `[9]` 水印文字 `[10]` 应用图标 `[11]` 渲染增强
   - `[12]` 还原渲染增强 `[13]` 还原字体 `[14]` 还原标题+持续重提炼 `[15]` 还原壁纸 `[16]` 恢复更新检查 `[17]` 还原时区 `[18]` 还原用量清理 `[19]` 还原挡位壁纸 `[20]` 还原开机动画 `[21]` 还原水印 `[22]` 还原应用图标
4. 确认后按序执行；某任务失败立即停止后续任务（已完成的任务保持其状态），修好后再跑一次即可
5. 全部成功后自动重启一次 ZCode

单独的 `patch-*-*.bat` / `restore-*-*.bat` 依然可用，行为与工具箱内对应任务一致。

**安装路径只解析一次**：工具箱在列出菜单前先定位一次 `resources` 目录（运行中进程 → 卸载注册表 → 常见安装路径），把结果放进环境变量 `ZCODE_RESOURCES_DIR`（同时给出 `ZCODE_INSTALL_DIR`）传给每个子脚本；子脚本的 `Find-ZCodeDir` 优先读取它，因此多选任务时**只在工具箱里问一次**，不会每个脚本各问一遍。单独双击 `.bat` 时该变量不存在，仍按原来的自动探测 + 手动输入的流程。顺带修复：`patch-zcode-font.ps1` / `restore-zcode-font.ps1` 的「运行中进程」分支此前返回的是安装根目录（少一层 `resources`），ZCode 正在运行时会拿到错误路径，现已改为返回 `resources` 目录。

任务编号清单（1–11 为打补丁，12–22 为对应还原，编号连续）：

- 打补丁：`[1]` 字体 `[2]` 标题修复+持续重提炼 `[3]` 壁纸 `[4]` 禁用更新检查 `[5]` 时区修复 `[6]` 用量历史保留 `[7]` 挡位壁纸 `[8]` 开机动画 `[9]` 水印文字 `[10]` 应用图标 `[11]` 渲染增强
- 还原：`[12]` 渲染增强 `[13]` 字体 `[14]` 标题+持续重提炼 `[15]` 壁纸 `[16]` 更新检查 `[17]` 时区 `[18]` 用量清理 `[19]` 挡位壁纸 `[20]` 开机动画 `[21]` 水印 `[22]` 应用图标

### 互不影响保证

三个 `app.asar` 补丁（字体 / 壁纸 / 禁更新）修改的文件互不重叠（字体与壁纸在渲染层 CSS，禁更新在 `out/main/index.js`），且**所有打补丁、换图和还原操作都基于当前 asar 原位进行**：

- 字体补丁：在当前 asar 上等长替换字体栈（不从备份重算全文）；
- 壁纸补丁：在当前 asar 上「剥旧块 → 加新块」后重打包（不从备份重建整包）；还原时优先原位剥块；
- 禁更新补丁：在当前 asar 上 25 字节等长替换；还原时优先原位反替换。

挡位壁纸补丁（第七章）与桌面壁纸补丁同为 CSS 追加块，但使用**独立标记**（`ZCODE-GWP-*` vs `ZCODE-WALLPAPER-*`）与**独立备份**（`app.asar.gwp-backup` vs `app.asar.wallpaper-backup`），各自的打补丁 / 换图 / 还原只识别和剥除自己的块，两个壁纸补丁可共存。

开机动画补丁（第八章）动的是 `out/renderer/index.html`（渲染层入口页，不是 CSS、也不是 bundle），使用**独立标记**（`ZCODE-BOOT-ANIMATION-*`）与**独立备份**（`app.asar.boot-backup`），与上述四个 asar 补丁的修改对象完全不重叠，可任意顺序叠加、单独还原。实测：在已打挡位壁纸补丁的 asar 上应用开机动画后，除 `index.html` 外 27772 个文件逐字节不变。

水印文字补丁（第九章）与桌面 / 挡位壁纸补丁改的是**同一个** `styles-*.css`，但使用**独立标记**（`ZCODE-DRAFTLOGO-*`）与**独立的轻量还原点**（`app.asar.draftlogo-css-backup.bin`，只存这份 CSS 的字节，约 700 KB，不再额外复制 350 MB 整包）。打补丁 / 换文字 / 还原都只剥除并重写自己的块，壁纸块与字体栈原样保留；还原时优先「原位剥块」，仅当两个标记被破坏时才回退到该还原点（届时会明确提示并要求确认）。

图标补丁（第十章）完全不经过 asar：只写 `resources\tray_icon.ico` 与 `resources\icon_windows.png`，再改 `.lnk` 的图标指向，因此与任何 asar 补丁零冲突，可单独打、单独还原；`ZCode.exe` 本身从不修改。

两个 `zcode.cjs` 补丁（标题 v7+refresh / 用量保留）修改同一文件的不同字节区域，全部基于**当前文件原位操作**：标题补丁会改变文件长度（`zcode.cjs` 为独立文件，长度可变且安全），用量保留为等长替换；还原优先在当前文件上反替换补丁片段（备份整文件覆盖仅作兜底，且仅当当前文件无法识别补丁痕迹时使用）。因此任意顺序叠加、重打或逐一还原，其余补丁始终保持完好。

各补丁的 `*-backup` 备份仅作为「出厂状态兜底还原」使用（当且仅当当前文件找不到可识别的补丁痕迹时才会启用，届时会明确提示）。备份与目标文件必须是同一 ZCode 构建版本，长度不一致时脚本会拒绝复用并提示删除重建，避免把 A 版本的备份覆盖到 B 版本的安装上。

**重跑安全（2026-10-15 修复）**：此前版本的壁纸 / 挡位壁纸补丁在「已有备份的重跑」场景（删过备份后换图、还原后再打等）存在 asar 双重建缺陷——同一对象上连续两次重打包会从错误偏移读数据，损坏 CSS 之后的所有文件（含启动入口 package.json），表现为 ZCode 静默无法启动、只能重装。现已根治：重建函数纯函数化（内部克隆 header，不再原地改写），且写盘前从磁盘重读源 asar、逐字节抽检 package.json 与 `out/main/index.js` 两个哨兵文件，任何错位立即中止且原 asar 不动。**若您在 2026-10-15 之前遇到过重跑后无法启动，不必重装——用本工具包重跑一次该补丁（或其还原）即可修复。**

---

## 一、UI 字体美化补丁

通过**等长字节替换**修改 ZCode 安装目录下 `resources/app.asar` 中的 Tailwind 根字体变量（`--font-sans` / `--font-mono`），两个变量使用各自独立的优先级栈（首个已安装的字体族命中）：

- **`--font-sans`（界面正文）**：Fragment Mono（英文）→ SFMono-Regular（macOS 专属，Windows 上为惰性声明）→ HarmonyOS Sans SC → PingFang SC（苹方，汉字）→ Source Han Sans SC（思源黑体）→ Noto Sans SC
- **`--font-mono`（代码 / 等宽）**：AnthropicMono Medium（英文）→ Fragment Mono → SFMono-Regular → HarmonyOS Sans SC → Noto Sans SC → PingFang SC（汉字由它们渲染）→ JetBrains Mono

无需重装客户端，可随时一键还原。

> **ZCode 4.0.0 起主字体栈出现两次**：除 `@layer theme` 的 `:root,:host` 主栈外，官方新增了 `:root:lang(ja) [lang]:not(:lang(ja))` 的日文回退覆盖，同样使用原字体栈。补丁会**同时替换两处**（等长填充，文件大小不变）；`--font-mono` 仍只有主栈一处。`:root:lang(ja)` 的 `"ZCode Han JP"` 专用日文栈不替换，日文界面保持官方字体。

> 注：等长替换窗口有限，补丁后的字体栈不再包含 `Segoe UI Emoji` / `Noto Color Emoji`；emoji 在 Chromium 渲染管线中仍会通过系统回退链正常显示，不受影响。

## 环境要求

- Windows 10 / 11（仅需系统自带 PowerShell，无第三方依赖；标题补丁写入前的语法检查用到 Node.js——未安装时自动跳过，版本与 ZCode 内置 bundle 语法不兼容时会提示并跳过，不会阻断打补丁）
- ZCode 桌面版 4.2.0（同时兼容 4.1.2 / 4.0.0 / 3.18.2；Electron 应用，安装目录含 `resources\app.asar`）

## 使用方法

### 字体补丁

**打补丁**

1. 完全退出 ZCode（托盘图标右键 → Quit；点窗口 X 可能只是最小化到托盘）
2. 双击 `patch-zcode-font.bat`
3. 脚本自动定位安装目录（运行中的进程 → 注册表卸载项 → 常见安装路径），全部失败时按提示手动输入包含 `app.asar` 的 `resources` 目录
4. 补丁完成后自动重启 ZCode

**还原**

1. 完全退出 ZCode
2. 双击 `restore-zcode-font.bat`，从备份恢复原始 `app.asar` 并重启 ZCode

### 标题自动生成修复补丁（3.12.3 / 3.14.x）

**适用症状**：ZCode 3.12.3 起，侧边栏新会话不再自动提炼中文短标题，标题停留在首条消息的原始截断文本（如 `NODE_ENV=development VUE_APP_BUILD_TYPE=…`），只能手动重命名。

**打补丁**

1. 完全退出 ZCode（托盘图标右键 → Quit）
2. 双击 `patch-zcode-title.bat`
3. 脚本自动定位安装目录，定位失败时手动输入包含 `zcode.cjs` 的 `resources\glm` 目录
4. 补丁完成后自动重启 ZCode；此后新建会话首轮对话完成后，侧边栏标题会自动替换为 LLM 提炼的短标题

**还原**

1. 完全退出 ZCode
2. 双击 `restore-zcode-title.bat`，从备份恢复原始 `zcode.cjs` 并重启 ZCode

> 三个 UI 补丁相互独立，可单独打/单独还原；同时使用时顺序不限。`restore-zcode-font.bat` 只还原字体、不影响标题补丁和壁纸补丁，壁纸补丁还原时也会保留字体补丁。更新禁用补丁改的是主进程文件，与三者互不干扰。

## 工作原理与安全机制（字体 / 标题补丁）

- **等长替换**：新字体栈比原字符串短，用空格填充到等长后写入。asar 索引头部记录的偏移量与尺寸全部保持不变，文件大小不变，无需重打包。
- **自动备份**：打补丁前把当前 `app.asar` 原样备份到工具包目录（`app.asar.font-backup`），并写入 SHA-256 指纹（`app.asar.font-backup.sha256`）。若已有备份与本机当前 asar 不一致（工具包拷贝自其他机器、或 ZCode 已升级），会先静默重建备份再打补丁，保证还原点始终是"本机打补丁前的原始状态"。
- **幂等**：重复运行自动识别当前状态——未打补丁则打，已打补丁则直接跳过并重启 ZCode，旧版本补丁自动升级。
- **版本保护**：asar 中找不到已知的原始 / 已补丁字符串（说明 ZCode 版本已变化）时拒绝写入，避免破坏性替换。
- **运行检查**：ZCode 未退出（asar 被占用）时拒绝执行；还原前校验备份文件与指纹一致，不一致时拒绝覆盖。

---

## 二、会话标题自动生成修复补丁

### 背景

ZCode 3.12.3（2026-09-17 发布）起，新建交互会话不再触发标题自动提炼。排查确认：

- 旧版（3.12.2 及更早）中，首轮对话完成后 agent 运行时会发起一次 `querySource=session_title` 的独立模型请求，把用户首条消息提炼成 3–7 词的短标题写回会话；
- 3.12.3 起运行时（`resources\glm\zcode.cjs`）中该请求彻底消失，且日志无任何 `session_title_generation.*` 事件（连 skipped 都没有）；
- 功能代码（标题提示词、模型调用、写回逻辑）全部保留，未被移除。

### 根因

`zcode.cjs` 中两个标题生成资格判断函数（内部名 `shouldAttemptSessionTitleGeneration` / `shouldAttemptGoalSummaryTitleGeneration`；混淆名随版本变化：3.12.3 为 `FYi`/`NYi`，3.14.1 为 `Pba`/`Tba`）的短路条件为：

```js
... || e.config.titleGeneration?.enabled===!1 || !e.config.titleGeneration || ...
```

其中 `!e.config.titleGeneration` 要求配置对象必须存在（真值）。桌面端 host 创建会话时传入的是空对象 `{}`，经上游运行时配置合并后可能变为 `undefined`，于是该条件恒为真，函数在发出任何日志前就返回 `false`——标题生成被静默跳过。**经逐字节比对确认 3.12.3 至 3.14.1 均保留同一回归 bug**（官方更新日志未声明此变更）。

### 补丁原理（v3，共两处修改）

**修改 1：恢复标题生成触发**。将两个函数中的 `||!e.config.titleGeneration` 条件删除（其余门槛全部保留：显式关闭、子会话、非交互任务、已尝试过、首条输入过短等仍正常拦截），删除出的 27 字节用等长的 `/*...*/` 空注释填充。补丁后的函数体经 Node 实测——配置 `undefined` / `{}` 时放行生成，`{enabled:!1}`（显式关闭）、短输入、非交互任务仍正确拦截；自动化/定时任务仍传 `titleGenerationEnabled:!1`，显式关闭语义不受影响。

**修改 2：强化标题语言规则**。标题提示词中的语言规则原文是弱约束 `- Use the user's primary language.`，实测部分模型（如 minimax-m3）不遵守，对全中文输入会输出英文标题。补丁将其强化为 `- MUST use the user's primary language.`（+5 字节）。`zcode.cjs` 是独立文件（不在 asar 归档内，无偏移量/长度头依赖），文件小幅变长安全。

**多版本适配（v3 新增；v3–v7 为历史机制，v9 起改为官方链路锚点，见下文 v9/v10 章节）**：函数名随版本被混淆器改名，v3 起脚本内置**按版本的特征签名表**，自动识别本机 `zcode.cjs` 对应哪个 ZCode 版本并选用对应原文片段：

| ZCode 版本 | 资格函数混淆名 | 支持状态 |
| --- | --- | --- |
| 4.2.0 | 官方链路（`JMt`/`Lkc`/`Fkc`/`mdi` 等） | ✅ v13 已适配（当前脚本） |
| 4.1.2 | 官方链路（`MDt`/`nhc`/`rhc`/`msi` 等） | ✅ v13 已适配（当前脚本） |
| 4.0.0 | 官方链路（`Cpc`/`$zn`/`Epc` 等） | ✅ v13 已适配（当前脚本） |
| 3.18.2 | 官方链路（`Ktc`/`t3n`/`Ztc` 等） | ✅ v13 已适配（当前脚本） |
| 3.17.2 | 官方链路（`D7a`/`gNn`/`O7a` 等） | 📦 v10 快照随 Release 归档 |
| 3.16.3 | 官方链路（`D4a`/`w2n`/`N4a` 等） | 📦 v9 快照随 Release 归档 |
| 3.14.x | `Pba` / `Tba` | 📦 已移至 GitHub Release `zcode-3.14.1` |
| 3.12.3 | `FYi` / `NYi` | 📦 已移至 GitHub Release `zcode-3.14.1` |
| 其他版本 | 未知 | ❌ 拒绝执行（安全保护） |

> 旧版补丁用户说明：直接重新运行 `patch-zcode-title.bat` 即可原地升级，脚本自动识别 v1/v2 状态（含无备份时从补丁态反向重建干净基线），无需先还原。ZCode 升级覆盖 `zcode.cjs` 后重跑脚本即可（见「升级注意」）。

### 安全机制

与字体补丁一致：

- 打补丁前把当前 `zcode.cjs` 备份到工具包目录（`zcode.cjs.title-backup`）并写入 SHA-256 指纹（`zcode.cjs.title-backup.sha256`）；
- 备份始终指向"本机打补丁前的原始状态"，已有有效备份不会被覆盖；
- 幂等：重复运行自动识别状态并跳过；
- 版本保护：`zcode.cjs` 中找不到任何已知版本的特征字符串（说明 ZCode 版本已变化）时拒绝修改；
- 运行检查：ZCode 未退出时拒绝执行。

### 生效验证

补丁并重启后，新建一个会话发一条消息，等首轮对话完成后：

- 侧边栏标题自动变为提炼后的短标题（会话列表 `title_source` 变为 `generated`）；
- 日志 `~/.zcode/cli/log/zcode-*.jsonl` 中出现 `"querySource":"session_title"` 的 `model.request.completed` 事件；
- **中文输入应产出中文标题**。若仍出现英文标题：先确认补丁已应用（检查 `zcode.cjs` 中语言规则是否为 `- MUST use the user's primary language.`），再检查该会话所用模型——个别模型对 MUST 指令遵从度仍低，属模型能力问题而非补丁失效。

### 升级注意

ZCode 版本升级会覆盖 `resources\glm\zcode.cjs`，标题补丁随之失效并出现 `unknown zcode.cjs state` 报错（这是版本保护在起作用，不是故障）。处理方式：

1. v13 补丁（本仓库当前版本）同时适配 ZCode 3.18.2、4.0.0、4.1.2 与 4.2.0：升级后直接重跑 `patch-zcode-title-lastturn.bat` 即可，脚本按文件形态自动选择锚点组；
2. 若官方标题实现再次重构导致锚点失配，需人工定位新版 `zcode.cjs` 中的新混淆函数名（官方函数带 `r(...,"maybeStartSessionTitleGeneration")` 等调试标注，可直接搜索），再更新两个脚本中的锚点常量；
3. 3.16.3 的 v9 与 3.14.1 时代的 v4–v7 补丁及 3.12.3 专用补丁保留在 GitHub Release，本仓库不再维护旧版签名表。

### v5：按“会话整体工作内容 + 动作前缀”生成标题（3.14.1，历史版本——v9 已继承其两阶段摘要机制）

旧标题补丁只在 `turnNumber===0` 触发：首轮被取消、或标题请求被 provider headers 刷新延迟后，标题会永久停在首句截断。v5 在保留原有资格修复、`MUST` 语言规则和 v4 触发逻辑的基础上，改为按会话整体工作内容提炼：

- 标题输入改为**会话内全部用户消息的压缩摘要**：短会话（用户文本 ≤1400 字）直接使用首条 700 字 + 最多 6 条近期消息各 220 字；长会话先把最多 4000 字的用户消息（首 1500 字 + 中间 1000 字 + 尾 1500 字）交给一次总结模型调用，压缩成不超过 100 字的工作摘要，再用摘要生成标题；
- 这是**两阶段摘要**：第一次调用只做「整体工作摘要」，第二次调用才输出标题；长会话会多一次模型调用，延迟和成本相应增加；总结调用失败时自动回退到压缩后的用户原文，不阻断标题生成；
- 标题提示词要求输出 `（修复）/（分析）/（排查）/（审查）/（方案）/（实现）/（重构）/（优化）/（配置）/（迁移）/（文档）` + 主题，并明确要求总结会话整体工作，而不是某一句话；
- 禁止逐字摘抄原文、禁止问候语和称呼、禁止把助手回复当作标题素材；
- 标题写回前做一次清洗：去掉开头的「主人/助手」称呼，把半角 `(修复)` 归一化为全角 `（修复）`；
- 失败/取消仍会在下一次成功轮次重试，`titleSource=custom` 永不覆盖。

示例：`（修复）外包单价金额修改不生效`、`（分析）委托单分组与导出不一致`、`（排查）加急审批提示任务不存在`、`（审查）样品退回页面权限与布局`。

使用方式：

- 打补丁：`patch-zcode-title-lastturn.bat`，或工具箱 `[2]`；支持从“干净文件”“旧标题补丁已打”“v4/v4-refresh/v5/v6 已打”状态升级；
- 还原：`restore-zcode-title-lastturn.bat`，或工具箱 `[14]`；优先原位反替换，会连同内置 refresh 一起还原，并保留用量历史等其他补丁；当前不提供“只关闭 refresh”的独立入口，需要改 N 时先完整还原再重打。
- 工具箱 `[2]/[14]` 调用的是 v7 脚本（文件名保留 `lastturn`），旧的 `patch-zcode-title.bat` 仅作为兼容入口保留。

注意：v7 默认每 5 个成功轮次持续重提炼；可用 `-RefreshTurns 1` 改为每轮。当前签名仅适配 ZCode 3.14.1，其他版本会被拒绝。

### v6：固定六类任务类型 + 严格解析（3.14.1）

v6 在 v5 两阶段摘要基础上修正标题格式与脏数据问题：

- 标题格式统一为 `（任务类型）任务总结`；任务类型固定为 `修复 / 新增 / 设计 / 排查 / 分析 / 其他`，禁止 `优化/实现/审查/方案/配置/迁移/文档` 等旧类型，优化/性能类归入 `其他`；
- 标题规则同时写入 `user` 消息：当前 provider 对标题调用会丢弃 `system`，模型只看到用户原文时会把它当普通提问回答，导致标题变成回答首句；
- 标题解析器拒绝长句、Markdown、多行、空标题和非六类输出；`（优化）` 归一化为 `（其他）`，`（问题排查）` 归一化为 `（排查）`；
- 修正总体摘要阶段 `String(sm)` 可能得到 `[object Object]` 的隐患；
- 失败/取消仍按 v5 逻辑重试，`titleSource=custom` 永不覆盖。

使用方式：`patch-zcode-title-lastturn.bat`（工具箱 `[2]`）。默认 `RefreshTurns=5`，可运行 `patch-zcode-title-lastturn.bat -RefreshTurns 1` 改为每轮重提炼；v5/v6 旧文件重跑脚本会自动升级到 v7+refresh，还原用 `restore-zcode-title-lastturn.bat`（工具箱 `[14]`）。示例：`（排查）生产环境页面登录报错`、`（新增）Excel导入与部门汇总`、`（设计）订单详情页双布局交互方案`。

### v7：任务类型前缀与正文之间不再插空格（3.14.1）

v6 的清洗函数把前缀重建成 `"（类型） " + 正文`，不管模型是否自带空格都会强插一个半角空格，与标题规则 `（任务类型）任务总结`、示例 `（修复）登录页白屏` 相冲突，侧边栏会出现 `（修复） 样品处理…` 这种明显空隙。

v7 只改清洗链里的前缀拼接：

- 半角 `(修复)` 归一化为全角 `（修复）` 时不再追加空格；
- 前缀无论「已合法」「被映射到六类」「整段补全」，都拼成 `（类型）正文`；
- 模型在 `）` 后自带的一个或多个空格（含全角空格）由前缀正则的 `\s*` 一并吞掉，同一条标题不会随模型随机加空格而忽宽忽窄；
- 六类枚举、前缀映射、长度截断、refresh 逻辑全部沿用 v6。

示例：`（修复）样品处理邮件通知模板错误与漏发人员`、`（排查）已完成的委托单未同步至结果发放中`。

使用方式：已打过 v6 的文件重跑 `patch-zcode-title-lastturn.bat`（工具箱 `[2]`）即可原地升级到 v7，不需要先还原；还原仍用 `restore-zcode-title-lastturn.bat`（工具箱 `[14]`）。

### v13：时间戳前缀 + 按真实意图提炼（当前版本）

v13 用时间戳取代 v12 的任务类型前缀，标题改为「生成时刻 + 用户此会话真实意图」：

- 标题格式为 `YYYYMMDD_意图摘要`（如 `20261218_修复生产环境登录白屏报错`）。时间戳取**标题生成时刻的本地日期**，由清洗函数统一补写，模型不参与生成时间，避免模型编造日期；
- 意图摘要**不超过 20 个汉字**（时间戳前缀 9 个字符不计入），超出按 17 字 + `...` 截断；英文、数字与专有名词按原样保留；
- 素材口径改为「最后三轮用户消息为主、整个会话上下文校正」：短会话取首条 500 字 + 最近三轮各 400 字并按尾部对齐截取 1200 字；长会话两阶段摘要按首 1200 字 + 中段 800 字 + 尾 2000 字取样，第一阶段提示词显式要求以最后三轮判断当前真实意图；
- 清洗函数新增三层兜底：剥掉模型自带的时间戳（`20261218_`、`202612181702_`、`2026-12-18 17:02_` 等）、剥掉残留的 `（类型）` 括号前缀、剥掉开头称呼；重复前缀不会叠加；
- 仍每 3 个成功轮次重新提炼（`RefreshTurns` 可调）；日期只到「天」，同一天内重提炼不会刷新标题前缀，跨天后自动更新为当天日期；
- 幂等判据从「提示词是否含 `重构` 转义」改为 `/*ZCODE-TITLE-STAMP*/` + `/*ZCODE-TITLE-DATE8*/` 双标记；已打 v11/v12 或旧 `YYYYMMDDHHMM` 版 v13 的文件重跑脚本会先自动还原再按当前版本重打，无需手动回退。

使用方式：`patch-zcode-title-lastturn.bat`（工具箱 `[2]`）。示例：`20261218_修复生产环境登录白屏报错`、`20261218_Excel 导入改造`、`20261218_登录超时根因排查`。还原用 `restore-zcode-title-lastturn.bat`（工具箱 `[14]`），实测还原后与官方干净文件逐字节一致。

### v12：适配 ZCode 4.0.0 / 4.1.2 / 4.2.0 官方标题链路（历史版本）

ZCode 4.1.2 沿用 4.0.0 的链路形态（构建函数双参数、清理函数已简化、trace 助手为 `lr`），仅符号名再次全量重排，且全部改名为等长（2→2 或 3→3），因此 v12 只需派生一套锚点：

| 4.0.0 | 4.1.2 | 作用 |
| --- | --- | --- |
| `woi` / `xoi` | `msi` / `gsi` | 标题提示词 / 语言行插值 |
| `fpc` / `hCe` | `nhc` / `NCe` | 构建标题消息 / 用户消息归一化 |
| `mpc` / `hpc` / `ypc` / `Soi` | `rhc` / `ohc` / `ahc` / `fsi` | 标题清理及其内部助手 |
| `JOt` / `Bzn` | `MDt` / `J5n` | 生成标题候选 / querySource |
| `Coi` | `vsi` | expectedTitleSources |
| `kpc` / `xpc` | `phc` / `fhc` | 短输入阈值 / 尝试入口 |
| `vri` | `dii` | 消息历史读取 |

> **版本判定只能用完整提示词字面量**：4.1.2 的短符号名与包内无关压缩代码重名（`Dtc=` 是 TypeScript 编译选项、`function Ntc(` 是 Map 辅助函数、`Vtc` 是词法分析器符号），用短名探测会误判版本。两个标题脚本的 4.1.2 分支均以 `msi=\`Generate a concise title` / `/*ZCODE-TITLE-V11*/msi=\`` 判定。

ZCode 4.0.0 保留了 3.18.2 的标题链路骨架，但混淆名再次全量重排，且官方做了三处结构性调整，v12 因此不是简单的锚点换名：

- **提示词常量迁移**：`Dtc` → `woi`，模板内新增 `${xoi}` 语言行插值（`xoi = "- Use the user's primary language."`）；v12 整体替换 `woi` 模板，语言参数因此在补丁后自然失效（标题恒为中文规则）；
- **消息构建函数新增语言参数**：`buildTitleMessages`（`Ntc` → `fpc`）官方签名变为 `fpc(e,t)`，第二参数是目标语言；v12 把第一阶段 prompt 放到**第三参数** `p`，调用点同步改为 `fpc(e, vri(...), t.prompt)`；
- **标题清理函数上游简化**：`cleanGeneratedTitle`（`Ltc` → `mpc`）不再调用 sha 解析助手，官方直接 `hpc(t)??ypc(t)` 并用 `Soi=100` 截断；v12 的清理替换体按 4.0.0 名字重写（`hpc`/`ypc`/`Soi`）。

4.0.0 函数名映射（3.18.2 → 4.0.0）：`iRt→YOt`、`t3n→$zn`、`Gtc→Tpc`、`Ktc→Cpc`、`nRt→JOt`、`Mtc→ppc`、`Ntc→fpc`、`Dtc→woi`、`Ltc→mpc`、`Ztc→Epc`、`Vtc→Coi`、`XBn→Bzn`、`dr→lr`、`Htc→kpc`。

| 官方函数（4.0.0） | 作用 | v12 改造 |
| --- | --- | --- |
| `woi` | 标题系统提示词 | 替换为 18 类任务前缀中文 prompt |
| `mpc` | 标题清理 | 整函数替换为 v7 前缀归一化版本 |
| `fpc` | 构建标题消息 | 增加第三参数承载第一阶段 prompt |
| `JOt` | 生成标题候选 | 会话标题分支注入全体用户消息摘要 |
| `$zn` | 尝试入口 | 注入每 N 轮重提炼冷却 |
| `Tpc` | 资格判断 | 去掉 `turnNumber!==0` 门（等长填充） |
| `Epc` | 持久化标题 | 同标题跳过写入 |
| `Cpc` | 生成并持久化 | 摘要经 `JOt` 调用注入 |

验证状态（本机 4.0.0.10870 实测）：补丁在 `zcode.cjs` 副本上执行成功，`node --check` 通过；`restore-zcode-title-lastturn.ps1` 反向替换后与官方原文件 **SHA-256 完全一致**（`0DE95DDD…2F3AFE19`，15,849,173 字节）；重复执行补丁输出「already present」不写入。

验证状态（本机 4.1.2.11125 实测，2026-12-07）：在 `zcode.cjs` 副本上执行 `patch-zcode-title-lastturn.ps1` 输出 `ZCode 4.1.2 title chain (msi/nhc/rhc/MDt anchors)`，写入后 `node --check` 通过；重复执行输出「already present」不写入；改 `-RefreshTurns 5` 触发原地重建（先由 restore 反向、再全量重打）成功；最后 `restore-zcode-title-lastturn.ps1` 反向，结果与官方原文件 **SHA-256 完全一致**（`4D21A0E0…1E284B1D`，15,913,634 字节）。

ZCode 4.2.0 沿用 4.1.2 的链路形态（构建函数双参数、清理函数骨架、`${lang}` 语言行插值），仅符号名再次全量重排，且全部等长改名；提示词模板与 4.0.0 逐字节相同（仅 `woi=`→`mdi=`、`${xoi}`→`${gdi}`）：

| 4.1.2 | 4.2.0 | 作用 |
| --- | --- | --- |
| `msi` / `gsi` | `mdi` / `gdi` | 标题提示词 / 语言行插值 |
| `nhc` / `NCe` | `Lkc` / `SEe` | 构建标题消息 / 用户消息归一化 |
| `rhc` / `ohc` / `ahc` / `fsi` | `Fkc` / `jkc` / `zkc` / `fdi` | 标题清理及其内部助手 |
| `MDt` / `J5n` | `JMt` / `q7n` | 生成标题候选 / querySource |
| `vsi` | `vdi` | expectedTitleSources |
| `phc` / `fhc` | `Hkc` / `Gkc` | 短输入阈值 / 资格判断 |
| `dii` | `dui` | 消息历史读取 |
| `lr` | `ur` | trace 助手 |

> 4.2.0 的官方新增不影响补丁语义：构建标题消息前官方先用 `SEe` 把输入截断到 1200 字符（`pdi=1200`），补丁的两阶段摘要仍按用户消息原文生成；`pdi` 常量不参与补丁替换。版本判定同样使用完整提示词字面量（`mdi=\`Generate a concise title` / `/*ZCODE-TITLE-V11*/mdi=\``）。

验证状态（本机 4.2.0.11320 实测，2026-12-10）：`patch-zcode-title-lastturn.ps1` 在 `zcode.cjs` 副本上输出 `ZCode 4.2.0 title chain (mdi/Lkc/Fkc/JMt anchors)`，写入后 `node --check` 通过；重复执行输出「already present」不写入；`restore-zcode-title-lastturn.ps1` 反向替换后与官方原文件 **SHA-256 完全一致**（`CEF22D5B…357C9B`，16,107,431 字节）。

### v11：嫁接 3.18.2 官方标题链路（3.18.2，历史版本）

ZCode 3.18.2 的标题链路结构未变，但混淆器把**整条链的标识符全部换名**，同时官方做了一处结构性精简：`cleanGeneratedTitle` 不再调用 `b7a`/`k7a` 两个 sha 解析助手（改为 `Ftc`/`Utc`），标题候选的模型绑定也从 `$P()`/`D0()` 改成 `LL()`/`bg()`。v11 因此只做**锚点换名 + 去掉两个已无对应物的子补丁**，业务规则与 v10 完全一致。

官方函数名映射（3.17.2 → 3.18.2）：`EIt→iRt`、`gNn→t3n`、`P7a→Gtc`、`D7a→Ktc`、`TIt→nRt`、`_7a/v4a→Mtc`、`y7a/b4a→Ntc`、`g7a/y4a→Dtc`、`v7a/S4a→Ltc`、`O7a→Ztc`、`E7a→Vtc`、`A7a→Htc`、`fNn→XBn`、`h7o→zYo`、`jwe/qke→XTe`、`Sr/yr→dr`、`U_/K0→by`、`PP/$P→LL`、`A0/D0→bg`。

| 官方函数（3.18.2） | 作用 | v11 改造 |
| --- | --- | --- |
| `Dtc`（system prompt） | 标题生成提示词 | 替换为 18 类开发任务中文提示词，全角括号后不加空格 |
| `Ltc`（cleanGeneratedTitle） | 标题清洗 | 换为 v7 解析器：半角括号归一、未知类型按关键词映射到 18 类、吞掉括号后空格（长度上限改用官方 `zYo`） |
| `Ntc` + 调用点 `_=Ntc(e),v=this.createEvent` | 构造消息 | 增加可选第二参数作为 system prompt（两阶段摘要通道） |
| `Ktc` 内 `nRt` 调用 | 标题候选生成 | 输入改为全体用户消息压缩摘要（首 700 + 近 6×220 / 长会话两阶段） |
| `Gtc` 的 `turnNumber!==0` | 仅首轮触发 | 等长注释填充移除，交给冷却逻辑 |
| `t3n`（seed 入口） | 触发守卫 | 每 N 个成功轮次重提炼（`sessionTitleGenerationTurn` 冷却标记，默认 3） |
| `Ztc`（persist） | 持久化 | 标题未变化时跳过写库（避免每次刷新都发 SessionTitleUpdated） |
| `iRt` 调用点的 `deferIfProviderRuntimeHeadersRefresh` | 把内联标题尝试推迟到 runtime headers 刷新之后 | 改为 `!1`，恢复内联尝试（理由同 v10 章节） |
| `Htc=10` 短输入门槛 | 当前输入少于 10 字符不触发标题 | 降为 1：v11 用整会话摘要，短轮次仍是有效刷新点 |
| `Ktc.call` 的 `.catch` | 失败只记日志 | 重置 `sessionTitleGenerationAttempted`，失败轮次不计入冷却 |

**相对 v10 去掉的两项**：① 标题模型 `reasoningLevel` 绑定改造——3.18.2 已把绑定收敛进 `LL()`/`bg()`，官方行为即为 v10 实测可用的 `values[0]`（low）档；② `%TEMP%\zcode-title-diag.log` 失败诊断——那是 3.17.2 排查期的一次性探针，锚点（`K0(I,()=>a.generateText(...))`）在新版已改为 `by(P,()=>c.generateText(...))`，不再随补丁安装。

验证状态（本机 3.18.2.10443 实测）：补丁可重复执行（第二次输出「already present」不再写入）；`restore-zcode-title-lastturn.ps1` 逐块反正后与官方 `zcode.cjs` **逐字节一致**（`cmp` 比对通过）。升级到 3.18.x 时 ZCode 会覆盖 `zcode.cjs` 回到官方态，直接重跑工具箱 `[2]` 即可。

### v10：嫁接 3.17.2 官方标题链路（历史版本，已由 v11 取代）

ZCode 3.14.3 起官方恢复了标题自动生成（`generateTitleCandidate` 独立模型请求），3.14.1 时代的 v4–v7 锚点随之全部失效。v10 在**官方新链路**上重建本项目的全部标题规则（锚点均经静态分析验证唯一）。v10 与 v9 逻辑完全相同，仅因 3.17.2 混淆器整体换名而更新全部锚点；官方函数名映射：`Qkt→EIt`、`w2n→gNn`、`D4a→P7a`、`M4a→D7a`、`Zkt→TIt`、`v4a→_7a`、`b4a→y7a`、`y4a→g7a`、`S4a→v7a`、`w4a→b7a`、`T4a→k7a`、`EBo→h7o`、`jwe→qke`、`PP→$P`、`A0→D0`、`U_→K0`、`R4a→A7a`、`v2n→fNn`、`P4a→E7a`、`Sr→yr`：

| 官方函数（3.17.2） | 作用 | v10 改造 |
| --- | --- | --- |
| `g7a`（system prompt） | 标题生成提示词 | 替换为 18 类开发任务中文提示词，全角括号后不加空格 |
| `v7a`（cleanGeneratedTitle） | 标题清洗 | 换为 v7 解析器：半角括号归一、未知类型按关键词映射到 18 类、吞掉括号后空格 |
| `y7a` + 调用点 | 构造消息 | 增加可选第二参数作为 system prompt（两阶段摘要通道） |
| `D7a` 内 `TIt` 调用 | 标题候选生成 | 输入改为全体用户消息压缩摘要（首 700 + 近 6×220 / 长会话两阶段） |
| `P7a` 的 `turnNumber!==0` | 仅首轮触发 | 等长注释填充移除，交给冷却逻辑 |
| `gNn` | 触发守卫 | 每 N 个成功轮次重提炼（`sessionTitleGenerationTurn` 冷却标记，默认 3） |
| `EIt` 调用点的 `deferIfProviderRuntimeHeadersRefresh` | 3.16.3 起新增：把内联标题尝试推迟到 runtime headers 刷新之后 | 改为 `!1`，恢复 3.14.1 的内联尝试。两个官方 `shouldRefreshBeforeModelRequest` 实现都恒返回 `true`，而 `gNn` 在推迟标志为真且需刷新时直接 `return false`，等于每次 turn 都跳过内联生成、完全依赖 turn 末尾的 `DBo` 兜底；实测 3.16.3 重启后连续 20+ 分钟活跃会话**一条 `session_title` 请求都没发出**（不是失败，是根本不发起）。清掉标志后由 `_7a` 自带的 `refreshRuntimeHeadersBeforeAttempt` 在真正请求前按需刷新 |
| `_7a` 的 `bind`（auxiliary 模型参数） | 官方 `$P()` 固定 `reasoningLevel.values[0]`（low） | 保持官方 low 档，仅保留 5e3 输出上限。历史改造曾改为传会话档位（max），实测用量表 `variant=max` 为 **0 成功 / 2 失败**，失败均在 ~1ms 内结束且无 provider status code（网关在非流式标题请求上直接断开）；low 为 110 成功 / 13 失败、disabled 为 22 / 1，low 才是长期可用的配置 |
| `O7a` | 持久化 | 标题未变化时跳过写库（避免每次刷新都发 SessionTitleUpdated） |

助手回复永不进入标题模型输入（摘要只取用户消息），规避回答首行被误存为标题的问题——与 v5 相同。`-RefreshTurns` 默认 3，还原脚本按原位逐块反替换，回写后与出厂 `zcode.cjs` 字节一致（已实测 SHA-256 比对）。已打过旧版补丁的文件重跑补丁时，脚本比对冷却轮次、提示词代次、档位绑定形态与推迟标志，任一项与本脚本不符就先原位还原、再整体重打（其他补丁不受影响），因此重跑一次即可把安装目录升级到当前形态。v9（3.16.3）用户升级到 3.17.2 后，ZCode 覆盖 `zcode.cjs` 即回到官方态，直接重跑本补丁即可。

### v9：嫁接 3.16.3 官方标题链路（历史版本，已由 v10 取代）

### 标题持续重提炼（已整合进 v6，3.14.1）

该能力已内置到 `patch-zcode-title-lastturn.ps1` 和工具箱 `[2]`，不再单独占用菜单项。它把“只生成一次”改成“每 N 个成功轮次重新提炼”，适合话题会持续变化的长会话：

- 从 `Pba` 移除一次性 `sessionTitleGenerationAttempted` 限制；
- `Wwn` 用 `sessionTitleGenerationTurn` 做冷却：每 `RefreshTurns` 个成功轮次才允许再次生成；
- 仍然使用 v6 的“会话整体用户消息”作为标题输入；
- `Oba` 在新标题与当前标题完全相同时跳过写回，减少标题抖动；
- `titleSource=custom` 永不覆盖；失败/取消仍在下一成功轮次立即重试；
- `RefreshTurns` 默认 3；`-RefreshTurns 1` 表示每个成功轮次都重提炼。统一工具箱勾选 `[2]` 时会像纱浓度一样交互询问 N（命令行传 `-RefreshTurns` 则跳过询问）。

使用方式：

- 打补丁：直接运行 `patch-zcode-title-lastturn.bat -RefreshTurns 5`，或工具箱 `[2]`；
- 还原：`restore-zcode-title-lastturn.bat`，或工具箱 `[14]`，会连同 refresh 一起还原；
- 修改 N：先运行 `restore-zcode-title-lastturn.bat` 完整还原，再用新的 `-RefreshTurns` 重新打；脚本运行中不会直接改已有 refresh 的 N。

注意：这是“每 N 轮重提炼”，不是语义级话题变化检测；如果希望“话题真正变化时才改标题”，需要额外的语义比较或模型判断，当前变体不包含。当前签名仅适配 ZCode 3.14.1。

---

## 三、桌面壁纸补丁

把 ZCode 桌面端窗口根背景（深/浅色主题下的纯色底）替换为一张照片：照片经等比缩放（长边 1920px）+ JPEG 压缩后以 data URI 形式内嵌进渲染层 CSS，整窗可见；聊天内容区叠加一层跟随主题色的半透明「纱」，纱越薄照片越清晰，越厚文字越易读。

**内置壁纸**：`wallpapers/` 目录自带 8 张（五路财神 / 仙逆佳人 / 水墨武士 / 女仆 / 白衬衫 / 动漫阳台 / 动感少女 / 水墨日出），也可在菜单选 `[0]` 输入任意本机图片路径（支持中文路径）。

**打补丁 / 换图**

1. 完全退出 ZCode（托盘图标右键 → Quit）
2. 双击 `patch-zcode-wallpaper.bat`（或 `zcode-toolbox.bat` 选 `[3]`）
3. 菜单选壁纸编号 + 输入纱浓度（0–85，`0` = 纯照片，越大纱越实、照片越淡，默认 60）
4. 完成后自动重启 ZCode

**随时换图**：直接再次运行 `patch-zcode-wallpaper.bat`，选另一张图或调整纱浓度即可，无需先还原。换图/还原基于当前 asar 原位操作，不会影响字体补丁和更新禁用补丁。

**还原**

1. 完全退出 ZCode
2. 双击 `restore-zcode-wallpaper.bat`（或工具箱选 `[15]`）：优先从当前 asar 原位剥除壁纸块（字体/更新补丁保留）；当前 asar 无可识别壁纸块时才回退备份 verbatim 还原

**工作原理与安全机制**

- **asar 重打包**（与字体补丁的等长替换不同，照片无法塞进等长窗口）：脚本自带 PowerShell 版 asar 读写器，解包 → 追加壁纸 CSS 块 → 重算全部文件偏移 → 重新打包。除目标 CSS 追加一段带 `ZCODE-WALLPAPER-PATCH` 标记的规则外，其余 27000+ 个文件逐字节保持不变（已实测比对）。产物已通过官方 `@electron/asar` 工具读取验证；本机 ZCode.exe 未启用 asar 完整性熔丝（EnableEmbeddedAsarIntegrityValidation），重打包可被正常加载。
- **自动备份**：首次打补丁时对当前 `app.asar` 做字节级备份（`app.asar.wallpaper-backup` + SHA-256 指纹）；若当前 asar 已含壁纸补丁而备份缺失，用「剥除补丁块」方式重建干净基线。还原即 verbatim 恢复备份。
- **幂等与状态识别**：重复运行自动识别已打补丁状态并支持换图；检测到损坏的补丁块时拒绝执行并提示先还原。
- **重跑自检（2026-10-15 新增）**：重打包写盘前从磁盘重读源 asar，逐字节抽检 `package.json`（Electron 启动入口）与 `out/main/index.js` 两个哨兵文件，与源不一致立即中止且原 asar 不动——杜绝重跑 / 还原场景下 asar 重建错位导致 ZCode 无法启动的问题（详见「互不影响保证」章「重跑安全」）。
- **与字体补丁共存**：字体栈在 CSS 补丁块之前，互不干扰；打壁纸补丁前打过字体补丁，还原壁纸后字体补丁仍然保留。
- **版本保护**：渲染层 CSS 按运行时从 asar 头部动态发现（`out/renderer/assets/styles-*.css` 唯一命中；3.14.1 为 `styles-C8Nayk5k.css`，3.16.3 为 `styles-9Z13W0KP.css`，3.17.2 为 `styles-NK68EN_n.css`，3.18.2 为 `styles-D4aYlB9N.css`），找不到唯一目标时拒绝执行。3.16.3 起 asar 头部带每文件 integrity（SHA256），重打包时未触碰文件的 integrity 原样保留、被替换文件重算，Electron 加载器校验依然通过。

> 升级注意：ZCode 升级会覆盖 `app.asar`（CSS 文件名随版本变化），壁纸补丁随之失效——先运行还原，再重打（脚本按 `styles-*.css` 通配动态定位，无需改代码即可适配新文件名）。

---

## 四、更新检查禁用补丁

ZCode 桌面端启动时会检查更新并每小时轮询一次，检测到新版本后侧边栏左上角常驻一枚绿色「更新」徽标（点开就是提示重启安装）。本补丁让应用走其自带的「product flavor 禁用更新」分支：不再发起任何更新检测请求，徽标永远不会出现；是否升级、何时升级完全由用户手动决定（自行下载新安装包覆盖安装即可）。

**打补丁**

1. 完全退出 ZCode（托盘图标右键 → Quit）
2. 双击 `patch-zcode-updates.bat`
3. 补丁完成后自动重启 ZCode

**还原**

1. 完全退出 ZCode
2. 双击 `restore-zcode-updates.bat`，从备份恢复原始 `app.asar` 并重启 ZCode，更新检测恢复如初

**工作原理与安全机制**

- **单一入口，等长替换**：更新逻辑只在主进程包 `out/main/index.js` 初始化（`initAutoUpdater`，全包唯一调用点；host/worker/preload 均无更新逻辑）。初始化函数的第一个分支就是应用自带的禁用开关（`enabled===!1`（严格相等布尔 false）时清掉轮询定时器直接返回），补丁把唯一调用点的 `enabled:<id>==="production"`（`<id>` 是构建期常量 `"production"`：3.14.1 为 `Ge`、3.16.3/3.17.2 为 `pt`、3.18.2 为 `ht`）**等长替换**为 `enabled:<id>&&!1/*xxxxxxx*/`（同样是 25 字节窗口，全文件仅 15 个字节变化），asar 头部偏移与文件大小不变，无需重打包。

自 3.18.2 适配起，`<id>` 不再写死在脚本里：补丁先用正则 `enabled:(\w+)==="production"` 捕获本机真实的标识符再派生替换串，且**替换后的形态保留该标识符**（`&&!1` 求值为布尔 false，注释填充保持等长），因此还原时不依赖任何外部映射，也能反推出原串做字节级回滚。识别不到唯一命中时仍然拒绝执行。

> 3.18.2 首次适配曾采用 `&&0`（数字 0）形态，在该版上**静默失效**：3.18.2 的调用点变为 `enabled:ht==="production"&&nh`（多了 `&&nh` 项），且禁用守卫是严格相等 `enabled===!1`——数字 `0` 不满足 `0===false`，守卫不触发，更新器照常初始化、徽标照常出现（补丁字节明明在位却无效）。当前版本已改为 `&&!1` 布尔形态并修复此问题；旧 `&&0` 形态的 asar 会被补丁脚本自动识别并原位升级，无需先还原。
- **禁用后的行为**（静态分析确认）：启动检查与每小时轮询均不注册；`UpdateStateChanged` / `UpdateReady` 不再广播；侧边栏绿色徽标由渲染层订阅这些状态渲染，状态恒为 idle，徽标不会出现；菜单「检查更新」点击后返回禁用态（渲染层弹「开发环境不检查更新」提示，不发起网络请求）。设置里的 `autoDownloadAndInstallUpdates` 开关只控制自动下载，与本补丁无关、互不影响。
- **自动备份与幂等**：与字体补丁同机制——首打时字节级备份当前 `app.asar`（`app.asar.updates-backup` + SHA-256 指纹）；备份缺失时从补丁态反向重建；重复运行自动识别已打补丁状态；写入前后自检（窗口内差异字节数必须等于两个窗口串的逐字符差异数：全新打补丁 15 字节、旧 `&&0` 形态升级 4 字节，tmp 文件通过 asar 解析校验后才替换）。
- **与其他补丁共存**：字体/壁纸补丁只改渲染层 CSS，本补丁只改主进程 `index.js`，互不干扰。
- **版本保护**：`app.asar` 内找不到目标片段（说明 ZCode 版本已变化）时拒绝执行。

> 升级注意：ZCode 升级会覆盖 `app.asar`，更新检测会随新版恢复——在新版 `app.asar` 上重跑 `patch-zcode-updates.bat` 即可（脚本会以新版 asar 作为新的备份基线；若签名因版本变化无法匹配，脚本会拒绝执行，等待工具包适配）。

---

## 五、定时任务时区修复补丁

让 ZCode 的定时任务（cron 自动化）按**上海时间（UTC+8）**解释和触发。补丁不改动 ZCode 程序文件，也不需要提前退出 ZCode。

### 问题背景

- 本机 Windows 系统时区是正确的「中国标准时间」，但**系统级环境变量 `TZ=UTC`** 把它覆盖了；
- ZCode 基于 Electron/Node.js，解析本地时区时**优先读 `TZ` 环境变量**，于是整个 ZCode 进程（包括 cron 定时任务的「本地时区」）被当成 UTC，定时任务比上海时间提前 8 小时触发；
- 验证方法：ZCode 会话内 `echo $TZ` 输出 `UTC`；`node -e "console.log(Intl.DateTimeFormat().resolvedOptions().timeZone)"` 输出 `UTC` 而非 `Asia/Shanghai`。

### 使用方法

1. 双击 `patch-zcode-timezone.bat`（或 `zcode-toolbox.bat` 选 `[5]`）
2. 脚本依次：诊断三层时区来源 → 记录还原点（`zcode-timezone-state.json`）→ 设置**用户级**环境变量 `TZ=Asia/Shanghai`（用户级变量会遮蔽系统级 `TZ=UTC`，无需管理员权限，系统级原值保持不动）
3. 设置完成后**退出并重启 ZCode 才生效**：脚本检测到 ZCode 正在运行时会提示手动重启（托盘图标右键 → Quit 后再启动）；ZCode 未运行时自动拉起

### 生效范围与说明

- 对当前用户**新启动的进程**生效；打补丁之前已经开着的窗口（正在运行的 ZCode、旧终端）保持旧时区，重开后恢复；
- ZCode 重启后，新创建的定时任务按上海时间解释；
- Git Bash 的 `date` 命令不识别 `Asia/Shanghai`（MSYS 运行时无 zoneinfo），仍显示 GMT——这只是 Git Bash 的显示行为，与 ZCode 定时任务无关；
- 重跑此补丁是幂等的（已打过则不重复写）。

### 还原

双击 `restore-zcode-timezone.bat`（或工具箱选 `[17]`）：按还原点恢复用户级 `TZ` 的旧值（原本未设置则删除该变量），系统级 `TZ=UTC` 重新生效。还原后重启 ZCode。

---

## 六、用量历史保留补丁

停用 ZCode 的用量统计 30 天滚动清理，让设置页「累计 Token 数」跨月持续累加、不再随高峰日出窗而缩水。需要提前退出 ZCode。

> **ZCode 3.18.2 起本补丁已自动判定为「无需打补丁」**：官方删掉了 30 天清理——`recordModelUsage`/`upsertTurnUsage`/`upsertToolUsage` 现在只做 UPSERT、不再调用清理函数，全包搜索也没有任何按时间删除 `model_usage`/`turn_usage`/`tool_usage` 的语句（`queryAppUsage` 的 `started_at >= ?` 只是界面查询区间，不是删除）。补丁检测到构建内不存在用量表 DELETE 时会打印「this build keeps usage history itself」并以成功状态退出，不再报 `unknown zcode.cjs state`。

### 问题背景

- 设置 → 使用统计里的「累计 Token 数」并非终身累计：agent 运行时只保留**最近 30 天**的用量明细，每写入一条新的用量记录（`model_usage` / `turn_usage` / `tool_usage`），都会顺带执行 `DELETE ... WHERE started_at < 当前时间 - 30 天`；
- 于是每当用量高峰日滑出 30 天窗口，累计值就往下掉——例如 9 月中旬每天约 1 亿 token 的高峰出窗后，累计从 20 多亿回落到 14.9 亿；
- 单次请求的 token 口径为「输入 + 输出（含缓存读取与缓存写入）」，缓存命中全额计入，这是数字庞大的主因，与本补丁无关。

### 补丁原理

修改安装目录 `resources\glm\zcode.cjs` 中保留期常量（minified 变量名随版本变化，脚本用正则捕获）：

```text
mos=30,hos=mos*24*60*60*1e3   →   mos=30,hos=9e15/*xxxxxxxx*/
```

等长 27 字节原位替换（16 字节差异），把保留期从 30 天改为约 28.5 万年——清理语句仍在执行，但永远匹配不到任何数据。`hos` 仅被清理函数引用，无其他行为变化；显式传入 `beforeTime` 的调用方（当前不存在）仍可主动清理。

### 使用方法与安全机制

1. 完全退出 ZCode（托盘图标右键 → Quit）
2. 双击 `patch-zcode-usage.bat`（或工具箱选 `[6]`）
3. 脚本依次：定位安装目录 → 识别当前补丁状态 → 备份干净原始文件（写入目标文件同目录，指纹存 `zcode.cjs.usage-backup.sha256`）→ 等长替换 → 自动重启
4. 幂等可重跑；版本更新导致目标片段变化时拒绝修改（unknown state），不会盲写

**注意**：打补丁之前已被清理掉的用量数据无法找回，累计值从打补丁当天起重新只增不减。

### 还原

双击 `restore-zcode-usage.bat`（或工具箱选 `[18]`）：优先在当前文件上原位反替换（保留同文件的其他补丁，如标题修复），必要时回退到干净备份整文件还原。还原后重启 ZCode，30 天滚动清理恢复。

---

## 七、挡位壁纸补丁（思考级别联动）

壁纸跟随输入框工具栏的「思考级别」下拉（低 / 高 / 最高）自动切换：每一档配一张图，切换档位的瞬间背景即时更换。纯 CSS 实现——ZCode 渲染层有一个隐藏状态节点实时携带当前档位属性（`data-thought="..."`），补丁向渲染层 CSS 追加一段基于 `:has()` 选择器的规则块，React 更新属性时浏览器自动重新匹配，**不注入任何 JavaScript**。

**档位与图片映射**：图片放 `images/` 目录，命名 `M1`–`M4`（jpg / jpeg / png / bmp / gif 均可），脚本按现有文件自动选择映射方案。jpg / jpeg / png / bmp 统一等比缩放（长边 1920px）+ JPEG q82；**gif 以原始字节内嵌、保留动画**，不缩放也不重编码（重新编码会只剩首帧），单张上限 2 MB，超限自动降级为首帧静态图并在编码阶段提示。**「关闭思考」不配图**——关闭时背景回归默认（打过桌面壁纸补丁则显示其壁纸）；其余所有思考档位都有对应图片：

| 文件 | 4 张图（M1–M4） | 3 张图（M1–M3） |
| --- | --- | --- |
| `M1.*` | 挡 1：极低 / 低（minimal、low） | 挡 1：极低 / 低（minimal、low） |
| `M2.*` | 挡 2：中（medium，及通用开启 on 等） | 挡 2：中 / 高（medium、high，及通用开启） |
| `M3.*` | 挡 3：高 / 极高（high、xhigh） | 挡 3：最高（xhigh、max、ultra） |
| `M4.*` | 挡 4：最高 / 极致（max、ultra） | — |

- **每一档都换图、无兜底图**：脚本只生成各挡位的 `:has()` 覆盖规则，不再设基础背景图——任何未映射的档位值（关闭、未知新值）都自然回落到默认背景或静态壁纸，四张图各自只服务自己的挡位；
- 「通用开启」（on / enable / enabled / true）是部分模型的"开启思考但不分级"取值，归入挡 2；
- 张数 3–4 张任意；超过 4 张只取前 4 张（ZCode 档位值共 off / on / minimal / low / medium / high / xhigh / max / ultra 九种归一值）；
- 换图只需替换同名文件后重跑补丁（脚本幂等，可反复运行重设）。

**打补丁 / 换图**

1. 完全退出 ZCode（托盘图标右键 → Quit）
2. 双击 `patch-zcode-wallpaper-gear.bat`（或 `zcode-toolbox.bat` 选 `[7]`）
3. 确认菜单列出的档位 → 文件映射，输入纱浓度（0–85，默认 60，含义与桌面壁纸补丁相同）
4. 完成后自动重启 ZCode；切换思考级别即可看到背景切换

**还原**

1. 完全退出 ZCode
2. 双击 `restore-zcode-wallpaper-gear.bat`（或工具箱选 `[19]`）：从当前 asar 原位剥除挡位壁纸块，字体 / 静态壁纸 / 禁更新等其它补丁全部保留

**工作原理与安全机制**

- **asar 重打包**：与桌面壁纸补丁同技术——解包 → 剥旧块 → 追加新 CSS 块 → 重算偏移 → 重打包，其余 27000+ 文件逐字节不变（已实测比对，产物通过官方 `@electron/asar` 读取验证，并在隔离副本上完成真实启动验证）。
- **独立标记与备份**：CSS 块用 `ZCODE-GWP-GEAR-WALLPAPER-BEGIN/END` 标记，备份文件为 `app.asar.gwp-backup` + SHA-256 指纹，与桌面壁纸补丁（`ZCODE-WALLPAPER-*` / `app.asar.wallpaper-backup`）完全隔离，可共存、可分别还原。
- **幂等与状态识别**：重复运行自动换图换浓度；损坏块拒绝执行并提示先还原。
- **重跑自检（2026-10-15 新增）**：重打包写盘前从磁盘重读源 asar，逐字节抽检 `package.json`（Electron 启动入口）与 `out/main/index.js` 两个哨兵文件，与源不一致立即中止且原 asar 不动——杜绝重跑 / 还原场景下 asar 重建错位导致 ZCode 无法启动的问题（详见「互不影响保证」章「重跑安全」）。
- **版本保护**：渲染层 CSS 按运行时从 asar 头部动态发现（`out/renderer/assets/styles-*.css` 唯一命中），找不到唯一目标时拒绝执行；3.16.3 起 asar integrity 保留/重算策略与桌面壁纸补丁一致。

> 升级注意：与桌面壁纸补丁相同——ZCode 升级覆盖 `app.asar` 后失效，重跑本补丁即可（CSS 文件名动态发现，无需等适配）。

---

## 八、开机动画补丁（启动片头）

参考 [dsh-boot-animation](https://github.com/NativeDog1/dsh-boot-animation) 的播放规则，给 ZCode 桌面版加一段**开机片头**：每次启动 ZCode 在窗口里播放一次视频，铺满整个窗口，点任意处或按 Esc 跳过，播完自动淡出，不打断任何功能。

**播放规则（与参考项目一致的决策契约）**

| 场景 | 行为 |
| --- | --- |
| 启动 ZCode | 播一次（等应用自身启动完成、界面就绪后再盖上来） |
| 视频自然播完 | 保留最后一帧 240 ms，再用 0.8 秒缓动溶开，同时把画面轻微推近 3%；淡出期间不拦截鼠标，界面可立即操作 |
| 同一窗口按 F5 刷新 | **不重播**（`sessionStorage` 记录，窗口关闭才清除） |
| 下次启动 / 重新打开窗口 | 再播一次 |
| 点任意处 / 按 Esc | 立即淡出并停止（不再阻塞界面） |
| 视频出错 / 25 秒内没播完 | 立即淡出并停止，绝不黑屏卡死 |
| 更新小窗（`windowKind=update-status`） | **不播**（同一入口页，脚本内显式排除） |
| 自动播放策略 | 先静音播放（Chromium 必然放行），随后尝试取消静音；若系统不允许有声自动播放，静默回退为静音继续播 |

**片源**：把片头视频放进工具包目录的 `boot-animation/`（支持 `.mp4` / `.webm` / `.mov`，单文件上限 12 MB）。目录里只有一个视频时直接使用；有多个时脚本会列出带编号和文件大小的清单让你选（直接回车默认第 1 个，输入 `q` 取消且不改动任何文件）；自动化场景可用 `-Clip <完整文件名或去扩展名>` 跳过选择。仓库自带 `deepseek-brand-intro.mp4`（1280×720、7 秒、1.25 MB）作为默认片源；换成自己的片子后重跑补丁即可。

**打补丁 / 换片**

1. 完全退出 ZCode（托盘图标右键 → Quit）
2. （可选）把新的片头视频放进 `boot-animation/`
3. 双击 `patch-zcode-boot-animation.bat`（或 `zcode-toolbox.bat` 选 `[8]`）
4. 完成后自动重启 ZCode，片头即生效

**还原**

1. 完全退出 ZCode
2. 双击 `restore-zcode-boot-animation.bat`（或工具箱选 `[20]`）：从当前 asar 原位剥除动画块，字体 / 壁纸 / 挡位壁纸 / 禁更新等其它补丁全部保留

**工作原理与安全机制**

- **注入点**：整个功能是追加到 `out/renderer/index.html` 的一段块（`<style>` + 覆盖层 `<div>` + `<script>`），在 `</body>` 之前插入，用 `ZCODE-BOOT-ANIMATION-BEGIN/END` 注释标记。选它而不是改渲染层 bundle，是因为 bundle 文件名带构建哈希、内容是压缩过的；`index.html` 名字稳定、可读，只需要锚点 `</body>` 存在。
- **片源自包含**：视频以 `data:video/*;base64` 内嵌在 `index.html` 里，运行时不读磁盘，工具包目录移动或删除都不影响已装好的补丁。
- **不抢跑**：等 ZCode 自己的启动信号（`zcode-react-startup-ready` 事件或 `body.zcode-startup-ready`）后再开播，另有 2.5 秒兜底，不会永远等不到。
- **失败不改坏宿主**：`ended` / `error` / 25 秒超时三条路径都汇到同一个「淡出并移除」，覆盖层只在自己可见时拦截点击。
- **asar 重打包**：解包 → 剥旧块 → 插入新块 → 重算偏移 → 重打包。除 `index.html` 外其余 27772 个文件逐字节不变（已实测比对），被替换文件的 asar integrity 按 electron/asar 格式重算并通过校验。
- **独立标记与备份**：`ZCODE-BOOT-ANIMATION-*` 标记 + `app.asar.boot-backup` + SHA-256 指纹，与其它 asar 补丁完全隔离。
- **幂等**：重复运行自动「剥旧块 → 写新块」，已实测同一输入产物逐字节一致；损坏块拒绝执行并提示先还原。
- **重跑自检**：重打包写盘前从磁盘重读源 asar，逐字节抽检 `package.json` 与 `out/main/index.js` 两个哨兵文件，任何错位立即中止且原 asar 不动。
- **版本保护**：`out/renderer/index.html` 找不到、或其中没有 `</body>` 时拒绝执行（说明 ZCode 版本结构变了，等适配）。

**已验证项（本机隔离副本实测）**

- 在已打挡位壁纸补丁的真实 asar 上打补丁：文件数 27773 不变，除 `index.html` 外 27772 个文件逐字节一致；
- `index.html` 中标记各 1 处、data URI 存在、块位于 `</body>` 之前，内嵌 base64 解码后的 SHA-256 与源视频一致；
- 被替换文件的 `integrity.hash` 与 `integrity.blocks` 均与重算结果一致；
- 重复运行产物与首次产物**逐字节相同**（幂等）；
- 还原后 `index.html` 与原始文件**逐字节相同**；
- 真实 Chromium 渲染验证：覆盖层铺满视口、视频 `readyState=4` 正常播放、按 Esc 立即移除并写入 `sessionStorage` 标记。

> 升级注意：与其它 asar 补丁相同——ZCode 升级覆盖 `app.asar` 后失效，重跑本补丁即可。片源要求视频编码能被 Chromium 解码（H.264 / VP9 / AV1 均可）；过大的片子（>12 MB）建议先压到 720p 再放进去。

---

## 九、输入框水印文字补丁（大 Z → 文字）

新建任务页（空输入框状态）居中那个大 Z 水印，把它换成一行文字水印（默认 `DeepSeek Harness`）。

**水印的来源**（3.16.3 实测；3.17.2 与 3.18.2 中 `data-v4-draft-logo`、`aspect-[5/4]` 与 `viewBox="0 0 400 320"` 锚点均仍然存在）：它与问候语在同一个组件里，渲染为 `<div aria-hidden="true" class="... aspect-[5/4] w-[min(72vw,25rem)] ...">` 容器内的两个节点——暗色主题是 `img[data-v4-draft-logo="dark"]`（一个 436×360 的 SVG data URI），亮色主题是内联 `<svg width="400" height="320" viewBox="0 0 400 320">`。

**补丁原理**：不碰 JS bundle，只向渲染层 `styles-*.css` 追加一段带 `ZCODE-DRAFTLOGO-PATCH-BEGIN/END` 标记的 CSS 块——先 `display:none` 隐藏上面两个节点，再用容器 `::after` 的 `content:"…"` 直接画**真实 CSS 文字**（不是背景图）。

**字体**：`font-family: "LXGW WenKai", "LXGW WenKai Lite", "LXGW WenKai Screen", var(--font-sans, "Segoe UI Semibold"), "Segoe UI Semibold", "Segoe UI", Inter, Arial, sans-serif`——优先**霞鹜文楷**（本机用户目录已安装 `LXGWWenKai-Regular.ttf`，Chromium 实测 `document.fonts.check('500 78px "LXGW WenKai"') = true`），未安装时回退 `--font-sans`，也就是第 1 章字体补丁改写的界面字体变量。之所以能复用，是因为水印是 CSS 文字：SVG 以图片形式加载时看不到 CSS 变量、也用不了 web 字体。注意族名只用英文：脚本以无 BOM 的 UTF-8 保存，PowerShell 5.1 会按 GBK 读取中文族名导致乱码（实测 `霞鹜文楷` 被读成 `闇為箿鏂囨シ`），所以中文别名不写入 CSS。

**尺寸与位置**：单行文字，`font-size: 78px`、字距 `.05em`、字重 500；`::after` 用 `left:50%;transform:translateX(-50%);width:max-content` 让盒子**正好包住文字**（关键：`background-clip:text` 只会在元素盒子范围内绘制渐变，盒子比文字窄时两端会被「截断」），再用 `top:-40%;bottom:62%;padding-bottom:12px` 贴住下沿。900×600 视口实测：水印文字宽 749px、盒子宽 749px（不截断），文字底边 y=250、问候语顶边 y=280，**间距 30px**。

**明暗两套配色**：ZCode 用 `@media (prefers-color-scheme: dark)` 切主题（已核对其编译产物），所以补丁写了两套渐变——**暗色主题用偏白墨色**（`#FFFFFF → #B6BCC7`），**亮色主题用偏黑墨色**（`#3B4048 → #171A1F`），通过 `background-clip:text` 上色；由于深墨在浅底上更「吃」，亮色分支的透明度取暗色的 1.5 倍。`-Opacity` / 交互输入只影响暗色主题的基准值。

**用法**：

1. 完全退出 ZCode（托盘图标右键 → Quit）
2. 双击 `patch-zcode-draft-logo.bat`（或工具箱 `[9]`）
3. 输入水印透明度 5–45（这是**暗色主题**的基准值，`16` 最接近原 Z 的观感；亮色主题自动按 1.5 倍渲染，直接回车即用默认值）
4. 完成后自动重启 ZCode

**换文字 / 换透明度**：重跑即可，只替换自己的 CSS 块，壁纸补丁与字体补丁原样保留。文字也可在命令行直接指定：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File patch-zcode-draft-logo.ps1 -Text "your text" -Opacity 20
```

**还原**：`restore-zcode-draft-logo.bat`（或工具箱 `[21]`）——优先在当前 asar 上剥除自己的块（壁纸 / 字体 / 开机动画全部保留）；只有两个标记被破坏时才回退到 `app.asar.draftlogo-css-backup.bin`，届时会提示「该还原点不含之后新增的 CSS 块」并要求确认。

**安全机制**：与壁纸补丁同一套 asar 重建器——只改一份 CSS，其余 27000+ 文件逐字节复制；写盘前用 `package.json` 与 `out/main/index.js` 两个哨兵文件逐字节比对，任何错位立即中止且原 asar 不动；重跑时只剥自己的块，不会重复叠加。

> 升级注意：ZCode 升级会覆盖 `app.asar`，补丁随之失效，重跑一次即可（脚本按 `styles-*.css` 通配定位，不写死文件名哈希）。若新版本改了水印节点的 DOM 结构，`::after` 的选择器可能匹配不到，表现为「Z 没了但文字也没出来」——此时用 `[21]` 还原，等工具包适配。

---

## 十、应用图标补丁

把 ZCode 在 Windows 上显示的图标换成自定义图标，**不修改 `ZCode.exe`**，因此不动数字签名、不触发杀软误报。

**覆盖的五类位置**：

| 位置 | 实际目标 | 说明 |
| --- | --- | --- |
| 托盘图标 | `resources\tray_icon.ico` | 主进程 `resolveDesktopTrayIconPath` 在打包态直接读取该文件 |
| 窗口 / 任务栏图标 | `resources\icon_windows.png` | 主进程 `new BrowserWindow({ icon })` 使用该 PNG |
| 「关于」窗口 / 拖拽图标 | `resources\icon.png` | `resolveAboutIconPath` 给关于窗口设图标；`resolveZCodeIcon` 生成 64 px 的拖拽预览图——Windows 同样读这个文件 |
| 侧边栏左上角 logo | `app.asar` 渲染层 `styles-*.css` 追加块 | 那个 Z 是组件内联 `<svg viewBox="0 0 256 218">`（渲染层画的，不在 resources 里）；补丁隐藏其 `path`，再按 `-SidebarStyle`（默认 `auto`）绘制：**浅色图标保留原色**，**深色图标转成主题色剪影**（白色鲸鱼画在深色品牌块上，与原 Z 同观感）——因为侧边栏那格底色固定偏深，黑图标贴上去必然看不清。想要强制彩色用 `-SidebarStyle color`，强制剪影用 `mono` |
| 开始菜单 / 桌面 / 固定到任务栏 | 对应 `.lnk` 的 `IconLocation` | 只改指向，不动目标程序；指向 `resources\zcode-icon-<内容哈希>.ico`——每次换色文件名都变，绕开资源管理器的路径级图标缓存 |

**用法**：

1. 运行前会列出 `icon\` 下的候选图标（`[1]` 蓝色鲸鱼 = 默认、`[2]` 黑色鲸鱼、`[0]` 自定义路径），输入编号即可；也可用 `-IconPath` 直接指定，跳过菜单
2. 完全退出 ZCode（侧边栏 logo 要改 `app.asar`，必须关闭）；侧边栏渲染方式可用 `-SidebarStyle auto|color|mono` 调整，默认 `auto`
3. 双击 `patch-zcode-icon.bat`（或工具箱 `[10]`）
4. 完成后自动重启 ZCode，五处一起生效

**多尺寸重建**：源图标只有一帧 256×256 时，托盘在 16 px 下会发糊，所以脚本按 16 / 20 / 24 / 32 / 40 / 48 / 64 / 128 / 256 重新生成——128 及以下用 32 bpp DIB 帧（小尺寸最清晰，GDI+ 与老工具都能读），256 用 PNG 帧（体积小）。`icon_windows.png` 与 `icon.png` 由同一张位图导出（最长边 512，源图更小则保持原尺寸）。

**还原点**：

- `icon\app-icon-original.ico`：首次打补丁时从 `resources\icon.png`（出厂应用图标，此时尚未被本补丁覆盖）生成的基线，用于还原出厂外观；
- `app-icon-backup\`：**仅当** `resources` 下的现有图标不是「本次要装的那一个」时才备份，含 `tray_icon.ico` / `icon_windows.png` / `icon.png`；如果该文件本来就是自定义图标（例如手动换过），不备份，还原时直接用上面的出厂基线重建，避免「还原成本还自定义图标」；
- `zcode-icon-state.json`：记录每个被改过的 `.lnk` 的原始 `IconLocation`。

**还原**：`restore-zcode-icon.bat`（或工具箱 `[22]`）——默认还原到**打补丁前**的状态：托盘、窗口、关于三处图标从 `app-icon-backup\` 恢复，没有备份则从出厂基线重建（托盘按 9 档多尺寸，两张 PNG 按基线可用尺寸）；侧边栏 logo 通过剥除 `ZCODE-APPICON-*` 块还原（水印 / 壁纸 / 字体块原样保留）；快捷方式只有当 `IconLocation` 仍是本补丁写入的值时才回滚（手动改过的不动）。加 `-Factory` 可忽略备份、强制从出厂基线重建（想把 ZCode 原始 Z 图标拿回来时用）。

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File restore-zcode-icon.ps1 -Factory
```

**共存与冲突**：侧边栏 logo 与第 9 章水印、壁纸、字体补丁共用同一份 `styles-*.css`，靠各自的 `ZCODE-APPICON-*` / `ZCODE-DRAFTLOGO-*` / `ZCODE-WALLPAPER-*` 标记隔离；已实测「先打水印 → 打图标（含侧边栏）→ 还原图标」后，水印块与壁纸块仍各为 1 个。

> 升级注意：ZCode 升级会重装 `resources` 下的图标文件**并覆盖 `app.asar`**，五处图标全部回退，重跑本补丁即可。`C:\ProgramData` 下的开始菜单快捷方式在没有管理员权限时可能写不进去，脚本会提示 `[warn] shortcut not updated` 并继续完成其余部分。

---

## 十一、渲染增强补丁（灰度抗锯齿 + GPU 光栅化）

ZCode 的界面抗锯齿由 Windows + Chromium 决定，CSS 层的 `-webkit-font-smoothing: antialiased` 在 Windows 上不生效（ZCode 自身也只把它挂在 `:root.platform-mac-desktop` 上供 macOS 使用）。本补丁改走 Chromium 启动开关，注入到 `app.asar` 的主进程 bundle `out/main/index.js`，位置紧跟官方已有的 `appendSwitch("remote-debugging-port","9229")`（`whenReady` 之前）：

| 开关 | 作用 |
| --- | --- |
| `--disable-lcd-text` | 关闭次像素（ClearType）抗锯齿，改为灰度抗锯齿；文字彩边消失、观感更均匀，高分屏上会略细 |
| `--enable-gpu-rasterization` | 页面内容用 GPU 光栅化 |
| `--ignore-gpu-blocklist` | 驱动在黑名单时仍启用 GPU 路径 |

主进程接收者（混淆后的 app 别名，4.2.0 为 `Q`）由正则从锚点里捕获，下一版即使只改名也能套用；锚点本身要求唯一（当前 1 处）。asar 采用整包重打包（与开机动画补丁同一套逻辑），只替换 `out/main/index.js`，其余文件逐字节原样复制，重建后先做哨兵比对再覆盖原文件。

用法：完全退出 ZCode → 双击 `patch-zcode-render.bat`（或工具箱 `[11]`）→ 自动重启；还原用 `restore-zcode-render.bat`（或工具箱 `[12]`）。标记 `/*ZCODE-RENDER*/` 保证幂等与精确反向，与字体 / 壁纸 / 开机动画等其它 asar 补丁可任意顺序叠加。

验证状态（本机 4.2.0.11320 实测，2026-12-11）：在 `app.asar` 副本上打补丁后 `node --check` 通过、标记与三个开关各 1 处；重复执行输出「already present」；还原后与官方 asar 逐文件比对 **31,945 个文件 / 397,499,047 字节全部一致（差异 0）**，条目数 31,962 不变。

注意：灰度抗锯齿是全局观感变化（2K/4K 上字形更细软）；GPU 光栅化会略增显存与功耗。若觉得字变虚，直接跑还原脚本即可。

---

## 字体说明

`fonts/` 目录附带全部字体资源压缩包，需解压后安装：

| 压缩包 | 内容 | 对应补丁栈字体族 |
| --- | --- | --- |
| `Anthropic Sans.zip` | AnthropicSans 静态字体 14 款（Light ~ Black，含斜体） | `AnthropicSans`（sans 首位，英文） |
| `Anthropic Mono.zip` | AnthropicMono 静态字体 7 字重 + AnthropicMonoVariable 可变字体 | `AnthropicMono`（mono 首位，英文）、`Anthropic Mono Variable` |
| `Anthropic Serif.zip` | AnthropicSerif 静态字体 14 款（Light ~ Black，含斜体） | 备用资源，不在补丁栈内 |
| `LXGWWenKai.zip` | 霞鹜文楷 Regular | `LXGW WenKai`（sans 汉字首选） |
| `PingFang SC.zip` | 苹方 SC（ttf / woff2，Thin ~ Semibold） | `PingFang SC` |
| `HarmonyOS-Sans.zip` | HarmonyOS Sans 全家族（含 SC / TC / Condensed / Naskh Arabic） | `HarmonyOS Sans SC` |
| `SourceHanSansSC.zip` | 思源黑体 SC 全字重（ExtraLight ~ Heavy） | `Source Han Sans SC` |
| `MiSans.zip` | MiSans 全字重 + 可变字体 | `MiSans` |
| `JetBrainsMono-2.304.zip` | JetBrains Mono v2.304（ttf / woff2 / 可变字体） | `JetBrains Mono`（mono 栈） |

补丁写入的字体族名（按命中优先级）：

- `--font-sans`：`Fragment Mono` → `SFMono-Regular` → `HarmonyOS Sans SC` → `PingFang SC` → `Source Han Sans SC` → `Noto Sans SC`
- `--font-mono`：`AnthropicMono Medium` → `Fragment Mono` → `SFMono-Regular` → `HarmonyOS Sans SC` → `Noto Sans SC` → `PingFang SC` → `JetBrains Mono`

CSS 按**字体族名**精确匹配，系统里需安装同名族名的字体文件才会命中，例如：

- AnthropicMono Medium（族名 `AnthropicMono Medium`，即 AnthropicMono 静态字重的传统族名形式，nameID 1 实测带字重）
- Fragment Mono（族名 `Fragment Mono`，仅 Regular / Italic 两个字重）
- `SFMono-Regular` 为 macOS 系统字体，Windows 上未安装也不影响——CSS 对缺失族名自动跳过下一级，声明无害
- HarmonyOS Sans SC（族名 `HarmonyOS Sans SC`）
- 苹方（族名 `PingFang SC`）
- JetBrains Mono（族名 `JetBrains Mono`）

> 注意：`fonts/` 中静态字体安装后注册的族名可能与补丁引用的族名不同（如 `Anthropic Mono Web`、`思源黑体`），不会直接命中补丁字体栈。`fonts/` 目录用于留存与分发字体资源；如需实际命中补丁效果，请安装族名匹配的字体版本。

## 文件清单

| 文件 | 说明 |
| --- | --- |
| `patch-zcode-font.bat` / `patch-zcode-font.ps1` | 字体补丁入口（bat 双击后调用同名 ps1） |
| `restore-zcode-font.bat` / `restore-zcode-font.ps1` | 字体还原入口 |
| `patch-zcode-title.bat` / `patch-zcode-title.ps1` | 标题自动生成修复补丁入口（3.12.3 专用） |
| `restore-zcode-title.bat` / `restore-zcode-title.ps1` | 标题补丁还原入口 |
| `patch-zcode-title-lastturn.bat` / `.ps1` | 标题类型前缀+持续重提炼入口（3.18.2 / 4.0.0 / 4.1.2 / 4.2.0，v12；`-RefreshTurns` 默认 3） |
| `restore-zcode-title-lastturn.bat` / `.ps1` | 标题类型前缀+持续重提炼还原入口（3.18.2 / 4.0.0 / 4.1.2 / 4.2.0） |
| `patch-zcode-wallpaper.bat` / `patch-zcode-wallpaper.ps1` | 桌面壁纸补丁入口（含选图菜单与纱浓度调节） |
| `restore-zcode-wallpaper.bat` / `restore-zcode-wallpaper.ps1` | 壁纸还原入口 |
| `patch-zcode-updates.bat` / `patch-zcode-updates.ps1` | 更新检查禁用补丁入口 |
| `restore-zcode-updates.bat` / `restore-zcode-updates.ps1` | 更新检测还原入口 |
| `patch-zcode-timezone.bat` / `patch-zcode-timezone.ps1` | 定时任务时区修复入口（设置用户级 `TZ=Asia/Shanghai`，不改 ZCode 程序文件） |
| `restore-zcode-timezone.bat` / `restore-zcode-timezone.ps1` | 时区设置还原入口 |
| `patch-zcode-usage.bat` / `patch-zcode-usage.ps1` | 用量历史保留补丁入口（停用 30 天滚动清理，`zcode.cjs` 等长替换；3.18.2 起自动判定为无需打补丁） |
| `restore-zcode-usage.bat` / `restore-zcode-usage.ps1` | 用量清理还原入口（优先原位反替换，兼容同文件其他补丁） |
| `patch-zcode-wallpaper-gear.bat` / `patch-zcode-wallpaper-gear.ps1` | 挡位壁纸补丁入口（思考级别联动换图，含纱浓度调节） |
| `restore-zcode-wallpaper-gear.bat` / `restore-zcode-wallpaper-gear.ps1` | 挡位壁纸还原入口（只剥自己的 CSS 块，其它补丁保留） |
| `patch-zcode-boot-animation.bat` / `patch-zcode-boot-animation.ps1` | 开机动画补丁入口（内嵌 `boot-animation/` 内视频；多个文件时交互选择，`-Clip` 可跳过） |
| `restore-zcode-boot-animation.bat` / `restore-zcode-boot-animation.ps1` | 开机动画还原入口（只剥自己的 HTML 块，其它补丁保留） |
| `patch-zcode-draft-logo.bat` / `patch-zcode-draft-logo.ps1` | 输入框水印文字补丁入口（默认 `DeepSeek Harness`，`-Text` / `-Opacity` 可覆盖；只追加 `ZCODE-DRAFTLOGO-*` CSS 块） |
| `restore-zcode-draft-logo.bat` / `restore-zcode-draft-logo.ps1` | 水印文字还原入口（优先原位剥块，其它 CSS 补丁保留） |
| `patch-zcode-icon.bat` / `patch-zcode-icon.ps1` | 应用图标补丁入口（托盘 + 窗口/任务栏 + 关于 + 快捷方式，不改 exe） |
| `restore-zcode-icon.bat` / `restore-zcode-icon.ps1` | 应用图标还原入口（默认回滚到打补丁前；`-Factory` 强制还原出厂外观） |
| `patch-zcode-render.bat` / `patch-zcode-render.ps1` | 渲染增强补丁入口（主进程注入 `--disable-lcd-text` / `--enable-gpu-rasterization` / `--ignore-gpu-blocklist`；工具箱 `[11]`） |
| `restore-zcode-render.bat` / `restore-zcode-render.ps1` | 渲染增强还原入口（按 `/*ZCODE-RENDER*/` 标记原位剥除，其它 asar 补丁保留；工具箱 `[12]`） |
| `icon/app-icon.png` | 图标补丁的默认源（540×540 透明 PNG，蓝色鲸鱼）；换成自己的图后重跑即可 |
| `icon/app-icon.ico` | 同款的 9 帧 ico（默认源缺失时的回退，也可用于其它需要 ico 的场景） |
| `icon/app-icon-alt-black.png` / `.ico` | 黑色鲸鱼备选稿（540 PNG + 256 ico）；用 `-IconPath "icon\app-icon-alt-black.png"` 切换 |
| `icon/app-icon-original.ico` | 出厂图标基线（首次打图标补丁时从 `resources\icon.png` 生成，供还原使用） |
| `app.asar.draftlogo-css-backup.bin` / `.sha256` | 水印补丁的轻量还原点（只存这份 CSS，约 700 KB，不入库） |
| `app-icon-backup\` | 图标补丁首次运行时的原始图标备份（不入库） |
| `zcode-icon-state.json` | 图标补丁的快捷方式还原点（记录每个 `.lnk` 原始 IconLocation） |
| `boot-animation/*.mp4` | 开机动画片源（自带 `deepseek-brand-intro.mp4`；换成自己的视频后重跑补丁即可，单文件 ≤12 MB） |
| `images/M1.*` … `images/M4.*` | 挡位壁纸的档位图片（M1 最低挡 … M4 最高挡；「关闭思考」不配图），见第七章映射表 |
| `zcode-timezone-state.json` | 时区补丁的还原点（记录打补丁前的用户级 TZ 值；还原时自动清理） |
| `zcode-toolbox.bat` / `zcode-toolbox.ps1` | 统一工具箱入口（任务清单多选，一次退出检查，最后统一重启） |
| `wallpapers/` | 桌面壁纸补丁的内置壁纸（8 张），可自行增删图片文件，菜单自动列出 |
| `fonts/*.zip` | 字体资源压缩包，需解压安装，见「字体说明」 |
| `app.asar.font-backup.sha256` / `zcode.cjs.title-backup.sha256` / `app.asar.wallpaper-backup.sha256` / `app.asar.updates-backup.sha256` | 备份 SHA-256 指纹 |
| `app.asar.gwp-backup.sha256` | 挡位壁纸补丁备份指纹（备份本体与其它 asar 备份一样不入库） |
| `app.asar.boot-backup.sha256` | 开机动画补丁备份指纹（备份本体不入库） |
| `zcode.cjs.usage-backup.sha256` | 用量补丁备份指纹（与备份同放目标文件目录） |
| `app.asar.font-backup` / `zcode.cjs.title-backup` / `app.asar.wallpaper-backup` / `app.asar.updates-backup` | 首次打补丁时在本机生成的原始文件备份（体积大，已被 `.gitignore` 排除，不入库） |
| `app.asar.gwp-backup` | 挡位壁纸补丁的原始文件备份（同上不入库，`.gitignore` 已排除） |
| `app.asar.boot-backup` | 开机动画补丁的原始文件备份（同上不入库，`.gitignore` 已排除） |
| `zcode.cjs.usage-backup` | 用量补丁的原始文件备份（生成在 ZCode 安装目录 `resources\glm\` 下，跟随目标文件，不入库） |

工具包可整体拷贝到任意目录使用，备份与指纹始终存放在工具包所在目录内。

## 常见问题

- **提示 ZCode is running**：从托盘完全退出 ZCode 后重试。
- **提示 unknown asar state / unknown zcode.cjs state**：ZCode 版本更新导致目标字符串变化，脚本拒绝修改。先运行对应的 `restore-*.bat` 还原，再等待工具包适配新版本。
- **ZCode 升级后字体变回默认**：升级覆盖了 `app.asar`，重新运行 `patch-zcode-font.bat` 即可；脚本会以新版 asar 作为新的备份基线。
- **ZCode 升级后标题又不生成了**：升级覆盖了 `resources\glm\zcode.cjs`，见「升级注意」。
- **ZCode 升级后壁纸消失了**：升级覆盖了 `app.asar` 且渲染层 CSS 文件名随版本变化，先运行 `restore-zcode-wallpaper.bat`（识别不了会拒绝执行），再等工具包适配新版后重打。
- **壁纸文字看不清**：重新运行 `patch-zcode-wallpaper.bat`，把纱浓度调高（如 70–85）。
- **挡位壁纸不随档位切换（所有档位都显示同一张图）**：确认用的是修正版脚本（2026-10-14 之前的版本选择器多了个空格，所有档位落到兜底图），重跑 `patch-zcode-wallpaper-gear.bat` 即可。
- **挡位壁纸某档不生效**：核对 `images/` 文件名与第七章映射表（四张图必须叫 M1–M4），改完文件后重跑 `patch-zcode-wallpaper-gear.bat`。
- **「关闭思考」也有壁纸 / 想让关闭时不显示图**：v2 映射（2026-10-15 起）已把关闭档排除——关闭时回归默认背景；若仍显示图，说明 asar 里是旧版映射块，重跑 `patch-zcode-wallpaper-gear.bat` 覆盖即可。
- **又出现绿色「更新」徽标了**：先看 asar 里补丁片段在不在——运行 `patch-zcode-updates.bat`，若它提示「already carries the update-disable patch」但徽标仍在，说明是 3.18.2 首次适配的旧 `&&0`（数字 0）形态静默失效（守卫是严格相等 `enabled===!1`，0 不等于 false）；当前版脚本会自动把旧形态升级为 `&&!1` 布尔形态后写入，重跑一次即可。若是 ZCode 升级覆盖了 `app.asar`，运行 `zcode-toolbox.bat` 勾选需要的补丁（含 `[4]` 禁用更新）一次重打即可。
- **ZCode 启动时打印 `Most NODE_OPTIONs are not supported in packaged apps`**：本机系统环境变量里设置了 `NODE_OPTIONS`（常见为 `--max-old-space-size=8192`），打包版 Electron 不支持该变量，每次启动都会打印这条 ERROR（仅提示，不影响功能）。本工具包的全部补丁 / 还原脚本在启动 ZCode 前会自动清掉本进程继承的 `NODE_OPTIONS`，经脚本重启的 ZCode 不再出现该报错；**手动**双击 ZCode 图标启动时仍会看到——若想去掉，请在系统环境变量中自行删除 `NODE_OPTIONS`，或接受这条无害提示。
- **还原时提示 backup not found**：本机从未打过对应补丁（备份由补丁脚本生成），或备份文件已被删除。备份丢失时无法用本工具还原，需重新安装 ZCode。
- **定时任务还是按 UTC 触发**：时区补丁只对**补丁之后启动**的进程生效——先运行 `patch-zcode-timezone.bat`，再完全退出并重启 ZCode；仍不生效时在 PowerShell 里执行 `[Environment]::GetEnvironmentVariable('TZ','User')`，应输出 `Asia/Shanghai`。Git Bash 的 `date` 显示 GMT 属正常现象（MSYS 不识别 IANA 时区名），不代表补丁失效。
- **累计 Token 数还是越来越少**：3.18.2 起官方已不再清理用量表，若累计值仍在下降，先确认补丁脚本输出的是 `this build keeps usage history itself`（说明构建内已无按时间删除语句），再检查是否是界面查询区间（`queryAppUsage` 的 `since/until`）导致的显示范围问题。3.17.2 及更早版本：用量保留补丁只对**补丁之后写入**的数据生效——先退出 ZCode，运行 `patch-zcode-usage.bat`（工具箱 `[6]`）再启动；打补丁前已被清理的历史无法找回。验证方法：PowerShell 在 `resources\glm\zcode.cjs` 中搜索 `hos=9e15`，能搜到即补丁在位；搜到 `mos*24*60*60*1e3` 则是未打或已还原状态。
- **提示 title fix already present / 上游已修复**：ZCode 3.14.3 起官方已修复标题自动生成。v12 补丁（3.18.2 / 4.0.0 / 4.1.2 / 4.2.0）基于官方新链路改造，不再依赖此提示；`patch-zcode-title.ps1`（3.12.3/3.14.1 签名表）在 3.18.2、4.0.0、4.1.2 与 4.2.0 上会直接提示「不适用」并退出，不会写文件。3.14.1 的旧版补丁保留在 GitHub Release `zcode-3.14.1`。
- **升级到 4.0.0 / 4.1.2 / 4.2.0 后标题补丁输出 `unsupported zcode.cjs`**：说明运行文件既不是干净的 3.18.2/4.0.0/4.1.2/4.2.0 标题链，也不是本工具已知的补丁形态（例如官方再次重构）。4.x 的函数名可从 bundle 自带的调试标注反查（`r(<fn>,"maybeStartSessionTitleGeneration")` 等），更新两个标题脚本里的锚点常量即可；在此之前脚本会拒绝写入，不会破坏文件。**4.x 的短符号名与包内无关压缩代码重名，版本判定必须用完整提示词字面量**（4.1.2 为 `msi=\`Generate a concise title`，4.2.0 为 `mdi=\`Generate a concise title`），详见「v12」章节。
- **还原用量补丁时提示 unknown state**：目标文件的补丁片段与脚本签名不匹配（通常是 ZCode 版本更新），脚本拒绝盲写。确认后可删除目标目录中的 `zcode.cjs.usage-backup` 让脚本重建基线，或等工具包适配新版本。
- **升级后主页大 Z 又出现了**：升级覆盖了 `app.asar`，水印 CSS 块随新版丢失——重跑 `patch-zcode-draft-logo.bat`（工具箱 `[9]`）即可；若新版改了水印 DOM，表现为 Z 消失但文字也不出现，先用 `[21]` 还原再等适配。
- **托盘图标没变 / 开始菜单还是旧图标**：托盘与窗口图标读的是 `resources` 下的文件，必须完全退出 ZCode 再启动；开始菜单图标来自 `.lnk`，若 `C:\ProgramData` 下那条写入失败（脚本提示 `[warn] shortcut not updated`），用管理员身份跑一次 `patch-zcode-icon.bat`，或右键快捷方式「属性 → 更改图标」手动指向 `resources\tray_icon.ico`。
- **换了图标颜色但桌面/开始菜单还是旧颜色**：资源管理器按**路径**缓存图标，同一个 `tray_icon.ico` 换内容它会继续显示旧位图。本补丁现在把快捷方式指向 `resources\zcode-icon-<内容哈希>.ico`（每次换色文件名都变，旧文件自动清理），因此换色必定刷新；若仍不刷新，退出 ZCode 后运行 `powershell -File patch-zcode-icon.ps1 -RestartExplorer`（会重启 explorer.exe，已打开的文件夹窗口会关闭），或注销/重启一次。
- **想换回 ZCode 原图标**：运行 `restore-zcode-icon.bat`（工具箱 `[22]`）；若 `app-icon-backup\` 不存在，脚本会用 `icon\app-icon-original.ico`（出厂基线）重建。
- **在 CSS 里加 `-webkit-font-smoothing: antialiased` 没有效果**：该属性只在 macOS/WebKit 生效，Windows 版 Chromium 走 DirectWrite 会直接忽略；ZCode 自己也只把它挂在 `:root.platform-mac-desktop` 上。要灰度抗锯齿请用 `patch-zcode-render.bat`（主进程 `--disable-lcd-text` 开关 + GPU 光栅化），还原用 `restore-zcode-render.bat`。
- **新机上标题补丁报 `node.exe : …临时文件….cjs:2` 加 `NativeCommandError`、脚本中断**：这是补丁写入前的语法检查（`node --check`）被终止。先确认本机 Node 能否解析这份 bundle：执行 `node --version`（3.18.2 的 `zcode.cjs` 需要较新的 Node，本工具包在 v22 上验证通过）。脚本已做**自校准**：若 Node 连**未打补丁**的原始 `zcode.cjs` 都解析不了，判定为环境侧不兼容，打印 `skipping the syntax gate` 后继续打补丁，不再中断；只有「原始文件能解析、补丁产物不能解析」时才拒绝写入并打印完整语法错误。想彻底避免，安装较新的 Node.js（v20+）并确保其在 `PATH` 上。

## Star History

[![Star History Chart](https://api.star-history.com/svg?repos=caixibei/zcode-modkit&type=Date)](https://star-history.com/#caixibei/zcode-modkit&Date)
