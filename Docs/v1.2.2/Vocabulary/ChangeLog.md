# EnglishOS v1.2.2 变更记录

## 2026-12-22 · R1–R4 修复、首周词典同步与离线补包

### 核心评测（R1）

- 新增 `Sources/EnglishOSCore/TransferFactEvaluator.swift`：
  - 接入 `docs/v1.2.2` 的任务级结构化事实校验（房间号、截止日/时间、持续时长、起止日、范围、故障动作、接收人、演示前后、附件/链接、回执、进度 vs 完成承诺、切换顺序）；
  - `Week1Service.evaluateMessage/oral` 改为先校验事实再语义匹配；新增 `evaluateMessageDetailed`/`evaluateOralDetailed` 返回 `Week1EvaluationDetail`（冲突/缺失字段、解释、语义分）；
  - 取消全句相似度直接通过；冲突优先 incorrect，缺事实/语义不足 pending；解释指出具体字段（room/deadline/since/duration/recipient/commitment/scope/action/timing/medium/status/sequence 等）。
- 结果结构 `Week1TransferResult` 新增 `oralExplanation`、`messageExplanation`、`reliableOralEvidence`；UI 结果页展示两类解释。

### 口语证据与历史记录（R2）

- 新增 `Week1OralEvidence`（attemptId、recordingVersion、recognizedText、source、manuallyEdited）；`submitTransfer(..., oralEvidence:)` 仅在录音存在、证据绑定本题 attemptId/版本、未被人工修改时评估口语。
- 仅录音 / 录音+手打 / 仅手打 / 无关录音+正确键入均 `oralStatus=notEvaluated`、`classification=notEvaluated`；`oralMatchStatus` 与 `messageStatus` 单列文字反馈；`statusNote` 明确未提供可靠识别或人工核听证据。
- `StoredDetail` 兼容旧 JSON（新增可选字段）；`makeTransferResult` 对历史无可靠证据记录强制显示未评估并保留原 oral/message 文本与解释；新提交的专用说明不被历史文案覆盖。
- Week1 录音区说明更新：录音仅回放，无可靠识别/人工核听时即使有录音并手打正确文本，口语仍记未评估、整体不能显示通过。

### 原文暴露持久化（R3）

- `Week1Service.recordListeningTextExposure(attemptId:family:catalog:now:)`：同事务写入尝试 `help_json` 的 `text_revealed` 事件、`help_used=1`、`hint_shown=1` 与 `week1_progress(kind=listening_exposure,state=revealed)`；`isListeningTextExposed` 查询；`startListeningAttempt` 校验 day 并按已暴露材料强制带帮助。
- `VocabularyService.startAttempt` 增加 `forceExposure`；`VocabularyAttemptStart` 新增 `textExposed`；`startFromStored` 从 `help_json` 还原。
- `AppStore.week1StartTextPractice` 先持久化再切 `textPracticeMode`，失败只报错不展示原文；`week1StartNextListening` 恢复 `textPracticeMode = start.textExposed`。

### 听力提交原子性与跳过区分（R4）

- `VocabularyService.submitAttempt(..., transactionHook:)` 在首次提交事务尾部执行钩子；重复提交不执行钩子并返回原回执。
- `Week1Service.startListeningAttempt`/`submitListeningAttempt`/`submitListeningTextPractice` 校验 family 对应日序；`submitListeningAttempt` 校验 attempt plan/family/task_type 并在同一 GRDB 事务写 `week1_progress(listening, done)`；新增错误 `bindingMismatch`、`dayMismatch`。
- `Week1DayProgress` 新增 `fullyDone`；`Week1View` 首页/当天页/听辨区区分“已练完”“已处理（跳过 N）”“听辨完成 X · 跳过 Y / 20”，总览显示已练完与已处理双计数；保留显式跳过与解锁自由。

### 词典同步（VOCAB-CORE 1.2.2）

- `Tools/vocabulary_tool.py`：`PACK_VERSION=1.2.2`、`CONTENT_VERSION_ID=cv.VOCAB-CORE.1.2.2.v1`；新增命令 `build-dictionary-v122`/`all-v122`；POS_MAP 增加“疑问副词→adv.”。
- `build_dictionary_content`：读取 `Docs/v1.2.1/Vocabulary/data/week1.csv` 与 v1.2.0 JSON，按稳定 ID 为 17 个首周新词补齐 IPA、词性、enGloss、34 条词形、17 条搭配、17 条教学句与 wordExamples、17 条搭配中文关键词、来源 `src.vocab.week1.v122`；词条/义项 `reviewStatus` 保持 `待完善`；不加入听辨/复测/对话。
- `run_build_pack`：从既有词典包和 `Week1.eospack` 复用音频字节与时长（不重新合成已有内容），仅缺失时兜底合成；manifest releasedAt 2026-12-22。
- 资源包更新：`App/Resources/VocabularyCore.eospack` 2,385,404 字节，309 媒体（292 词音 + 17 例句音），SHA-256 `0d08ba6f194be29454386f9d17bd7f74e693738e317b4b18286909d02ef25360`。

### 音频覆盖与资源中心补装

- `Week1AudioDependency`/`Week1AudioCoverage` 与 `Week1Service.audioCoverage`：词头 60 与例句 60 分开计数，缺失词头按来源课包分组；新词缺包归入 `VOCAB-CORE` 兜底分组。
- `OfflineChecker` 新增 `week1_audio` 项（仅内置 optional：35/60 词头、60/60 例句；九包齐全 ready：60/60 分别计数）。
- `AppStore` 新增 `week1AudioCoverage`；`ResourceViews` 资源中心新增首周词头发音覆盖卡片、25 词来源分组（B02/B03/B04/B07/B08/B15）及“导入本地资源包补装（B02–B08 / B15）”按钮。

### 测试与构建

- 新增 `Tests/EnglishOSCoreTests/Week1V122Tests.swift` 11 项：R1 24 条夹具 + 扩展/口头反馈、R2 证据绑定/历史回显、R3 两条恢复路径+写失败+新题隔离、R4 原子回滚/幂等/异日异族/跳过区分、17 词词典读回/泄漏扫描/legacy 次义项/升级回退数据保留、仅内置与九包音频覆盖/失败保留旧包。
- 更新 `VocabularyCatalogTests` 词典版本断言 1.2.2；更新 `Week1Tests` D7 期望符合 R2。
- 结果：Swift **81 项通过、0 失败、0 跳过**；Python 编辑基线 5/5、validate-week1 0 问题、九包 verify_curriculum 通过、validate --packs 0 问题；QODER 指定 `xcodebuild Release` 成功（`/tmp/englishos-v122-release-final.OFC9ap/.../EnglishOS.app`）。
- 隔离 UI（同源码非沙盒 Release + `ENGLISHOS_DATA_ROOT=/tmp/eos-v122-ui-walk`）完成资源中心九包导入/更新/回退、真实麦克风允许/拒绝/失焦中断/回放、D2–D6 各一条新听辨、D7 六组逐题提交、R3 原文暴露重进与跳过/完成显示验证；未测边界见 `Test-Report.md` 与 `Pending-Issues.md`。
