---
name: EnglishOS v1.2.0 单词模块实现与本地验证状态
description: 继续开发 EnglishOS v1.2.0 单词与词典模块时使用;核对格式 2 词典包与 v3 词汇表迁移时使用;接续完善词库内容与界面验收时使用
metadata:
  type: project
  category: project_architecture
  source: user
  keywords: EnglishOS, word_meaning, VocabularyService, 格式2词典包
---

2026-12-21 在 EnglishOS 本地工作区完成 v1.2.0 单词模块核心增量（基于拉取的 GitHub main 709f1fe Docs，保留未提交的 v2 记单词改动；未提交、未推送、未发布）：
- 数据库：UserDatabase currentSchemaVersion=3，新增 v3_vocabulary 迁移：vocabulary_source、vocabulary_plan_item、vocabulary_attempt、vocabulary_diagnosis；BackupService 恢复表清单同步加入，旧 v2 库与 v2 备份可升级恢复。
- 包格式 2：PackManifest.resourceType=course|dictionary；PackFormat.currentFormatVersion=2；词典包不得混入课程/课时/知识点/题目/答案，要求词条有非空中文义项；PackManager 激活前跨包冲突检查（同 ID 异形/异义拒绝并保留旧包）；resource_pack.resource_type、word/word_meaning.review_status 列与 id_mapping 写入；ContentCatalog 合并同 ID 来源。
- 内容与工具：Tools/vocabulary_tool.py validate/build-catalog/build-pack 可重复执行；App/Resources/vocabulary_catalog.json（5000 候选，2000 有简义，208 旧词头/210 旧义项/60 例句/226 搭配）；App/Resources/VocabularyCore.eospack（格式 2 纯词典包 VOCAB-CORE 1.2.0，含 292 个新增首批候选、292 条 m4a 本机合成音频，统一 reviewStatus=待完善）；m.update.2→v.、m.work.2→n. 在运行时映射修订并保留 legacySenses 原值。
- 核心服务：Sources/EnglishOSCore/VocabularyService.swift 实现 5000 候选分类筛选、首周 60/首批 500/四领域计划、词汇量 12 词摸底（5 分钟、未测/自评不独立、不外推词汇量）、word_meaning 义项级 5 类任务（看词识义/听音识义/拼写/主动口语自评/场景搭配）、ReviewScheduler 复用、来源合并收藏/笔记、四行成长记录（<5 有效样本只显示次数）、弱能力推荐、AI 教师提示词；Engine 自动安装内置词典包并在 lookup 应用修订。
- 界面：App/VocabularyView.swift 与 VocabularyStudyView.swift；侧栏「记单词」升级为单词学习（今日/计划/词库分类/生词本/成长），旧 WordBookView 移到 .customWordbook「我的词书」；词典页按所选义项收藏/笔记/加入复习；今天与报告入口更新。
- 验证：swift test 共 57 项通过（原有 40 + 新增 VocabularyCatalogTests 3、VocabularyImportTests 4、VocabularyMigrationTests 3、VocabularyReviewTests 7），0 失败 0 跳过；Release xcodebuild 成功产物在 /private/tmp/englishos-vocab-dd.vFYD8x/Build/Products/Release/EnglishOS.app；隔离 QA 副本走查了首页/词卡/离线 AI 教师/摸底/词库筛选/词卡收藏/成长页；未完成项见 Docs/v1.2.0/Vocabulary/Pending-Issues.md（292 新词缺 IPA/词形/搭配/例句/审校、3000 待编义、词汇多场景晋级、预算合并、完整 UI 复测）。
