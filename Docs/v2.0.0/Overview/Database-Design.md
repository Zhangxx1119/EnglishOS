# EnglishOS 2.0 · 数据库设计（个人库增量）

2026-12-22 · 个人库 `english_user.db` 由 schema 4 升至 5。只读教学库 `english_content.db` 未改动。

## 1　迁移

| 项 | 值 |
|---|---|
| 迁移标识 | `v5_eos2_plan_and_evidence` |
| `UserDatabase.currentSchemaVersion` | 4 → 5 |
| 性质 | 只新增表与索引，不改写、不删除任何既有表或列 |
| 重放 | `UserDatabase.migrate(queue:upTo:)` 仅供隔离档案重放旧结构，正式启动不传 `upTo` |
| 备份 | `BackupService` 的导出、恢复与清空表清单已包含五张新表 |

既有迁移顺序保持 `v1_initial` → `v2_wordbook` → `v3_vocabulary` → `v4_week1_and_attempt_drafts` → `v5_eos2_plan_and_evidence`。重复启动不会重复执行；DDL 失败按 GRDB 事务回滚。

## 2　表结构

### eos2_plan　每日计划

| 列 | 说明 |
|---|---|
| plan_id | 主键 |
| day_key / revision | 学习日与修订号，`UNIQUE(day_key, revision)` |
| minutes | `CHECK IN (5,15,30,60)` |
| quiet | 静默模式，`CHECK IN (0,1)` |
| status | `active` / `archived`；部分唯一索引 `eos2_active_day` 保证每天只有一份 active |
| rules_version / created_at | 排课规则版本与创建时间 |

### eos2_step　计划步骤实例

| 列 | 说明 |
|---|---|
| step_id | 主键；与内容 ID 分离 |
| plan_id | 外键，`ON DELETE CASCADE` |
| position | 计划内顺序，`UNIQUE(plan_id, position)` |
| objective_id / ability | 关联知识点与能力 |
| source_kind / source_id / source_version | 来源类型、来源标识与钉住的内容版本 |
| family / variant_group | 题族与答案暴露组 |
| expected_seconds | 预计时长，`CHECK > 0` |
| status | `ready` / `started` / `done` / `deferred` / `missing` |
| substitute_for | 静默替代或换题时指向原步骤 |
| attempt_ns / attempt_id | 提交引用；`CHECK ((attempt_ns IS NULL) = (attempt_id IS NULL))`，`status='done'` 时必须非空 |
| updated_at | 更新时间 |

索引：`eos2_step_queue(plan_id, status, position)`、`eos2_step_attempt(attempt_ns, attempt_id)`；唯一约束 `UNIQUE(plan_id, attempt_ns, attempt_id)`。

### eos2_attempt_link　作答索引

`(namespace, attempt_id)` 为主键，另存 `objective_id`、`family`、`content_version`、`submitted_at`。只保存个人目标与原回执的联系，**不含任何分数或分类**；成绩仍以 `learning_record`、`vocabulary_attempt`、`week1_transfer_attempt` 的有效回执为准。争议、删除或重算后按原回执重建。索引 `eos2_link_objective(objective_id, submitted_at)`。

### eos2_exposure　答案暴露

`(family, variant_group, event_kind)` 为主键，保存 `first_at` 与 `origin`。内容换版不会自动恢复「未见」状态；无法判定来源时按已接触处理。

### eos2_resume　断点

`session_id` 为主键，保存 `route`、`step_id`、`source_version`、`anchor_json`、`updated_at`。2.0 的路由锚点仍以计划或单项练习为粒度；草稿在同一张表按 `eos2.draft.<attempt_id>` 单独保存选项、词块顺序、文本、播放完成状态与已用提示层级。同一写事务中提交回执、完成继承该作答的步骤、记录曝光并清理匹配的锚和草稿；事务失败时保留可续接状态。原经典断点仍由原服务持有；可读取早期 2.0 断点。录音不进入草稿或备份。无需新增表或迁移。

### note　学习笔记（复用既有表）

统一学习笔记复用 v1 创建的 `note(id, ref_kind, ref_id, body, created_at, updated_at)`，不新增表、列或迁移，`UserDatabase.currentSchemaVersion` 保持 5。逻辑唯一键为 `(ref_kind, ref_id)`；历史重复行与空白行不做一次性删除，由 `NoteService` 读取时按 `updated_at DESC, id DESC` 去重并跳过空白，写入时更新最新行并清理同目标其余行。`ref_kind` 使用 `word`、`word_meaning`、`v2_lesson`、`v2_step`、`v2_expression`；未知旧类型原样保留并在学习中心只读展示。笔记不写入 `learning_record`、`knowledge_mastery`、`eos2_*` 或 `review_task`。备份、恢复与清空沿用 `BackupService` 既有 `note` 表清单。

## 3　一致性规则

1. 计划重排在一个写事务内归档旧 revision 并插入新 revision；已完成步骤按稳定 ID 继承。
2. 提交时先读既有回执，再由原领域服务原子提交，最后写 `eos2_attempt_link` 与步骤状态；不嵌套 `dbQueue.write`。
3. 同作答号重复提交返回同一回执；同号不同内容返回冲突并呈现已有结果。
4. 帮助事件先落库再展示；写入失败不展示答案。
5. 场景与教师讲解只写 `eos2_resume`，不写成绩。

## 4　升级与回退

- 升级验证在隔离档案完成：旧库（schema 4）升级后个人数据键集与关键列摘要一致，见 `V2Tests.testUserDatabaseUpgradesFromV4KeepingPersonalData` 与 `VocabularyMigrationTests`。
- UI 回退只切导航开关，客户端仍认识 schema 5。
- 二进制降级不把 schema 5 的个人库交给旧程序；需要先在另一目录恢复旧备份并验证。
