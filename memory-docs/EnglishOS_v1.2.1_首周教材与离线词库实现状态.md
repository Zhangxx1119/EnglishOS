# EnglishOS v1.2.1 首周教材与离线词库实现状态

- 更新日期：2026-12-21
- 代码基线：GitHub main `4c1da52` + 本轮 v1.2.1 改动（随后提交推送）
- 真实数据边界：仅临时目录/`/tmp/eos-v121-qa-*` 隔离档案；真实个人库未打开或改写。

## 已完成

### P0 A1–A5

- **A1 摸底有效题**：`VocabularyService.diagnosisSession` 只选真实可播条目按 6/3/2/1 补位；`recordDiagnosis` 忽略无音频项的听辨结果并记录 `listeningTested/readingTested`；`VocabularyStudyView` 未播放禁用选项并提供 `vocabularyDiagnosisSkipListening` 继续阅读；结果页显示有效题数。
- **A2 防泄题**：任务列表/继续卡隐藏目标英文、词性、释义、音标并标注教学预览/独立检查；拼写题隐藏音标、搭配题隐藏目标词；查词写 `help_json`；Week1 听辨/对话/复测文本仅存受控表与媒体引用，`PackBuilder.validateWeek1` 禁止进入 `sentence`/FTS。
- **A3 断点恢复**：个人库 schema v4 新增 attempt 草稿字段（`draft_key/plan_id/material_family/content_version/prompt_version/prompt/options_json/correct_index/expected_answer/selected_index/draft_text/hint_shown/help_json/audio_played/updated_at/receipt_json/review_auto`）与未提交草稿部分唯一索引；`startAttempt` 恢复原 attemptId/选项/输入/提示/版本，不再按 meaning_id 删除其他能力草稿；缺包保留草稿。
- **A4 单事务幂等**：`submitAttempt` 单 GRDB 写事务完成条件更新+changesCount 校验+`daily_statistics`+掌握度/复习+`receipt_json`；重复提交返回同一回执；听力未播放抛 `audioNotPlayed` 并整笔回滚（测试用触发器注入失败验证）。
- **A5 分列口径**：计划预览/今日概览/成长报告分列初次独立与稳定通过；辅助保留有效分母但不计独立；口语自评与文字替代仅未评估；预算统一由 `LearningService.dailyReviewBudget` 扣除课程与词汇自动复习（`review_auto=1`）并限制词汇自动到期调度，手动加练不占自动上限。

### 首周 60 词与离线库

- `Tools/vocabulary_tool.py` 新增 `validate-week1` / `build-week1` / `all-v121`，保留旧校验；读取 `Docs/v1.2.1/Vocabulary/data` 与 v1.2.0 JSON，生成 `App/Resources/Week1.eospack`（WEEK1 1.2.1，60 卡/122 词形/6 天/24 对话/120 听辨/6 复测/60 教学句/210 条 m4a 配音，缓存键含文本版本/声线/口音/语速/文本）。
- 包格式 2 扩展 `week1` 载荷与独立表 `week1_lesson/dialogue/card/listening/transfer`，媒体新增 `purpose/source_id`；`ContentDatabase` 兼容旧库并按需读取；`ContentCatalog.week1Database` 只认 WEEK1 内容库；`OfflineChecker` 增加首周课程检查。
- `PackManager` 顺序为格式/客户端/依赖/路径哈希/内容/空间→版本：拒绝降级、同版异内容冲突、同版同内容幂等；`Engine` 启动激活内置课程/词典/首周包只升不降，同版异内容保留本机并写启动警告；资源中心显示类型/版本/依赖/缺失/更新/回退/卸载影响，内置三包支持修复/更新。
- `Week1Service` + `App/Week1View.swift`：D1–D6 开场对话仅音频、提示后显示全文；卡片示范/例句/查义/标记/录音跟读（复用 RecordingService，缺词音频给 B02 等包提示）；听辨音频先播门禁、乱序两条中文选项、跳过、文字替代未评估、混淆点反馈、5 分钟断点；按听辨 done/skipped 记录逐日解锁，打开不推进；`source_scenario = family`（`w1.vNNNN.a/b`）参与 ReviewScheduler 跨日稳定晋级；D7 正式会话需六组未见且音频齐全，支持口头确认+录音/打字+短消息、must/oral/message/reject/why 反馈、规则语义等价/待确认、未评估口语不能由写作替代、预览/使用后降级练习、会话/草稿恢复与幂等提交。
- `AppPaths.defaultRoot()` 支持 `ENGLISHOS_DATA_ROOT` 临时目录覆盖，用于隔离验证。

## 测试与构建结果

- Swift 全量：**70 项通过，0 失败，0 跳过**（设置 `ENGLISHOS_PACK_DIR` 指向九包目录；新增 `Week1Tests.swift` 13 项，覆盖 A1–A5、Week1 内容/防泄题、D1–D6 解锁/听辨/调度、共享预算、D7、包版本守卫与更新保留个人数据）。
- Python：编辑基线 `build.py` 通过、`test_build` 5/5；`validate-week1` 0 问题；`vocabulary_tool.py validate --packs` 0 问题；`verify_curriculum.py --packs` 九包通过（修复了其对 v1.2.0 后新增默认列的显式列插入兼容）。
- Release 构建成功：`/tmp/englishos-v121-release.bokr6E/Build/Products/Release/EnglishOS.app`；隔离 Release 启动（`ENGLISHOS_DATA_ROOT=/tmp/eos-v121-qa-direct`）初始化 schema 4 并激活 B01 1.0.0、VOCAB-CORE 1.2.0、WEEK1 1.2.1，随后结束隔离进程。
- 解锁屏幕后完成隔离 Release UI 走查（`ENGLISHOS_DATA_ROOT=/tmp/eos-v121-ui-walk`，CUA 操作 PID 38106）：今日→记单词首周页签、任务行隐藏答案/教学预览、摸底音频门禁与跳过听辨继续看词、D1 目录/解锁、对话先音频后提示显示全文、V0002/V0003/V0008 缺 B02 提示与 V0004 卡片示范/跟读详情/标记已学、听辨播放门禁/提交混淆点反馈/草稿恢复/文字替代未评估/逐条跳转过当天并解锁 D2、D7 夹具解锁后正式首组（audioText 交卷可见、无录音口语未评估、must/oral/message/reject/why 反馈）与放弃后降练习、资源中心三包类型/版本/依赖/缺失/更新/回退/卸载影响、成长记录初次独立/未评估分列。走查后修复“有草稿但处理数 0 时按钮显示开始听辨”为“继续听辨”，重编 Release 以 `/tmp/eos-v121-ui-label` 复测。
- 未验证/部分：D2–D6 逐日 UI 未逐项点击（共享 D1 组件+核心单测；D7 解锁使用隔离库进度夹具）；系统麦克风授权/拒绝弹窗与失焦中断未实测；210 条合成配音未人工听感/授权审校；无 ASR/转写/发音评分，D7 口语未录/打字记未评估；25 个旧词头发音依赖扩展包；词典包保持 1.2.0 且 292 新词仍“待完善”；M2 未开始。隔离进程已结束，真实用户进程 18102/真实库未触碰。

## 文档与下一轮注意

- 文档：`Docs/v1.2.1/Vocabulary/{Development-Plan,Development-Progress,Test-Report,ChangeLog,Pending-Issues,Database-Design}.md`，`Docs/README.md` 状态已更新。
- 解锁 Mac 并启用 Computer Use 后，按 `Test-Report.md` 补录 UI 走查；正式发布前需人工复核/听审与授权；不得把本机合成音或规则语义判断冒充正式审校。
