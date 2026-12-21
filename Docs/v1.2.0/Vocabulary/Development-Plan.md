# EnglishOS v1.2.0 单词模块开发计划

> 基线：GitHub main `709f1fe`（docs: 归档设计文档）+ 本地未提交记单词改动（已完整保留并继续增量开发）。
> 依据：`Docs/v1.2.0/Vocabulary/EnglishOS-Vocabulary-PRD-v1.0.md`、`EnglishOS-Vocabulary-Technical-Design-v1.0.md`、`vocabulary.v1.json`。
> 状态更新：2026-12-21。

## 阶段任务清单

### M0 数据核对与兼容
- [x] `vocabulary.v1.json` 只读校验工具：5,000 词头、2,000 简义、208 旧词头/210 旧义项、60 双语例句、226 搭配关联、两个词性修正回归（`Tools/vocabulary_tool.py validate`）
- [x] 生成离线内置词库目录 `App/Resources/vocabulary_catalog.json`（5,000 候选，不改写源文件）
- [x] 包格式 2：`resourceType = course | dictionary` 解码/校验/构建/安装；词典包独立完整性校验，拒绝混装课程实体
- [x] 词典包冲突检测（同 ID 异形/异义拒绝激活，旧包保持可用；同 ID 同义合并来源）
- [x] `m.update.2` 修订为动词、`m.work.2` 修订为名词（保留 `legacySenses` 原值，运行时映射覆盖）
- [x] 生产工具生成 `App/Resources/VocabularyCore.eospack`（292 新增词 + 本机合成发音，统一标记待完善）
- [x] 个人库迁移 `v3_vocabulary`：`vocabulary_source`、`vocabulary_plan_item`、`vocabulary_attempt`、`vocabulary_diagnosis`；备份/恢复/清空纳入
- [x] 词典/内容目录支持来源、评价状态、同 ID 合并；纯词典包不增加课程与试题数

### M1 首周与核心学习路径
- [x] 单词学习首页：今日新词（上限 10）、到期复习、句型/搭配、断点续学、计划进度
- [x] 词汇量摸底：12 词（基础 6/职场 3/技术 2/电商 1），听音理解 → 看词选义 → 抽 3 个口头回应，5 分钟限时，未完成记未测，不外推词汇量
- [x] 选词与学习计划：首周 60 词、首批 500 词及四个领域清单；预览已学/新增；切换不清空历史
- [x] 单词学习卡片：看词识义、听音识义、单词拼写、主动口语（自评/文字替代，未评估）、场景搭配
- [x] 音标与发音：已装音频播放；无音频隐藏/禁用播放并提示待补齐；不生成音素分
- [x] 义项级目标 `word_meaning` 接入 `ReviewScheduler` 3/7/14/30 天与 `review_task` / `knowledge_mastery`
- [x] 生词本与笔记：按义项收藏/来源合并、个人笔记、到期复习、取消收藏不删历史
- [x] 词典页：义项切换绑定所选义项（收藏/笔记/朗读/加入复习），待完善标记，查词不回显试题
- [x] 多维度成长记录：能看懂/能听懂/能说出/能写出四行，独立/辅助/待复练/未评估计数，<5 有效样本只给次数
- [x] AI 教师辅助：复用现有本地/在线 AI 权限与计费门禁，离线回退内置讲解，不修改正式成绩
- [x] 离线检查：纯词典包资源与词义任务纳入检查，缺媒体提示

### M2 首批上线数据完善（部分完成）
- [x] 首批 500 词接入词库/计划：旧包 208 沿用稳定 ID + 新包 292 标记“待完善”
- [x] 首批内容完整性报告（见 `Vocabulary-Validation-Report.md` 与 `Pending-Issues.md`）
- [ ] 292 新词的音标、词形、搭配、双语例句、独立听辨情境与审校（清单未提供，不伪造，已列缺项）
- [ ] 208 旧词的逐项语言审校与两处示例句子修订（词性已修订）

### M3 扩容与长期能力（部分完成）
- [x] 全量 5,000 候选分类/筛选/搜索（主分类、场景、阶段、状态）
- [x] 词库工具支持分批生成（`--limit` / `--new-limit` / `--no-audio`）与增量扩充
- [ ] 1,000 → 2,000 → 3,000 → 5,000 分批词典包生产与发布审校
- [x] 批量更新/回退路径沿用 PackManager；缺口写入 `Pending-Issues.md`

### 验收与交付
- [x] W01–W18 逐项可复核测试（临时库，不操作真实数据；详见 `Test-Report.md`）
- [x] 新增 XCTest：`VocabularyCatalogTests` / `VocabularyImportTests` / `VocabularyReviewTests` / `VocabularyMigrationTests`
- [x] `swift test`、Release `xcodebuild`、`git diff --check`
- [x] 过程文档：Development-Plan / Development-Progress / Database-Design / Test-Report / ChangeLog / Pending-Issues
- [x] 本地记忆文档同步到 `memory-docs/`
