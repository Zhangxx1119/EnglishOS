# EnglishOS v1.2.2 · Qoder 开发与验收任务

基线 [cfd2873](https://github.com/Zhangxx1119/EnglishOS/commit/cfd28736f7ab900f18a4445f667545aeac8a9577) · 2026-12-22。请遵守 [AGENTS.md](../../../AGENTS.md)。本轮你负责首周客户端、测试、词典与离线资源集成。后续教材由内容侧独立维护，请勿重写第二周教材、生成批量词条或移动候选 ID。

## 先读再动手

- 读 [首周复核单](EnglishOS-v1.2.1-QA.md)、[六组评分回归数据](d7-cases.json)、[前版实测](../../v1.2.1/Vocabulary/Test-Report.md) 和 [遗留项](../../v1.2.1/Vocabulary/Pending-Issues.md)。代码行引用固定于 1f5285a，以符号名定位当前版本。
- cfd2873 已补做主界面走查和“继续听辨”文案修复。保留这些成果，优先补测下列路径。不要重复报告锁屏阻塞。工作区有改动时先看差异，勿覆盖。所有故障测试仅用临时数据根目录。
- 先用现有版本写失败测试，再分项修复。一个任务因系统权限或设备受阻时，继续其他独立任务。每项都保留失败与修复后的证据。

## 第一组 · 先保住反馈和进度的可信度

| 编号 | 实施范围 | 验收要求 |
|---|---|---|
| R1 | Week1Service.evaluateMessage 与口头文字反馈。用任务级结构化事实先校验数字、单位、截止时间、对象、否定和承诺，再做语义匹配 | 按 family 读取 JSON 的 24 条输入，逐条断言 expected。六条错事实均不得通过。新增“承诺汇报变成保证修好”、双重否定和数字同义写法。判分解释指出冲突字段。不得硬编码整句 |
| R2 | AppStore.week1SubmitTransfer 与 Week1Service.submitTransfer 分离录音存在、识别证据和手打文字 | 无可靠识别或人工核听时口语均 notEvaluated。无关录音加正确键入不可显示口语或整体通过。录音可回放，文字单列反馈，权限拒绝可继续。检查历史无证据的结果展示，保留原始作答 |
| R3 | week1StartTextPractice 在展示原文前持久化暴露记录，绑定 attemptId 及材料族，断点重进保留帮助 | 看原文不提交，返回再进及杀进程重启两条路径均不能刷出独立听力通过。写入失败时不暴露原文。新未见题不受污染 |
| R4 | submitListeningAttempt 将首周进度与作答和回执放进同一 GRDB 事务，或实现可验证的幂等恢复 | 对 week1_progress 注入写失败。检查进度、作答、统计、掌握、复习、回执无半成功，重试一次有效。异日序、异 family 拒绝，双击只记一次。保留显式跳过，但界面分开显示跳过和真实完成 |

[d7-cases.json](d7-cases.json) 是测试夹具。测试使用 scenarios 中的 family 查找当前真实复测题，逐一执行 cases。若教材版本已经改变，先核对任务语义。禁止将测试文件加入客户端、普通搜索或模型上下文。必要事实要分别定义口头和书面要求，不能要求简短消息复述全部口头确认。

## 第二组 · 词典和离线资源

1. 校对 WEEK1 与 VOCAB-CORE 的 17 个新义项，按稳定 ID 合并 IPA、词性、词形、搭配、例句及来源。先验 hear，再跑 17 项读回检查。保留 draft 和原审校状态，不把听辨题或 D7 答案放进词典。验证 update、work 的次义项独立，升级和回退不丢笔记、收藏和复习日。
2. 仅安装内置包时核对首周 35/60 单词发音与 60/60 例句。列出 25 个缺失词和来源包，提供资源中心补装路径。导入 B02–B08 与 B15 后验证 60/60、断网实播及摸底有效题数。不得把例句播放算成词头播放。补装失败保留旧包。若选择随包提供基础音频，需要先核对使用授权和 ID 冲突。
3. 补测真实麦克风允许、拒绝、失焦中断，D2–D6 各取一条新题，D7 六组逐题提交。验证资源中心导入、更新、回退以及旧档案恢复。若系统无法切换权限，记录未测分支。无需为本轮接入新的 ASR 或调用在线模型。

## 自测与交接

从项目根目录执行。ENGLISHOS_PACK_DIR 必须指向已准备好的九个 1.1.0 样包所在目录。

```bash
git status --short --branch
git log -1 --oneline
python3 -B Tools/vocabulary_tool.py validate-week1
(cd Docs/v1.2.1/Vocabulary && python3 -B -m unittest -v test_build)
python3 Tools/verify_curriculum.py --packs "${ENGLISHOS_PACK_DIR:?请指定九包目录}"
ENGLISHOS_PACK_DIR="$ENGLISHOS_PACK_DIR" swift test --package-path .
xcodebuild -project EnglishOS.xcodeproj -scheme EnglishOS -configuration Release -derivedDataPath "$(mktemp -d)" -destination 'platform=macOS' build
git diff --check
git diff --cached --check
```

上版 70 项 Swift 通过为参考基线。新增回归应单列，不能只报告旧用例。使用独立数据目录启动 Release，补录上述操作。将实施计划、进度、测试报告、变更与遗留项写入本目录，需迁移则附迁移和回滚说明。说明每项实测或未测、文件范围、提交和剩余风险。提交前同步检查远端保留教材侧变更，避免覆盖索引，不强推，不发布应用或改动真实学习库。
