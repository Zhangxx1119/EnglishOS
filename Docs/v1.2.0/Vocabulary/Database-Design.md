# EnglishOS v1.2.0 单词模块数据库设计

## 1. 结构版本与迁移

个人学习库 `english_user.db` 由 `UserDatabase.currentSchemaVersion` 管理，本轮从 2 顺延到 **3**（`v2_wordbook` 已被既有记单词模块占用）。

| 迁移 | 内容 | 兼容性 |
|---|---|---|
| `v1_initial` | 原有课程、复习、掌握度、收藏、笔记、备份台账等表 | 保留 |
| `v2_wordbook` | `user_word`、`word_study_attempt`；`word` 级 `review_task` 的 listening → reading | 保留 |
| `v3_vocabulary` | 新增 `vocabulary_source`、`vocabulary_plan_item`、`vocabulary_attempt`、`vocabulary_diagnosis` | 新增表；旧 v2 库打开时自动迁移，保留原有表与偏好 |

备份恢复顺序 `BackupService.userTablesInRestoreOrder` 追加 `vocabulary_source`、`vocabulary_plan_item`、`vocabulary_attempt`、`vocabulary_diagnosis`。恢复较旧备份时先在副本库执行迁移，再逐表替换；清空个人数据会一并清空这些表，但保留已安装课包与词典包。

## 2. 新增个人库表

```sql
CREATE TABLE vocabulary_source(
    meaning_id TEXT NOT NULL,
    source_kind TEXT NOT NULL,
    source_id TEXT NOT NULL,
    created_at REAL NOT NULL,
    PRIMARY KEY (meaning_id, source_kind, source_id)
);
CREATE INDEX vocabulary_source_reverse ON vocabulary_source(source_kind, source_id);

CREATE TABLE vocabulary_plan_item(
    plan_id TEXT NOT NULL,
    plan_version TEXT NOT NULL,
    meaning_id TEXT NOT NULL,
    word_id TEXT NOT NULL,
    ordinal INTEGER NOT NULL,
    state TEXT NOT NULL CHECK (state IN ('active','paused','completed')),
    PRIMARY KEY (plan_id, plan_version, meaning_id)
);
CREATE INDEX idx_vocab_plan_ordinal ON vocabulary_plan_item(plan_id, plan_version, ordinal);

CREATE TABLE vocabulary_attempt(
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    attempt_id TEXT NOT NULL UNIQUE,
    meaning_id TEXT NOT NULL,
    word_id TEXT NOT NULL,
    ability TEXT NOT NULL,
    difficulty TEXT NOT NULL DEFAULT 'basic',
    session_kind TEXT NOT NULL DEFAULT 'learn',   -- learn | review | practice
    task_type TEXT NOT NULL DEFAULT 'recognition', -- recognition | listening | spelling | speaking | collocation
    source_scenario TEXT NOT NULL DEFAULT 'vocabulary',
    is_new INTEGER NOT NULL DEFAULT 0,
    answer TEXT NOT NULL DEFAULT '',
    correct INTEGER,
    self_rating TEXT NOT NULL DEFAULT '',
    help_used INTEGER NOT NULL DEFAULT 0,
    classification TEXT,                           -- independent | assisted | retry | not_evaluated
    disputed INTEGER NOT NULL DEFAULT 0,
    local_day TEXT NOT NULL,
    started_at REAL NOT NULL,
    submitted_at REAL
);
CREATE INDEX idx_vocab_attempt_target ON vocabulary_attempt(meaning_id, ability, difficulty);
CREATE INDEX idx_vocab_attempt_day ON vocabulary_attempt(local_day);

CREATE TABLE vocabulary_diagnosis(
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    taken_at REAL NOT NULL,
    local_day TEXT NOT NULL,
    total_items INTEGER NOT NULL DEFAULT 0,
    tested_items INTEGER NOT NULL DEFAULT 0,
    listening_understood INTEGER NOT NULL DEFAULT 0,
    reading_understood INTEGER NOT NULL DEFAULT 0,
    speaking_tested INTEGER NOT NULL DEFAULT 0,
    summary_json TEXT NOT NULL DEFAULT '{}'
);
```

## 3. 复用既有个人库表

- **目标身份**：`knowledge_mastery` 与 `review_task` 新增目标类型 `target_kind = 'word_meaning'`，`target_id = meaningId`，`ability ∈ {reading, listening, speaking, spelling, writing}`，`difficulty = 'basic'`。旧 `word` 级记录不迁移、不扩散到新义项。
- **收藏**：`favorite(kind = 'word_meaning', ref_id = meaningId)`；同一义项多处收藏只保留一张 favorite，并在 `vocabulary_source` 记录全部来源。
- **笔记**：`note(ref_kind = 'word_meaning', ref_id = meaningId)`。
- **作答幂等**：`vocabulary_attempt.attempt_id UNIQUE`，重复提交同一 attemptId 直接返回原结果，不新增记录/调度。

## 4. 课包格式 2（只读内容库）

- 清单 `pack.json` 新增可选 `resourceType`：`course | dictionary`；格式 2 必须显式声明；缺省（格式 1）按 `course` 处理。`PackFormat.currentFormatVersion = 2`。
- `resource_pack` 新列 `resource_type TEXT NOT NULL DEFAULT 'course'`；`word` 与 `word_meaning` 新列 `review_status TEXT NOT NULL DEFAULT 'published'`；`content.json` 可选 `idMappings` 写入既有 `id_mapping` 表。
- 词典包（`resourceType=dictionary`）校验：词条非空；不得包含 `courses / lessons / knowledgePoints / questions / answerVariants`；每个词条至少 1 个义项且中文释义非空；句子不得引用课时。课程包分支保持原有校验与 Bxx 空主题拒绝规则。
- 激活冲突：新包与其它活动包出现相同 `wordId` 但词形不同、或相同 `meaningId` 但中文/词性冲突时拒绝激活并删除新代次，旧包继续可用；同 ID 同语义可并存并在 `ContentCatalog` 合并来源。
- 纯词典包不写课程/题目行，不计入已安装主题数；`OfflineChecker` 单独校验词典包词条与媒体文件，缺失媒体会报需修复。

## 5. 内容数据映射（候选清单 → 稳定 ID）

- 旧词头：`wordId = legacyId`（如 `update`、`work`），义项保持 `legacySenses` 中的 `m.update.1 / m.update.2 / m.work.1 / m.work.2` 等原 ID；`legacySenses` 原值保留在清单中作对照，运行时映射修订 `m.update.2 → v.`、`m.work.2 → n.`。
- 新增候选：`wordId = "w." + candidateId.lowercased()`（如 `w.v0004`），`meaningId = "m." + candidateId.lowercased() + ".1"`；生成映射写入 `id_mapping`（`candidate_word` / `candidate_meaning`）。
- `App/Resources/vocabulary_catalog.json`：5,000 条候选只读目录（主分类、场景、阶段、简义、状态、来源、legacy 信息、搭配、首周例句），不直接写入个人库；不随清单变动重排 ID。
- `App/Resources/VocabularyCore.eospack`：格式 2 纯词典包（`packId=VOCAB-CORE`、`version=1.2.0`），包含首批 500 中的 292 个新增候选（音标、词形、搭配、例句缺失统一标记 `review_status=待完善`），并附带本机合成单词音频（m4a/AAC，媒体来源 `Samantha`），不包含课程实体。

## 6. 统计口径

- 成长记录按 `vocabulary_attempt` 有效记录（`submitted_at IS NOT NULL AND disputed = 0`）分四行：能看懂（reading）、能听懂（listening）、能说出（speaking，仅自评/文字未评估）、能写出（spelling + writing）。
- 少于 5 个有效样本只显示次数；查询规模（候选 5000 / 有简义 2000 / 已接入可查 / 可练）与学习进度（学习中 / 已掌握）分开显示。
