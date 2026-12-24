# 阶段学习 · 开发进度

2026-12-23 初版实施，2026-12-24 SL-7 教材卫生收口与 2.1.0 (5) 发布 · [PRD](EnglishOS-StageLearning-PRD-v2.1.md) · [开发计划](Development-Plan.md) · [数据库设计](Database-Design.md) · [验收报告](Test-Report.md) · [变更记录](ChangeLog.md) · [遗留问题](Pending-Issues.md) · [Docs 索引](../../README.md)

## 1. 总体状态

- **原生实现与 SL-6/SL-7 体验及内容收口**：SL-0 至 SL-5 完成 SL01–SL06、G04/G28/G29–G32 专项面板、检查、快练、小结与统一笔记接入；SL-6（2026-12-24）完成用户要求的「先讲后练 + 模块信息架构与排版整改 + G04 300 词全量离线词卡」重构。学习小节默认先展示完整讲义（双语例句、规则、正误对比、避坑与口诀），学完一键进入练习并无缝接续今日计划练习步骤（讲解 SQL 守卫只完成 `stage_teaching` 步骤）；复习、快练、检查、起步词回忆保持练习优先。练习页可展开「回顾本节讲解」。全模块统一 1060 pt 阅读宽度与自适应留白、修复右侧超宽裁切、去除重复巨型标题与 SL/英文审核术语铺屏，位置调整、审核统计与辅助工具折叠收纳；底层证据诚实规则全部保留。SL-7（同日继续收口）进一步清理教材散文中的内部代号/字段名/内部 slug 括号与 G04 过时「缺包」误导及包归属元问题题（改考真实英语题），修正学前预备范围与「从这里开始」真实新增略过提示、窄栏品牌防折行，并把内容卫生规则固化进 `validator.py` 与 `StageLearningTests`；**本轮因 Qoder 运行环境 MCP 全部断开（`node_repl`/Computer Use 不可用），未执行 CUA 界面点击走查**。
- **个人库**：`english_user.db` 迁移至 `schema_version = 6`（`v6_stage_learning`，新增 5 张 `stage_*` 表，SL-6 无新增表或迁移），只读教学库 `english_content.db` 零改动。备份导出/恢复与 `< 6` 旧备份升级已接入 `BackupService`。
- **内容状态（关键边界）**：`stage_learning_content.json`（`contentVersion = 2.1.0-stage.2`）顶层 `status = editorial-preview`、`formalEvidence = false`。10 阶段 32 关共 **179** 小节（176 必修 + 3 选修）、小节题 **2,253** 道、独立检查题 **503** 道；语言审校与正式题审定未完成，正式已审检查题 **0 / 503**。G30 缺音频题 13（小节）+ 6（检查）`audioId` 全空。G04 起步 300 词已 100% 内置离线词卡（`lexicon`：241 条课包例句 + 59 条标注来源的内置教学例句），未装扩展包也能学词并完成小批，且不写入用户五档词书。
- **版本与发布**：SL-0 至 SL-5 保持 `2.0.0 (3)` 未发版；SL-6 按用户明确授权升至 `2.1.0 (4)`（提交 `b89f7312cb6dae62b7c5cc3a7a38c7df182f72c4` 已推送）；SL-7 将构建号升至 **`2.1.0 (5)`**（`App/Info.plist` `CFBundleVersion = 5`、`CFBundleShortVersionString` 仍为 `2.1.0`，`PackManager.clientVersion = "2.1.0"` 不变，`README.md` 版本行改为 `2.1.0（5）`），本地 ad-hoc 签名 Release（非 Apple 开发者证书、未公证）替换本机正式版（替换前完整备份 app / Application Support / 旧 zip / `before.sqlite` 到新独立回滚目录，不动 SL-6 回滚目录 `atkzL8`），并普通推送 GitHub `origin/main`（`git push origin main`）与 Gitee `master`（`git push gitee main:master`）（不创建 tag、不强推、不改签名团队、不 amend）。实测数值与远端哈希见 [验收报告](Test-Report.md) 与最终交接说明。
- **三类口径分开报告**：可学习关数 **32/32**（编辑预览讲义/题与 300 离线词卡均可离线学习）；必修小节规划 **176**（另 3 选修）、已学按用户实际完成计算；可独立正式验证关数 **0/32**（真实内容已审题 0，正式检查如实进入「暂不能验证，可继续学习」；独立已审夹具下 5/4、10/8 与关键项规则已由单测验证）。

## 2. 里程碑记录（SL-0 至 SL-5）

| 阶段 | 状态 | 实际交付与证据 |
|---|---|---|
| SL-0 | 已完成 | 核对基线 `cde7162`、工作区未提交改动、个人库 v5 与现有 `V2Planner`/`V2Session`/`NoteService`/`BackupService` 接口；记录旧库基线与真实库只读核对方式（`sqlite3 -readonly`）。 |
| SL-1 | 已完成 | `StageCatalog`、`StageModels`、`StageProgressService` 位置/跳过/浏览逻辑；`V2Section.stageLearning` 插在 `teacher` 与 `center` 之间；SL01 `StageOverviewView`、SL02 `StageGateDetailView`、起点选择 `StageStartPickerSheet`；仅浏览不改今日计划。对应 SL-A01–A04。 |
| SL-2 | 已完成（流程在 SL-6 改为先讲后练） | 微课与练习 `StageSectionView`（初版「一屏一知识点、先答后解释」，SL-6 起默认先讲后练；IME 组合态不提交、自评对照保持）、`StageGrader`（G17 `did + base verb` 诊断与 `was/were` 区分）、草稿自动保存/换版只读/强制中断恢复、`NoteService` 统一笔记与学习中心跳转；无麦克风/无音频偏好下 G01–G28 可学。对应 SL-A03、A05、A07–A09、A13。 |
| SL-3 | 已完成 | 主线切换预览/确认/切回 `StagePlanAdapter`（单事务快照与恢复、旧计划切 `archived`、暂缓旧听/说复习任务保持 `due_day`/`state`）、四档预算 5/15/30/60 与临时调整、5 分钟快练 `StageQuickView`（独立 attempt、完成即停、不标计划完成）、G04 Starter-300 小批与召回 `StageSpecialPanels`、断点与到期复习。对应 SL-A02、A04–A06、A09、A14。 |
| SL-4 | 已完成 | 内容工具 `Tools/build_stage_learning_content.py` 与 `Tools/stage_content/` 生成 32 关 179 小节 2,253 题及 503 道独立检查题；G20 选修隔离、G28 八小目标面板、G29–G32 边界（阅读认读/缺音频替代与 TTS 不冒充听力/拒麦文字回退与自评待复核无发音分/A/B 对话阅读与自由表达自评对照）；SL05 `StageCheckView`、跳级验证、补弱推荐与 SL06 `StageTodayAndSummary`；SL-4 单测发现并修复关键项配额与换题缺陷（见第 3 节）。对应 SL-A05、A07–A13、A15。 |
| SL-5 | 已完成（初版验收） | `validate.py`、30 项阶段核心单测与全量 `swift test`（`163 tests, 0 failures, 0 skipped` 见 `swift-test-final3.log`；后续复跑 `164 tests` 中 2 项因未设 `ENGLISHOS_5000_DIR` 跳过见 `swift-test-final4.log`）、真实 v5 副本迁移与故障回滚、QA ad-hoc 隔离包实机 CUA 走查（`com.xuexin.EnglishOS.stageqa231`）、无麦/无音频偏好路径、未签名 Release 构建。详见 [验收报告](Test-Report.md)。 |
| SL-6 | 已完成（含 2.1.0 (4) 正式版替换与双远端推送，实测见验收报告） | 先讲后练与计划步骤无缝接续、`teaching` 提交 SQL 守卫、1060 pt 限宽与 `RootView` 超宽裁切修复、文案与折叠收纳减负、`contentVersion = 2.1.0-stage.2`（300 词全量 `lexicon` 离线词卡、241 课包例句 + 59 内置教学例句）、`canLearnOffline` 小批完成口径与五档词书零污染；Stage 单测 **38 项**（`StageLearningTests` 19 + `StagePlanAndCheckTests` 19）全部通过，全量 `swift test` **171 项 0 失败 0 跳过**；双隔离 bundle id（`com.xuexin.EnglishOS.stageqa231`、`com.xuexin.EnglishOS.stageqasl6fresh`）实机 CUA 走查；应用版本 `2.1.0 (4)`。实测、发布与未运行子项见 [验收报告](Test-Report.md)。 |
| SL-7 | 代码与内容已完成（`2.1.0 (5)` 构建、备份替换与推送实测见验收报告；CUA 因 MCP 全断未运行） | 79 个教材内容源文件清理 `Gxx`/`Fxx`/`B0x` 代号、`audioId`/`audioScript`/`rubric` 字段名、11 个 slug 括号、G04 过时缺包误导与 5 道包归属元问题题、贬损选项与学前预备范围；`validator.py` 与 2 项新 XCTest 双层防回归（`StageLearningTests` 21 项、`StagePlanAndCheckTests` 19 项 = 40 项全过），全量 `swift test` **173 项 0 失败 0 跳过**；「从这里开始」toast 真实新增略过差集提示与起点弹窗/详情说明统一、窄栏 `EnglishOS` 品牌防折行；`2.1.0 (5)` Release 构建验签、回滚备份替换、zip 打包与 `origin/main` + `gitee/master` 推送。本轮 MCP 全断，未执行 CUA 界面走查。 |

## 3. 本轮测试驱动发现并修复的缺陷

1. **关键项配额失控（核心抽题与换题逻辑）**
   - **发现**：新增 `testStageCheckEightOfTenThresholdAndKeyRuleFixtures` 首轮全量回归失败（日志 `/tmp/englishos-stage-evidence/swift-test-final.log`，`163 tests, 7 failures`，7 处断言全在该方法内，`swift test` 退出码 1）。实测 S01 阶段检查 `nonKeySlots = 0`（10 题全进 `keyItemIDs`），G01 关卡 5 题有 4 题进 `keyItemIDs`；G01 关键槽设备异常自动换题也失败（`replaceSlotItem` 返回 false，原槽保留判 `notEvaluated`）。
   - **根因**：`makePlan` 的 `eligible` 将 `isKeyApplication` 排在最前，Step 3 通用补位继续优先抽入关键标记题，末尾 `keyIDs = selected.filter(\.isKeyApplication)` 把所有抽中的关键标记题都列为必测关键项；同时 Step 3 把所有候选关键题塞进当前卷，耗尽了关键槽换题后备。`replaceSlotItem` 的 `wasKey` 又混入 `oldItem.isKeyApplication`，非关键槽换入关键标记题会错误扩张 `key_item_ids_json`。
   - **修复**：`StageCheckEvaluator.makePlan` 首轮配额封顶（关卡 2、阶段 3）后立即快照 `keyIDs`，Step 3 普通补位优先非关键题（`generalFillOrder`），后备关键标记题即使入选也按普通槽计分；`StageCheckSessionService.replaceSlotItem` 的 `wasKey` 只读 `snapshot.keyItemIDs`，关键槽仅换入 `isKeyApplication` 新题并原位更新 `key_item_ids_json`，非关键槽不改动关键集。
   - **回归**：加强 `testStageCheckEightOfTenThresholdAndKeyRuleFixtures` 断言（`keyItemIDs.count == 3`、替换关键槽后关键集配额不变且换入关键题）。修复后 Stage 两组共 **30 项全部通过、0 失败、0 跳过**（日志 `/tmp/englishos-stage-evidence/swift-test-stage-filter2.log`，`exit=0`）。全量最终回归与实机结果见 [验收报告](Test-Report.md)。

2. **macOS `.confirmationDialog` 在辅助功能树/自动点击下不稳定（界面交互）**
   - 参照 2.0 笔记走查经验，将检查中止/提前结算、丢弃草稿、「从这里开始」「设为当前关」改为应用内内联确认卡，跳过原因/主线切换/检查设置使用 `.sheet`，保证按钮可通过 AX 树稳定定位与触发。

3. **实机隔离签名边界（环境约束，非应用缺陷）**
   - 本机 0 个有效代码签名身份，手工 `codesign --force --sign -` 重签副本会卡 `_dyld_start`（`amfid Code=-423`）。隔离实机包采用构建期覆盖 `PRODUCT_BUNDLE_IDENTIFIER`（QA-A `com.xuexin.EnglishOS.stageqa231`、QA-B `com.xuexin.EnglishOS.stageqasl6fresh`）+ Xcode 默认本地 ad-hoc 签名（不传 `CODE_SIGNING_ALLOWED=NO`），沙盒容器独立，不替换真实应用。正式版 Release 同样由 `xcodebuild` 构建期完成默认 ad-hoc + hardened runtime 签名（entitlements 含沙盒/音频输入/用户选文件读写/网络客户端 4 项、无 `get-task-allow`），替换后不再手工重签。AGENTS.md 的未签名 Release（`CODE_SIGNING_ALLOWED=NO`）单独用于验证 Release 编译与 bundle 资源完整性。

4. **SL-6 隔离实机走查与第二轮自测发现并修复的缺陷（详细前后对照见 [变更记录](ChangeLog.md) 第 0 节）**
   - **重排丢失今日已完成回执**：调预算/重排会把今日已完成步骤重置为 `ready`。修复为重排继承已完成 `done` 步骤与 `attempt_id`/`attempt_ns`/用时；回归 `testReplanPreservesTodayDoneStepsAndSummaryEvidence`，实机 30→15→30 分钟复验通过。
   - **跨计划草稿劫持**：未提交草稿会串到其它计划或临时练习步骤；改为按 `step_id` 与上下文精确匹配恢复，回归 `testPlanStepDraftResumeDoesNotHijackOtherPlanOrAdHocDrafts` 与 SQL 快照核对。
   - **当前关与「已略过」并列**：设当前关未清本关 `is_skipped`；改为只清目标关自身跳过标记，回归 `testSetCurrentGateClearsOwnSkippedFlagOnly`（测试种子补 `v2_lesson` 行使外键约束满足，属测试夹具修正而非放宽断言）。
   - **换题旧报错残留**：`replaceCurrentSlot` 成功后未清 `actionError`；已补 `actionError = nil`，实机确认报错与成功提示不再并存。
   - **检查弹窗代号前缀与未评估结果页徽章条件**：关卡/阶段菜单去 `G`/`S` 前缀；未评估结果页不再显示「关键应用题未全对 / 范围覆盖不足」徽章或通过说明，正式与预览未评估历史结果页均已实机截图确认。
   - **G04 全量列表 AX 树撑爆与反馈卡按钮 ID 覆盖**：300 行非懒加载改分页 `browseLimit` + `showMore`；`stage.feedback.card` 移到标题叶子，`stage.feedback.next`/`retry` 独立可寻址。
   - **macOS 切回「跟随系统」窗口卡在上一主题（真实产品缺陷，三轮实机定位）**：`.preferredColorScheme(.dark)` 改写环境与窗口外观，`.preferredColorScheme(nil)` 不清除覆盖。第一轮仅同步 `NSApp.appearance`、第二轮同步 `NSApp` + `NSWindow` 但保留修饰符均实机仍深（`SL6-new-QAA-theme-system-after-dark-fixed.png`、`SL6-r4-QAA-theme-system-restored-light.png`）；最终 `RootView` 移除 `.preferredColorScheme`，由 `applyAppAppearance` 单点同步 `NSApp.appearance` 与所有 `window.appearance`（`system` → `nil` 继承系统），第 5 轮 QA-A 实机两种往返路径均正确恢复系统浅色（`SL6-r5-QAA-system-after-dark.png`、`SL6-r5-QAA-system-final.png`），第 6 轮对 4 个 target 统一重编发布。

## 4. 证据索引

所有日志、迁移核对 JSON 与界面截图均保存在仓库外的 `/tmp/englishos-stage-evidence/`（不进 git；下文文件名均相对该目录）：

- **SL-7 本轮测试、构建与发布核对**：
  - 全量单测：`swift-test-full-sl7.log`（**173 tests, 0 failures (0 unexpected), 0 skipped**，`SWIFT_TEST_EXIT=0`，含 `StageLearningTests` **21 项**（含新增 `testStageProseHasNoInternalCodesFieldNamesOrStalePackAttribution`、`testStartHereNewlySkippedDeltaMatchesActualNewlySkippedGates`）与 `StagePlanAndCheckTests` **19 项**）。
  - 离线脚本与校验：`offline-scripts-sl7.log`（`CHECK1=PASS`–`CHECK4=PASS`，`prototype-test.cjs` 46 项 PASS）、`validate-sl7-final.log`（最终文档后复跑 `validate.py`）。
  - 构建与签名：`sl7-builds-summary.txt`（`SIGNED_RELEASE_BUILD_EXIT=0`、`UNSIGNED_RELEASE_BUILD_EXIT=0`）、`signed_release_dd_sl7.txt` / `unsigned_release_dd_sl7.txt`、`release-sign-verify-sl7.log`（`2.1.0` / `5` / `com.xuexin.EnglishOS`、ad-hoc runtime、`codesign_verify_deep_strict_exit=0`、entitlements 4 项）。
  - 正式版替换与真实库只读核对：`replace-release-sl7.log`、`rollback-dir-sl7.txt`（新独立回滚目录，SL-6 旧回滚目录 `EnglishOS-2.1.0-rollback.atkzL8` 保留未动）、`release-new-pid-sl7.txt`、`installed-entitlements-sl7.plist`、`real-db-baseline-pre-release-sl7.json`、`real-db-after-release-sl7.json`、`real-db-compare-sl7.json`；zip 信息 `zip-sl7-info.txt`、`zip-sl7-unzip-test.log` 与临时解压验签 `zip-sl7-codesign-verify.log`；未签名 Release 日志 `xcodebuild-release-unsigned-sl7.log`；双远端推送核对 `git-push-sl7.txt`（推送后生成）。
  - **CUA 未运行说明**：本轮 Qoder MCP 全部断开（`No MCP servers are connected right now`），`node_repl` 与 Computer Use 不可用，SL-7 无新实机界面截图；SL-6 截图仍保留为 `2.1.0 (4)` 历史证据。
- **SL-6 最终测试与脚本（历史记录）**：
  - 全量单测：`swift-test-full-sl6e.log`（171 tests, 0 failures, 0 skipped，`SWIFT_TEST_EXIT=0`，含 `StageLearningTests` 19 项与 `StagePlanAndCheckTests` 19 项）；单独复跑 `StageLearningTests` 见 `swift-test-stage-sl6e.log`（19/19 通过）。
  - 4 个离线脚本：`offline-scripts-sl6d.log`（`build_stage_learning_content.py --check`、`verify_curriculum.py`、`migration-test.py`、`prototype-test.cjs`，`CHECK1=PASS` … `CHECK4=PASS`）；静态与文档检查日志 `validate-sl6-final.log`。
  - 构建与签名核对：`sl6-builds-summary6.txt`（外观最终修复后 QA-A Debug、QA-B Debug、签名 Release、未签名 Release 四个退出码；前轮见 `sl6-builds-summary3.txt`、`sl6-builds-summary4.txt`）、`release-sign-verify-sl6f.log`（`2.1.0` / `4` / `com.xuexin.EnglishOS` / `codesign_verify_deep_strict_exit=0` / entitlements）。
- **SL-6 实机与数据核对**：
  - 跨计划草稿核对：`sl6-r3-step5-db-verify.txt`；真实库升级前只读基线：`real-db-baseline-pre-release-sl6e.json`；正式版替换后只读核对：`real-db-after-release-sl6.json`；回滚目录路径记录：`rollback-dir-sl6.txt`；zip 大小与 SHA-256：`zip-sl6-info.txt`。
  - 截图目录：`/tmp/englishos-stage-evidence/screenshots/`（`SL6-*` 与 `SL6-new-QAA-*` 为 SL-6 新二进制实机截图，`SL-A*` 为 SL-5 基线实机截图，逐文件对应见 [验收报告](Test-Report.md)）。
- **SL-5 基线证据（保留历史事实）**：
  - 测试日志：`swift-test-run1.log`、`swift-test-final.log`（暴露关键配额缺陷，`exit=1`）、`swift-test-stage-filter2.log`（修复后 Stage 30/30 通过）、`swift-test-final3.log`（163 项 0 失败 0 跳过）。
  - 迁移与故障注入：`sl-a14-temp-migration-fault.json`、临时目录 `/tmp/englishos-stage-v5-fixture/`、隔离备份恢复夹具 `backup-fixtures/`。
  - 课包校验：`verify_curriculum.log`；旧静态校验失败记录 `validate.log`（当时进度文档尚未创建导致的断链，本轮文档齐备后复跑通过，见 `validate-sl6-final.log`）。
