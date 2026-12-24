# 阶段学习 · 遗留问题与未验证边界

2026-12-23 初版，2026-12-24 SL-7 更新（当前正式版 `2.1.0 (5)`） · [PRD](EnglishOS-StageLearning-PRD-v2.1.md) · [验收报告](Test-Report.md) · [数据库设计](Database-Design.md) · [开发进度](Development-Progress.md)

> **SL-7 环境限制说明**：本轮收口时 Qoder 运行环境的 MCP 服务全部断开（`node_repl`、Computer Use、chrome-devtools 等工具不可用），因此 SL-7 整轮**未执行 CUA 界面点击走查**；验证依据为全量 `swift test`、4 个离线脚本、`validate.py`、静态全量内容审计、`validator.py` 负向注入测试、构建与签名/entitlements 验签及真实库只读核对。同理 Qoder 云端记忆工具不可用，记忆只落本地 `memory/*.md` 与 git 跟踪的 `memory-docs/`。

## P0 · 正式检查证据链未解锁（内容侧阻塞，非代码缺陷）

- **现象**：`App/Resources/stage_learning_content.json` 顶层 `status = editorial-preview`、`formalEvidence = false`。
  - 小节练习/应用题共 **2,253** 道（`practice` 1,497 + `transfer` 756）：`reviewStatus` 全部为 `editorial-preview`，`formalEvidence = true` 为 **0**，`isApprovedForFormalCheck = true` 为 **0**。
  - 独立检查题库 `checkItems` 共 **503** 道：同样全部 `editorial-preview`，`formalEvidence = true` 为 **0**，可正式验证题 **0**。
- **结果**：真实内容下 `mode = .formal` 的关卡检查（5 题）与阶段检查（10 题）**必然 `shortage = requiredTotal`**，界面按 PRD 显示「暂不能验证，可继续学习」，不产生伪造的正式通过、不授予独立验证徽章。预览自测（`mode = .preview`）可正常发满 5/10 题并完整结算，但结论明确标「预览自测达标（非正式证据）/ 预览自测（非正式证据）」，不授予正式验证。
- **手动换题连带影响**：由于正式已审检查题为 0，正式模式下手动换题或设备异常自动换题也没有合格已审后备题（单测 `testShortageKeepsDenominatorManualReplaceFalseAndResultIdempotent` 与 `testDeviceFailureAutoReplacementOnFinalizeOneShotAndRetrySession` 覆盖返回 false / 不伪造替换）；预览模式优先换未曝光可交付题（SL-6 实机已验证填原因换题成功并生成新 `attempt_id`）。
- **恢复条件**：语言审校与教研复核完成后，将审定检查题的 `reviewStatus` 置为 `approved`、`formalEvidence` 置为 `true`（并保证 `gradingMode = objective`、非 `freeSentence`、曝光组查重与已审数量满足 5/4、10/8 门槛及关键应用题覆盖；G20 另有 4 道挂在选修小节的检查题 `foundation.G20.check.c13–c16` 不进必修范围池；G28 有 1 道 `selfCheck` 检查题不可进正式池），重新生成 `stage_learning_content.json` 后运行 `validate.py` 与 `StagePlanAndCheckTests` 回归。当前已有独立已审夹具单测（`testFormalGatePassThresholdsAndKeyApplicationRule`、`testStageCheckEightOfTenThresholdAndKeyRuleFixtures` 等）覆盖通过/未通过/关键题错/辅助规则逻辑。
- **本轮单测驱动的抽题/换题修复（已回归通过）**：原 `makePlan` 通用补位会把额外 `isKeyApplication` 题不断并入 `keyItemIDs`（S01 预览/夹具曾出现 10 题全成必测关键项导致 8/10 永不通过，G01 5 题中 4 题成必测关键项）；原 `replaceSlotItem` 的 `wasKey` 还混入目录标记使非关键槽换题可能扩张 `keyItemIDs`。现改为首轮配额封顶（关卡 2、阶段 3）后即定 `keyItemIDs`、普通槽优先非关键题补位并保留未入选关键题作后备；换题时 `wasKey` 仅看 `snapshot.keyItemIDs`，关键槽只换关键题、非关键槽不动 `key_item_ids_json`。新增回归断言覆盖 8/10 过、7/10 不过、8/10 关键错不过、关键槽换题保持关键集配额。

## P1 · 媒体与评分能力缺口

1. **G30 听力音频未交付**：
   - 小节题中 `requiresAudio = true` 共 **13** 道，全部位于 **G30**；`audioId` 非空为 **0**。
   - 检查题 `checkItems` 中 `requiresAudio = true` 共 **6** 道，全部位于 **G30**，`audioId` 非空为 **0**。
   - 现状：G30 缺音频题在学习页显示缺音频说明与「文字替代辅助」开关（开启后明确标辅助/非听辨证据），另提供手动「播放 TTS 示范音」按钮（不计入已播放音频证据）；正式与预览检查在 `makePlan` 阶段自动排除缺音频的听力题，若因此槽位不足则按缺题处理而不降分母。
   - 恢复条件：交付 G30 授权音频文件与 `audioId` 映射，并按正式包流程审校导入。
2. **G31 口语/发音证据边界（设计约束，非缺陷）**：
   - G31 共 5 小节 60 道小节题（`practice` 40 + `transfer` 20，其中 5 道 `transfer` 为 `selfCheck`/`freeSentence`），小节 `requiresAudio = false`；G31 检查题 14 道全为 `objective`，其中含 1 道带语境 `passage` 的检查题。
   - 本机无离线声学发音评分模型，按 `AGENTS.md`「缺声学证据不生成发音分数」。`StageSpeakingPracticePanel` 手动录音只在用户主动点击后请求麦克风权限、仅供回听；拒绝麦克风时可走文字替代。录音、跟读、人工修改转写与自评**均不授予独立口语成绩**，`selfCheck` 自评通过回执归 `notEvaluated` 并计入待人工复核（`pendingReviewCount`），不推进 `mastery.level`。
   - 若未来接入声学评分或人工评卷，需先补充许可与离线模型说明，并保持「自评 ≠ 独立口语证据」红线。
3. **`selfCheck`（`freeSentence`）题口径**：小节侧共 **144** 道 `selfCheck`（`freeSentence`）题，全部位于小节 `transfer`（G20 有 4 道挂在选修小节 `transfer`）；检查题侧另有 **1 道** `selfCheck`（`freeSentence`）位于 **G28**（G28 的 16 道检查题中其余 15 道为 `objective`）。全库 `freeSentence` 合计 **145** 道。自评后只显示「自评对照 / 未评估」，不算独立正确，不进正式检查池（`isDeliverable` 要求 `objective` 且非 `freeSentence`）。

## P2 · Starter-300 词卡与扩展课包的关系（SL-6 已解阻塞，保留口径说明）

- G04 全量词表 **300** 个不同词 ID（与 `word_id` 一一对应），SL-6 起 **300/300 均内置离线词卡**（释义/音标/词性/词形/双语例句/搭配）：
  - **226** 词属于内置课包组合（`B01` + `VOCAB-CORE` + `VOCAB-PLUS`），另 **74** 词原始来源为扩展课包 `B02–B08`、`B15`（`1.1.0`）；
  - 未安装扩展包时，74 词（或仅装 B01 时的 263 个非内置包词）仍如实标记 `packReady == false`（`packId` 保留真实来源包），但 `canLearnOffline == true`（`hasOfflineEntry == true`），**可直接学词卡、参与回忆与小批完成**，不再因缺包卡住学习。筛选器中的「缺包」筛选仍如实列出未装扩展包的词，方便用户后续在资源中心导入 `.eospack` 获得完整扩展课包发音与课程；
  - 59 个原无课包/词库例句的词使用内置手写双语教学例句并在词卡数据中标注 `exampleSource = "内置教学例句"`，其余 241 个使用课包原句（`exampleSource` 记录来源）；这些内置例句为教学编写内容，未做外部母语审校，不冒充已审校正式材料；
  - 阶段词卡「标为已学」只写 `stage_section_progress`/`stage_attempt` 等阶段学习记录，**不写入 `user_word` / `vocabulary_plan_item` / `knowledge_mastery`**，不改变用户已选五档词书；
  - 词库未背完不阻塞语法路径：G04 提供“继续学习「常见词性」”入口（SL-6 实机走查后按钮文案去 `G05` 代号，仍定位 G05），只切换当前关位置、不伪造 G01–G04 已学或已验证。

## P3 · 预览自测补题与已见题口径

- 正式检查（`mode = .formal`）严格排除 `priorAttemptItemIDs`、`exposedItemIDs`、`exposedGroups` 已曝光的题及同 `exposureGroup` 重复题。
- 预览自测（`mode = .preview`）优先抽未见题，不足时允许从当前可交付池补入已练题（`previewBackfill`），并在结论中固定标注「非正式证据」。`testFormalUnseenExcludesPreviouslyStartedItems` 等单测覆盖此区分；用户若需严格「未见题自测」，须先解锁正式已审题库。

## P4 · 本机签名与实机验证环境边界

- 本机（macOS 27.2.1 `26B131` arm64，Xcode 27.2 `27B52`）`security find-identity -v -p codesigning` 返回 **0 个有效代码签名身份**；无 Apple Development 证书。
- 在 macOS 27.2 上，把已构建 `.app` 复制后手工执行 `codesign --force --sign -` 会导致启动卡在 `_dyld_start`（`amfid` `Code=-423`）。因此：
  - `AGENTS.md` 未签名 Release 构建（`CODE_SIGNING_ALLOWED=NO`）用于验证 Release 编译通过，不代表签名分发或可直接双击运行的安装包；
  - 隔离实机界面走查使用**构建期** `PRODUCT_BUNDLE_IDENTIFIER = com.xuexin.EnglishOS.stageqa<唯一后缀>` 覆盖并采用 Xcode 默认本地 ad-hoc 签名（不传 `CODE_SIGNING_ALLOWED=NO`），沙盒容器落在 `~/Library/Containers/<唯一 bundle id>/`，与真实用户容器 `com.xuexin.EnglishOS` 完全隔离，不替换、不修改真实应用与数据库。
- 本机未测试外接麦克风硬件故障与真实扬声器无声（软件层通过 `cannot_listen`/`cannot_speak` 偏好、跳过、设备异常回执与模拟 `audioAvailable = false` 覆盖）。
- SL-0 至 SL-5 阶段未修改版本号；SL-6（2026-12-24）按用户明确授权将应用版本升至 `2.1.0 (4)`，SL-7（2026-12-24 同日收口）将构建号升至 **`2.1.0 (5)`**（`CFBundleShortVersionString` 保持 `2.1.0`、`PackManager.clientVersion` 保持 `"2.1.0"`、`contentVersion` 保持 `"2.1.0-stage.2"`），构建本机 ad-hoc 签名 Release（非 Apple Developer 证书签名、未公证、无 `get-task-allow`），走「先整份备份 app + Application Support + 旧 zip + `before.sqlite` 回退目录 → `ps` 核实 PID 退出旧正式版 → 替换并启动 → `mode=ro` 只读连接核对真实库」流程替换正式版，并普通推送 GitHub `git push origin main` 与 Gitee `git push gitee main:master`（远端分支为 `main` 与 `master`，不打 tag、不强推）。SL-7 的具体实测与未运行子项以 [验收报告](Test-Report.md) 为准。
- **本轮明确未实跑或受环境限制的子项（详见验收报告对应行）**：
  - 物理断网（拔网线/关 Wi-Fi）与物理拔掉麦克风未执行：以「仅本机」开关、`cannot_listen`/`cannot_speak` 软件偏好、模型权限关闭与单测覆盖替代验证；
  - VoiceOver 实际语音朗读未开启实听：仅核对 AX 标签、`accessibilityIdentifier` 与键盘焦点可达性；
  - 真实中文输入法手工组合态（`markedTextRange`）未用真实 IME 逐键敲击模拟：代码保留组合态回车不提交守卫，实机验证了 `Return` 插入换行不直接提交；
  - 真实跨自然日等待后重新打开未实跑：跨日/跨场景掌握门槛由单测 `testLongTermMasteryRequiresCrossDayAndCrossScenarioFormalReceipts` 验证；
  - G31 系统麦克风权限弹窗未触发「允许」（按安全红线不授予未批准权限，录音按钮 `stage.g31.record.start` 在 SL-6 新二进制复验中未点击；拒麦路径以 `cannot_speak` 文字替代与 SL-5 拒麦走查证据覆盖）；
  - 系统文件选择面板（`NSOpenPanel`）按隐私规则不截图、不记录面板内私人文件名，备份导出/恢复与损坏包拒绝由单测与 SL-5 隔离夹具证据覆盖；
  - **SL-7 整轮未运行 CUA 界面点击走查**：因 Qoder 运行环境 MCP 全部断开（`node_repl`/Computer Use 不可用），SL-7 的 UI 文案与窄栏品牌防折行改动（`RootView` `lineLimit(1).minimumScaleFactor(0.75)`、「从这里开始」toast 按真实新增略过数提示、起点弹窗与详情页提示统一）与清理后教材散文**未经 SL-7 新包实机界面截图复跑**，验证依据为单测（含新增 2 项回归测试）、离线脚本与静态全量审计；SL-6 已测的界面结果仅代表 SL-6 `2.1.0 (4)` 二进制。
  - 内容文本与窄栏品牌项的 SL-7 处置状态：讲义/解析/题干/选项中的内部 `Gxx` 代号、`Fxx`/`B0x` 批次代号、`audioId`/`audioScript`/`rubric` 字段名、11 个内部 slug 括号、G04 过时「缺包/扩展包归属」误导文案已在 **SL-7 源内容与 JSON 中清零**（含 5 道考「内置包 vs 扩展包归属」元问题的题目改造为真实英语题、G04 贬损选项清除、4 处学前预备范围/自指/场景表述修正），并固化进 `validator.py` 与 `StageLearningTests` 防回归；窄窗口 175 pt 侧栏 `EnglishOS` 品牌文字已加 `lineLimit(1).minimumScaleFactor(0.75)` 防折行（未做 CUA 截图复跑，列入后续 MCP 恢复后的目视确认项）。
