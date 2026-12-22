# EnglishOS v1.2.2 开发进度

- 日期：2026-12-22
- 代码基线：`175212a` + 本轮改动（提交与远端核对见下）
- 数据边界：全部使用临时/隔离目录；真实个人学习库未打开或改写；未发布应用。

## 已完成

### R1 · 结构化事实优先的 D7 评测

- 新增 `Sources/EnglishOSCore/TransferFactEvaluator.swift`：
  - 按任务级结构化事实校验：房间号（14/15/40）、截止日/时间（Thursday、11 点）、持续时长（20 分钟）、起止日（since Monday）、范围（only new users）、故障动作（上传照片报错）、接收人（Mia/Jo）、演示前后、附件 vs 链接、确认回执、汇报进展 vs 承诺修好、先后顺序；
  - 明确冲突 → `incorrect`，缺事实或语义匹配不足 → `pending`，事实满足且语义匹配通过 → `accepted`；
  - 输出 `Week1EvaluationDetail`：`conflicts` / `missing` 与可读解释（字段名：room、deadline、since、duration、recipient、commitment、scope、action、timing、medium 等）。
- 测试夹具 `d7-cases.json` 24 条逐条断言 expected 全部通过；新增承诺变保证修好、双重否定、数字同义写法（fourteen/14/one four、eleven/11、twenty/20）、by vs after、口头反馈参考句/改错/缺事实断言。
- 结果页新增“口语文字反馈判定（单列）”“短消息事实判定”展示。

### R2 · 录音、识别证据与手打文字分离

- `submitTransfer` 新增可选 `Week1OralEvidence`（attemptId/录音版本/识别文本/来源/人工修改）；仅当录音存在且证据绑定本题 attemptId、版本有效、未被人工修改时，才按可靠证据评估口语。
- 仅录音、录音+正确键入、仅键入、无关录音+正确键入均：`oralStatus=notEvaluated`、`classification=notEvaluated`；文字反馈（`oralMatchStatus`/`messageStatus`）单列为通过/未通过；`statusNote` 明确“未提供可靠识别或人工核听证据”。
- `makeTransferResult` 对历史无证据记录强制回显未评估（含旧 `recordingAvailable=true` 的历史通过记录），保留原始 oral/message 文本并补充解释；新记录的专用说明不被历史文案覆盖。
- UI 录音仍仅回放，不伪造转写/分数；AppStore 提交分离“录音存在”与“可靠证据”。

### R3 · 原文暴露前持久化

- `Week1Service.recordListeningTextExposure`：在同一事务把 `text_revealed` 事件写入尝试 `help_json`、置 `help_used/hint_shown=1`，并写入 `week1_progress(listening_exposure, revealed)`；`VocabularyAttemptStart.textExposed` 与 `isListeningTextExposed` 供恢复使用。
- `VocabularyService.startAttempt` 支持恢复/强制暴露帮助；`AppStore.week1StartTextPractice` 先调用持久化，失败只显示错误、不置 `textPracticeMode`（不展示原文）；断点重进/新进程恢复保留文字模式与帮助。
- 同一材料后续新尝试也强制带 `text_revealed` 帮助；未暴露的新材料不受影响；`Week1Tests` 与 `Week1V122Tests` 覆盖返回重进、关闭重开引擎、触发器写失败、新未见题独立通过。

### R4 · 听力提交与进度同事务

- `VocabularyService.submitAttempt(..., transactionHook:)` 在首次成功提交的同一事务内调用扩展；重复提交直接返回原回执、不执行钩子。
- `Week1Service.submitListeningAttempt` 校验 family 与 day（按卡片/听辨映射）、attempt 的 plan/family/task_type 绑定；在提交事务内写 `week1_progress(listening, done)`；失败整笔回滚。
- `startListeningAttempt`/`submitListeningTextPractice` 同样拒绝异日序；新增错误 `bindingMismatch`、`dayMismatch(expected:actual:)`。
- `Week1DayProgress.fullyDone` 区分“真实完成全部听辨”与 `completed`（含跳过可继续）；首周目录/当天页/听辨区显示“已练完 / 已处理（跳过 N）/ 听辨完成 X · 跳过 Y”。

### 词典同步 · VOCAB-CORE 1.2.2

- `Tools/vocabulary_tool.py`：
  - `PACK_VERSION` 升至 `1.2.2`，新增 `build-dictionary-v122`/`all-v122`；复用既有 292 词音频与 WEEK1 17 条例句音频，不重复合成已有内容；
  - 按稳定 ID 为首周 17 个新词写入 IPA、词性（中文词性映射）、词形 34 条、搭配 17 条、教学例句/句子 17 条（复用 `w1.ex.*` 与 `teach.*` 音频）、中文搭配关键词、来源 `src.vocab.week1.v122`；
  - 词条/义项 `reviewStatus` 保持 `待完善`，不写入听辨题/复测答案/对话题干。
- 生成 `App/Resources/VocabularyCore.eospack`：VOCAB-CORE 1.2.2，2,385,404 字节，SHA-256 `0d08ba6f194be29454386f9d17bd7f74e693738e317b4b18286909d02ef25360`；292 词/292 义项/34 词形/17 搭配/17 教学句/17 例句关联/309 媒体（292 词音 + 17 例句音）/2 来源。
- 先验 `hear`（w.v0004/m.v0004.1）与 17 项读回检查全部通过；`update`（m.update.1 名词 / m.update.2 v.）与 `work`（m.work.1 动词 / m.work.2 n.）次义项独立；合成升级/回退测试不丢笔记、收藏与复习日。
- 无个人库 schema 迁移：沿用 v4；版本升级/回退仅切换课包代际，个人数据保留；旧备份恢复由既有临时库测试验证。

### 首周音频覆盖与离线补包

- `Week1Service.audioCoverage`：词头与例句分别计数（例句不计入词头覆盖）；缺失词头按 `sourcePack` 分组输出词/候选 ID；资源中心新增覆盖卡片、25 词来源分组及「导入本地资源包补装」入口；`OfflineChecker` 新增 `week1_audio`（仅内置为可选提示，九包齐全为 ready）。
- 仅内置：词头 35/60、例句 60/60、缺 25 词（B02 5：repeat、slowly、spell、confirm、first；B03 1：start；B04 2：reply、later；B07 7：scope、deadline、priority、receive、request、message、share；B08 7：finish、error、result、fail、log、service、restart；B15 3：affect、recover、monitor）；V0002 词头缺失但例句可用不计入词头。
- 导入 B02–B08 与 B15（含 B01 更新）后 60/60 + 60/60，所有音频 URL 可读；摸底 12 条全部有可播音频；补装损坏包失败后激活包/覆盖不变。

## Mac 实测（隔离 Release）

- 构建：QODER 指定无签名参数之外的 `xcodebuild ... Release ... build` 成功；为在临时 `/tmp` 数据目录运行，UI 走查使用同源码 `CODE_SIGNING_ALLOWED=NO` Release（ad-hoc/非沙盒），`ENGLISHOS_DATA_ROOT=/tmp/eos-v122-ui-walk`；真实用户进程 18102 与真实容器库未操作（真实库 mtime 保持 Dec 19）。
- **资源中心**：仅内置时显示 35/60 词头、60/60 例句及六组缺失包；经系统文件面板多选导入九个 1.1.0 包成功：B01 升级到 1.1.0 第 2 代并出现 1.0.0 回退按钮，覆盖 60/60+60/60；点击回退 B01 到 1.0.0 成功，覆盖仍 60/60；V0002 示范播放不再出现缺 B02 提示。
- **麦克风权限**：系统提示“允许 EnglishOS 访问麦克风？”后选“不允许”→ 显示“未获得麦克风权限：可改用文字回答，口语记为未评估。”；`tccutil reset` 后选“允许”→ 显示“停止录音 0:05”真实录制；切到 Finder 再返回 → 显示“录音被中断，已保留已录部分，可回放或重录”，回放按钮出现“停止回放”；删除录音后恢复“开始跟读录音”。测试结束已重置麦克风授权为未决定。
- **D2–D6**：隔离库预置 D1 全部、D2–D6 各 19 条跳过并保留当天首条听辨；逐日进入 D2–D6 各播放并提交一条新听辨，反馈均含正确理解与易混项，逐日解锁推进，D7 最终解锁为 6 组未见题。
- **D7 六组**：正式会话第 1–6 组逐组播放、填写口头确认与短消息并提交；第 1 组使用真实录音 + 正确键入，结果显示“未评估 · 正式复测 · 未见题 · 口语：未评估（文字反馈：通过）· 短消息：通过”，并展示口语文字反馈/短消息事实判定解释；其余组仅键入同样全部未评估；交卷后显示 audioText 与 must/oral/message/reject/why；结束后“未见 0/6 · 已提交 6”，新会话降为练习。
- **R3 UI**：D3 取消一条跳过进度后进入听辨，未播音频点“改用文字替代练习”显示原句；保留断点返回再进入，自动恢复“文字替代练习”显示原句（未回退为独立音频题）；提交后显示未评估；隔离库记录 `listening_exposure=revealed`、尝试 `help_json` 含 `text_revealed`，无该义项听力掌握度。
- **旧档案恢复**：由 XCTest 覆盖 v2 旧备份迁移恢复、v4 备份恢复与清空（临时档案）；本轮未再通过 UI 文件面板重放旧备份。

## 部分完成 / 未验证

- **人工听感/授权审校**：首周 210 条配音、词典 292 词音与 17 条例句音均为本机合成音，未逐条人工核听或授权确认；“断网实播”验证了仅本机模式、文件 URL 与点击无缺失弹窗，未做声学听审或真实断网抓包。
- **识别/人工核听证据链**：仅核心支持可选 `Week1OralEvidence` 绑定校验；UI 未接入真实 ASR，所有真实录音与键入组合均按未评估展示（符合本轮边界）。
- **视觉无音频/损坏音频分支**：听辨文字替代与缺包提示已测；未通过物理损坏媒体触发运行时音频失败弹窗（核心有缺包保留草稿与离线修复检查）。
- **真实个人库**：未打开、未迁移、未写入；未发布/覆盖安装应用。
