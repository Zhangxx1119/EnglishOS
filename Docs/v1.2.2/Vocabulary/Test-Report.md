# EnglishOS v1.2.2 测试报告

- 日期：2026-12-22
- 基线：`175212a`（`cfd2873` 之后快进，保留教材侧并行提交）
- 环境：Mac arm64，macOS 27.2.1，Xcode 27.2，Swift 6.4.2
- 输入：`ENGLISHOS_PACK_DIR=/private/tmp/EnglishOS-Review-1.1.0/EnglishOS-Review-1.1.0/Packs`（B01–B08、B15 共九个 1.1.0 样包）；新词典 `VOCAB-CORE 1.2.2`（SHA-256 `0d08ba6f194be29454386f9d17bd7f74e693738e317b4b18286909d02ef25360`）
- 数据边界：所有故障注入/导入/恢复/UI 均在临时或隔离目录（`/tmp/eos-v122-ui-walk`）；真实个人库未打开或改写；未发布应用。

## 先写失败测试（修复前）

新增 `Week1V122Tests` 3 项首跑（`/tmp/v122-failing-tests.log`）：**3 项失败、11 处断言失败**：

- R1 24 条夹具中 6 条错事实均被旧相似度逻辑判为 `accepted`（room 15、Friday、12 点、Tuesday、10 分钟、Jo）；
- R2 仅录音 + 正确键入被旧逻辑判为 `oralStatus=accepted`、整体 `accepted`；
- R4 对 `week1_progress` 注入失败后旧实现仍提交成功，作答/统计/掌握度/复习留下半成功，且异 family/异日序未拒绝。

修复后全部转为通过，并补充证据链与边界测试。

## 命令与结果

| 检查 | 命令/方法 | 期望 | 实测 |
|---|---|---|---|
| 首周输入 | `python3 -B Tools/vocabulary_tool.py validate-week1` | 0 问题 | 通过，0 问题 |
| 编辑单测 | `(cd Docs/v1.2.1/Vocabulary && python3 -B -m unittest -v test_build)` | 5/5 | 通过 5/5（0.318s） |
| 九包课程检查 | `python3 Tools/verify_curriculum.py --packs "$ENGLISHOS_PACK_DIR"` | 9 包 SQLite/音频/内容通过 | 通过（B01 41 题、其余各 34 题，SQLite ok） |
| 词表基线 | `python3 Tools/vocabulary_tool.py validate --packs "$ENGLISHOS_PACK_DIR"` | 0 问题 | 通过，problemsCount=0 |
| 词典包重建 | `python3 Tools/vocabulary_tool.py build-dictionary-v122` | 生成 VOCAB-CORE 1.2.2，复用音频结果确定 | 通过；2,385,404 字节、292 词/292 义项/34 词形/17 搭配/17 句/17 例句/309 媒体/311 关键词；两次构建 SHA 一致 |
| 完整 Swift 测试 | `ENGLISHOS_PACK_DIR=… swift test --package-path .` | 81 项全过、无跳过 | **81 项通过，0 失败，0 跳过**（40 Core + 13 Week1 + 3 Catalog + 4 Import + 3 Migration + 7 Review + 11 Week1V122；九包真实导入与补装 60/60 用例实际执行） |
| Release 构建（QODER 命令） | `xcodebuild -project EnglishOS.xcodeproj -scheme EnglishOS -configuration Release -derivedDataPath "$(mktemp -d)" -destination 'platform=macOS' build` | BUILD SUCCEEDED | 通过；`/tmp/englishos-v122-release-final.OFC9ap/Build/Products/Release/EnglishOS.app`（34M universal，ad-hoc 沙盒签名） |
| 隔离 UI Release | 同源码 `CODE_SIGNING_ALLOWED=NO` Release + `ENGLISHOS_DATA_ROOT=/tmp/eos-v122-ui-walk`（沙盒签名版无法写 /tmp，故 UI 用非沙盒编译产物；真实库未触碰） | 隔离启动 | 通过；PID 63879/70410，资源、进度与录音全部落在临时目录；真实库 mtime 保持 Dec 19 |
| 差异检查 | `git diff --check` / `git diff --cached --check` | 无错误 | 通过（提交前执行） |

## 新增回归（11 项，单列）

| 用例 | 覆盖 | 结果 |
|---|---|---|
| `testR1D7CasesFixture24` | 读取 `d7-cases.json` 逐条执行 24 条 message 用例，断言 expected | 通过 24/24 |
| `testR1StructuredFactsConflictsAndOralFeedback` | 六条错事实未通过且解释指出冲突字段；承诺汇报变保证修好（finish/fix/guarantee）判 incorrect(commitment)；双重否定（won't forget / Not all users, only new users）通过；数字同义写法通过；by vs after 判 incorrect(deadline)；六组口头参考句通过，改错房间/时长/接收人/状态判 incorrect，缺区分 40 判 pending | 通过 |
| `testR2RecordingPresenceAndTypedTextNeverGrantOralPass` | 录音存在 + 正确 oral/message：oralMatch accepted、message accepted，但 oralStatus/classification 必须 notEvaluated | 通过 |
| `testR2EvidenceBindingAndHistoricalResultDisplay` | attemptId 不符 / 录音版本 0 / 人工修改 → 口语未评估；绑定正确的可靠证据才可评估通过；只录音不打字全未评估；历史旧 detail_json（accepted + recordingAvailable）回显未评估且保留原 oral/message | 通过 |
| `testR3TextExposurePersistsAndBlocksIndependentEvidence` | 暴露后返回重进、关闭重开引擎再提交 → assisted 非独立；暴露写入触发器失败不暴露且不改作答；未暴露新题仍 independent；暴露不改听辨完成/跳过计数 | 通过 |
| `testR4ListeningSubmitAtomicWithProgress` | `week1_progress` 注入失败 → 作答/统计/掌握/复习/进度全回滚；重试成功一次；重复提交幂等；异 family/异日序拒绝且不落库 | 通过 |
| `testR4SkipStaysDistinctFromFullyDone` | 1 条完成 + 19 条跳过：completed=true、fullyDone=false、listeningDone=1、skipped=19；错误日序开始被拒绝 | 通过 |
| `testDictionarySyncSeventeenNewWordsAndLegacyIsolation` | 先验 hear（pos/ipa/enGloss/forms/phrases/examples/reviewStatus/source/audio）；17 新词逐项读回；词典包无听辨/复测/对话泄露及来源；update/work 次义项独立 | 通过 |
| `testDictionaryUpgradeAndRollbackPreserveUserData` | 旧 1.2.0 合成词典 → 安装 1.2.2 → 回退 1.2.0；收藏/笔记/复习到期日保持不变 | 通过 |
| `testWeek1AudioCoverageBuiltinOnly` | 词头 35/60、例句 60/60 分开计数；缺 25 词按 B02(5)/B03(1)/B04(2)/B07(7)/B08(7)/B15(3) 分组；V0002 例句可用不抵扣词头；离线项 optional 且不报 warning | 通过 |
| `testWeek1AudioCoverageWithNinePacks` | 导入九个 1.1.0 包后 60/60+60/60、所有词头/例句文件 URL 可读、离线项 ready、摸底 12 题均有可播音频；损坏包补装失败保留原激活包与覆盖 | 通过（设置 ENGLISHOS_PACK_DIR 实际执行） |

旧用例更新：词典版本断言 1.2.0→1.2.2；既有 D7 用例期望按 R2 改为口语/整体未评估；其余 70 项旧基线全部保持通过。

## 隔离 Release 界面与权限实测

| 项目 | 操作与输入 | 预期 | 实测 | 结果 |
|---|---|---|---|---|
| 仅内置资源覆盖 | 启动隔离 Release → 资源中心 | 显示 35/60 词头、60/60 例句、25 词来源分组与补装入口 | 检查清单显示“词头 35/60 · 例句 60/60（分别计数）”；资源卡列 B02 5、B03 1、B04 2、B07 7、B08 7、B15 3 词及“导入本地资源包补装”按钮；VOCAB-CORE 显示 1.2.2 | 通过 |
| 资源中心导入/更新 | 点击补装入口 → 系统文件面板 Cmd+Shift+G 到九包目录 → Cmd+A 选 9 项 → 打开 | 安装 B02–B08/B15 并更新 B01，覆盖 60/60 | 面板显示“9 个项目 · 9 份文稿”；提示“已安装并激活 B01 第 2 代、B02…B15 第 1 代”；B01 变为 1.1.0 第 2 代、出现 1.0.0“回退到此版本”；覆盖 60/60 词头与 60/60 例句 | 通过 |
| 资源中心回退 | 点击 B01 1.0.0“回退到此版本” | 回到上一完整代，保留个人进度/覆盖 | 提示“已回退到 1.0.0”；B01 1.0.0 当前活动、1.1.0 成为上一代可回退；覆盖保持 60/60+60/60 | 通过 |
| 补装后词头实播 | D1 卡片点 V0002（repeat）示范 | 不再报缺 B02，能播放 | 无缺失提示弹窗，音频播放启动无错误（仅本机模式开启；未做声学听审） | 通过（点击/无错误）；声学未核听 |
| 麦克风拒绝 | 开始跟读录音 → 系统弹窗“不允许” | 提示改用文字，口语未评估，流程不阻塞 | 显示“未获得麦克风权限：可改用文字回答，口语记为未评估。”，控件仍可继续文字练习 | 通过 |
| 麦克风允许 | `tccutil reset` 后再次点击录音 → 系统弹窗“允许” | 开始录音并显示计时 | 显示“停止录音 0:05”真实录制 | 通过 |
| 失焦中断/回放 | 录音中切到 Finder 再返回；点回放；删除录音 | 自动中断保留已录部分，可回放/重录 | 显示“录音被中断，已保留已录部分，可回放或重录”；回放按钮变为“停止回放”；删除后恢复“开始跟读录音”。测试后已重置 TCC 授权 | 通过 |
| D2–D6 各一条新听辨 | 隔离库预置 D1 全跳过、D2–D6 各 19 跳过留首条；UI 依次进入 D2–D6 播放→选正确→提交→返回 | 每天一条新题可完成、反馈含混淆项、次日解锁 | D2 确认送货地址、D3 提议午餐后开始、D4 地图有问题、D5 日志中有两次尝试、D6 把收据发给 Kim 均正确反馈；进度 1/20 完成 + 19 跳过；D7 最终显示“6 组未见题” | 通过（进度夹具预置） |
| D7 六组逐题提交 | 正式复测 6 组逐组播放、填入口头确认+短消息并提交；第 1 组真实录音+键入，其余仅键入 | 6 组均未见；无可靠识别时口语/整体未评估；文字反馈单列；交卷后显示反馈 | 第 1 组含录音与正确键入，显示“未评估 · 正式复测 · 未见题；口语：未评估（文字反馈：通过）· 短消息：通过”，并展示口语/短消息事实判定（语义匹配 1.00）；6 组结果均 notEvaluated；结束后“未见 0/6 · 已提交 6”，再次进入降为练习 | 通过 |
| R3 看原文返回重进 | D3 取消一条跳过进度，未播音频点“改用文字替代练习”显示原句 → 保留断点返回 → 继续听辨 | 写入暴露后再显示；返回重进保留文字模式/帮助，不能产生独立证据 | 首次显示“文字替代练习…I'll finish the slides tonight.”；返回重进直接恢复文字替代模式与原句；提交显示“文字练习选错（未评估）…不计入听力证据”；隔离 DB：`listening_exposure/revealed`、尝试 `help_json` 含 `text_revealed`、`help_used=1`、未生成独立听力掌握度 | 通过 |
| 旧档案恢复 | XCTest 临时档案验证 v2 旧备份迁移恢复、v4 备份恢复与清空 | 保留原记录/旧数据可用 | `VocabularyMigrationTests` 3 项通过（v2→v4 升级、v2 备份迁移恢复、v4 备份/恢复/清空） | 通过（核心测试）；未通过 UI 文件面板重放旧备份 |
| 跳过与真实完成显示 | 查看 D1–D6 进度与总览 | 不把跳过显示为达标 | 总览显示“已练完 0/6 · 已处理 6/6（含跳过）”；行状态“已处理（跳过 20/19）”；听辨区“完成 X · 跳过 Y / 20” | 通过 |

## 未测 / 边界

1. 210 条首周配音、292 词音、17 条例句音未人工听审/授权复核；词头“实播”仅验证无错误弹窗与文件可读，未做声学确认或真实断网抓包。
2. 真实 ASR/人工核听证据链未接入 UI；`Week1OralEvidence` 仅在核心单测中验证绑定/版本/人工修改规则。
3. 物理媒体损坏导致的运行时音频失败弹窗/修复按钮未在 UI 触发（核心测试覆盖缺包保留草稿、离线检查与补齐后 60/60）。
4. 系统麦克风授权状态测试后已重置为未决定；`tccutil` 仅验证本机 `com.xuexin.EnglishOS`。
5. 旧 v2 备份恢复经 XCTest 验证，未通过 UI 备份文件面板重放；9 包导入通过系统文件面板实际执行。
6. 真实个人学习库未打开或迁移；未发布/覆盖应用安装包。
