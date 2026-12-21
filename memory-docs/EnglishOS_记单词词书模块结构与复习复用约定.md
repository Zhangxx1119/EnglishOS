---
name: EnglishOS 记单词词书模块结构与复习复用约定
description: 扩展 EnglishOS 记单词与词书功能;排查自定义词查询与复习到期异常;调整 EnglishOS 用户库迁移与备份范围
metadata:
  type: project
  category: project_architecture
  source: auto
  keywords: WordbookService, 用户库词书表, 词表导入预览, user_word 主题字段, 复习调度复用
---

EnglishOS 的记单词能力由用户库词书模块承载，与课包词库并行：Sources/EnglishOSCore/WordbookService.swift 负责自定义词条的增删与查询、CSV/TSV 词表导入（先出预览再确认，标注可导入/跳过/重复/无效行，教材已收录的词按跳过计）、手动添加校验与学习记录；用户库经 UserDatabase 迁移新增词书表，使自定义词随备份、恢复与清空个人数据一起流转。词典查询侧由 ContentCatalog 与 ContentDatabase 把用户库词条合并进原有课包词条结果，因此自定义词在「单词与词组」页同样可查、可收藏与加入复习。复习与掌握度不新建调度：沿用 review_task 的 3/7/14/30 天间隔与 knowledge_mastery 口径，自定义词的到期项在记单词页以真实作答（看词选义、拼写）产出证据，而不是像早期实现那样只跳回词卡；自评「认识」后需答对确认题才记独立通过，选错记待复练，自评「模糊/不认识」不强制答题。

界面入口自 v1.2.0 起分层：侧栏原「记单词」入口升级为单词学习模块（App/VocabularyView.swift 与 VocabularyStudyView.swift，含今日、计划、词库分类、生词本、成长），承载自定义词条的 App/WordBookView.swift 移到独立的「我的词书」页面，今天页与学习报告的单词入口同步更新。学习内容来源也不再只有 208 个课包教材词：v1.2.0 另以纯词典形式的内置词库包把首批候选词随应用发布，但课包教材词在应用内仍不可改写。

据 2026-12-19 数据库实测，user_word 表字段仅 id、word_id、lemma、lemma_key、pos、phonetic、meaning、example、example_zh、source、created_at、updated_at，没有主题/分类字段：导入词的主题归类只存在于词表 CSV 行序与 wordlists/README.md 说明中，界面按导入顺序平铺展示；要支持按主题筛选背单词，需给 user_word 新增 category 字段并同步扩展 CSV 解析与界面分组。已导入的 74 条自定义词 source=import，与 208 个教材词条零重叠，全应用不重复单词共 282 个。

## 来源
- EnglishOS 记单词词书模块与词表导入开发
- EnglishOS 74词词表与9课包完全体导入及词量核对
- EnglishOS v1.2.0 单词模块与词库工具开发
