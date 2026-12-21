# Qoder 开发接手说明

## 可复制的任务

> 请按仓库 AGENTS.md 和 Docs/v1.2.1/Vocabulary/QODER.md 开发单词模块的 P0 与 M1。先核实分支和基线，跑资料校验，逐项复现再修。使用本轮 60 张卡、6 天对话、120 条听辨脚本和 D7 六组新场景，保留 v1.2.0 的稳定 ID。先在隔离档案跑通 D1，再扩至全周。未审内容只做开发预览，不把答案导入普通词典。不要直接改真实学习库，不批量改写五千词，不替我发布。按验收表记录结果，汇报已完成项、阻塞和下一批建议。

## 0. 先取得正确上下文

在 Mac 项目 EnglishOS 根目录执行。先按 [AGENTS.md](../../../AGENTS.md) 检查本地修改、分支与上游。工作区有改动或历史分叉时先看差异，保留用户工作。确认当前分支为跟踪 origin/main 的 main 且可快进时使用 git pull --ff-only。

```bash
git status --short --branch
git log -1 --oneline
D=Docs/v1.2.1/Vocabulary
python3 "$D/build.py"
(cd "$D" && python3 -B -m unittest -v test_build)
OUT="$(mktemp -d)/editorial"
python3 "$D/build.py" --out "$OUT"
sqlite3 "$OUT/editorial.sqlite" 'SELECT day,lemma,mid FROM teaching WHERE day=1 ORDER BY rank'
```

1. 先读 [本轮概览](README.md)、[数据库说明](Database-Design.md)、[验收表](Test-Report.md)。再对照 [旧版 PRD](../../v1.2.0/Vocabulary/EnglishOS-Vocabulary-PRD-v1.0.md) 的 W01–W18 与 [上轮遗留](../../v1.2.0/Vocabulary/Pending-Issues.md)。本轮补充验收缺口，保留此前确认的功能。
2. 对照 [首周教材](Week-1.md) 了解学习动作。程序以 data 目录和旧版 JSON 为输入。不要从 Markdown 抓取表格，不能把 editorial.sqlite 当作生产课包。编辑数据含未见题明文，禁止整个目录加入 App Resources。
3. 基线读数应为 5,000 候选、502 义项、60 卡、120 听辨、6 复测、210 条待配音文本。从全新档案录一次“摸底 → D1 → 查词 → 退出 → 继续 → 提交 → 复习”。若本地已修复某项，保留证据并跳过重复开发。

## 1. P0 先修数据可信度

| 编号 | 复现与入口 | 实现要求 |
|---|---|---|
| A1 | 仅安装两个内置包。查看 VocabularyService.diagnosisSession、VocabularyStudyView 和 AppStore.vocabularyDiagnosisSelectOption | 按 6/3/2/1 领域比例从真实可播项补位。音频未播或播放失败不记录听辨正误，显示实际有效题数。保障阅读可继续 |
| A2 | 从 VocabularyView 的任务行和继续卡进入拼写或听辨 | 区分教学预览和独立检查。检查前隐藏会泄题的英文、释义、音标等。查词与帮助留痕，普通搜索不可查到未见脚本、选项和答案 |
| A3 | 看提示后输一半，退出重开。追踪 AppStore.startVocabularyTask 与 VocabularyService.startAttempt | 按原 attemptId 恢复输入、题目版本、选项、提示与材料族。不要删除同义项其他能力的草稿。缺包保留原断点 |
| A4 | 同步双击、写入中断、提交后立即退出。检查 VocabularyService.submitAttempt | 条件更新、证据、统计、复习和回执在同一事务。失败可重试，重复提交不多记一次 |
| A5 | 认读首次正确，听力错误，口语自评。对照计划、成长报告和推荐 | 初次独立、稳定通过、未评估分列。草稿仅记练习。有效首答用帮助时按 PRD 保留分母，不计独立通过 |

每项先加回归测试。A1、A2 通过后，使用 D1 的 repeat 验证断网播放和求助。A3、A4、A5 通过后检查跨日推荐和调度，再进行批量内容接入。

## 2. M1 从一个词做通到七天

1. **先做 V0004**。查 teaching、inflection、listening 和 narration 四处数据，核对 hear → w.v0004 → m.v0004.1。按 [转换合同](Database-Design.md) 扩充 Tools/vocabulary_tool.py 的版本化输入，保留旧校验。用开发预览包验证例句确实可查，听辨脚本查不到。再做 V0002 的旧包依赖和 V0030 的多义词隔离。
2. **再做 D1**。断网并拒绝麦克风。开场只播放对话，点提示才显示全文。每个词可听示范、查义项和跟读。处理听辨时只出音频和乱序中文选项，提示语可用“这句话表达了什么？”。提交后解释混淆点。练习任务允许文字替代并记录未评估。配音故障先给出可修复选项。制作音频的细节见 [内容规范](Content-Plan.md)。
3. **扩充 D2–D6**。每日最多十词，按已完成材料记录日序，支持跳过、五分钟断点和分时段继续。使用真实来源族参与 ReviewScheduler。课程与词汇统一在 LearningService 预算内调度。应用侧不得根据打开次数自动升到下一天。
4. **D7 专项**。不新增词。每题先播 audioText，只展示 prompt。记录口头确认和短消息。在反馈阶段对照 must、oral、message、reject 和 why。允许语义等价，歧义进入待确认。未评估的口语不能用写作替代。若题目已预览或使用过，不再算未见题，材料不足时回到练习。
5. **权限与更新**。复用课堂录音、回放和失焦清理能力。迟到的识别结果须匹配原作答和会话代次。仅本机模式不外发。未安装模型时离线讲解可用。资源中心显示包类型、版本、依赖、缺失、更新、回退和卸载影响。词典更新后旧笔记与到期日不变。
6. **进入 M2 的条件**。在隔离用户档案通过第一周验收，附每张卡的缺项及人工复核证据。M2 首批取 candidate.batch 为 M2-01 的 50 词。未审内容不入正式包，500 词之外的候选本轮不改写。

## 3. Mac 验证与回报

先按仓库 README 准备九包目录，确认其中包含 B01–B08 与 B15。若放在其他位置，请将下面环境变量指向真实目录。

```bash
export ENGLISHOS_PACK_DIR="$PWD/Tools/out"
python3 Tools/verify_curriculum.py --packs "$ENGLISHOS_PACK_DIR"
python3 Tools/vocabulary_tool.py validate --packs "$ENGLISHOS_PACK_DIR"
swift test --package-path .
xcodebuild -project EnglishOS.xcodeproj -scheme EnglishOS -configuration Release \
  -derivedDataPath "$(mktemp -d)" -destination 'platform=macOS' build
git diff --check
git diff --cached --check
git status --short
```

记录真实导入测试的执行与跳过数，使用独立 bundle ID 和独立数据目录走查 UI。若 Gatekeeper、签名、麦克风、模型或声音不可用，明确列出阻塞与恢复条件，再继续其他验证。严禁用测试替身冒充真人语音、模型或实际 Mac 验收。

在本迭代目录维护 Development-Plan、Development-Progress、Test-Report、ChangeLog 和 Pending-Issues。沿用编号报告“基线 → 修复文件 → 测试命令 → 期望与实测 → 未完成原因”。数据库变化补充迁移方案和回退证据。未经额外指令不要发布应用或改动用户现有安装。
