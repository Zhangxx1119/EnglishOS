# EnglishOS v1.2.0 单词模块开发进度

> 更新：2026-12-21。所有代码与文档均在本地工作区，未提交、未推送、未发布、未覆盖原有安装包。

## 当前状态

| 阶段 | 状态 | 说明 |
|---|---|---|
| 需求分析与代码审查 | 完成 | 拉取 `709f1fe` Docs；确认本地 v2 记单词改动保留；核对基线 `a8b2413` 与现有 40 项测试 |
| 差距分析 | 完成 | 旧实现只有词级 `word` 目标、词典取首词条、格式上限 1、没有计划/摸底/多能力卡片/成长记录 |
| 数据库设计与迁移 | 完成 | 用户库 v3_vocabulary；格式 2 词典分支；备份/恢复/清空同步 |
| 核心服务与词库工具 | 完成 | `Tools/vocabulary_tool.py`；`VocabularyService`；`vocabulary_catalog.json`；`VocabularyCore.eospack`（292 新词 + 292 合成音频） |
| 单词学习 UI | 完成 | 侧栏「记单词」升级为单词学习；今日/计划/词库分类/生词本/成长/词卡详情/学习卡片/摸底；保留「我的词书」入口 |
| 听说训练与复习 | 完成（能力边界内） | 看词识义、听音识义、拼写、主动口语自评/文字替代、场景搭配；3/7/14/30 调度；无自动发音评分 |
| 词库内容补充 | 部分完成 | 5,000 候选入库可查/可筛；2,000 有简义；292 新词生成词典包与合成音频；其余缺口如实标记待完善 |
| 单元测试与集成测试 | 完成 | 57 项 XCTest 通过（原有 40 + 新增 17），0 失败，0 跳过 |
| 代码审查与问题修复 | 完成 | 修复测试期间发现的 `self_rating` 解码、重复选项排序性能、来源文案 ViewBuilder 等问题 |
| Release 构建与验收 | 完成 | Release `xcodebuild` 成功；隔离副本界面走查覆盖主要流程（见 Test-Report） |

## 关键文件

- 内容工具：`Tools/vocabulary_tool.py`
- 资源：`App/Resources/vocabulary_catalog.json`、`App/Resources/VocabularyCore.eospack`
- 核心：`Sources/EnglishOSCore/VocabularyService.swift`，以及 `PackSchema/PackBuilder/PackManager/ContentDatabase/ContentCatalog/OfflineChecker/UserDatabase/BackupService/Engine/LearningService`
- 界面：`App/VocabularyView.swift`、`App/VocabularyStudyView.swift`、`App/AppStore.swift`、`App/DictionaryView.swift`、`App/TodayView.swift`、`App/ReportView.swift`、`App/RootView.swift`
- 测试：`Tests/EnglishOSCoreTests/VocabularyCatalogTests.swift`、`VocabularyImportTests.swift`、`VocabularyReviewTests.swift`、`VocabularyMigrationTests.swift`
- 生成报告：`Docs/v1.2.0/Vocabulary/Vocabulary-Validation-Report.md`

## 下一步交接

1. 先读 `Pending-Issues.md` 的未完成项：292 新词的音标/词形/搭配/例句/独立材料与 3,000 待编义项。
2. 内容扩充只需扩展 `vocabulary_tool.py` 的输入映射与 `--new-limit` 分批参数，重新生成词典包后在资源中心导入/回退；不要手工改数据库。
3. 多义项、同形词与冲突规则回归见 `VocabularyImportTests` / `VocabularyReviewTests`；备份兼容见 `VocabularyMigrationTests`。
