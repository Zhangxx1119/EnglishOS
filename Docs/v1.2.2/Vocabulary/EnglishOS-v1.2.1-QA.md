# EnglishOS v1.2.1 复核单 · 首周试用前的四项修正

2026-12-21 · [GitHub main 1f5285a](https://github.com/Zhangxx1119/EnglishOS/commit/1f5285a5c462a735316d6611009f0b741a8b8070) · 对比 4c1da52。下文包含复测答案，仅供开发与测试。读过答案的学习者应换用新材料做正式复测。

## 给 Qoder 的任务

> 按 AGENTS.md 检查当前分支，核对 1f5285a 后的差异。只处理下面四项，先加失败回归，再改实现。保留用户数据，用临时档案和隔离的 macOS 构建验证。严禁把手打文字当独立口语证据，禁止把整套测试反例硬编码成黑名单。逐项记录复现、修正、结果及未测原因，更新 Docs/v1.2.1/Vocabulary 的测试报告和遗留清单。先完成此轮验收，再扩大教材范围。

## 1. D7 短消息的关键事实被词汇相似度掩盖

[Week1Service.swift 的打分逻辑](https://github.com/Zhangxx1119/EnglishOS/blob/1f5285a5c462a735316d6611009f0b741a8b8070/Sources/EnglishOSCore/Week1Service.swift#L697-L800) 将规范化后的词集合与参考答案和反例比较。只要相似度和召回率达到阈值，并且没有触发特定否定或反例判断，就可能判定 accepted。必达事实没有独立否决权。

以下以仓库 data/transfer.json 的 message 为基准，每行只替换表内一个词，其余不变。用 Python 依照 Swift 规则复算全部为 accepted。这里报告的是短消息分项，未在 Mac 上执行 Swift 测试。

| family | 原词 → 修改 | 错误 | 复算 F1 |
|---|---|---|---:|
| w1.transfer.1 | fourteen → fifteen | 房间号 14 变 15 | 0.75 |
| w1.transfer.2 | Thursday → Friday | 周四交付推迟到周五 | 0.91 |
| w1.transfer.3 | eleven → twelve | 最迟 11 点改成 12 点 | 0.88 |
| w1.transfer.4 | Monday → Tuesday | 故障开始日期错误 | 0.91 |
| w1.transfer.5 | twenty → ten | 观察时长从 20 分钟减到 10 分钟 | 0.91 |
| w1.transfer.6 | Mia → Jo | 消息发错人 | 0.92 |

**修复建议**　为每个版本化任务增加结构化必达条件，区分口头确认与书面消息需要表达的事实。先核对数字及单位、日期时间、接收人、否定范围、先后顺序和承诺类型。明确矛盾判 incorrect，缺证据或歧义判 pending。只对已经满足必要事实的答案使用相似度辅助判断。保留规则解释。

**验收**　在 Week1Tests 内直接调用 evaluateMessage，覆盖原始参考、上述六条反例、等价改写、缺失条件和显式反例。错误句不得 accepted。能区分 14 与 40、by 与 after、发进度与承诺修复。测试同时覆盖 oral 文本反馈。记录分类与理由。

## 2. 录音文件存在不等于口语内容正确

[输入框](https://github.com/Zhangxx1119/EnglishOS/blob/1f5285a5c462a735316d6611009f0b741a8b8070/App/Week1View.swift#L853-L865) 允许手输口头确认。[提交入口](https://github.com/Zhangxx1119/EnglishOS/blob/1f5285a5c462a735316d6611009f0b741a8b8070/App/AppStore.swift#L1813-L1822) 仅检查录音 URL 是否存在。[核心服务](https://github.com/Zhangxx1119/EnglishOS/blob/1f5285a5c462a735316d6611009f0b741a8b8070/Sources/EnglishOSCore/Week1Service.swift#L602-L649) 据此把口头文本匹配结果作为 oralStatus。该判断没有验证录音里说了什么。

**复现**　播完 D7 题目，录一句无关的话，在口头确认和短消息框分别输入正确参考句。再试只录音不打字。检查口语状态、文字反馈和综合结果。

**验收**　没有可靠语音识别或人工核听证据时，所有录音与手工录入组合均为口语未评估，文本反馈单列，综合不能判口语通过。保留回放。后续识别结果应绑定本题 attemptId、录音版本和回答来源，人工修改后失去独立口语资格。

## 3. 听力切换成文字再返回会丢失帮助痕迹

[文字替代入口](https://github.com/Zhangxx1119/EnglishOS/blob/1f5285a5c462a735316d6611009f0b741a8b8070/App/AppStore.swift#L1688-L1695) 只改变内存内的 textPracticeMode。离开后清空会话，[重入时](https://github.com/Zhangxx1119/EnglishOS/blob/1f5285a5c462a735316d6611009f0b741a8b8070/App/AppStore.swift#L1585-L1599) 使用默认模式重新包装原题。提交原题时帮助状态决定能否记 independent。

**复现**　首周听辨未播放时点击“改用文字替代练习”，看到英文原文后不提交，点击“保留断点返回”。继续原题，播放并选对。重复一次，中途改为退出应用后重开。

**验收**　展示原文前把暴露事件持久化到作答和材料记录中。返回时保留文字模式，或将原题永久降为辅助练习。看过原文的同一材料不能产生独立听力证据。真正需要独立检查时换未见材料。测试写入失败时不提前展示原文。

## 4. 首周进度与作答提交仍分两步写入

[submitListeningAttempt](https://github.com/Zhangxx1119/EnglishOS/blob/1f5285a5c462a735316d6611009f0b741a8b8070/Sources/EnglishOSCore/Week1Service.swift#L385-L389) 先提交通用作答，再独立调用 recordListeningDone。后者使用 try?。若第二步失败，计分与调度可能已成功，但断点仍指向旧题。通用作答事务已改进，这个风险位于其外层。

**复现**　仅在临时档案内，对 week1_progress 的听辨写入注入失败。提交一次，模拟重启并查询 vocabulary_attempt、daily_statistics、knowledge_mastery、review_task、week1_progress 与回执。另测传入错误日期序号或不匹配的 family。

**验收**　优先让首周进度与作答共用 GRDB 写事务，从已绑定的作答和材料推导 day、family。也可实现可验证的幂等恢复流程。写入失败不得显示成功。重试、双击和中断恢复后仅有一次计分、一次调度、一个正确断点。

## 验收边界

- 本次从 GitHub 获取了 36 个变更文件。校验 WEEK1 的 211 个清单文件、210 个脚本文本和音频关联。210 段 m4a 全部可解码且解码结果互异。脚本文字与清单对应不证明朗读正确。教材校验 0 问题，编辑库 5 项单测通过。
- Qoder 的测试报告记载 70 项 XCTest 通过、Release 编译和隔离启动成功。当前审查环境未安装 Swift 和 Xcode，未重跑这些测试。2026-12-22 更新：cfd2873 已补主要界面走查。权限分支、失焦、完整复测和九包实操仍需补证。
- 首周 60 个例句有音频，独立词头发音在仅装内置包时覆盖 35 个。分别验收仅内置及导入扩展包两种条件。17 个新词的完整字段仍需同步到词典。
- 全部听辨跳过也能解锁 D7 是现有测试认可的行为。建议保留跳过自由，区分“可继续”和“已练完”，避免把跳过显示为达标。
