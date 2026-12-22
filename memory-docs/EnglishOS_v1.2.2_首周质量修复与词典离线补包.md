# EnglishOS v1.2.2 首周质量修复与词典离线补包

- 更新日期：2026-12-22
- 基线：GitHub main `175212a`（在 `cfd2873` 后快进，保留教材侧并行提交）
- 真实数据边界：只改客户端/测试/本轮文档与词典包；真实个人库未打开或改写；未发布/覆盖应用。

## R1–R4 修复

- **R1 结构化事实评测**：新增 `Sources/EnglishOSCore/TransferFactEvaluator.swift`，按 family 定义任务级事实（room、deadline、since、duration、recipient、commitment、scope、action、timing、medium、status、sequence 等）；先校验事实再语义匹配；冲突→incorrect、缺事实/语义不足→pending；`evaluateMessageDetailed`/`evaluateOralDetailed` 返回冲突/缺失字段与解释；`Week1TransferResult` 增加 `oralExplanation`/`messageExplanation`/`reliableOralEvidence` 并在结果页展示。`d7-cases.json` 24 条全过；六条错事实均 incorrect 且指出字段；新增承诺变保证修好、双重否定、数字同义、by vs after、口头参考/改错/缺事实测试。
- **R2 口语证据分离**：新增 `Week1OralEvidence`（attemptId、recordingVersion、recognizedText、source、manuallyEdited）；`submitTransfer` 仅在录音存在、证据绑定本题 attemptId/版本、未被人工修改时才评估口语；仅录音/录音+正确键入/仅键入/无关录音均 `oralStatus=notEvaluated` 且整体 notEvaluated；文字反馈单列；历史无可靠证据记录回显未评估并保留原 oral/message 文本；新记录保留专用说明。
- **R3 原文暴露持久化**：`Week1Service.recordListeningTextExposure` 同事务写尝试 `help_json`（`text_revealed`）、`help_used/hint_shown=1` 与 `week1_progress(listening_exposure=revealed)`；`VocabularyAttemptStart.textExposed`；`AppStore.week1StartTextPractice` 持久化成功后才显示原文，失败只报错；断点/杀进程重启保留文字模式与帮助；同一材料永久不能产生独立听力证据，未见题不受污染。
- **R4 提交与进度原子性**：`VocabularyService.submitAttempt(..., transactionHook:)` 首次提交事务内钩子，重复提交不执行钩子；`Week1Service.submitListeningAttempt` 校验 family/day 与 attempt plan/family/task_type 绑定，并在同一事务写 `week1_progress(done)`；失败整笔回滚，重试/重复/双击幂等；异日序/异 family 拒绝；`Week1DayProgress.fullyDone` 与 UI 区分“已练完/已处理（跳过 N）”。

## 词典与离线资源

- `Tools/vocabulary_tool.py` 升级 `VOCAB-CORE` 至 **1.2.2**（`build-dictionary-v122`/`all-v122`），复用既有 292 词音频与 WEEK1 17 条例句音频；按稳定 ID 合并 17 个首周新词的 IPA、词性、词形 34、搭配 17、教学句/例句 17、搭配关键词与来源 `src.vocab.week1.v122`；保持 `reviewStatus=待完善`；不含听辨/复测/对话。新包 2,385,404 字节，SHA-256 `0d08ba6f194be29454386f9d17bd7f74e693738e317b4b18286909d02ef25360`。验证 `hear` + 17 项读回、update/work 次义项独立、升级/回退保留收藏/笔记/复习日。
- `Week1Service.audioCoverage` 词头/例句分开计数；仅内置 35/60 词头 + 60/60 例句，缺 25 词按 B02(5)/B03(1)/B04(2)/B07(7)/B08(7)/B15(3) 分组；资源中心显示覆盖卡与补装入口；`OfflineChecker` 增加 `week1_audio`；导入 B02–B08/B15 后 60/60+60/60；损坏包失败保留旧包。
- 个人库沿用 v4，无新增迁移；包升级/回退只切换代际。

## 验证结果

- 先写失败测试：`Week1V122Tests` 3 项首跑 11 处断言失败（R1 六错事实 accepted、R2 录音+键入 accepted、R4 进度注入后仍部分成功）。
- 最终 Swift **81 项通过，0 失败，0 跳过**（新增 11 项 `Week1V122Tests`，`ENGLISHOS_PACK_DIR` 九包真实导入与补装 60/60 实际执行）；Python 编辑单测 5/5、`validate-week1` 0 问题、`verify_curriculum.py` 九包通过、`validate --packs` 0 问题；QODER 指定 Release 构建成功（`/tmp/englishos-v122-release-final.OFC9ap/.../EnglishOS.app`）。
- 隔离 Release UI（同源码非沙盒 Release，`ENGLISHOS_DATA_ROOT=/tmp/eos-v122-ui-walk`，真实用户进程/库未触碰）：仅内置覆盖 35/60+60/60 及六组缺包；系统文件面板多选导入九包 → B01 1.1.0 第 2 代、覆盖 60/60；回退 B01 至 1.0.0 成功且覆盖不变；V0002 无缺包弹窗；麦克风拒绝提示、允许真实录音 0:05、切 Finder 失焦中断保留录音并可回放、删除恢复（测后重置 TCC）；D2–D6 各一条新听辨提交成功并逐日解锁 D7；D7 六组逐题提交（第 1 组真实录音+正确键入仍整体未评估、文字反馈通过、事实判定解释展示），结束未见 0/6 已提交 6 并降练习；R3 看原文返回重进恢复文字模式并记录 exposure，未产生独立掌握度；跳过/已练完显示区分。

## 未测/边界

- 合成音频未人工听审/授权；词头“实播”仅验无错误弹窗/文件可读，未声学核听或断网抓包；无 UI ASR，可靠证据链仅核心单测；运行时物理损坏音频失败弹窗未触发；旧 v2 备份恢复由 XCTest 验证未走 UI 文件面板；真实库未升级；未发布/覆盖安装。
