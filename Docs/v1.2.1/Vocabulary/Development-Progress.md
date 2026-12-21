# EnglishOS v1.2.1 开发进度

- 日期：2026-12-21
- 基线：`4c1da52`；本轮代码改动在工作区，提交与远端核对见交付说明。
- 真实数据边界：仅使用临时目录与 `/tmp/eos-v121-qa-*` 隔离档案；未打开或改写真实个人学习库。

## 已完成

### P0（A1–A5）

- **A1**：`VocabularyService.diagnosisSession` 只选有可播音频的条目（按 6/3/2/1 领域补位，不足则缩短并如实显示）；`recordDiagnosis` 仅在音频存在且结果传入时计有效听辨，新增 `listeningTested`/`readingTested` 与有效题数展示；AppStore 增加 `audioPlayed/audioFailed` 状态与 `vocabularyDiagnosisPlayAudio`/`vocabularyDiagnosisSkipListening`；`VocabularyStudyView` 未播放音频时禁用选项并允许跳过听辨继续阅读。回归：`testA1DiagnosisOnlyUsesPlayableItemsAndReportsEffectiveCounts`。
- **A2**：任务列表/继续卡不再显示目标英文、词性、中文与音标，标注“教学预览/独立检查”；拼写题隐藏音标，搭配题隐藏目标词；查词（顶栏与听辨会话）写入 `help_json` 留痕；Week1 听辨/对话/复测脚本与答案只存受控表与媒体引用，`PackBuilder` 校验防止进入普通 `sentence`/FTS。回归：`testA2TaskInputsHiddenFromSearchInGeneratedContent`、`testWeek1PackContentSearchIsolationAndLegacyDependencies`。
- **A3**：`v4_week1_and_attempt_drafts` 新增恢复字段（`draft_key`、`plan_id`、`material_family`、`content_version`、`prompt_version`、`prompt`、`options_json`、`correct_index`、`expected_answer`、`selected_index`、`draft_text`、`hint_shown`、`help_json`、`audio_played`、`updated_at`、`receipt_json`、`review_auto`）及未提交草稿部分唯一索引；`startAttempt` 按计划/材料族/义项/题型恢复原 attemptId 与现场，不再按 meaning_id 删除其他能力草稿；缺包/缺音频保留草稿。回归：`testA3DraftRestoresAndDoesNotDeleteOtherAbilityDrafts`、`testA3MissingPackKeepsOriginalDraft`。
- **A4**：`submitAttempt` 单事务完成条件更新（检查 changesCount）、统计、掌握度/复习与回执 `receipt_json`；听力未播放抛 `audioNotPlayed` 且整笔回滚；重复/双击返回同一回执且不重复计分调度。回归：`testA4SubmitIsSingleTransactionAndIdempotent`（含 SQLite 触发器注入失败）。
- **A5**：计划预览、今日概览、成长报告分列初次独立/稳定通过/未评估；辅助保留有效分母但不计独立；口语自评与文字替代只记未评估；推荐按能力分离。回归：`testA5InitialStableAssistedAndNotEvaluatedStaySeparate`。

### 首周教材、离线数据库与 D1–D7

- **音频与包**：`Tools/vocabulary_tool.py` 扩展 `validate-week1`/`build-week1`/`all-v121`，复用 v1.2.0 JSON 与 v1.2.1 数据生成 `App/Resources/Week1.eospack`：WEEK1 1.2.1、6 天、60 卡、122 词形、60 条双语教学例句（可普通查词）、24 句对话、120 条听辨、6 组 D7 复测、210 条 m4a 配音（Samantha/Daniel，按文本+声线+语速缓存）。包大小 2,771,323 字节，SHA-256 `13c942c48ad760d53231d8e84080935029761f8508b1627b09a9f253054ed13f`。重复执行 `build-week1` 复用 `Tools/out/week1-audio-cache`，不重复生成已有词音频。
- **格式与内容库**：`PackSchema`/`PackBuilder`/`ContentDatabase`/`ContentCatalog` 支持 `week1` 载荷、独立表（`week1_lesson/dialogue/card/listening/transfer`）与媒体 `purpose/sourceId`；`OfflineChecker` 新增首周课程完整性与修复检查；V0030 `m.update.1/m.update.2` 隔离、V0002 缺 B02 时显示导入提示、V0004 `hear → w.v0004 → m.v0004.1` 可查且听辨脚本不可搜。
- **版本守卫**：`PackManager` 按格式/客户端/依赖/空间→版本顺序检查，拒绝降级与同版本异内容，同版同内容幂等；`Engine` 启动激活内置课程/词典/首周包时只升级修复不降级；资源中心显示类型、版本、依赖、缺失、更新、回退与卸载影响。回归：`testPackVersionGuardAndDictionaryUpdatePreservesUserData`。
- **服务与 UI**：新增 `Week1Service.swift` 与 `App/Week1View.swift`；AppStore 接入 Week1 状态、音频播放、录音（复用 `RecordingService` 与失焦/离开清理）、听辨草稿/跳过/文字替代、D7 会话/草稿/评估/练习降级；学习页新增“首周课程”页签，今日页/成长/计划同步显示分列口径。
- **共享预算**：`LearningService.dailyReviewBudget` 合并课程与词汇自动复习分钟（每条按 3 分钟，上限 `min(15, 日预算/2)`，受当日剩余与本次可用约束），词汇自动到期按额度调度，手动加练不占自动上限。回归：`testSharedAutoReviewBudgetDeductsVocabularyAndCapsScheduling`。
- **迁移/备份**：`UserDatabase.currentSchemaVersion = 4`；`BackupService.userTablesInRestoreOrder` 纳入 `week1_progress`、`week1_transfer_session`、`week1_transfer_attempt`；v2 备份恢复、v4 备份恢复/清空测试通过。
- **验证工具**：`Tools/verify_curriculum.py` 适配新增 schema 默认列（显式列插入，不降低校验），九包验证恢复运行；`Tools/vocabulary_tool.py validate --packs` 0 问题。

## 已完成（解锁后补充 UI 走查）

- **交互式 UI 走查（隔离 Release）**：解锁屏幕后用 `open -na` 启动最终 Release 与 `ENGLISHOS_DATA_ROOT=/tmp/eos-v121-ui-walk` 隔离目录，Qoder Computer Use 操作 PID 38106，走通：今日→记单词首周页签、任务行隐藏答案与教学预览标识、摸底音频门禁/跳过听辨继续阅读、D1 首周目录/解锁状态、对话先音频后提示显示全文、V0002/V0003/V0008 缺 B02 缺包弹窗与去资源中心、V0004 卡片示范/跟读详情/标记已学、听辨播放门禁/提交反馈/草稿中断恢复/文字替代未评估/逐条跳转过当天并解锁 D2、D7 夹具解锁后正式首组（audioText 隐藏到交卷、无录音口语未评估与文字反馈通过、must/oral/message/reject/why）、放弃后降练习、资源中心三包类型/版本/依赖/缺失/更新/回退/卸载影响、成长记录初次独立/未评估分列。走查发现并修复“仅保存草稿、处理数 0 时按钮仍显示开始听辨”，重编 Release 后以 `/tmp/eos-v121-ui-label` 复测显示“继续听辨”。隔离进程已结束，未触碰真实库（原用户进程 18102 未操作）。
  - 未单独走查：D2–D6 每天的卡片/听辨逐项点击（共享 D1 组件与核心单测覆盖；D7 解锁使用隔离库预置 D2–D6 进度夹具）、系统麦克风授权/拒绝弹窗与失焦中断、9 包本地文件选择器导入。

## 部分完成 / 未验证

- **真实听感/授权审校**：210 条配音与词汇音频均为本机合成语音，未由人工逐条试听、审校或确认分发授权；内容仍是内部学习草案。
- **跟读转写/真实 ASR**：项目没有离线 ASR/发音评测，跟读与 D7 口语仅录音回放+文字确认；无录音/仅打字时口语按要求记未评估，未伪造转写或分数。
- **D7 语义评估**：基于规则（规范化数字、缩写、否定词与 token 相似度）判定通过/未通过/待确认，未接模型或人工复核；歧义会停“待确认”，复杂等价表达可能误分。
- **词条发音覆盖**：首装仍为 35/60 词头内置音频，25 个旧词（如 V0002）依赖 B02 等扩展课包；缺包时卡片只显示示例音频/文字与资源中心提示。
- **词典包本体**：`VOCAB-CORE` 保持 1.2.0（292 个新增候选与音频未重复生成）；周教材的 17 个新词元数据（IPA/词性/词形/搭配/教学句）来自 WEEK1 包，词典包内仍标“待完善”。词典升级保留个人数据的守卫用合成测试包验证。
- **人工复核与 M2**：未完成逐卡缺项清单和人工复核证据，因此按 Qoder 条件不进入 M2；未生成未审正式包。
- **资源卸载动作**：资源中心展示卸载影响与回退，但未新增真正删除课包的卸载按钮；回退/修复/更新可用。
