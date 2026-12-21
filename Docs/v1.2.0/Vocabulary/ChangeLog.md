# EnglishOS v1.2.0 单词模块变更记录

> 基线：`709f1fe`（docs 归档）+ 本地既有记单词 v2 改动（保留未丢弃）。未提交、未推送、未发布、未覆盖原有安装包。

## 新增

- `Sources/EnglishOSCore/VocabularyService.swift`：词汇目录模型/分类检索；学习计划（首周 60、首批 500、四个领域）；义项级作答（看词识义/听音识义/拼写/口语自评/场景搭配）；`word_meaning` 目标调度（3/7/14/30 复用 `ReviewScheduler`）；收藏/来源合并/笔记；12 词摸底与建议；成长记录与查询/学习分开统计；弱能力推荐；AI 教师提示词。
- `App/VocabularyView.swift`：单词学习根视图与五个页签（今日学习、学习计划、词库分类、生词本、成长记录）、任务行、词卡详情、成长证据、AI 教师面板。
- `App/VocabularyStudyView.swift`：单词学习卡片（含键盘快捷键）、结果页、12 词摸底全流程。
- `Tools/vocabulary_tool.py`：候选清单校验/报告、目录生成、格式 2 词典包生成（本机合成 m4a 音频）。
- `App/Resources/vocabulary_catalog.json`：5,000 候选只读目录（1.30 MB）。
- `App/Resources/VocabularyCore.eospack`：格式 2 纯词典包（292 新增词、292 合成音频）。
- 测试：`VocabularyCatalogTests.swift`、`VocabularyImportTests.swift`、`VocabularyReviewTests.swift`、`VocabularyMigrationTests.swift`（新增 17 项）。
- 文档：`Docs/v1.2.0/Vocabulary/Vocabulary-Validation-Report.md` 及本轮要求的六份过程文档。

## 修改（核心）

- `PackSchema.swift`：`PackManifest.resourceType`；`PackContent.idMappings`；`WordRecord/WordMeaningRecord.reviewStatus`；`IdMappingRecord`。
- `PackBuilder.swift`：`currentFormatVersion = 2`；词典分支校验（非空词条/义项、中文非空、禁止混入课程/课时/知识点/题目/答案、句子不引用课时）；`resource_pack.resource_type`、`word/word_meaning.review_status` 列；写入 `id_mapping`；词典包 `word_list` 名称使用标题。
- `PackManager.swift`：格式 2 必须声明 resourceType、未知类型/旧格式词典拒绝；词典包激活前跨包冲突检测（同 ID 异形/同义项异义拒绝，旧包保留）；内置词典包 ID 常量。
- `ContentDatabase.swift`：`PackDBInfo.resourceType`；`word.review_status`/`word_meaning.review_status` 读取（兼容旧库缺列）；`allWordEntries()`；`WordEntry.sourcePackIds/reviewStatus`。
- `ContentCatalog.swift`：同 ID 跨包合并（来源、音频、义项、词形、关键词、短语、例句）；`allWordEntries()`、`entry(containingMeaningId:)`。
- `UserDatabase.swift`：`currentSchemaVersion = 3`；`v3_vocabulary` 迁移（4 张新表，既有 v2 词书模块保留）。
- `BackupService.swift`：恢复表清单加入词汇 4 表（随备份/恢复/清空流转）。
- `LearningService.swift`：`word_meaning` 任务在 `reviewQueue` 中以单词复习项展示、不再进入课程解决路径/课程今日自动复习；`removeReviewTask` 支持 `word_meaning`。
- `OfflineChecker.swift`：词典包词条与媒体完整性检查（缺媒体标需修复）；`word_meaning` 复习材料检查（含听辨音频）。
- `Engine.swift`：`vocabulary` 服务；初始化可选 `builtinDictionaryURL`、`vocabularyCatalogURL`；自动安装内置词典包；`lookup`/`wordEntry` 应用词性修订与评价状态。

## 修改（界面）

- `AppStore.swift`：现有词典操作改为按选中义项收藏/笔记/加入复习；新增词汇首页/计划/词库/生词本/成长/详情/学习/摸底/AI 教师状态与动作；`openVocabulary` 保留学习会话；顶栏查词标记辅助；`refreshHome`/`refreshReport` 同步词汇概览/成长；清空/恢复时重置词汇临时状态。
- `RootView.swift`：`.wordbook` 路由到 `VocabularyRootView`，新增 `.customWordbook` 承接旧「我的词书」。
- `DictionaryView.swift`：义项可切换并高亮；收藏/笔记/发音/加入复习/来源绑定所选义项；待完善标记；收藏点击定位词义；缺音频时提示；无音标显示待补齐。
- `TodayView.swift`：今日单词入口显示词汇计划/待复习/新词/第几天。
- `ReportView.swift`：报告中的单词卡片改用词汇成长报告（查询/学习分开统计）。
- `AppStore.beginAddWordFromDictionary` 跳转 `.customWordbook`，保留旧词书添加流程。

## 工具与数据

- `Tools/vocabulary_tool.py validate`：0 问题；输出 `Vocabulary-Validation-Report.md`。
- 复核九包映射：208/208 旧词头、210/210 旧义项。
- 新增词典包：`VOCAB-CORE 1.2.0`，格式 2，resourceType=dictionary，292 词 / 292 义项 / 292 音频 / 294 中文关键词 / 2,184,933 字节。

## 修复记录

- `VocabularyService.growthReport` 误把 `self_rating` 当 Int 解码导致运行时崩溃 → 改为字符串判空。
- `shuffleOptions` 比较器内重复计算 SHA-256（摸底 53 秒）→ 预计算哈希后排序（全量测试 ~25 秒）。
- `DictionaryView.sourceLine` 在 ViewBuilder 内用 if 赋值导致编译错误 → 提取为纯函数。
- `VocabularyStudyView` 计时使用 `timeIntervalSince(Double)` → 改为时间戳相减。
- `VocabularyDailyOverview` 缺少 `dueCount`、ForEach 缺 id → 补齐。
- 首页首次进入前 `refreshHome` 未激活默认计划显示“尚未选择清单” → 统一调用 `ensureDefaultPlan()`。
- 摸底界面缺少退出入口 → 增加“退出摸底”。
