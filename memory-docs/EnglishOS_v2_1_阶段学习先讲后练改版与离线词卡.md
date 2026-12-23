---
name: EnglishOS v2.1 阶段学习先讲后练改版与离线词卡
description: EnglishOS 2.1.0 (4) 阶段学习模块信息架构重排、先讲后练流程与 SQL 守卫、排版限宽整改、Starter 300 词全量离线词卡与词书零污染、外观跟随系统三轮定位修复、隔离 QA 与正式版替换实测结论
metadata:
  type: project
  category: project_architecture
  source: auto
  keywords: 阶段学习, 先讲后练, 离线词卡, 排版整改, 2.1.0发布
---

# EnglishOS v2.1 阶段学习先讲后练改版与离线词卡

## 版本与内容基线

- 应用版本 `2.1.0 (4)`（`App/Info.plist` `2.1.0`/`4`、`PackManager.clientVersion = "2.1.0"`、`README.md` 版本行同步），内容版本 `contentVersion = 2.1.0-stage.2`，个人库 schema 6（`v6_stage_learning` 新增 5 张 `stage_*` 表与 7 个索引）。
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

- `RootView` 固定 `contentW` 防止右侧超宽裁切（⚡ 按钮完整可见）；`StageScaffold` 1060 pt 限宽居中；去重标题、`V2Wrap` 自动换行、`stageRichText` 渲染粗体不显示字面 `**`、界面文案去 `PRD`、当前关不与「已略过」并列。1024/1440/1512 宽窄窗与大字模式实测通过（175 pt 极窄侧栏品牌名折行为已知轻微现象）。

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

- 自动化：`swift test` **171 项 0 失败 0 跳过**（Stage 38 项：`StageLearningTests` 19 + `StagePlanAndCheckTests` 19），4 个离线脚本 PASS，`python3 Docs/v2.1.0/StageLearning/validate.py` 输出 `PASS: 10 stages, 32 preview gates, linked skills, 300 words (226 + 74), 16 checks, links`（退出码 0）。
- 构建：第 6 轮最终源码统一重编 QA-A Debug、QA-B Debug、签名 Release、未签名 Release 四个 target 全部 exit 0。签名 Release 为 `xcodebuild` 构建期默认 ad-hoc + hardened runtime（`Signature=adhoc`、`flags=0x10002(adhoc,runtime)`），`codesign --verify --deep --strict` 通过，CDHash `61f9ed348c10d39666e07bba63fc544f4ab08cc5`，entitlements 恰为 `app-sandbox`/`device.audio-input`/`files.user-selected.read-write`/`network.client` 4 项且无 `get-task-allow`。
- 双隔离 QA（`com.xuexin.EnglishOS.stageqa231`、`com.xuexin.EnglishOS.stageqasl6fresh`）CUA 走查：外观跟随系统往返、宽窄窗、新手三入口、先浏览 SQL 隔离核对、首小节默认讲解页均实测通过。
- 正式版替换：替换前备份旧 app 双重保留（`ditto` 副本 `EnglishOS-before.app` 与 `mv` 原路径 `original-location/EnglishOS.app`）、整份 `AppSupport-before/`、旧 zip（1.0.0/2.0.0）与 `before.sqlite` 至回滚目录 `/Users/xuexin/Library/Application Support/EnglishOS-2.1.0-rollback.atkzL8`；`before.sqlite` 因继承 WAL 头用 `immutable=1` 只读核验 `integrity_check=ok`、5 条迁移、38 表行数与基线零差异。`ps` 核实旧正式版 PID 79323 完整路径后 `kill -TERM` 退出，`ditto` 安装新包（**绝不手工 codesign 重签**），启动后 PID 62661 约 3 秒完成 v5→v6 迁移。
- 真实库只读核对：`integrity_check=ok`、`schema_version='6'`、`grdb_migrations` 6 条（含 `v6_stage_learning`）、业务表 43 张（原 38 + 5 张 `stage_*`）；原 38 张表仅 3 项预期差异（`grdb_migrations` 5→6，跨日启动自动建 `2026-12-24` 当日计划导致 `eos2_plan` 3→4、`eos2_step` 27→32），其余 35 张行数逐一不变（`user_word=74`、`vocabulary_plan_item=60`、`knowledge_mastery=0`、`learning_record=9`（submitted 4）、`note=0`、`favorite=0`、`review_task=0`、`pack_activation=15`），`packs/` 15 目录一致；正式版仅切侧边栏浏览「阶段学习」页后 5 张 `stage_*` 表仍全 0 行。
- zip：`build/EnglishOS-2.1.0.zip`（gitignored，不入库），**51,303,493** 字节，SHA-256 `64bc9d536efb6196e8ff5c2846f9d073de5d9ba1c926d08463aa9047976d6599`。

## 未验证与已知边界

- `Test-Report.md` 中如实标 `跳过` 的项：SL-A05（物理断网/拔麦硬件操作未做）、SL-A12（G28 八目标未全量逐题答完、未真实跨日等待）、SL-A16 部分子项（VoiceOver 实际语音朗读与真实中文输入法手工组合态逐键模拟未运行；其自动化与构建/签名/外观/宽窄窗/大字/快捷键子项均已通过）。
- 其他边界：G31 新包未重复触发系统麦克风权限框（绝不点「允许」，也未点 `stage.g31.record.start`）；系统 `NSOpenPanel` 按隐私规则不截图不记私人文件名，由单测与 SL-5 覆盖；本机 0 开发者证书，正式版为 ad-hoc 本地签名，未做 Developer ID 公证或商店分发；个别讲义散文仍含 `G04/G05` 或「第 1 步 · 词」既有内容文案；175 pt 极窄侧栏品牌折行；G01「从这里开始」toast 复用通用「前面的关卡标为略过」文案但实测跳过数为 0。

## 来源

EnglishOS 阶段学习 SL-6 改版、自测与 2.1.0 (4) 正式版发布（2026-12-24），详见 `Docs/v2.1.0/StageLearning/Test-Report.md`、`ChangeLog.md`、`Development-Progress.md`。
