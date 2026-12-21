# EnglishOS v1.2.1 首周教材与离线词库 · 开发计划

- 日期：2026-12-21
- 基线：GitHub `main` `4c1da52`（Docs v1.2.1 教材与编辑数据）
- 依据：[QODER.md](QODER.md)、[README.md](README.md)、[Database-Design.md](Database-Design.md)、[Content-Plan.md](Content-Plan.md)、[Week-1.md](Week-1.md)、[Test-Report.md](Test-Report.md)

## 范围与顺序

### 第一阶段：P0 问题修复（每项先补回归测试）

| 编号 | 拟改文件 | 计划改动 | 验证 |
|---|---|---|---|
| A1 摸底有效题与音频门禁 | `VocabularyService.swift`、`VocabularyStudyView.swift`、`AppStore.swift` | 摸底仅从真实可播条目按 6/3/2/1 补位；未播放/播放失败不允许选择或提交；不记录听辨对错；结果记录并显示有效听辨/阅读题数；阅读可继续 | 新增 `testA1...`；核心计数 + UI 门禁代码审查 |
| A2 任务入口防泄题与帮助留痕 | `VocabularyView.swift`、`VocabularyStudyView.swift`、`PackBuilder.swift`、`Tools/vocabulary_tool.py`、`AppStore.swift` | 任务列表/继续卡隐藏目标英文、中文与音标，标注教学预览/独立检查；拼写隐藏音标、搭配隐藏目标词；听辨未播放不可作答；查词写帮助事件；听辨/对话/复测文本不进 `sentence`/FTS | 新增 `testA2...`、`testWeek1Pack...`；搜索隔离断言 |
| A3 断点恢复与多能力草稿隔离 | `UserDatabase.swift` v4、`VocabularyService.swift`、`AppStore.swift` | 新增 attempt 草稿列、部分唯一索引；按 plan/材料族/义项/能力恢复原 attemptId、选项、输入、提示、版本；禁止按 meaning_id 删除其他能力草稿；缺包保留草稿 | 新增 `testA3...` 两项（含删除媒体模拟缺包） |
| A4 单事务提交与幂等 | `UserDatabase.swift` v4、`VocabularyService.swift`、`BackupService.swift` | 条件更新 + 统计 + 掌握度/复习 + 回执写入同一写事务；受影响行数校验；重复提交返回原回执；听力未播放抛错并回滚 | 新增 `testA4...`（触发器注入失败回滚、重复/双击幂等、未播放门禁） |
| A5 掌握度分列与共享预算口径 | `VocabularyService.swift`、`VocabularyView.swift`、`LearningService.swift` | 计划/成长/概览分列初次独立、稳定通过、未评估；辅助保留在有效分母；自动复习预算统一扣除课程与词汇并约束词汇到期调度 | 新增 `testA5...`、`testSharedAutoReviewBudget...` |

### 第二阶段：M1 首周 60 词完整闭环

1. **版本化工具与首周包**：扩展 `Tools/vocabulary_tool.py`（`validate-week1` / `build-week1` / `all-v121`），生成 `Week1.eospack`（WEEK1 1.2.1，60 卡/6 天/24 句对话/120 听辨/6 组复测/60 条教学例句/210 条配音）；按文本版本+声线+语速缓存音频；听辨、复测与对话文本只进受控表/媒体引用，不进普通句子检索。
2. **包格式与内容库**：`PackSchema`/`PackBuilder`/`ContentDatabase`/`ContentCatalog` 支持 `week1` 载荷与独立表；校验脚本/答案不进普通搜索、媒体引用与源族结构；`OfflineChecker` 加入首周课程完整性与修复提示。
3. **包版本守卫**：`PackManager` 校验顺序调整为格式/客户端/依赖/空间→版本；拒绝降级、同版本异内容冲突、同版同内容幂等；`Engine` 启动只升级不降级内置课程/词典/首周包；资源中心显示类型、版本、依赖、缺失、更新、回退与卸载影响。
4. **Week1 服务与 UI**：新增 `Week1Service.swift`、`App/Week1View.swift` 和 AppStore 状态；D1–D6 对话先音频后文本、卡片示范/查义/跟读录音、听辨音频门禁/跳过/文字替代未评估/混淆点反馈/5 分钟断点；按已完成听辨记录解锁下一天，打开页面不自动推进；D7 正式复测仅允六组未见且音频齐全，支持口头确认+短消息、录音/打字、must/oral/message/reject/why 反馈、语义等价与待确认、预览/使用后降级练习。
5. **调度与持久化**：听辨来源族 `w1.vNNNN.a/b` 写入 `source_scenario` 参与 ReviewScheduler 3/7/14/30 天；个人库升级 `v4_week1_and_attempt_drafts`，新表进入备份/恢复/清空。
6. **验证与文档**：Python 编辑/教材校验、9 包真实导入、完整 XCTest、Release 构建、隔离目录启动检查；UI 走查受屏幕锁定阻塞时如实记录；更新进度/测试报告/遗留问题/数据库设计与索引。

## 非目标

- 不改写真实个人学习数据库，不自动发布应用或覆盖现有安装。
- 本轮不生产 M2 新词，不改写 500 词以外候选，不伪造 ASR/发音分数。
- 未安装扩展课包的 25 个旧词发音继续按缺包提示，不复制词条制造 ID 冲突。
