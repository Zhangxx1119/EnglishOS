# EnglishOS v1.2.2 开发计划

- 日期：2026-12-22
- 同步基线：GitHub `main` `175212a`（在 `cfd2873` 之后快进，保留教材侧并行文档/夹具）
- 依据：[AGENTS.md](../../../AGENTS.md)、[QODER.md](QODER.md)、[首周复核单](EnglishOS-v1.2.1-QA.md)、[d7-cases.json](d7-cases.json)
- 数据边界：所有测试/故障注入/导入/恢复使用临时或隔离档案；真实个人学习库未打开或改写，未发布或覆盖应用。

## 实施顺序

1. **先写失败回归**：在现有实现上新增 `Tests/EnglishOSCoreTests/Week1V122Tests.swift`：
   - 读取 `Docs/v1.2.2/Vocabulary/d7-cases.json` 的 24 条输入逐条断言 expected；
   - R2 录音存在 + 正确键入不得显示口语/整体通过；
   - R4 对 `week1_progress` 注入写失败后必须整笔回滚；
   - 运行确认失败并保留日志（`/tmp/v122-failing-tests.log`：3 项测试 11 处失败，其中 R1 六条错事实全部 accepted）。
2. **修复 R1–R4**：
   - R1：新增 `TransferFactEvaluator.swift`，按 family 的任务级结构化事实校验数字/单位、日期、接收人、范围、否定、顺序与承诺类型；事实冲突优先 incorrect、缺事实/语义不足 pending；输出 `Week1EvaluationDetail`（冲突字段/缺失字段/解释），客户端结果页展示；
   - R2：`submitTransfer` 增加可选 `Week1OralEvidence`（绑定 attemptId、录音版本、来源、人工修改标记）；默认/仅录音/手打文字均 `oralStatus=notEvaluated`、整体不能通过；历史无可靠证据记录展示为未评估但保留原作答；
   - R3：新增 `recordListeningTextExposure`（尝试表帮助事件 + `week1_progress(listening_exposure)` 同事务持久化）；`AppStore.week1StartTextPractice` 写入成功后才展示原文；断点/重启恢复 `textPracticeMode`，暴露过原文的尝试永久按辅助/未评估处理；
   - R4：`VocabularyService.submitAttempt` 增加事务内扩展钩子；`Week1Service.submitListeningAttempt` 校验 day/family/plan 绑定并在同一 GRDB 写事务写 `week1_progress`；失败全回滚、重试/重复/双击幂等；`Week1Service`/`Week1View` 增加 `fullyDone` 并区分“已练完/已处理（跳过 N）”。
3. **词典同步**：扩展 `Tools/vocabulary_tool.py` 构建 `VOCAB-CORE 1.2.2`，按稳定 ID 合并 17 个首周新词的 IPA、词性、词形、搭配、教学例句与来源；复用现有 292 词音频与 WEEK1 例句音频；保留 `待完善` 审校状态，不写入听辨/复测/对话题干；校验 update/work 次义项独立与升级/回退保留笔记、收藏、复习日。
4. **离线补包与覆盖**：`Week1Service.audioCoverage` 分开统计 60 词头与 60 例句；列出 25 个缺失词头及来源课包分组；资源中心增加覆盖卡片和导入路径；`OfflineChecker` 增加 `week1_audio` 项；验证仅内置 35/60+60/60、导入九包 60/60、补装失败保留旧包。
5. **Mac 实测**：构建最终 Release；使用独立数据目录启动隔离 Release，完成资源中心导入/更新/回退、真实麦克风允许/拒绝/失焦中断、D2–D6 各一条新听辨、D7 六组逐题提交、R3 看原文返回重进；记录未测分支。
6. **收尾**：完整命令验证、Release 构建、差异检查、文档更新、安全提交并推送 GitHub（快进同步远端，不强推）。

## 非目标

- 不接入新 ASR/在线模型，不生成发音分数；不修改真实个人库；不发布应用/覆盖安装；不改写第二周教材或候选 ID。
