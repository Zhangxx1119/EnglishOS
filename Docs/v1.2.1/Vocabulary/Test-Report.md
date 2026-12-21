# 首周资料验证和客户端复测表

2026-12-21 · 资料基线 0cc362f · 本次仅验证教材数据和临时 SQLite 编辑流程。

## 本轮实测

| 检查 | 方法 | 结果 |
|---|---|---|
| 数据完整性 | python3 build.py，外键和 SQLite integrity_check | 通过。5,000 候选，502 义项，502 条待复核记录，3,000 词缺中文简义 |
| 主卡和形态 | 主义项绑定、词性与适用词形数量、参考句目标词、IPA 格式 | 通过。60 张卡，122 条带类别的词形记录，6 天各 10 张 |
| 任务 | 校验 24 句对话、每个主义项两条不同 ID 的听辨、6 组 D7 任务和配音文本去重 | 通过。120 条听辨、6 组复测，210 条配音清单。仅验证结构与规范化文本，语义独立性待审 |
| 查询与导出 | 在新目录生成 SQLite 和 3 个 CSV，执行数据库说明的四条 SQL | 通过。首周内置音频关联 35/60。默认摸底缺 repeat、slowly、scope、error、price。缺听辨对的义项为 0 |
| 异常测试 | python3 -B -m unittest -v test_build | 5/5 通过。包括范围及草稿审核约束、错误义项、缺题、重复脚本、拒绝覆盖已有目录 |

仓库旧报告记录过 57 项 XCTest 与 Release 编译通过。本轮没有运行 Swift、Xcode、真实模型、麦克风或系统播放测试。没有制作新媒体、构建正式包或改动两个应用数据库。语音、版权、教学难度、最终 UI 与下表均待后续验证。

## Qoder 必须补录的证据

每行填写设备、系统、构建版本、输入包版本、操作、实测、结论和证据路径。若被阻塞保留复现信息，不能用上轮结果替代。

| PRD | 输入与预期行为 | 本轮状态 |
|---|---|---|
| W01、W16 | 首装、断网、拒绝麦克风、缺包、损坏媒体。未播放不计听力，齐包后 60/60 示范可播、12/12 摸底可听，纯词典不增加课程和正式题 | 待测 |
| W02、W14 | 看懂但听错后推荐听辨。4 次有效加 2 次自评只报次数，不报小样本比例。首答正确不等于稳定掌握 | 待测 |
| W03、W04 | update 两来源同义收藏合并，work 两词性分开。重启后仍定位原义项 | 待测 |
| W05、W06 | 中英、词形、短语命中。任务列表与继续卡不泄题，查词后回原输入，帮助留痕。未见材料不进入搜索 | 待测 |
| W07 | 同日换声线不晋级。跨日新情境才推进。无新材料显示待补，检查 3→7→14→30 天 | 待测 |
| W08 | 日预算 60 分钟，自动复习已用 13，当前可用 5。新增自动复习不超过 2 分钟，合计任务不超过 5 分钟 | 待测 |
| W09 | 双击提交、事务中断、回执前崩溃重试，保留原题与提示，只有一条有效记录和一次调度 | 待测 |
| W10、W11、W18 | 取消录音后手改，不接收迟到识别。能区分“报告进展”和“完成”。沟通成功与指定词使用分判 | 待测 |
| W12、W13 | 空间不足、错 ID、低版本、升级回退、旧备份恢复。用户笔记、原日期和旧义项证据保持不变 | 待测 |
| W15 | 本机模式用正常、缺失、异常模型。无远程请求与自动下载，回退仍能学习。在线验证另需已启用与预算 | 待测 |
| W17 | 真实 5,000 词可查样库关闭 FTS，记录机型、系统、混合查询命中和预热后 100 次精确查询 P95，目标 ≤200 ms。候选清单不能替代完整查询库 | 待测 |
| 首周完整路径 | D1 中断重进、D2–D6 跨日、D7 六组未见题。确认材料与答案隔离，可回听、拒权可替代。使用正式目标构建的隔离副本复测 | 待测 |

---

## Qoder 接手实施与验证证据（2026-12-21）

基线未改动，以下为 v1.2.1 本轮新增证据。设备：Mac arm64（macOS 27.2.1，Darwin 27.2.0，Xcode 27.2，Swift 6.4.2）。输入包：`StarterPack.eospack` B01 1.0.0、`VocabularyCore.eospack` VOCAB-CORE 1.2.0、`Week1.eospack` WEEK1 1.2.1（SHA-256 `13c942c48ad760d53231d8e84080935029761f8508b1627b09a9f253054ed13f`）。测试档案全部位于临时目录或 `/tmp/eos-v121-qa-*`，真实个人库未被打开或改写。

### 命令与构建

| 检查 | 命令/方法 | 期望 | 实测 |
|---|---|---|---|
| 编辑基线与异常 | `python3 Docs/v1.2.1/Vocabulary/build.py`；`python3 -B -m unittest -v test_build` | 固定数量/外键/完整性；5 项单测通过 | 通过。5000 候选、502 基线、60 卡、122 词形、120 听辨、6 复测、210 配音、35/60 内置音频、缺 5 诊断词；5/5 通过 |
| 首周输入校验 | `python3 Tools/vocabulary_tool.py validate-week1` | 0 问题；60 卡/17 新词/122 词形/210 配音 | 通过，0 问题 |
| 首周包生成 | `python3 Tools/vocabulary_tool.py build-week1` | 生成 WEEK1 1.2.1 与 210 条缓存音频 | 通过；2,771,323 字节，211 清单文件（content + 210 media） |
| 九包课程验证 | `python3 Tools/verify_curriculum.py --packs /private/tmp/EnglishOS-Review-1.1.0/EnglishOS-Review-1.1.0/Packs` | 9 包内容/SQLite/音频检查通过 | 通过（修正校验器对新增默认列的显式列插入后）：B01 41 题、其余 8 包各 34 题，SQLite ok |
| 词汇清单核对 | `python3 Tools/vocabulary_tool.py validate --packs …/Packs` | 0 问题，208 旧词头/210 旧义项映射完整 | 通过，problemsCount=0 |
| 完整 Swift 测试 | `ENGLISHOS_PACK_DIR=…/Packs swift test --package-path .` | 全量通过，无跳过 | **70 项通过，0 失败，0 跳过**（40 Core + 13 P0/Week1 + 3 Catalog + 4 Import + 3 Migration + 7 Review）；真实九包导入用例实际执行 |
| Release 构建 | `xcodebuild -project EnglishOS.xcodeproj -scheme EnglishOS -configuration Release -derivedDataPath "$TMP" -destination 'platform=macOS,arch=arm64' ARCHS=arm64 -disableAutomaticPackageResolution -skipPackageUpdates CODE_SIGNING_ALLOWED=NO build` | BUILD SUCCEEDED，产物含 Week1.eospack | 通过；产物 `/tmp/englishos-v121-release.bokr6E/Build/Products/Release/EnglishOS.app`（17 MB 可执行，Resources 含 StarterPack/VocabularyCore/Week1/catalog） |
| 隔离档案启动 | `ENGLISHOS_DATA_ROOT=/tmp/eos-v121-qa-direct` 启动 Release 可执行文件，随后只读检查临时 DB | 正常初始化 schema v4 与 3 个内置包；不触碰真实库 | 通过。`/tmp/eos-v121-qa-direct/database/english_user.db`：schema 4，迁移 v1–v4，激活 B01 1.0.0、VOCAB-CORE 1.2.0、WEEK1 1.2.1；随后已结束隔离进程 |
| 差异检查 | `git diff --check` / `git diff --cached --check` | 无空白错误 | 通过（提交前执行） |

### 验收编号逐项

| PRD | 验证方式与实测 | 结果 | 证据路径/测试 |
|---|---|---|---|
| A1 / W01、W16 | 仅两个内置包时 12 词按 6/3/2/1 全部有可播音频且不含 repeat/slowly/scope/error/price；未播音频听辨不计入、阅读 12 题可继续，结果保留有效题数且旧 JSON 可解码；UI 未播放禁用选项/弹出“跳过听辨”按钮 | 核心通过；UI 未交互验证 | `testA1DiagnosisOnlyUsesPlayableItemsAndReportsEffectiveCounts`；`VocabularyService.diagnosisSession/recordDiagnosis`、`VocabularyStudyView`、`AppStore` |
| A2 / W05、W06 | 60 条教学例句在 `sentence` 表且可查（`I can't hear you clearly` 命中 `w1.ex.m.v0004.1`）；听辨/复测/对话脚本和中文答案在普通 `lookup` 无命中；`PackBuilder` 拒绝听辨脚本进入 `sentence` 或缺失音频；任务行/继续卡/拼写/搭配隐藏答案，查词写帮助事件 | 核心与内容校验通过；UI 静态代码核对，未交互走查 | `testA2TaskInputsHiddenFromSearchInGeneratedContent`、`testWeek1PackContentSearchIsolationAndLegacyDependencies`、`PackBuilder.validateWeek1` |
| A3 / W09 | 保存选择+输入+提示后重进恢复原 attemptId、选项顺序、输入、hint/help、prompt/content 版本；同义项识别与拼写两份草稿并存；删除听辨音频模拟缺包时抛错但原草稿仍在；Week1 听辨/复测草稿同样恢复 | 通过 | `testA3DraftRestoresAndDoesNotDeleteOtherAbilityDrafts`、`testA3MissingPackKeepsOriginalDraft` |
| A4 / W09 | 触发器注入复习写入失败后，attempt 仍未提交、daily_statistics/knowledge_mastery/review_task 全部回滚；正常提交一次后统计=1；重复提交返回原分类/答案/到期且不重复计数；听力未播放抛 `audioNotPlayed` 不改记录 | 通过 | `testA4SubmitIsSingleTransactionAndIdempotent` |
| A5 / W10、W11、W18 | 首次独立→`initial_independent` 3 天；次日不同情境再次独立→`independent` 7 天；成长/计划/概览分列初次独立 1/稳定 0 → 0/1；辅助计入有效分母但非独立；口语自评只记未评估且不生成掌握度；推荐读懂未听→听辨 | 通过 | `testA5InitialStableAssistedAndNotEvaluatedStaySeparate` |
| A2 帮助/隔离（补充） | V0004 可查、听辨 `w1.v0004.a/b` 不可搜；V0002 无 B02 时词音频不可用且提示包 B02、例句音频可用；V0030 `m.update.1` 与 `m.update.2` 分列，动词词性修订生效；首周离线检查 `week1=ready` 且无警告 | 通过 | `testWeek1PackContentSearchIsolationAndLegacyDependencies` |
| D1–D6 学习流 | 6 天各 20 条听辨/10 卡，D1 解锁仅 1→按完成记录逐日解锁；仅打开/取断点不推进；音频未播不可提交；草稿恢复；答后反馈含混淆项；来源族 `w1.v0001.a/b` 跨日独立推进到稳定 7 天；其余跳过解锁 D2；文字替代写 `not_evaluated`、不建听力掌握度 | 核心通过；交互式 UI 阻塞 | `testWeek1DaysUnlockByMaterialAndListeningDraftFlow`、`testWeek1Day7LockedUntilSixDaysCompleted` |
| D7 综合复测 | 完成 D1–D6 解锁；未完成前六天时不可开（`dayLocked(7)`）；6 组未见+音频齐全为正式会话，草稿恢复；语义等价消息通过、反例句拒绝、缺信息句待确认；录音条件打字/跳过口语→`oralStatus=notEvaluated` 且整体未评估（不能以写作替代）；重复提交幂等；6 组用过后新会话降练习且 `isUnseen=false`；预先预览 1 组后 formalAvailable=false 并降练习 | 核心通过；交互式 UI 阻塞 | `testWeek1Day7FormalEvaluationPracticeAndResume`、`testWeek1PreviewInvalidatesFormalRetest` |
| W08 预算 | 5 条自动词汇复习=15 分钟用满 `min(15,60/2)` → 自动词义到期被推迟、手动加练仍显示；删除 1 条后剩余 3 分钟且可用受当日剩余/本次 5 分钟约束；4 条→可用 3、自动到期恢复显示 | 通过（核心预算公式与调度） | `testSharedAutoReviewBudgetDeductsVocabularyAndCapsScheduling` |
| W12、W13 包更新/恢复 | 合成词典包：同版异内容冲突保留旧包；降级拒绝；同版同内容幂等；更新/回退后收藏、笔记、到期日不变；启动时本机较新不降级、同版异内容给可见警告、新版本才升级；v2 旧备份恢复升级到 v4、v4 备份恢复与清空通过 | 通过 | `testPackVersionGuardAndDictionaryUpdatePreservesUserData`、`VocabularyMigrationTests` 3 项、`testWordbookBackupRestoreAndClear` |
| 首周完整路径（交互） | 隔离 Release 启动初始化成功；但 macOS 会话处于锁定状态，`screencapture` 无法取屏，Computer Use 返回 `Locked Use is disabled (featureDisabled)`，System Events 读到 0 个窗口，无法点击验证新 UI 的对话先音频、卡片跟读/缺包提示、听辨门禁、D7 交互与资源中心显示 | **阻塞/未验证** | 恢复条件：解锁 Mac 并在 Qoder 设置启用 Computer Use 后按本表复测；不得以核心测试代替 UI 验收 |
| 录音权限/失焦清理 | 复用 Recorder/回放/失焦停录逻辑；Week1 记录权限拒绝提示与断点保留；未在真实锁定会话中触发系统麦克风弹窗 | 部分验证（代码+核心），权限弹窗未验证 | `AppStore`、`AppStore+Sessions`；需解锁后补测拒绝/授权 |
| W15/W17 | 本轮无模型请求；离线讲解由卡片本地材料提供，AI 教师仍走既有离线回退；未执行关闭 FTS 的 5000 词 P95 基准 | 未验证（沿用 v1.2.0 未完成项） | 见 `Pending-Issues.md` |

### 未完成/未验证边界

1. 交互式 UI 走查因屏幕锁定与 Computer Use 关闭而阻塞；Release 构建与隔离数据层启动已验证，但不能记作 UI 通过。
2. 未运行真实 ASR、发音评分、在线模型或人工听感/授权审校；D7 语义评估为规则匹配，复杂表达可能落入待确认。
3. 未完成 9 包真实 UI 导入操作（真实导入由 XCTest `testAdditionalPacksThroughProductionImporter` 在临时档案执行并通过）。
4. 数据库变更的迁移/回退证据：在临时库验证 v2/v3→v4 升级、v4 备份恢复、v2 备份迁移恢复、清空后无残留；真实库未执行升级。
