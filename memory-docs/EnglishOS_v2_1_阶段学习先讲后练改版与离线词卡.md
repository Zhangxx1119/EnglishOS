---
name: EnglishOS v2.1 阶段学习先讲后练改版与离线词卡
description: EnglishOS 2.1.0 (5) 阶段学习先讲后练与排版整改、教材散文卫生清理与误导题改写、防回归校验、Starter 300 词离线词卡、外观修复、无 MCP/CUA 环境边界与正式版替换只读核对结论
metadata:
  type: project
  category: project_architecture
  source: auto
  keywords: 阶段学习, 先讲后练, 离线词卡, 排版整改, 2.1.0发布
---

# EnglishOS v2.1 阶段学习先讲后练改版与离线词卡

## 版本与内容基线

- 当前应用版本 **`2.1.0 (5)`**（`App/Info.plist` `CFBundleShortVersionString=2.1.0`、`CFBundleVersion=5`，`PackManager.clientVersion = "2.1.0"` 不变，`README.md` 版本行 `2.1.0（5）`），内容版本 `contentVersion = 2.1.0-stage.2` 不变，个人库 schema 6 不变。历史发布：SL-6 为 `2.1.0 (4)`（commit `b89f7312cb6dae62b7c5cc3a7a38c7df182f72c4`）。
- 顶层 `status = editorial-preview`、`formalEvidence = false`：10 阶段 32 关共 **179** 小节（176 必修 + 3 选修）、小节题 **2,253** 道、独立检查题 **503** 道；正式已审检查题 **0 / 503**，正式可独立验证 **0/32**，正式检查如实提示「暂不能验证，可继续学习」，预览/自测不冒充正式认证。G30 缺音频题 13（小节）+ 6（检查）`audioId` 为空，不进听辨检查池，TTS/文字辅助不计听辨证据。32/32 关可离线学习。

## 模块信息架构与文案减负

- 学习者视角重排 SL01–SL06 与各子面板：突出「当前学到哪 / 下一步 / 主按钮」，收起或去除 SL/G/S 代号、`focus` 英文值、「已跳过/已略过」铺陈与审核统计铺屏（统计与验证说明默认折叠），关卡行显示 `第 N 关 · 中文名`（底层 `accessibilityIdentifier` 稳定 ID 与证据诚实规则保持不变）。
- 总览首屏：顶部当前关卡卡（必修进度、下一步、继续学习、5 分钟快练）+「第一次学习？从这里开始」三入口：`stage.newuser.startG01`（从第 1 关开始）、`stage.newuser.pickStart`（自选起点 sheet，支持「先浏览」只读浏览与「从这里开始」）、`stage.newuser.checkMe`（先测测我会多少，打开关卡检查 sheet 且默认「预览自测（推荐先练手）」）。「先浏览」只写 `browse_gate_id` 并显示浏览横幅（`stage.detail.clearBrowse` 退出后回 NULL），不产生 `stage_attempt` / `stage_section_progress` / 跳过记录，不改 `current_gate_id`。
- 检查弹窗与结果页同步去 `G`/`S` 前缀；未评估结果不显示误导性红徽章或「通过」说明；换题清空旧报错残留；列表行避免 300 行全量 AX 树卡顿，反馈卡按钮 `accessibilityIdentifier` 不被覆盖。

## 先讲解后做题与计划衔接

- 学习小节默认打开完整讲义（`tabPicker` 值 `1`「1 讲解」）：学习目标 / 为什么学 / 学前预备 / 核心讲解 / 双语例句（示范朗读标注不计听力证据）/ 正误对比 / 避坑提醒，查词辅助与历史草稿默认折叠，主按钮「学完讲解，开始练习」（`stage.teaching.complete`）无缝接续今日计划 `stage_practice` 步骤并复用同一 `stepID`。
- SQL 守卫保证 `context='teaching'` 的讲解完成提交只完成 `stage_teaching` 步骤，不冒充练习或正式证据。进入小节讲解页会写 1 条 `item_id='teach.<section>'`、`context='teaching'`、`submitted_at IS NULL`、`evidenceLabel='未作答'` 的讲解草稿占位行（并在 `stage_section_progress` 建 `teaching_completed=0` 行），不计分不授证据——实机只读核对时看到 `stage_attempt` 1 行属此预期设计。
- 复习、快练、检查、起步词回忆保持练习优先；重排今日计划时继承已有 `done` 回执，跨计划草稿严格隔离不串题。

## 排版整改与外观修复

- `RootView` 固定 `contentW` 防止右侧超宽裁切（⚡ 按钮完整可见）；`StageScaffold` 1060 pt 限宽居中；去重标题、`V2Wrap` 自动换行、`stageRichText` 渲染粗体不显示字面 `**`、界面文案去 `PRD`、当前关不与「已略过」并列。SL-6 实测 1024/1440/1512 宽窄窗与大字模式通过。SL-7 给窄栏品牌文字 `EnglishOS` 加 `.lineLimit(1).minimumScaleFactor(0.75)` 防 175 pt 侧栏折行（SL-7 未做 CUA 截图复验）。

## SL-7 教材散文卫生与起点提示收口（2026-12-24）

- **教材散文清理（79 个 `Tools/stage_content/*.py` 写回，AST 写回后全新子进程重载全等校验）**：清除学习者可见散文中的独立 `Gxx` 代号、`Fxx`/`B0x` 批次代号、`audioId`/`audioScript`/`rubric` 字面字段名（`rubric` 改中文「自评对照要点」）、11 个 `prerequisite` 内部 slug 括号；防误伤正则用 `(?<![A-Za-z0-9])G\d{2}(?![A-Za-z0-9])`，不动 JSON 结构字段与 `foundation.Gxx...` 标识。`rubric` 是合法 JSON 键名，**清理只针对散文文本中的字面泄露**。
- **G04 过时缺包误导与包归属题清零**：300 词卡已全内置离线可学（`canLearnOffline` 全真、判分无 `packReady` 豁免），原讲义/解析却残留「缺包不扣分/先用内置词代替」说教及 5 道「内置包 vs 扩展包归属」元问题题；SL-7 改写 G04 `focusNote` 明确全内置正常判分，5 道包归属题与 `people.p08`/`people.t03`/`communication.p08`/`time.p06`/`actions.p07` 等改考真实英语动词搭配/介词/系动词/代词，清除 `time.t03` 贬损干扰项。全库仅 **3 道** 题 `correctOptionIds` 变化：`foundation.G04.time.t03`→`["B"]`、`foundation.G04.places.p07`→`["A","B","D"]`、`foundation.G04.communication.p06`→`["A","B","E"]`，`sampleAnswer` 同步一致。`itemVersion` 含 `prompt`/`options`/`correctOptionIds`/`sampleAnswer` 但不含 `explanation`/`hint` 等解析字段：改题干/选项/答案触发换版时，未提交旧版草稿在 `startOrResumeAttempt` 自动只读并新建 attempt，已答对进度按 `item_id` 统计不受影响。
- **学前预备与 G30 边界**：修正 `G12`/`G22`/`G25.emphasis`/`G25.inversion` 学前预备范围、`G11.plural` 自指为「本关后面的数量词小节」、`G15.negation-questions.why` 为「产品需求（PRD）沟通」职场语境（此处 `PRD` 为业务缩写非规格引用）。G30 `focusNote` 明确正式音频未交付、文本辅助前不显示原文、辅助作答不计听力证据；`audioScript` 结构字段保留（G30 `audioChoice` 19/19 非空，全库 `audioChoice` 共 **55** 题 `audioScript` 全非空），G30 `requiresAudio` 13（小节）+6（检查）题 `audioId` 仍全空，绝不用 TTS 冒充正式听力音频/证据。
- **防回归双层固化**：`validator.py` 新增 `_check_prose_hygiene`（覆盖 gate/section/item 全部散文）与 `singleChoice` 恰 1 正确项时 `sampleAnswer == 正确选项 text` 断言（真实数据 0 错误 + 7 项负向注入全部拦截）；`StageLearningTests` 新增 `testStageProseHasNoInternalCodesFieldNamesOrStalePackAttribution` 与 `testStartHereNewlySkippedDeltaMatchesActualNewlySkippedGates`（19→21 项，未改既有断言）。`StageLearningTests` 21 + `StagePlanAndCheckTests` 19 = 40 项，全量 `swift test` **173 项 0 失败 0 跳过**（须设 `ENGLISHOS_PACK_DIR` 与 `ENGLISHOS_5000_DIR`）。
- **`startHere` toast 精确差集**：底层 `startHere` 只跳过未学未验证且未略过的前关（已略过保留原原因与 `skipped_at`、已学/已验证不标、目标关自身清略过并 `startedHere=1`）。`StageStore.startStageHere` 用 `afterSkipped.subtracting(beforeSkipped).count` 计算真实新增略过数：>0 提示「前面 N 个未学关卡标为略过（不计为已学会，可撤销）」，=0 只提示「已从「…」开始学习」。起点弹窗/详情说明统一为「前面未学且未验证的关会标为略过…已学或已验证不受影响；从第 1 关开始不略过」。

### 深色切回「跟随系统」不恢复（三轮定位最终结论）

- 根因：SwiftUI `.preferredColorScheme(.dark)` 会直接改写环境并覆盖 `NSWindow.appearance`，随后 `.preferredColorScheme(nil)` **不会清除**已写入的覆盖。
- 第 1 轮只同步 `NSApp.appearance`：切深色后窗口仍深色，失败（截图 `SL6-new-QAA-theme-system-after-dark-fixed.png`）。
- 第 2 轮保留 `.preferredColorScheme` 修饰符同时同步 `NSApp` 与 `NSWindow`：修饰符仍覆盖回深色，跟随系统恢复失败（`SL6-r4-QAA-theme-system-restored-light.png`），而显式浅色正常（`SL6-r4-QAA-theme-light-explicit.png`）。
- 第 3 轮定稿：**从 `RootView` 彻底移除 `.preferredColorScheme`**，只由 `applyAppAppearance(store.appearance)` 单点驱动 AppKit（`dark`→`.darkAqua`、`light`→`.aqua`、`system`→`nil`，同时设 `NSApp.appearance` 与所有 `NSWindow.appearance` 并 async 复应用）。通过截图 `SL6-r5-QAA-dark.png`、`SL6-r5-QAA-system-after-dark.png`、`SL6-r5-QAA-system-final.png`。**后续切勿把 `.preferredColorScheme` 加回 `RootView`**。

## Starter 300 词全量离线词卡与词书零污染

- `Tools/build_stage_learning_content.py` 为 G04 全部 300 个起步词生成 `lexicon`（`gloss / pos / ipaUs / forms / exampleEn / exampleZh / collocationEn / collocationZh / exampleSource`）：释义/词性/音标/词形取自 `EnglishOS-5000.csv` 与本地 `.eospack`；**241** 条例句取自课包原句，**59** 个无课包/词库例句的词用手写双语教学例句补齐并标 `exampleSource = "内置教学例句"`（教学编写内容，未做外部母语审校，不冒充已审校正式材料）。注意区分：`validate.py` 输出中的 `300 words (226 + 74)` 指 226 内置词 + 74 扩展词的词源构成，不是例句来源数。
- `canLearnOffline` 与 `packReady` 分离：未安装扩展课包也能离线学词卡并完成小批，同时如实展示课包未安装事实（不伪造 `packReady`）。
- 阶段词卡学习**不写入** `user_word` / `vocabulary_plan_item` / `knowledge_mastery`。全新 QA-B 首启看到 `vocab_plan_item=60` 是应用首次启动默认五档词书初始化数据，不是阶段 Starter-300 写入（此时 `user_word=0`、`knowledge_mastery=0`）。

## 验证、正式版替换与数据核对（2026-12-24）

### SL-7（`2.1.0 (5)`）本轮实测

- 自动化与脚本：全量 `swift test` **173 项 0 失败 0 跳过**（`StageLearningTests` 21 + `StagePlanAndCheckTests` 19 = 40 项全过），`CHECK1`–`CHECK4` 离线脚本 PASS（原型 46 断言 PASS），`validate.py` PASS。
- 签名 Release 构建与验签：全新 `/tmp` 独立 `derivedDataPath` 构建 exit 0，`2.1.0`/`5`/`com.xuexin.EnglishOS`，`codesign --verify --deep --strict` exit 0，`Signature=adhoc`、`flags=0x10002(adhoc,runtime)`、CDHash `467ff8346b8c357384b963340b7daf208c144000`，entitlements 恰 4 项无 `get-task-allow`，bundle 内 `contentVersion=2.1.0-stage.2`。
- 正式版替换与真实库只读核对：新建回滚目录 `/Users/xuexin/Library/Application Support/EnglishOS-2.1.0-b5-rollback.9SK7DR`（旧 SL-6 回滚目录 `atkzL8` 未动）。`ps` 精确匹配可执行路径后 `kill -TERM` 旧 PID `62661` 干净退出；**旧进程退出后对静止库采集 `mode=ro` 基线**，再做 `.backup` `before.sqlite` 并用 `immutable=1` 核对（`integrity_check=ok`、6 迁移、43 表行数零差异，消除运行中 WAL 时间差竞争）。备份 `ditto` 旧 app + `mv` 原路径包 + 整份 `AppSupport-before` + 旧三个 zip。`ditto` 安装新包（绝不手工 codesign）并复核 entitlements 精确 4 键后启动，新 **PID 4628** 保持运行。替换后真实库 `integrity_check=ok`、`schema_version='6'`、迁移 6 条、业务表 43 张，**43 张表行数差异 `{}`（全部零变化）**，列定义与 `packs/` 15 目录一致；5 张 `stage_*` 表均 0 行。
- zip：`build/EnglishOS-2.1.0.zip`（gitignored），**51,306,570** 字节，SHA-256 `37d2fb481f64fe74123fbf04355663065001bb6dbce12d7b4fa1b97b74a50e76`，`unzip -t` 通过、临时解压后 `codesign --verify --deep --strict` 通过（验签后删除临时解压副本，不运行）。
- **CUA 与云端记忆边界**：本轮 Qoder MCP 全部断开（`No MCP servers are connected right now`），`node_repl`/Computer Use/云端记忆工具不可用 → **SL-7 未执行任何 CUA 界面走查与正式版界面截图**，也未写 Qoder 云端记忆；只更新本地既有 `source:auto` MD、`MEMORY.md` 与 `memory-docs/`。

### SL-6（`2.1.0 (4)`）历史实测（保留备查）

- SL-6 时 `swift test` 171 项 0 失败 0 跳过（Stage 38 项）；QA-A Debug、QA-B Debug、签名 Release、未签名 Release 四构建 exit 0；签名 CDHash `61f9ed348c10d39666e07bba63fc544f4ab08cc5`。
- 双隔离 QA（`com.xuexin.EnglishOS.stageqa231`、`com.xuexin.EnglishOS.stageqasl6fresh`）CUA 走查通过（外观跟随系统往返、宽窄窗、新手三入口、先浏览 SQL 隔离核对、首小节默认讲解页）。
- SL-6 回滚目录 `/Users/xuexin/Library/Application Support/EnglishOS-2.1.0-rollback.atkzL8`（旧 PID 79323 退出后替换，启动 PID 62661 完成 v5→v6 迁移，当时仅 `grdb_migrations` 5→6 与跨日建当日计划 `eos2_plan` 3→4、`eos2_step` 27→32 三项预期差异）。
- SL-6 zip 为 51,303,493 字节、SHA-256 `64bc9d536efb6196e8ff5c2846f9d073de5d9ba1c926d08463aa9047976d6599`（已备份进 SL-7 回滚目录，现 `build/` 下为 SL-7 zip）。

## 未验证与已知边界

- **SL-7 未运行项**：SL-7 新包 CUA 界面点击走查（含窄栏品牌防折行目视确认、toast 实机弹出、清理后讲义页渲染）与 Qoder 云端记忆写入，均因 Qoder MCP 全部断开而未运行，不得写成已通过；待 MCP 恢复后在隔离 QA bundle id 下补做界面目视确认。
- 历史已标 `跳过` 的子项（SL-6 遗留，SL-7 同样未做）：SL-A05 物理断网/拔麦硬件操作、SL-A12 G28 八目标未全量逐题答完与未真实跨自然日等待、SL-A16 VoiceOver 实际语音朗读与真实中文输入法手工组合态逐键模拟。
- 其他边界：G31 不点 `stage.g31.record.start`、不点系统麦克风「允许」；`NSOpenPanel` 不截图不记私人文件名；本机 0 开发者证书，正式版为 ad-hoc 本地签名，未做 Developer ID 公证或商店分发；正式已审检查题 0/503、可独立正式验证 0/32、G30 正式音频缺口均保持不变。

## 来源

EnglishOS 阶段学习 SL-6 改版与 `2.1.0 (4)` 发布、SL-7 教材卫生收口与 `2.1.0 (5)` 发布（2026-12-24），详见 `Docs/v2.1.0/StageLearning/Test-Report.md`、`ChangeLog.md`、`Development-Progress.md`。
