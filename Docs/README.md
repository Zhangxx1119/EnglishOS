# EnglishOS 开发文档

当前试学迭代见 [2.2 表达主线](v2.2.0/Expression/README.md)，基于 2.1.0（5）。[2.1 阶段学习执行单](v2.1.0/StageLearning/QODER.md) 作为历史参考。目录版本表示规划迭代，客户端和课包按各自的版本号发布。

| 迭代 | 模块 | 产品需求 | 技术方案 | 状态 |
|---|---|---|---|---|
| v1.0.0 | 产品全局 | [EnglishOS PRD v1.0](v1.0.0/Overview/EnglishOS-PRD-v1.0.md) | [macOS 技术方案 v1.0](v1.0.0/Overview/EnglishOS-macOS-Technical-Design-v1.0.md) | 全局基线，保留根目录原版以兼容旧引用 |
| v1.2.0 | 单词与词典 | [单词模块 PRD v1.0](v1.2.0/Vocabulary/EnglishOS-Vocabulary-PRD-v1.0.md) | [单词模块技术方案 v1.0](v1.2.0/Vocabulary/EnglishOS-Vocabulary-Technical-Design-v1.0.md) | 核心功能已入库，首周完整验收见下一轮 |
| v1.2.1 | [首周教材与离线词库](v1.2.1/Vocabulary/README.md) | [首周教材](v1.2.1/Vocabulary/Week-1.md) · [内容建设](v1.2.1/Vocabulary/Content-Plan.md) | [数据库设计](v1.2.1/Vocabulary/Database-Design.md) · [Qoder 接手](v1.2.1/Vocabulary/QODER.md) | P0 A1–A5 修复与首周 60 词/离线库/D7 核心接入完成，核心测试、Release 与隔离启动通过；主要 UI 路径已补测，权限与完整验收待补，见 [进度](v1.2.1/Vocabulary/Development-Progress.md)、[测试报告](v1.2.1/Vocabulary/Test-Report.md)、[遗留项](v1.2.1/Vocabulary/Pending-Issues.md) |
| v1.2.2 | 首周质量与离线体验 | [复核单](v1.2.2/Vocabulary/EnglishOS-v1.2.1-QA.md) | [Qoder 任务](v1.2.2/Vocabulary/QODER.md) · [D7 用例](v1.2.2/Vocabulary/d7-cases.json) · [数据库/包说明](v1.2.2/Vocabulary/Database-Design.md) | R1–R4 修复、VOCAB-CORE 1.2.2 词典同步、35/60→60/60 离线补包与隔离 Release UI/权限复测完成；见 [计划](v1.2.2/Vocabulary/Development-Plan.md)、[进度](v1.2.2/Vocabulary/Development-Progress.md)、[测试报告](v1.2.2/Vocabulary/Test-Report.md)、[变更](v1.2.2/Vocabulary/ChangeLog.md)、[遗留项](v1.2.2/Vocabulary/Pending-Issues.md) |
| v1.2.2 | 第二周教材 M2-01 | [D8–D14 教材](v1.2.2/Curriculum/Week-2.md) | [编辑库与验证](v1.2.2/Curriculum/README.md) | 第 61–110 词编辑稿，待审校、配音及客户端接入 |
| v1.2.3 | 5,000 词离线词典 | [词头核对表](v1.2.3/Vocabulary/EnglishOS-5000.csv) | [Qoder 接入说明](v1.2.3/Vocabulary/README.md) · [计划](v1.2.3/Vocabulary/Development-Plan.md) · [数据库](v1.2.3/Vocabulary/Database-Design.md) | B01–B08/B15 + VOCAB-CORE 1.2.3 + VOCAB-PLUS 1.2.3 + 完整清单接入，累计计划/七领域/离线检索/详情合并完成；86 项核心测试、Release 构建与隔离 UI 抽查通过，不发布/不改真实库；见 [进度](v1.2.3/Vocabulary/Development-Progress.md)、[测试报告](v1.2.3/Vocabulary/Test-Report.md)、[变更](v1.2.3/Vocabulary/ChangeLog.md)、[遗留](v1.2.3/Vocabulary/Pending-Issues.md) |
| v2.0.0 | [学习体系与交互](v2.0.0/Overview/README.md) | [总体 PRD](v2.0.0/Overview/EnglishOS-Overview-PRD-v2.0.md) · [HTML 原型](v2.0.0/Overview/EnglishOS-2.0.html) | [技术与迁移](v2.0.0/Overview/EnglishOS-Overview-Technical-Design-v2.0.md) · [Qoder 执行单](v2.0.0/Overview/QODER.md) | 原生客户端 2.0.0（3）已完成本机正式版打包、替换启动与数据核对，未上架或公证；回执、异议、恢复、离线词库搜索与课包修复已通过隔离验收；八单元 120 步编辑预览教材与统一学习笔记随正式版交付，全量核心 133 项 0 失败。统一笔记复用 note 表，支持词义、课程、步骤、今日表达及学习中心搜索、类型筛选、编辑与删除，隔离界面走查通过；预览教材待审校与多课次界面走查。经典五档计划与词书已原生抽查。见[任务](v2.0.0/Overview/Backlog.csv)、[进度](v2.0.0/Overview/Development-Progress.md)、[验收](v2.0.0/Overview/Test-Report.md)、[变更](v2.0.0/Overview/ChangeLog.md)、[数据库](v2.0.0/Overview/Database-Design.md)、[遗留](v2.0.0/Overview/Pending-Issues.md) |
| v2.1.0 | 阶段学习 | [PRD](v2.1.0/StageLearning/EnglishOS-StageLearning-PRD-v2.1.md) · [10 阶段 32 关](v2.1.0/StageLearning/Roadmap.json) · [基础 300 词](v2.1.0/StageLearning/Starter-300.csv) | [开发计划](v2.1.0/StageLearning/Development-Plan.md) · [数据库设计](v2.1.0/StageLearning/Database-Design.md) · [Qoder 执行单](v2.1.0/StageLearning/QODER.md) | 随客户端 **2.1.0（4）** 交付：SL01–SL06 与 G04/G28/G29–G32 按「先讲后练、计划步骤无缝接续、1060 pt 限宽与模块减负」改版；G04 起步 300 词全量内置离线词卡（`2.1.0-stage.2`，不污染五档词书）；个人库 schema 6 与统一笔记 `v2_stage_section` 保持兼容。题库仍为 `editorial-preview`（已审正式题 0/503）、G30 音频未交付，不授予正式验证或长期掌握。见[进度](v2.1.0/StageLearning/Development-Progress.md)、[验收报告](v2.1.0/StageLearning/Test-Report.md)、[变更](v2.1.0/StageLearning/ChangeLog.md)、[数据库](v2.1.0/StageLearning/Database-Design.md)、[遗留](v2.1.0/StageLearning/Pending-Issues.md) |
| v2.2.0 | [表达主线（试学版）](v2.2.0/Expression/README.md) | [17 课表达教材源码](../Sources/EnglishOSCore/ExpressionLessons.swift) | [课程与后续路线源码](../Sources/EnglishOSCore/ExpressionCourse.swift) · [模块说明与验收](v2.2.0/Expression/README.md) | 基于 `83a021d`（2.1.0（5））合并：新首页与侧栏、17 课 54 题 17 自由造句、错题间隔复习、草稿与进度存 `preference`（schema 6 不变）；音标与旧教材保留在学习资料；Mac 端 `swift test` 178 项 0 失败（设环境变量 0 跳过）、Release 编译与隔离预览界面冒烟通过，其余走查边界见[模块 README](v2.2.0/Expression/README.md) M09 |

**已有课包 1.1.0**　参见[仓库说明](../README.md)中的「离线课包 1.1.0」和[集成提交 a8b2413](https://github.com/Zhangxx1119/EnglishOS/commit/a8b24138d4432047861400ba6c99582342f2e36b)。单词模块沿用这批教材的词条 ID。

## v1.2.0 单词模块历史资料

下方数字仅描述初版编辑清单。当前覆盖以 [v1.2.3 测试报告](v1.2.3/Vocabulary/Test-Report.md) 和实际激活的课包为准。请勿用初版工具重建或覆盖现有清单。

1. 阅读模块 PRD 第 2 节的选词范围和第 6 节的验收条件，结合技术方案核对当前分支。
2. 将 [离线词表](v1.2.0/Vocabulary/EnglishOS-Vocabulary-5000.html) 下载或拉取后用浏览器打开，按场景、内容状态或首周学习日筛选。
3. 以 [JSON 候选清单](v1.2.0/Vocabulary/vocabulary.v1.json) 为编辑输入。5,000 个词头中前 2,000 个有中文简义，后 3,000 个待编义。第一批为 208 个已有词头与 292 个新增候选。清单不能直接替换学习数据库。
4. 开发时先报告缺字段、冲突、旧版本兼容性，再制作小样。每轮输出变更范围、实际执行的测试、未验证项，以及对应的 PRD 验收编号。

## 后续文档放置约定

- 每轮用 `Docs/v主版本.次版本.修订号/模块名/`，如 `Docs/v1.2.0/Vocabulary/`。全局架构或产品需求归入对应迭代的 Overview 目录。新迭代只放有变化的模块，在此索引指向沿用的基线。
- 需求命名为 `EnglishOS-<Module>-PRD-vX.Y.md`，技术方案命名为 `EnglishOS-<Module>-Technical-Design-vX.Y.md`。配套的字段说明、样本和核对数据放在同目录。
- 新版本与旧版本并存，在本页更新当前版本链接、状态和依赖。历史版本的语义变化与迁移说明写进新版方案。全局 v1.0 两份文档是根目录原件的快照，后续版本统一在 Docs 维护。
- 提交前核对相对链接、文件版本与数据统计。避免将本地数据库、用户录音、访问凭据、临时验证文件或构建产物一并提交。
