# EnglishOS v1.2.3 数据与包结构说明

- 日期：2026-12-22
- 个人学习库：沿用 schema v4（`v4_week1_and_attempt_drafts`），本轮无新增迁移；导入/升级/回退只切换 `pack_activation` 与课包内容代际，不改 `english_user.db` 中的学习记录。
- 内容包：B01–B08/B15 保持 1.1.0；`VOCAB-CORE` 升级为 **1.2.3**；新增独立词典包 `VOCAB-PLUS` **1.2.3**；`WEEK1` 保持 1.2.1 独立保留。
- 应用内置资源（`App/Resources`）：
  - `VocabularyCore.eospack`：2,404,479 字节，SHA-256 `6b83abe175654eee01a895b08854c45b6be6a0a1232079ee09bd8cf2405fdccf`（manifest `VOCAB-CORE@1.2.3`）
  - `VocabularyPlus.eospack`：29,464,517 字节，SHA-256 `912d81c90b4f09f35eec0ef47ba796ef6469294f2ee6a22a5444af170fb7623f`（manifest `VOCAB-PLUS@1.2.3`）
  - `vocabulary_catalog.json`：1,393,735 字节，SHA-256 `0a5e335cf52a44b8359e0397471844be2ba65dfedb04daf14403e4b0b210738e`

## 课包与覆盖统计

| 包 | 版本 | 词条 | 义项 | 说明 |
|---|---|---:|---:|---|
| B01–B08、B15（九包） | 1.1.0 | 208 | 210 | 旧课程包；B01 44/46，B02–B06 各 18/18，B07 24/24，B08 24/24，B15 26/26；`update`/`work` 各含次义项 |
| VOCAB-CORE | 1.2.3 | 292 | 292 | `formatVersion=2`、`resourceType=dictionary`、`minClientVersion=1.0.0`、`requiredPacks=[]`；351 词形、171 搭配、171 句（17 teaching + 154 example）、171 wordExamples、309 媒体、311 关键词、3 来源（含 `src.vocab.week1.v122`）；课程/试题/答案 0 |
| VOCAB-PLUS | 1.2.3 | 4,500 | 4,500 | `formatVersion=2`、`resourceType=dictionary`、`minClientVersion=1.2.1`、`requiredPacks=[]`；V0501–V5000；4,787 词形、591 搭配、591 句、591 wordExamples、4,500 媒体、4,570 关键词、来源 `src.lex5.extra123`；课程/试题/答案 0 |
| 合并（九包 + CORE + PLUS） | — | **5,000** | **5,002** | 去重词 ID 5,000；规范词头（trim+lowercase）唯一 5,000；义项 ID 唯一 5,002；`m.update.2=v.`、`m.work.2=n.` 修正保持 |
| 仅内置 B01 + CORE + PLUS | — | 4,836 | 4,838 | 缺 164 词来自其余八包（B02–B08/B15） |

- 内容库字段质量：5,000 词条均有 `pos`、`ipaUs`、`audioId`；5,002 义项均有 `pos` 与中文 `cn`；5,000 个词头音频文件均在磁盘存在；无重复词 ID、词头、义项 ID，无空释义、缺音标、缺音频或断引用。
- 词形/例句资源：合并词形 5,486 条（2,591 词有词形）；短语 988；内容库 wordExamples 982 条（970 词）；候选目录双语例句 805/5,000，搭配关联 971 条（953 个候选有搭配）。

## 候选清单 `vocabulary_catalog.json`（5,000 条）

- 字段兼容旧清单并接入新内容：`rank/candidateId/headword/domain/topic/stage/gloss/sourcePack/legacyId/legacySenses/collocations/example/translation/status`。
- 分类：7 个领域——基础沟通 1,000、日常生活 1,000、动作与描述 800、职场商务 700、软件开发 700、讨论与论证 500、电商业务 300。
- 阶段：500（500 条）、1,000（500 条）、2,000（1,000 条）、3,000（1,000 条）、5,000（2,000 条）。
- 来源：旧课包 208 条（`legacyId` 非空，含 `status=课包待复核`）；新增 4,792 条（`legacyId` 为空，`status=释义草案`）；总义项 5,002（含旧词 2 个次义项）。
- 检索与展示合并规则：`VocabularyService.mergedSense/mergedSenses` 用内容库补齐新增候选的空 `pos`/`enGloss`；详情、出题、做题结果均使用合并后的词性、音标、中文与例句；`availableInContent` 区分候选目录存在但未安装（不可查/不可练）与已安装词条。
- 旧基线：`Docs/v1.2.0/Vocabulary/vocabulary.v1.json` 与旧 App 清单原 SHA-256 均为 `3a56d2c37412ffcd442aa3e8523f36603f0f7d9a065e699a1a707875c5ea026f`，保持不动；旧 2,000/60/226 断言改读该冻结文件。
- 编辑材料边界：`review/contexts.csv` 共 5,000 行（原教材 60、词典试用 745、待语言审校 4,145、第二周编辑稿 50）；只有 745 条筛入试用及既有资源进入候选/包；4,145+50 未导入。`review/pronunciation.csv` 926 条优先复听项保持待审，未标记为通过。

## 学习计划与内容就绪

- 计划预设：`week1`（60）、`core500`（500）、`core1000`（1,000）、`core2000`（2,000）、`core3000`（3,000）、`core5000`（5,000）、`new4500`（V0501 起 4,500；别名 `plus4500` 兼容）、七个 `domain:<领域>`（全库范围）。
- 新词来源按当前计划和内容库实际安装选择：非 `week1` 计划跳过 `content.wordEntry` 不存在的候选；`week1` 维持原有首周诊断与学习路径。`planPreview` 增加 `installedCount/trainableCount`，`growthReport` 继续分别统计候选词头/有释义/已安装可查/可练/学习中/已掌握。
- 切换计划只重建该计划 `vocabulary_plan_item` 行，不改 `vocabulary_attempt`、`knowledge_mastery`、`review_task`、`favorite`、`note`；`activatePlan` 写入失败（如触发器注入）整笔回滚且不更新偏好。断点草稿按 `draft_key` 跨计划/重启恢复。

## 构建入口与旧工具保护

- 新入口 `Tools/sync_vocabulary_5000.py`：读取 `ENGLISHOS_5000_DIR`（或调用 `prepare.py`），校验三个交付件 SHA-256、旧冻结基线 SHA、清单计数后原子替换 `App/Resources`；`--check` 只校验不写入。
- `Tools/vocabulary_tool.py` 保留旧 v1.2.0 校验/构建逻辑，但在覆盖 `App/Resources/vocabulary_catalog.json`（旧 SHA 基线）或 `VocabularyCore.eospack`（旧 1.2.2 SHA）前拒绝，避免旧 2,000 简义流程误覆盖 v1.2.3 资源；`validate` 基线仍 0 问题。
- 核心优化：`ContentDatabase.allWordEntries()` 由逐词 N+1 查询改为单事务批量加载；`ContentCatalog` 缓存合并词条/媒体映射（媒体文件存在性仍在调用时检查，删除文件可立即识别）。交付导入测试耗时由基线 115.095s 降至约 32s。
- 升级/回退：`PackManager.activateBundledIfNeeded` 只升不降，同版同内容幂等，同版异内容保留本机并警告；CORE 升级保留上一代可回退；PLUS 首次安装无上一代；删除活动媒体会在离线检查/启动中暴露并可回退/修复。个人库无半写入。
