# 阶段学习 · 变更记录

2026-12-23 初版实施，2026-12-24 SL-7 教材卫生收口与 `2.1.0 (5)` 发布 · [PRD](EnglishOS-StageLearning-PRD-v2.1.md) · [开发计划](Development-Plan.md) · [开发进度](Development-Progress.md) · [数据库设计](Database-Design.md) · [验收报告](Test-Report.md) · [遗留问题](Pending-Issues.md)

基线：`cde7162 docs(stage-learning): plan 10 stages and 32 gates with a 300-word starter list and Qoder acceptance criteria`。SL-0 至 SL-5 在工作区完成原生实现；SL-6（2026-12-24）按用户「先讲后练、模块与排版整改、补齐教材、自测后打包正式版并 push」指令将应用版本升至 `2.1.0 (4)`、内容版本升至 `2.1.0-stage.2`（提交 `b89f7312cb6dae62b7c5cc3a7a38c7df182f72c4`，已推 `origin/main` 与 `gitee/master`）。SL-7（2026-12-24 同日）将构建号升至 **`2.1.0 (5)`**（`CFBundleShortVersionString` 与 `PackManager.clientVersion` 仍为 `2.1.0`，`contentVersion` 仍为 `2.1.0-stage.2`，个人库 schema 仍为 6），再次执行备份后正式版替换、zip 打包与普通双远端推送（不打 tag、不强推、不 amend）。

## SL-7 教材散文卫生与体验细节收口（2026-12-24，本轮最新）

- **教材散文与误导题清理（79 个 `Tools/stage_content/*.py` 内容源写回 + AST 重载全等校验）**：
  - 清除讲义/规则/小结/解析/提示/选项等学习者可见散文中的内部关卡代号 `Gxx`、批次代号 `Fxx`/`B0x`、内部字段名 `audioId`/`audioScript`/`rubric`（`rubric` 两处改为中文「自评对照要点」）、11 个 `prerequisite` 内部 slug 括号后缀，以及紧贴英文边界的误伤防护（正则 `(?<![A-Za-z0-9])G\d{2}(?![A-Za-z0-9])`，代码标识 `foundation.Gxx...` 与 JSON 结构字段名完全不动）。
  - **G04 过时「缺扩展包」误导清零**：300 词卡在 SL-6 已 100% 内置离线词卡（`canLearnOffline` 全真、判分无包豁免），但部分讲义/解析仍残留「缺包不扣分 / 先用内置词代替 / 不是你的错」及 `VOCAB-CORE`/`VOCAB-PLUS` 包名归属说教。SL-7 将 G04 `focusNote` 改写为明确「300 词卡全部内置离线可学、正常判分」；将 5 道考「内置包 vs 扩展包归属」的元问题题与 `people.p08`/`people.t03`/`communication.p08`/`time.p06`/`actions.p07` 等改造为真实英语动词搭配、介词、系动词与代词题；清除 `time.t03` 贬损干扰项。
  - **题目与学前预备事实修正**：全库仅 **3 道** 题 `correctOptionIds` 变化（`foundation.G04.time.t03` → `["B"]`、`foundation.G04.places.p07` → `["A","B","D"]`、`foundation.G04.communication.p06` → `["A","B","E"]`），对应 `sampleAnswer` 同步一致；`tokens`/`acceptedAnswers`、所有 ID/结构字段、`reviewStatus = editorial-preview`、`formalEvidence = false`、顶层 `status`/`formalEvidence` **100% 不变**。`itemVersion` 仅因上述题干/选项/正确答案变化而更新，未提交旧版草稿按既有换版机制自动只读并新建 attempt，已答对进度按 `item_id` 保留。另修正学前预备与场景表述：`G12`/`G22`/`G25.emphasis`/`G25.inversion` 学前预备范围改准、`G11.plural` 自指改为「本关后面的数量词小节」、`G15.negation-questions.why` 改为「在日常工作和产品需求（PRD）沟通中」（此处 `PRD` 为职场「产品需求文档」业务缩写，非内部规格引用）。
  - **G30 音频边界文案如实化**：`G30` `focusNote` 明确正式音频未交付、开启文本辅助前不显示原文文本、辅助作答不计听力证据、美式 IPA/KK 对照与盲听边界；`audioScript` 结构字段保留（19/19 非空），19 道 G30 `audioChoice` 与 13+6 道 `requiresAudio` 题 `audioId` 仍全空，绝不使用 TTS 伪造正式听辨音频或证据。全库 `audioChoice` 55 题 `audioScript` 均非空。
  - 规模口径复核不变：10 阶段、32 关、179 小节（176 必修 + 3 选修）、小节题 2,253（1,497 + 756）、检查题 503、正式已审 0/503、`selfCheck`（`freeSentence`）共 145（144 + 1）、词卡 300/300 离线可学（226 内置组合来源 + 74 扩展包来源仅作词源统计）。
- **防回归双层固化**：
  - `Tools/stage_content/validator.py` 新增 `_check_prose_hygiene` 与常量正则，覆盖 gate `prerequisiteText`/`focusNote`、section 全部散文（`objective`/`explanation`/`why`/`summary`/`reviewTip`/`prerequisite`/`scenarios`/`rules`/`examples[].note`/`contrasts[].why`/`mistakes` 三字段）与 item 的 `prompt`/`explanation`/`keyPoint`/`hint`/`avoidTip`/`sampleAnswer`/`options[].text`；新增 `singleChoice` 恰 1 个正确项时 `sampleAnswer == 正确选项 text` 断言。经真实全量数据 0 错误 + 7 项负向注入测试（全部拦截）验证。
  - `Tests/EnglishOSCoreTests/StageLearningTests.swift` 新增 2 项测试（19 → **21** 项，未改任何既有断言）：`testStageProseHasNoInternalCodesFieldNamesOrStalePackAttribution`（全库散文代号/字段名/G04 过时包词零残留、证据标记不变、choice 正确答案子集与 `singleChoice.sampleAnswer` 一致）与 `testStartHereNewlySkippedDeltaMatchesActualNewlySkippedGates`（`startHere` 对 G01 新增略过 0、复杂已学/已略过/目标关已略过场景下差集恰好为真实新增略过关、保留原略过原因与时间和目标关 `startedHere`）。两份 `stage_learning_content.json` 与 `Content-Inventory.json` 重新生成，`--check` 通过且两份 JSON 内容全等。
- **UI 文案与窄栏细节收口（4 个 Swift 文件）**：
  - `App/StageStore.swift`：`startStageHere` toast 改用 `beforeSkipped`/`afterSkipped` 差集计算真实新增略过关数，有新增时提示「前面 N 个未学关卡标为略过（不计为已学会，可撤销）」、无新增时仅提示「已从「…」开始学习」（消除从第 1 关开始时误称「前面关卡标为略过」的误导）；`skipStageGate` 空原因 toast 统一为「请填写略过原因」。
  - `App/StageGateDetailView.swift` 与 `App/StageSheets.swift`（`StageStartPickerSheet`）：起点说明统一明确「前面未学且未验证的关会标为略过（不算已学会，可撤销），已学或已验证的关不受影响；从第 1 关开始则不略过任何关」，与 `StageProgressService.startHere` 实际语义一致。
  - `App/RootView.swift`：窄侧栏品牌文字 `EnglishOS` 增加 `.lineLimit(1).minimumScaleFactor(0.75)` 防止 175 pt 侧栏下折行（`applyAppAppearance` 与无 `.preferredColorScheme` 约束保持不变）。
- **验证与边界**：全量 `swift test` **173 项、0 失败、0 跳过**（`StageLearningTests` 21/21、`StagePlanAndCheckTests` 19/19），4 个离线脚本全 PASS，`validate.py` PASS。**本轮因 Qoder MCP 服务全部断开（`node_repl`/Computer Use 不可用），未执行 CUA 界面点击走查**；验证依据为单测、离线脚本、静态全量内容审计、构建验签与真实库只读核对。Qoder 云端记忆未写入，仅更新本地 `memory/*.md`、`MEMORY.md` 与 `memory-docs/`。

---

## 0. SL-6 体验重构与教材补充（2026-12-24，历史发布记录）

- **先讲后练流程（取代 SL-2 原「先答后解释」）**：
  - `StageModels.swift` 新增 `StageSectionEntryTarget`（`.teaching` / `.practice`）与 `StageLearningFlow.initialTarget(context:teachingCompleted:)`：学习小节与计划学习默认 `.teaching`；`.review`、`.quick`、`.check`、`.starter` 保持 `.practice` 练习/任务优先。
  - `App/StageStore.swift`：`openStageSection` 默认先开讲义（`openStageTeaching`）；`openStagePlanStep` 遇到未完成讲解的 `stage_practice` 步骤时先开讲解并记录 `stagePendingPlanStepID`，学完点开始后由 `StageSectionView.openPracticeNext` 无缝接续原 `stage_practice` 步骤（复用 `stepID` 与计划草稿）。`continueStageMainline` 统一走该入口。
  - `StageProgressService.submit` 增加 SQL 守卫：讲解（`.teaching`）上下文提交时，`UPDATE eos2_step ... SET status='done'` 强制限定 `AND source_kind = 'stage_teaching'`，即使误传 `stage_practice` 的 `stepID` 也绝不会误标练习步骤完成，同时仍正常写入 `stage_section_progress.teaching_completed = 1`。
  - `StageSectionView` 新增「1 讲解 / 2 练习」分段切换、讲义页「已学过讲解 · 直接开始练习」与「进入本小节练习」、练习页「回顾本节讲解」折叠讲义；`StagePracticeSurface` 增加 `showLessonReview` 参数（快练传 `false`）。
- **模块信息架构与排版整改**：
  - `App/RootView.swift`：GeometryReader 右侧内容列固定宽度 `contentW = max(320, width - sidebarW)` 并给 `pageContent` 设 `minWidth: 0`，外层容器固定 `geometry.size.width`，彻底消除子视图理想宽度撑爆造成的右侧超宽裁切（顶栏 ⚡ 按钮恢复完整可见）；顶栏标题/副标题限一行。
  - `App/StageDesign.swift`：`StageScaffold` 最大阅读宽度 1060 pt 居中 + 16/24/36 pt 自适应内边距；`StageHeaderView` 支持 `showsTitle: false` 去除与 `TopBarView` 重复的大标题；`StageQuestionHeader`、`StageAnswerInputView`（「自评对照要点」）、`StageFeedbackCard`（「你的答案 / 参考表达 / 题目解析」）、`StageHelpBar`（「提示 / 参考表达 / 听力原文」折叠内按钮换行）与 `StageMicroLessonView`（卡片化讲义 `compact` 模式）文案中文化与排版整改。
  - 全部 Stage 页面（`StageOverviewView`、`StageGateDetailView`、`StageSectionView`、`StageSpecialPanels`、`StageCheckView`、`StageQuickView`、`StageTodayAndSummary`、`StageSheets`）统一：按钮组改 `V2Wrap` 换行（去内部 `Spacer()`）、卡片显式 `maxWidth: .infinity, alignment: .leading`、SL 代号与英文技术字段名移出主界面、负向标签弱化、位置/跳过/统计/规则明细/历史草稿/回执异议改 `DisclosureGroup` 折叠。保留全部关键自动化 `accessibilityIdentifier`（含 `stage.section.practice.*`、`stage.teaching.*`、`stage.g04.*`、`stage.check.*`、`stage.switch.*` 等）。
- **G04 Starter-300 全量离线词卡与教材补充**：
  - `Tools/build_stage_learning_content.py` 为全部 300 个起步词生成 `lexicon`（`gloss / pos / ipaUs / forms / exampleEn / exampleZh / collocationEn / collocationZh / exampleSource`）：释义/词性/音标/词形来自 `EnglishOS-5000.csv` 与本地 `.eospack` 的 `content.json`、`vocabulary_catalog.json`；241 条例句取自课包原句，59 个无课包/词库例句的词用手写规范双语教学例句补齐并标 `内置教学例句`。两份 `stage_learning_content.json` 与 `Content-Inventory.json` 重新生成，`contentVersion = "2.1.0-stage.2"`，`--check` 通过。
  - `StageStarterLexicon` 模型与 `StarterBatchItem.lexicon` / `hasOfflineEntry` / `canLearnOffline`（`packReady || hasOfflineEntry`）；`StarterFilter` 标题与 `.readyOnly` 口径更新（`.readyOnly` 现匹配 `canLearnOffline`，筛选「离线可学」为 300/300，`missingPack` 仍如实为未装对应扩展包的 74 词，仅装 B01 时 `missingPack` 为 263 词）。
  - `StageProgressService`：小批抽词 `buildNextStarterWindow` 与计划 `stage_vocab` 候选按 `canLearnOffline` 过滤；`isStarterSubBatchComplete` 与 `statusLabel`（`回忆正确` / `已回忆·待巩固` / `已学·待回忆` / `词库已掌握` / `暂缺词条` / `未学`）支持离线拓展词参与小批完成；回忆题提示与解析附例句。全程不读写污染 `user_word`、`vocabulary_plan_item`、`knowledge_mastery`（单测验证表行数不变、G04 不伪造 `isVerified`）。
  - `StageSpecialPanels` 词卡 UI：单词 + 音标 + 词性 + 状态徽标、中文释义、双语例句与单词/例句示范朗读喇叭（标注不计听力证据）、搭配、右侧「标为已学」按钮（已学禁用）；「浏览全部 300 词」折叠收纳搜索与筛选。
- **测试与断言更新**：
  - `Tests/EnglishOSCoreTests/StageLearningTests.swift`：`testStarterCoverageMissingPacksAndWordPlanIsolation` 断言同步到 `missingInAll.count == 263`（仅装 B01 时未装课包词数）与全 300 `canLearnOffline`、74 词 `!builtInGroup` 全 `missingPack && canLearnOffline`；新增/加强 `testMissingPackWordsParticipateInSubBatchCompletionWithoutWordbookPollution`、`testStarterOfflineLexiconCompleteForAll300AndRecallQuality`、`testStageLearningFlowTeachingFirstEntryTargets`、`testTeachingAttemptOnlyCompletesTeachingPlanStep`、`testSetCurrentGateClearsOwnSkippedFlagOnly`、`testReplanPreservesTodayDoneStepsAndSummaryEvidence`、`testPlanStepDraftResumeDoesNotHijackOtherPlanOrAdHocDrafts`。
  - Stage 测试合计 **38 项**（`StageLearningTests` 19 + `StagePlanAndCheckTests` 19）全部通过；全量 `swift test` 实测 **171 项、0 失败、0 跳过**（退出码 0，日志 `/tmp/englishos-stage-evidence/swift-test-full-sl6e.log`）。
- **排版与文案细节补充（SL-6 后半段）**：
  - `stageRichText` 将讲义与解析中的 Markdown 粗体 `**...**` 渲染为加粗文本而非字面星号；学习界面文案去掉 `PRD` 字样；G04 词卡改紧凑双列信息布局、图标使用 SF Symbols 真实存在的 `book.pages`。
  - 辅助条文案与实际判分口径对齐：「使用提示/看答案/查词后答对记为「辅助完成」，答错记为「待复练」，均不计独立通过」；当前关不再并列显示「已略过」标签；复习旧知/继续下一项与小结三段（独立、辅助、待巩固）分类一致。

### SL-6 隔离实机走查驱动发现并修复的问题

1. **调整预算重排丢失今日已完成回执**：原重排把今日已完成的阶段步骤重置为 `ready`；改为重排继承已完成步骤的 `done` 状态、`attempt_id`、`attempt_ns` 与实际用时，仅切分剩余预算。回归测试 `testReplanPreservesTodayDoneStepsAndSummaryEvidence`；实机 30→15→30 分钟切换后 `p05`/`p06` 回执与用时保持，截图 `SL6-new-QAA-budget15-after.png`。
2. **跨计划草稿劫持**：旧草稿恢复逻辑会把其它计划或临时练习的未提交草稿套到当前 `stage_practice` 步骤；改为按计划步骤 `step_id` / 上下文精确匹配恢复。回归测试 `testPlanStepDraftResumeDoesNotHijackOtherPlanOrAdHocDrafts`；SQL 核对记录 `/tmp/englishos-stage-evidence/sl6-r3-step5-db-verify.txt`。
3. **当前关与「已略过」状态并列**：对略过关卡执行「设为当前关」时未清除本关 `is_skipped`；现 `setCurrentGate` 仅清除目标关自身的跳过标记、不影响其它已略过关。回归测试 `testSetCurrentGateClearsOwnSkippedFlagOnly`（同步修正测试种子补 `v2_lesson` 行以满足外键约束）；实机截图 `SL6-new-QAA-g06-skipped.png` 与 `SL6-new-QAA-g06-current-not-skipped.png`。
4. **手动换题成功后旧报错残留**：`StageCheckView.replaceCurrentSlot` 换题成功路径补 `actionError = nil`，避免「请填写换题原因」旧报错与成功提示同时显示。实机截图 `SL6-new-QAA-check-replace-error-cleared.png`。
5. **检查设置弹窗露出 `G`/`S` 代号前缀**：关卡与阶段 `Picker` 选项由原始 ID 前缀改为 `第 N 关 · 中文名` 与阶段中文名（底层 `tag` 与 AX ID 不变）。截图 `SL6-new-QAA-check-setup-gate.png`、`SL6-new-QAA-check-setup-stage.png`。
6. **未评估结果页徽章与文案条件过宽**：原结果页在未评估（`notEvaluated`）时也显示「关键应用题未全对 / 范围覆盖不足」红色徽章或通过说明；现改为徽章仅在 `statusValue != .notEvaluated` 时显示、通过说明仅在 `result.passed` 时显示，未评估专属「为什么暂不能验证？」说明卡保持显示。截图 `SL6-new-QAA-check-formal-notEvaluated.png`、`SL6-new-QAA-check-preview-notEvaluated.png`。
7. **G04 浏览全部 300 词撑爆 AX 树**：非懒加载 `VStack` 一次渲染 300 行导致辅助功能滚动区子节点丢失；改为首屏 30 词 +「显示更多」（`stage.g04.showMore`）分页，筛选/搜索变化时重置上限。
8. **反馈卡容器 ID 覆盖内部按钮 ID**：`StageFeedbackCard` 外层容器设置 `stage.feedback.card` 导致 macOS AX 子按钮 ID 被覆盖；改把 `stage.feedback.card` 放到标题叶子文本上，`stage.feedback.next` / `stage.feedback.retry` 恢复独立可寻址。
9. **macOS 切回「跟随系统」窗口不恢复系统主题（三轮实机定位）**：根因是 `.preferredColorScheme(.dark)` 同时改写 SwiftUI 环境 `colorScheme` 与窗口外观，而 `.preferredColorScheme(nil)` 不会清除已写入的覆盖。第一轮仅同步 `NSApp.appearance` 实机仍深（`SL6-new-QAA-theme-system-after-dark-fixed.png`）；第二轮（第 4 轮构建）同步 `NSApp.appearance` 与各窗口 `window.appearance` 但保留 `.preferredColorScheme` 修饰符，实机 `深色 → 跟随系统` 仍深（`SL6-r4-QAA-theme-system-restored-light.png`，已用 `NSApplication.shared.effectiveAppearance` 确认系统为 `NSAppearanceNameAqua`，排除夜间自动深色干扰），而同轮显式「浅色」「深色」切换正常（`SL6-r4-QAA-theme-light-explicit.png`）。最终方案（第 5/6 轮构建）**移除 `RootView` 的 `.preferredColorScheme` 修饰符**，改由 AppKit 单点驱动：`applyAppAppearance` 在 `.onAppear` 与 `.onChange(of: store.appearance)` 同时设置 `NSApp.appearance` 与所有 `NSApp.windows` 的 `window.appearance`（`dark` → `.darkAqua`、`light` → `.aqua`、`system`/默认 → `nil`），并 `DispatchQueue.main.async` 复应用一次；`system` 下窗口 `effectiveAppearance` 继承系统，SwiftUI `colorScheme` 环境随窗口走，系统外观动态变化也自动跟随。实机往返「跟随系统 → 深色 → 跟随系统」与「浅色 → 深色 → 跟随系统」全部正确恢复浅色（`SL6-r5-QAA-dark.png`、`SL6-r5-QAA-system-after-dark.png`、`SL6-r5-QAA-system-final.png`）。注意后续不要再把 `.preferredColorScheme` 加回 `RootView`。
10. **其余交互稳定性收敛**：`.confirmationDialog` 在 macOS AX/自动点击下不稳定，统一改为 `.sheet` 或页面内内联确认卡；`StageSheets` 起点选择按阶段末关映射修正；G31 手动录音面板明示「不自动录音」、拒绝麦克风给文字替代且不生成发音分数；G29–G32 边界说明卡统一为「本关学习说明」。

---

## 以下为 SL-0 至 SL-5 初版实施记录（保留历史事实）

## 1. 核心库（`Sources/EnglishOSCore/`）

- **新增只读目录 `StageCatalog.swift`**：加载内置 `Resources/StageLearning/stage_learning_content.json`（同时复制到 `App/Resources/` 供 App bundle 使用，`Package.swift` 声明 `.copy("Resources/StageLearning/stage_learning_content.json")` 精确拷贝到资源根目录），校验 `routeId + revision`（初版 `contentVersion = 2.1.0-stage.1`，SL-6 起为 `2.1.0-stage.2`）、10 阶段 / 32 关顺序、`previous` 链、`relatedSkillIds`、G04 15 个词批与稳定 ID；计算 `item_version`（SHA-256 前 24 位），提供必修小节过滤、可交付题池与换题候选。
- **新增模型 `StageModels.swift`**：`StageItem`、`StageSection`、`StageGate`、`StageStage`、`StageProfile`、`StageGateState`、`StageSectionProgress`、`StageAttempt`、`StageCheckSession`、`StageCheckPlan`、`StageCheckResult`、`StageFeedbackEnvelope` 等 Codable 模型；`isApprovedForFormalCheck` 要求 `formalEvidence == true && reviewStatus == "approved" && gradingMode == "objective" && type != "freeSentence"`。
- **新增判分 `StageGrader.swift`**：客观题本地判分；G17 专项诊断（`did/didn't` 后接过去式如 `checked` 诊断 `did + base verb` 并建议还原 `check`；`was/were` be 动词与一般动词区分；给出知识点锚点与换题练习）；自由表达 `selfCheck` 不做机器独立判分，自评回执 `classification = notEvaluated` 并进入待人工复核计数。
- **新增进度服务 `StageProgressService.swift`**：
  - 主线位置、`browseGateID`（仅浏览不改 `currentGateID`）、「从这里开始」与手动跳过/撤销跳过（只标 `stage_gate_state`，不授 `isLearned`、独立验证或 `mastery`）；
  - 尝试生命周期：草稿自动保存（`eos2_resume` 键 `stage.draft.<attemptID>`）、`requestHelp`/查词标志同事务持久化、换版只读草稿、首次提交原子写入 `stage_attempt` + `learning_record` + `evaluation` + `record_revision` + `study_interval` + `eos2_step` + `review_task`（`target_kind = 'stage_section'`）且重复提交幂等返回原回执；
  - `discardUnsubmittedDraft` 只清理未提交草稿关联行；看答案/提示/查词/看原文锁定 `assisted` 不洗白；争议标记 `disputed` 并从正式证据排除；
  - G04 Starter-300 词批与召回自测、G28 八小目标顺序进度、G29–G32 边界（G29 阅读认读不计听辨；G30 缺音频 `requiresAudio` 排除正式/预览检查交付且 TTS 示范/文字替代不置 `audio_played = 1`；G31 录音仅回听、自评归待复核、不生成发音分；G32 A/B 对话阅读展示、自由表达自评对照）。
- **新增计划适配 `StagePlanAdapter.swift`**：按 `active_source`（`textbook` / `foundation`）排今日计划，四档预算 5/15/30/60 精确切分，阶段步骤 `source_kind ∈ {stage_review, stage_vocab, stage_teaching, stage_practice, stage_wrapup}`、`attempt_ns = 'stage'`，不写 `eos2_attempt_link` 独立成绩；主线切换预览 → 单事务确认（快照 `textbook_snapshot_json` + 旧 `active` 计划切 `archived` + 生成阶段计划；暂缓旧听/说 `review_task` 保持原 `due_day`/`state`）→ 切回教材原样恢复快照与草稿。G20 选修小节不进必修计划与检查池；G01–G28 过滤 `StageFoundationRules` 禁区（听录音、篇章 `passage`、口头录音等）。
- **新增检查服务 `StageCheckEvaluator.swift` + `StageCheckSessionService.swift`**：
  - 固定分母（关卡 5 / 阶段 10）与门槛（4/5、8/10 且必测关键项全对、必修关覆盖、0 未答、0 未评估、`shortage == 0`）；`mode == .formal` 才判 `passed`；题不足保存 `notEvaluated` 并显示「暂不能验证，可继续学习」；预览自测结论固定标「非正式证据」，不授正式验证徽标。
  - 正式模式严格排除 `priorAttemptItemIDs`、`exposedItemIDs`、`exposedGroups`；预览优先未见、不足时 `previewBackfill` 并显式标注。
  - 关卡通过不直接授予 `mastery`；长期掌握需跨日、跨场景正式回执（`testLongTermMasteryRequiresCrossDayAndCrossScenarioFormalReceipts`）。
  - 换题与结算：`replaceSlotItem` 只作用于 `inProgress` 会话，发新 `attemptID`、原 attempt 保留；`finalize` 对设备异常/媒体失败/争议槽先自动尝试换题再评估，结算幂等（二次 `finalize` 零写入）；`startRetrySession` 开全新不重叠卷。
  - **本轮测试驱动修复（关键项配额缺陷）**：首轮必测关键项配额封顶（关卡 `min(2, max(1, total/2))`、阶段 `min(3, max(1, total/3))`）后立即固定 `keyItemIDs`；普通补位槽优先非关键题，非关键题不足才补关键标记题且仍按普通槽计分、不并入 `keyItemIDs`，保留未入选关键题作换题后备；`replaceSlotItem` 中 `wasKey` 仅按 `snapshot.keyItemIDs` 判定，关键槽只换关键题、非关键槽不动 `key_item_ids_json`。修复前 G01 5 题混入 4 个必测关键项、S01 10 题全成必测关键项导致 8/10 永不可能通过，且 G01 关键槽设备异常无后备关键题可换。

## 2. 数据库、备份与统一笔记

- `UserDatabase.swift`：新增 GRDB 迁移 `v6_stage_learning`（`schema_version` 5 → 6），新增 `stage_profile`、`stage_gate_state`、`stage_section_progress`、`stage_attempt`、`stage_check_session` 5 张表与 7 个索引；不改只读教学库与历史迁移。`LearningService.swift` 适配新迁移版本号。
- `BackupService.swift`：备份导出 `VACUUM INTO` + `PRAGMA integrity_check`（manifest `schemaVersion = 6`）；`userTablesInRestoreOrder` 纳入全部 5 张新表；恢复先在 staging 将 `< 6` 的旧备份升级到 v6，生成 `Rollback-before-restore-<ts>.englishbackup` 回退副本，再在单事务 `ATTACH` 中按序替换个人表并保留本机 `pack_activation` 指针、强制 `mode = basic`、`only_local = 1`。
- `NoteService.swift`、`V2Notes.swift`、`V2CenterView.swift`：新增 `NoteKind.stageSection`（`ref_kind = 'v2_stage_section'`、`ref_id = section.id` 稳定锚点），学习中心支持检索、类型筛选并跳回原小节，与 `v2_lesson`、经典课次、词书笔记互不覆盖。

## 3. 内容与工具

- 新增 `Tools/build_stage_learning_content.py` 与 `Tools/stage_content/` 分关内容源，生成 `App/Resources/stage_learning_content.json` 与 `Sources/EnglishOSCore/Resources/StageLearning/stage_learning_content.json`，并输出 `Docs/v2.1.0/StageLearning/Content-Inventory.json`。
- 内容规模：10 阶段、32 关、179 小节（176 必修 + 3 选修，选修均在 G20）、小节题 2,253（`practice` 1,497 + `transfer` 756，含 144 道 `selfCheck`/`freeSentence`、93 道 `isKeyApplication`）、独立检查题 `checkItems` 503（`objective` 502 + `selfCheck` 1 在 G28，154 道 `isKeyApplication`），小节题与检查题 ID 零重叠。
- 全部内容 `reviewStatus = editorial-preview`、`formalEvidence = false`，正式已审题 **0 / 503**；G30 小节 13 道、检查 6 道 `requiresAudio` 题 `audioId` 全空。保留 `editorial-preview` 与 `formalEvidence = false` 标识，UI 固定展示「编辑预览 · 未审校」。

## 4. 客户端 UI（`App/`）

- 导航接入：`AppStore.swift`、`AppStore+V2.swift`、`RootView.swift` 在 `V2Section` 的 `teacher` 与 `center` 之间插入 `stageLearning`（侧栏顺序「AI 教师 → 阶段学习 → 学习中心」，分隔线仍绑在 `center` 前），面包屑 `EnglishOS / 阶段学习`，支持后退/前进栈；经典视图（10 个经典侧栏项，无阶段学习入口，保留「返回 2.0」）不变。`V2TodayView.swift` 接入阶段主线今日计划与小结入口。
- 新增视图与状态：
  - `StageStore.swift`（`@MainActor` 视图状态与 `store.engine` 服务桥接，App 层不 `import GRDB`、不写裸 SQL）、`StagePlayerController.swift`（音频/TTS 播放状态，TTS 不冒充交付音频证据）；
  - `StageDesign.swift`（共用卡片、选项/文本作答、反馈回执、提示/查词辅助条、词典搜索弹层、争议弹层）；
  - `StageOverviewView.swift`（SL01：当前阶段/当前关/下一步 + 一个继续按钮 + 10 段折叠列表 + 新用户起点选择 + 主线切换入口）；
  - `StageGateDetailView.swift`（SL02：关卡/阶段列表、状态与验证徽标、仅浏览/设为当前/从这里开始/跳过/撤销跳过、关卡/阶段/跳级检查入口）；
  - `StageSectionView.swift`（SL03 微课与 SL04 练习：一屏一个知识点、正反例/拆解/提示/练习、先答后解释、IME 组合态不提交、自由表达仅对照自评、历史草稿丢弃内联确认、统一笔记、查词）；
  - `StageCheckView.swift`（SL05：范围与新题数、槽位导航、缺题原因回看、换题与补槽、未答提前结算内联确认、中止内联确认、结果页「预览自测非正式证据 / 暂不能验证 / 正式验证」标签与错因微课/换题复习推荐）；
  - `StageQuickView.swift`（5 分钟快练：独立尝试号、做完即停、不标今日计划完成）、`StageTodayAndSummary.swift`（SL06 小结：新学/可独立完成/明天先练 + 回今日/继续下一小节/复习旧知）；
  - `StageSpecialPanels.swift`（G04 Starter-300 面板、G28 八小目标面板、G31 口语练习面板）、`StageSheets.swift`（主线切换预览/切回确认、起点选择、跳过原因、检查设置弹窗，均使用 `.sheet` 或内联确认卡以保证 macOS 交互与可访问性树稳定）。

## 5. 测试与工程配置

- `Package.swift`：为核心 target 声明 `resources: [.copy("Resources/StageLearning/stage_learning_content.json")]`（不使用 `.process("Resources")`，确保 JSON 原样拷贝至 bundle 根资源目录且键路径稳定）。
- 新增 `Tests/EnglishOSCoreTests/StageTestSupport.swift`、`StageLearningTests.swift`、`StagePlanAndCheckTests.swift`：SL-5 初版共 30 项新增核心测试，SL-6 扩充至 **38 项**（`StageLearningTests` 19 项、`StagePlanAndCheckTests` 19 项），全量核心测试由 163 项增至 **171 项**。
- 适配 `Tests/EnglishOSCoreTests/CoreTests.swift`、`NoteTests.swift`、`VocabularyMigrationTests.swift` 以覆盖 v6 表清单、`NoteKind.stageSection` 与迁移后 schema 断言（未删除或放宽原有用例断言）。
- 未修改 `EnglishOS.xcodeproj` 中的签名团队或发布配置（应用版本在 `App/Info.plist` 升为 `2.1.0 (4)`）；隔离实机走查仅通过命令行构建参数覆盖 `PRODUCT_BUNDLE_IDENTIFIER` 与独立 `derivedDataPath`。
