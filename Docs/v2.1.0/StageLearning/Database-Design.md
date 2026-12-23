# 阶段学习 · 数据库设计（个人库 v5 → v6）

2026-12-23 · [PRD](EnglishOS-StageLearning-PRD-v2.1.md) · [开发计划](Development-Plan.md) · [2.0 数据结构](../../v2.0.0/Overview/Database-Design.md) · [验收报告](Test-Report.md)

## 1. 迁移与边界

- 迁移标识：`v6_stage_learning`，定义于 `Sources/EnglishOSCore/UserDatabase.swift`，将个人库 `english_user.db` 从 `v5_eos2_plan_and_evidence`（`schema_version = 5`）升级到 `schema_version = 6`。
- 只读教学库 `english_content.db` 与课包内 SQLite **零改动**；课程内容从 `stage_learning_content.json`（`contentVersion = 2.1.0-stage.2`）只读加载到内存 `StageCatalog`，不写进用户库表。
- 新增表全部使用 `CREATE TABLE`（无前缀冲突）、固定 `CHECK` 约束与索引；GRDB 迁移在单事务内执行，失败整体回滚。已升级到 v6 后重复执行 `UserDatabase.migrate` 不重复建表、不重复插入 `grdb_migrations`。
- 迁移前由 `UserDatabase` 既有机制在 `<数据根>/backups/` 生成迁移前备份（见 `UserDatabase` 打开流程）。
- 新增表**只存个人学习状态**，不存题目正文、正确答案、音频二进制或检查题板书；题干与版本哈希通过 `item_id` + `item_version`（`StageCatalog.computeItemVersion`，SHA-256 前 24 位）引用当前目录。

## 2. 新增表（5 张）与索引

### 2.1 `stage_profile`（单行学习档案与主线快照）

| 列 | 类型 / 约束 | 含义 |
|---|---|---|
| `id` | `TEXT PRIMARY KEY NOT NULL` | 固定 `'default'` 单行 |
| `active_source` | `TEXT NOT NULL DEFAULT 'textbook' CHECK(active_source IN ('textbook','foundation'))` | 当前主线：`textbook` 教材主线 / `foundation` 阶段主线 |
| `current_stage_id` | `TEXT NOT NULL DEFAULT 'S01'` | 当前阶段 ID（`S01`–`S10`） |
| `current_gate_id` | `TEXT NOT NULL DEFAULT 'G01'` | 当前学习位置关卡（`G01`–`G32`） |
| `current_section_id` | `TEXT`（可空） | 当前小节游标 |
| `browse_gate_id` | `TEXT`（可空） | 「仅浏览此关」临时标记；不影响 `current_gate_id` |
| `started` | `INTEGER NOT NULL DEFAULT 0 CHECK(started IN (0,1))` | 是否已正式启动阶段主线 |
| `textbook_snapshot_json` | `TEXT NOT NULL DEFAULT '{}'` | 切入阶段主线前快照：教材 `v2_lesson`、预算、静默、课次等，切回教材时原样恢复 |
| `starter_progress_json` | `TEXT NOT NULL DEFAULT '{}'` | G04 Starter-300 词批进度（当前小批、已完成小批、词状态映射等） |
| `updated_at` | `REAL NOT NULL` | 更新时间（Unix 秒） |

### 2.2 `stage_gate_state`（跳过关卡标记）

| 列 | 类型 / 约束 | 含义 |
|---|---|---|
| `gate_id` | `TEXT PRIMARY KEY NOT NULL` | 关卡 ID |
| `is_skipped` | `INTEGER NOT NULL DEFAULT 0 CHECK(is_skipped IN (0,1))` | 是否跳过；跳过只标位置，不授已学/验证/掌握 |
| `skip_reason` | `TEXT NOT NULL DEFAULT ''` | 跳过原因（「从这里开始」自动生成，手动跳过要求非空） |
| `skipped_at` | `REAL`（可空） | 跳过时间 |
| `started_here` | `INTEGER NOT NULL DEFAULT 0 CHECK(started_here IN (0,1))` | 是否由「从这里开始」产生 |
| `updated_at` | `REAL NOT NULL` | 更新时间 |

撤销跳过将 `is_skipped` 置 0 并清空原因，不删除已有作答。

### 2.3 `stage_section_progress`（小节位置与讲解完成游标）

| 列 | 类型 / 约束 | 含义 |
|---|---|---|
| `section_id` | `TEXT PRIMARY KEY NOT NULL` | 小节 ID（如 `foundation.G17.*`） |
| `gate_id` | `TEXT NOT NULL` | 所属关卡 ID |
| `teaching_completed` | `INTEGER NOT NULL DEFAULT 0 CHECK(teaching_completed IN (0,1))` | 讲解是否已读完（讲解完成不等于练习完成或掌握） |
| `teaching_completed_at` | `REAL`（可空） | 讲解完成时间 |
| `last_item_id` | `TEXT`（可空） | 最近练习题目 ID |
| `last_position` | `INTEGER NOT NULL DEFAULT 0` | 小节内位置下标 |
| `updated_at` | `REAL NOT NULL` | 更新时间 |

索引：`stage_section_progress_gate(gate_id)`。
「已学」`isLearned` 不落库为静态布尔，而由讲解完成 + 必修练习已答/提交口径实时计算（`StageSectionProgress`）；「独立验证」由 `stage_check_session` 正式通过结果计算；「掌握」由正式回执跨日/跨场景规则计算。

### 2.4 `stage_attempt`（阶段尝试与未提交草稿主表）

| 列 | 类型 / 约束 | 含义 |
|---|---|---|
| `attempt_id` | `TEXT PRIMARY KEY NOT NULL` | 尝试号 `sa.<uuid>`；计划内复用同一步骤的尝试号，快练每次新号 |
| `item_id` | `TEXT NOT NULL` | 题目 ID（小节题 / 检查题 / `starter.recall.<wordId>` / `teach.<sectionId>`） |
| `item_version` | `TEXT NOT NULL` | 开答时题目版本哈希；与当前目录不一致则草稿只读（换版） |
| `content_version` | `TEXT NOT NULL` | 内容包版本（当前 `2.1.0-stage.2`） |
| `section_id` | `TEXT NOT NULL` | 所属小节 ID（讲解题为对应小节 ID） |
| `gate_id` | `TEXT NOT NULL` | 所属关卡 ID |
| `context` | `TEXT NOT NULL` | `teaching` / `practice` / `plan` / `quick` / `review` / `check` |
| `context_ref` | `TEXT NOT NULL DEFAULT ''` | 上下文引用：小节 ID、计划批次或检查 `sessionID` 或快练 `quickSessionID` |
| `answer_text` | `TEXT NOT NULL DEFAULT ''` | 文本作答草稿/提交答案 |
| `selected_json` | `TEXT NOT NULL DEFAULT '[]'` | 选项题所选 option id JSON 数组 |
| `order_json` | `TEXT NOT NULL DEFAULT '[]'` | 排序题 token 顺序 JSON 数组 |
| `is_correct` | `INTEGER`（可空） | 客观判分结果（自评/讲解/跳过/异常为 NULL） |
| `self_assess` | `TEXT NOT NULL DEFAULT ''` | 自评状态（`pass` / `fail` 等） |
| `hint_used` | `INTEGER NOT NULL DEFAULT 0` | 提示使用标志（提交前锁定） |
| `answer_revealed` | `INTEGER NOT NULL DEFAULT 0` | 看答案标志（提交前锁定，一旦置 1 不可洗白） |
| `transcript_revealed` | `INTEGER NOT NULL DEFAULT 0` | 看原文/字幕标志 |
| `audio_played` | `INTEGER NOT NULL DEFAULT 0` | 已交付音频播放标志（TTS 示范与文字替代不置 1） |
| `classification` | `TEXT NOT NULL DEFAULT ''` | `independent` / `assisted` / `retry` / `notEvaluated` |
| `error_point` | `TEXT NOT NULL DEFAULT ''` | 错因诊断点（如 G17 `did + base verb`） |
| `feedback_json` | `TEXT NOT NULL DEFAULT '{}'` | `StageFeedbackEnvelope`：`feedback` + `meta`（`slot`、`stepID`、`dictionaryUsed`、`mediaFailed`、`audioAvailable`、`textAssistedAudio`、`priorSubmittedOnItem`、`formalEvidenceLabel`、起步词标记）+ `evidenceLabel` |
| `effective_seconds` | `INTEGER NOT NULL DEFAULT 0 CHECK(effective_seconds >= 0)` | 本次有效作答秒数 |
| `local_day` | `TEXT NOT NULL` | 本地日期 `YYYY-MM-DD` |
| `started_at` | `REAL NOT NULL` | 开始时间 |
| `submitted_at` | `REAL`（可空） | 首次提交时间；NULL 即未提交草稿 |

索引：`stage_attempt_item(item_id, submitted_at)`、`stage_attempt_section(section_id, submitted_at)`、`stage_attempt_gate(gate_id, submitted_at)`、`stage_attempt_context(context, context_ref)`。

### 2.5 `stage_check_session`（关卡/阶段检查会话与结果）

| 列 | 类型 / 约束 | 含义 |
|---|---|---|
| `session_id` | `TEXT PRIMARY KEY NOT NULL` | 会话 ID |
| `scope` | `TEXT NOT NULL CHECK(scope IN ('gate','stage'))` | 关卡检查 / 阶段检查 |
| `mode` | `TEXT NOT NULL CHECK(mode IN ('formal','preview'))` | 正式验证 / 预览自测 |
| `scope_id` | `TEXT NOT NULL` | 关卡 ID 或阶段 ID |
| `is_skip_level` | `INTEGER NOT NULL DEFAULT 0 CHECK(is_skip_level IN (0,1))` | 是否跳级验证（只授验证，不补学习时长、不标已学） |
| `gate_ids_json` | `TEXT NOT NULL` | 范围内目标关卡 ID 列表 |
| `item_ids_json` | `TEXT NOT NULL` | 已排入槽位的题目 ID（可少于 `required_total`，缺槽不补未审题） |
| `key_item_ids_json` | `TEXT NOT NULL` | 必测关键应用项 ID 列表（首轮配额：关卡最多 2、阶段最多 3；普通补位槽即使含 `isKeyApplication` 标记题也不并入此列表） |
| `attempt_ids_json` | `TEXT NOT NULL` | 槽位对应尝试号映射 |
| `required_total` | `INTEGER NOT NULL CHECK(required_total > 0)` | 固定分母（关卡 5、阶段 10） |
| `required_correct` | `INTEGER NOT NULL CHECK(required_correct >= 0)` | 独立答对门槛（关卡 4、阶段 8） |
| `status` | `TEXT NOT NULL CHECK(status IN ('inProgress','completed','abandoned','notEvaluated'))` | 会话状态；`finalize` 后未评估完成态为 `notEvaluated`，`completed_at` 非空表示已结算 |
| `result_json` | `TEXT NOT NULL DEFAULT '{}'` | `StageCheckResult` JSON（每槽 outcome、原因、weakSectionIDs、证据标签等）；中止保持 `{}` |
| `created_at` / `updated_at` / `completed_at` | `REAL`（`completed_at` 可空） | 时间戳 |

索引：`stage_check_scope(scope, scope_id, created_at)`、`stage_check_status(status)`。

## 3. 复用的既有表（不新增列、不改旧约束）

阶段学习通过外键式逻辑键（`attempt_id`、`section_id`）复用以下既有表，备份与恢复已全部覆盖（`BackupService.userTablesInRestoreOrder` 含全部 5 张新表与下列表）：

| 表 | 用途与键约定 |
|---|---|
| `learning_record` | 每次发起尝试同步写入（`attempt_id = stage_attempt.attempt_id`，`question_id = item_id`，`question_version = item_version`，`knowledge_point_id = section_id`，`lesson_id = gate_id`）。正式证据标志 `formal`、争议 `disputed`、跳过 `skipped`、自评 `self_assessed`、设备异常 `device_failure` 存于此表；`formal = 1 AND disputed = 0 AND submitted_at IS NOT NULL` 才进入掌握度/复习到期重算 |
| `evaluation` / `record_revision` / `assistance_event` / `dispute` | 评估规则版本与反馈包、修订号（首次提交 revision 1）、提示/查词事件、争议与撤销记录（撤销争议按 `dispute` 重算 `disputed`） |
| `study_interval` | 首次提交写 1 行，`source = 'stage'`、`ref_id = attempt_id`；重复提交先查 `existingIntervals == 0` 防重复计时长 |
| `daily_statistics` | 由 `study_interval` 汇总重建，丢弃未提交草稿或异常回滚时回减 |
| `eos2_plan` / `eos2_step` | 教材与阶段共用每日计划表；阶段步骤 `source_kind ∈ {stage_review, stage_vocab, stage_teaching, stage_practice, stage_wrapup}`，`attempt_ns = 'stage'` 区分命名空间；每天仅一个 `status = 'active'` 计划（旧计划同事务切 `archived`，`status` CHECK 为 `active`/`archived`） |
| `eos2_resume` | 草稿锚点：`session_id = 'stage.draft.<attemptID>'`、`route = 'stage'`，`anchor_json` 存 `StageDraftAnchor`（答案、selected、orderedTokens、辅助标志、textAssistedAudio、位置等）；小节位置游标：`session_id = 'stage.resume.<sectionID>'` |
| `review_task` | 阶段小节复习任务 `target_kind = 'stage_section'`、`target_id = sectionID`；旧听力/口语复习任务在阶段主线期间不删除、不改 `due_day` 与 `state` |
| `note` | 阶段小节统一笔记：`ref_kind = 'v2_stage_section'`（`NoteKind.stageSection`）、`ref_id = section.id`，与 `v2_lesson`、经典课次、词书笔记互不覆盖 |

## 4. 一致性、幂等与故障回滚

1. **提交原子性与幂等**：`submit` 在单个 `userDB.queue.write` 事务内先查 `submitted_at`：非空直接返回原回执（`alreadyExisted = true`），不写新 `study_interval`、不重复推复习；未提交时同事务写 `stage_attempt`、`learning_record`、`evaluation`、`record_revision`、`study_interval`、`eos2_step`（仅 `plan` 或带 `stepID` 的 `teaching`）与复习任务。测试中注入抛错后事务整体回滚，草稿保持未提交、`study_interval` 为 0，重试成功一次。
2. **帮助/查词标志同事务**：`requestHelp` 与查词事件在同一事务写 `hint_used` / `answer_revealed` / `transcript_revealed` 与 `assistance_event`、`feedback_json.meta.dictionaryUsed`，强制杀进程后重开仍恢复。
3. **草稿删除边界**：`discardUnsubmittedDraft` 仅删除 `submitted_at IS NULL` 的行，并在同一事务清理 `stage_attempt`、`learning_record`、`evaluation`、`record_revision`、`assistance_event`、`dispute` 与 `eos2_resume` 对应草稿键；绝不触碰已提交回执。
4. **主线切换原子性**：切到阶段主线（写快照 + `active_source = 'foundation'` + 生成阶段 `eos2_plan`）与切回教材（恢复原快照课次/预算/静默 + `active_source = 'textbook'` + 恢复教材 active 计划）都在单事务完成；任一步失败整体回滚，不残留半切换状态。暂缓的旧听/说 `review_task` 保持原 `due_day`/`state`。
5. **关键项配额与换题一致性**：
   - `makePlan` 第 1 步分散挑选必测关键项并封顶配额（关卡 `min(2, max(1, total/2))`、阶段 `min(3, max(1, total/3))`），第 1 步结束即快照 `key_item_ids_json`；第 2 步补未覆盖必修关、第 3 步普通槽**优先非关键题**补足 `required_total`（非关键题不足时才补关键标记题，仍按普通槽计分、不并入 `key_item_ids_json`）。这样普通槽答错只扣总分不误伤 `keyItemsAllCorrect`，8/10 门槛真实可达，且未入选关键题保留为关键槽换题后备。
   - `replaceSlotItem(sessionID:slot:reason:)`：仅允许 `inProgress` 且未结算会话；`0 <= slot < required_total`（`slot == item_ids.count` 为补短缺槽）。非关键槽换题不修改 `key_item_ids_json`；关键槽（原 `item_id ∈ key_item_ids`）只换入 `is_key_application = true` 的合格新题并原位替换 `key_item_ids_json` 中的旧 ID，若池内无合格关键题则保留原槽并在结算时按未评估处理（绝不偷降关键项约束）。所有换题均换发新 `attempt_id`（原 attempt 行保留），`required_total` 分母不变。
6. **备份与恢复**：`exportBackup` 使用 `VACUUM INTO` 生成一致快照并跑 `PRAGMA integrity_check`，manifest `schemaVersion = 6`；`restoreBackup` 先在 staging 解压校验并把旧版备份（schemaVersion < 6）的暂存库升级到 v6，再生成 `Rollback-before-restore-<ts>.englishbackup` 回退副本，然后在单事务 `ATTACH` 中按 `userTablesInRestoreOrder` 替换个人表（保留本机 `pack_activation` 指针，重置外部服务开关与 `mode = basic`、`only_local = 1`），事务失败则保留原库数据。
