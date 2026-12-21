# EnglishOS v1.2.1 变更记录

## 2026-12-21 · P0 修复与首周 60 词接入

### 数据层

- `UserDatabase.currentSchemaVersion`：3 → **4**；新增迁移 `v4_week1_and_attempt_drafts`：
  - `vocabulary_attempt` 新增 `draft_key`、`plan_id`、`material_family`、`content_version`、`prompt_version`、`prompt`、`options_json`、`correct_index`、`expected_answer`、`selected_index`、`draft_text`、`hint_shown`、`help_json`、`audio_played`、`updated_at`、`receipt_json`、`review_auto`；
  - 未提交草稿部分唯一索引 `idx_vocab_attempt_open_draft(draft_key) WHERE submitted_at IS NULL`；
  - 新增 `week1_progress`、`week1_transfer_session`、`week1_transfer_attempt`。
- `BackupService.userTablesInRestoreOrder` 纳入上述 3 张 Week1 表；保留 v2→v4、v4 备份恢复与清空验证；恢复仍按既有 `SELECT *` 事务（列顺序一致由迁移保证）。

### 核心逻辑

- `VocabularyService`：
  - 摸底只从可播条目按 6/3/2/1 领域比例生成，记录 `listeningTested/readingTested` 并调整建议文案；
  - `startAttempt` 支持计划/材料族/自定义选项/音频覆盖/场景；同一草稿键恢复原 attemptId、选项、输入、提示与版本；不再删除同义项其他能力草稿；新增 `saveDraft`、`recordHelpEvent`、`markAudioPlayed`、`abandonAttempt`、`activeAttempt(attemptId:)`；
  - `submitAttempt` 合并为单个 GRDB 写事务：条件更新 + 受影响行校验 + `daily_statistics` + 掌握度/复习 + `receipt_json`；重复提交返回同一回执；听力未播放抛 `VocabularyError.audioNotPlayed`；辅助判定包含持久化 hint/help 事件；
  - `overview`/`planPreview` 分列初次独立与稳定通过，并按共享自动复习预算限制自动到期任务；成长报告分列 `initialIndependent/stable`。
- 新增 `Week1Service`：6 天课程读取、逐日解锁（按听辨完成/跳过记录，不随打开推进）、断点、听辨作答（复用词汇 attempt 表）、文字替代 `not_evaluated`、D7 会话/正式与练习模式/预览降级/未见题判定/规则语义评估/草稿恢复/重复提交幂等。
- `LearningService.dailyReviewBudget`：统一课程与词汇自动复习预算（当日剩余、当前时段、`min(15, 日预算/2)` 扣减已完成，词汇自动复习按 `review_auto` 计入；手动加练不占自动上限）。
- `PackManager`：客户端版本 1.2.1；新增 `inspectManifest` 与 `activateBundledIfNeeded`；导入检查顺序为格式/客户端/依赖/空间→版本；拒绝降级、同版异内容冲突，同版同内容幂等；失败保留旧代；`Engine` 启动激活内置课程/词典/首周包只升不降并输出可见警告。
- `PackSchema`/`PackBuilder`/`ContentDatabase`/`ContentCatalog`：支持 `week1` 载荷与媒体 `purpose/sourceId`；新增 Week1 校验（听辨/复测/对话不得进入普通句子检索、媒体与引用完整）；内容库新增 Week1 受控表读取；`OfflineChecker` 新增首周课程完整性检查。
- `AppPaths.defaultRoot()` 支持 `ENGLISHOS_DATA_ROOT` 环境变量覆盖，用于隔离档案验证；未设置时行为不变。

### 工具与资源

- `Tools/vocabulary_tool.py`：保留旧命令；新增 `validate-week1`、`build-week1`、`all-v121`；缓存音频键包含文本版本/声线/口音/语速/文本；新增 `App/Resources/Week1.eospack`（2.6 MB，210 条 m4a 配音，60 条教学例句句子 + 独立 Week1 表）。
- `Tools/verify_curriculum.py`：修复对 v1.2.0 后新增默认 schema 列的兼容（显式列插入+列名映射），未放宽内容断言。
- `App/Resources/VocabularyCore.eospack` 与 `vocabulary_catalog.json` 未重新生成，保持 1.2.0 既有 292 词与音频。

### 界面/交互

- `App/VocabularyView.swift`：新增“首周课程”页签路由；任务列表/继续卡隐藏目标英文、词性、释义与音标并标注教学预览/独立检查；计划/成长分列统计；诊断卡显示有效题数。
- `App/VocabularyStudyView.swift`：拼写隐藏音标、搭配隐藏目标词；听力未播放音频禁用选项并提示；诊断听音未播放禁用选项、支持跳过听辨继续阅读、显示有效题数与音频失败提示。
- `App/Week1View.swift`（新增）：首周目录（进度/解锁/预算说明）、D1–D6（对话先音频后全文、卡片示范/例句/查义/标记/录音跟读、听辨音频门禁+跳过+文字替代+5 分钟断点+反馈）、D7（正式/练习、音频先播、口头确认与录音、短消息、must/oral/message/reject/why 反馈、下一组）。
- `App/AppStore.swift`、`AppStore+Sessions.swift`：启动加载 `Week1.eospack`；词汇草稿/帮助/音频门禁；诊断音频门禁；Week1 状态、播放、录音、失焦中断与离开清理；资源中心包类型/版本/依赖/缺失/更新/回退/卸载影响与内置包修复入口。
- `App/ResourceViews.swift`：资源包管理卡片展示类型、依赖、缺失依赖、可用更新、回退按钮、卸载影响与内置包修复/更新入口。

### 测试与构建

- 新增 `Tests/EnglishOSCoreTests/Week1Tests.swift`（13 项）：A1–A5 回归、Week1 内容与搜索隔离、D1–D6 解锁/听辨/来源族调度、共享预算、D7 正式/练习/评估/预览、版本守卫与更新保留个人数据。
- 更新既有测试：schema 版本断言 → 4；听力提交前标记音频已播放；备份版本断言 → 4；迁移测试 v2 模拟同步清除 v4 记录/表。
- 结果：Swift 70 项全过（0 跳过，九包真实导入执行）；Python 编辑基线 5/5；`validate-week1` 0 问题；`verify_curriculum.py` 九包通过；Release 构建成功；隔离 Release 启动初始化 schema v4 与 3 个内置包。解锁屏幕后完成隔离 Release UI 走查：首周页签、摸底门禁、D1 完整路径与 D2 解锁、D7 正式首组与放弃降练习、资源中心与成长分列均走通；走查后修复“有草稿但处理数为 0 时按钮显示开始听辨”为“继续听辨”（`AppStore.week1HasOpenListeningDraft` + `Week1View`），重编 Release 并复测；D2–D6 逐日 UI 与麦克风系统弹窗未单独实测，详见 `Test-Report.md` 与 `Pending-Issues.md`。
