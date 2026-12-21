# EnglishOS 单词模块产品需求文档

**V1.0 评审稿　｜　2026 年 12 月 21 日　｜　macOS · 离线优先　｜　产品、内容、开发、测试共用**

> 用户在站会上听见 “Can you give me an update by four?”，能听出四点前需要的是进展，能答 “Yes, I'll update you by four.”。隔天换个交付物和时间，依然能听懂并回答。这是首版用来检验学习效果的一项任务。

配套词表 **EnglishOS-Vocabulary-5000.html** 可离线筛选，**vocabulary.v1.json** 供内容编辑与开发核对。本文规定产品行为。文中的增量功能、排期和验收指标均为设计目标，配套清单为选词稿。

## 1　产品决策

| 决策 | 首版约定 |
|---|---|
| 主要用户 | 中文母语的开发者，认识部分基本词，音标遗忘，英语会议中容易听漏关键信息，表达时依赖翻译 |
| 首次打开 | 默认进入「今天练什么」，可直接试 5 分钟，也可用 12 个词做一次分能力摸底 |
| 学习单位 | 展示按词头聚合，训练按具体义项、能力和难度分别记录。短语、句型独立管理 |
| 第一批 | 500 个学习词头。现有 208 个逐项复核，净增 292 个。优先打通首周 60 个词的完整学习路径 |
| 每日 | 学习日初始推荐最多 10 个新词、3 个搭配、2 个句型。每周 6 天学习，1 天迁移复测。已掌握的直接跳过 |
| 重点 | 同一词能读懂却听不懂，下一轮优先练听辨。能听懂却说不出，下一轮给中文意图，让用户自己回答 |
| 离线 | 查词、播放已安装音频、做题、记笔记、复习、查看来源均可断网执行。缺模型仍能录音回听或用文字练习 |
| 首版边界 | 先完成可核对的听辨、拼写、回忆和语境任务。暂不提供自动音素分、口音等级或未经验证的词汇量推断 |

### 1.1 目标与统计

**中长期目标**为认识 5,000 个学习词头，其中 3,000 个能听懂、2,000 个能主动表达、1,000 个能在工作或生活里熟练使用。这四个数字描述学习方向，不能相加。各能力用自己的证据计算，允许出现“会说但不会拼”的情况。

- 词头覆盖按唯一词头 ID 统计。check、checks、checked、checking 共用一个词头。work 的名词和动词各自存学习记录。roll back 是动词短语，rollback 是名词。
- 能力达标按学习计划指定的目标义项计算。某词有两个目标义项时，两个均达标才计入该能力的达标词头。其他扩展义项不阻挡当前目标。变化后的目标集单列版本。
- 熟练使用的建议定义为同一目标义项在两种不同场景中能听懂、能独立表达，并通过第 14 天间隔对应的迁移检查。查看例句、跟读、AI 提示后复述均只记练习。
- 词头包括 API、SKU 等工作中常见缩写及技术专名。界面使用“学习词条”，单列缩写与专名筛选。该口径不直接换算考试分数或 CEFR 等级。

## 2　词库规划与实物清单

### 2.1 四类内容

| 内容层 | 长期规划 | 如何使用 |
|---|---:|---|
| 离线查询词典 | 10 万以上可查词条 | 按需安装，支持快速查询与阅读。查过的词不会自动进入每日计划 |
| 核心学习清单 | 5,000 个唯一词头 | 每个词有一个主分类，可挂多个主题。下表和附件给出完整候选名单 |
| 场景专题 | 高频口语 1,000，软件开发 2,000，职场商务 1,500，电商 1,000 | 专题允许跨表复用，也可包含核心清单外的扩展词。用多对多关系引用同一义项，重复加入不增加复习负担 |
| 表达材料 | 首阶段方向为 1,000 组常用搭配、500 个句型。长期 3,000 搭配、1,500 句型、30,000 双语例句 | 关联多个词和场景。区分教学示范、独立检查与同源复练。单独统计，不折算成单词 |

**本次清单的实际状态**　5,000 个不同的英文检索头，按大小写折叠后去重。前 2,000 个有中文简义，其中 208 个沿用九包资料，1,792 个为新编草案。后 3,000 个列出英文和场景，等待编义。首周另有 60 组中英教学例句。完整义项、听力音频、词形及独立检查仍需逐批补齐。上表的专题与大词典规模属于远期规划。

### 2.2 到底学哪些词

下表各列为**累计**数量。主分类用于分配制作工作，基础沟通也包含日常词汇和动作词。首版按任务价值选词，未使用未经验证的词频排名。编号体现候选清单的编排，实际排课还看诊断、先修与个人选择。

| 主分类 | 首批 500 | 入门 1,000 | 扩展 2,000 | 进阶 3,000 | 完整 5,000 | 代表词 |
|---|---:|---:|---:|---:|---:|---|
| 基础沟通 | 382 | 809 | 925 | 997 | 1,000 | repeat, slowly, mean, need, before |
| 日常生活 | 0 | 0 | 240 | 480 | 1,000 | apartment, tenant, refrigerator, grocery |
| 动作与描述 | 0 | 0 | 184 | 384 | 800 | adapt, adjust, avoid, identify |
| 职场商务 | 54 | 82 | 220 | 370 | 700 | scope, deadline, optional, priority |
| 软件开发 | 47 | 73 | 211 | 357 | 700 | log, reproduce, deploy, rollback |
| 电商业务 | 17 | 36 | 105 | 177 | 300 | order, refund, payment, discount |
| 讨论与论证 | 0 | 0 | 115 | 235 | 500 | infer, premise, evidence, bias |
| **合计** | **500** | **1,000** | **2,000** | **3,000** | **5,000** | 同一检索头只计一次 |

### 2.3 首周 60 词与沟通任务

每行是可调整的候选池。若用户已会其中 6 个，只补弱项和少量新词。第一次学习先听整句，再揭示关键短语和中文，最后在新情境中回应。第七天不补欠下的新词。

| 学习日 | 10 个目标词 | 当天能做的事 |
|---|---|---|
| 1 · 请求重说 | sorry, repeat, slowly, hear, again, say, mean, spell, check, need | 听不清就请求重说，确认数字或姓名 |
| 2 · 对齐需求 | confirm, scope, include, exclude, optional, must, first, deadline, by, priority | 确认哪些必须做、最晚何时完成 |
| 3 · 汇报进度 | start, finish, still, yet, ready, progress, today, tomorrow, before, update | 分清在做、已做完与尚未做完 |
| 4 · 描述故障 | issue, error, happen, when, only, affect, reason, reproduce, result, fail | 说明影响范围，询问首次出现的时间 |
| 5 · 排查和恢复 | log, service, restart, fix, temporary, try, work, wait, recover, monitor | 提出临时做法，说明还需观察 |
| 6 · 消息交接 | send, file, link, receive, reply, request, report, message, share, later | 确认文件与接收人，约好回复时间 |
| 7 · 迁移复测 | 从前六天选 6 组未见材料 | 听懂一个新请求，口头确认，再写一条简短消息 |

**第一天样例**　优先练 repeat the last part、speak more slowly、say that again 三个搭配。两种句型是 “Could you ___?” 和 “Do you mean ___?”。听到 “Please send me the last two files.” 后，如果没听清数量，可以问 “Do you mean two files?”。能主动澄清即达成沟通目标。专项练 repeat 时，另测能否使用这个词。

**第七天样例**　先听 “Please send the order list by three. You can send the chart tomorrow.”。正确要点是三点前发订单清单，图表可明天发。可接受 “I'll send the list by three and the chart tomorrow.”。把两个时间倒置属于关键信息错误。此示例只供编辑审题，学习者见过后换独立材料。每次只纠正一个最影响沟通的问题。

## 3　用户路径与界面

### 3.1 模块入口

| 页面 | 首屏信息与主要操作 | 状态或异常 |
|---|---|---|
| 今日 | 继续上次、预计分钟数、到期项、新词上限，按钮「开始 5 分钟」 | 无音频设备时给静音任务，保留未完成听说断点 |
| 选词与计划 | 选择工作沟通、通用基础或自建清单，预览重复数量和新增义项 | 切换清单不清空历史。资料不全的词显示「待补齐」 |
| 单词学习 | 单一任务、播放、揭示、回答、跳过。显示本轮进度和当前目标 | 切到后台暂停计时，返回时恢复同一道题 |
| 查词与词卡 | 英文、中文、变形、短语查询，当前义项、音标、声音、例句、来源、个人笔记 | 无精确结果给本机建议与「加入待查」。没有声音时隐藏对应播放按钮 |
| 生词与复习 | 到期、听不出、说不出、易混、已收藏、暂停。可查看推荐理由 | 缺包项原日期挂起。取消收藏保留学习历史 |
| 成长记录 | 能看懂、能听懂、能说出、能写出四行，分列有效检查、辅助、自评、未评估 | 点击某一行可看具体词和证据。样本不足 5 条只给次数 |
| 资源中心 | 版本、来源、许可说明、占用、安装和回退，显示缺失的必需材料 | 更新中仍可查旧库，失败时显示原因与恢复操作 |

### 3.2 第一次使用

1. 先选本次可用时长 5、10 或 15 分钟，再选「可以开口」「只能听」「只看文字」。保留上次偏好，可随时调整。拒绝麦克风不阻断查词和其他练习。
2. 可选摸底取 12 个候选词，基础 6、职场 3、技术 2、电商 1。先做听音理解，后做看词选义，再从已理解项中抽 3 个做口头回应。限时 5 分钟，未完成项显示未测。不同模式缺失的证据保持未知。
3. 输出具体建议，如“看懂 9 个，听懂 4 个。下次先听 check、ready 和 issue”。分母用实际有效尝试数。不能把小样本外推为“你的词汇量有 3,750”。
4. 允许跳过摸底，直接从请求重说的对话开始。第一个任务结束后提供「继续」「稍后复习」和「今天到这里」。

### 3.3 一张词卡的内容

**示例词 update · V0030**。从汇报进度场景进入先展示名词义“最新进展”，搭配 give someone an update，教学句 “I'll give you an update by four.”。展开后可切换到动词义“向某人通报最新情况”，示例 “I'll update you after the meeting.”。显示重音、可用发音、变形、相关短语、来源、笔记和下次复习。音标可点击听辨，首屏不要求先学完全部音标。

| 交互 | 预期 |
|---|---|
| 选中动词义再点「加入复习」 | 加入动词义，不能回落到搜索结果的第一项 |
| 从课程和邮件收藏同一义项 | 一张卡显示两处来源，复习任务不重复 |
| 看到中文能说，但听不出来 | 保留主动表达证据，安排换声音或换上下文的听辨 |
| 词条已熟悉 | 可跳过教学或安排一次无提示检查。手动标熟不产生独立通过记录 |
| 跳转查词后返回 | 恢复原题、选项、播放位置和输入。正式检查中若查询揭示目标，记录辅助，不展示参考答案 |
| 删除个人来源 | 删除该来源的索引、原句和相关私有音频。其他合法来源仍可查看，缺少依据的证据重算 |

### 3.4 练习设计

| 能力 | 第一次怎么教 | 独立检查 | 禁止的误判 |
|---|---|---|---|
| 看词识义 | 展示目标词和场景 | 新句中选正确义项 | 看过同题答案后重做不升级 |
| 听音识义 | 先整句，后分段、慢放、文字 | 新录音正常速度，无字幕，判断时间、动作或范围 | 设备出错不判不会 |
| 口头调用 | 听示范、跟读、撤掉提示 | 给中文意图或对方提问，自主说一句 | 跟读与手改转写不计独立口语 |
| 拼写与书写 | 词形对比，给出例句 | 听写或根据时态补词，再写简短消息 | 不因拼写一项错误清空听力进度 |
| 搭配与迁移 | check the logs、roll back a change | 换任务、换对象，自己选择合适搭配 | 换音色或替换人名不增加独立材料数 |
| 发音观察 | 原音、慢放、录音回听、单点提示 | 具备已验证声学能力后再开放自动判定 | 识别文本正确不推导音素得分 |

### 3.5 Mac 操作

建议空格播放或暂停，数字键选项，Return 提交或继续，Esc 取消录音或关闭浮层。编辑框聚焦时优先处理文字输入，中文输入法组词期间不提交。播放和录音互斥，录音有明确状态与停止按钮。VoiceOver 可读出按钮与进度，未揭示答案不得提前进入辅助功能标签。错误同时给出文字提示。
## 4　推荐、复习与证据

### 4.1 时间预算

每天总学习预算 60 分钟，建议 10 分钟复习、10 分钟新词、15 分钟盲听、15 分钟工作回应、10 分钟读写。词汇在各模块共用，同一个任务不重复计时。每日自动安排的到期复习取 15 分钟和当日总预算一半中的较小值，再扣掉已完成或已安排的自动复习。用户主动加练单列。

- **只剩 5 分钟**　有断点先继续。否则选一个最影响下一课的弱项，听一句、回答一次、看一条反馈。到期项过多时减少新词。当前时长放不下完整任务时改为短练。
- **优先级**　可继续的断点 → 下一课必需的薄弱义项 → 反复出错与逾期 → 主动收藏 → 当前主题新词。先过滤时长、音频、可否开口、资源就绪和已见材料。候选同分按到期日、清单顺序、稳定 ID 排序。
- **新词限额**　10 个是上限。下一个任务需要的复习预算已经用尽时，允许用户结束或主动选择加练。连续两周各有至少 20 次有效延后检查且独立通过率均达到 85%，无明显积压时，可建议把上限调到 12，最高建议 15。低于 60% 或连续两天预算不足，建议降到 5。以上为可调产品假设，调整须用户选择。
- **中断与恢复**　首次显示题目时保存 attemptId、材料版本和已用辅助。提交要幂等。离开三天先给回顾，满一周先用熟悉任务热身，停止学习的天数不累加成新词债务。

### 4.2 调度规则

调度键为「目标义项或搭配 × 能力 × 难度」。同一学习日最多推进一次，按实际有效检查日计算，不按原计划追赶。沿用主技术方案第 5 章。

| 有效结果 | 保存记录 | 下次怎么安排 |
|---|---|---|
| 新学、用了关键提示、含关键错误 | 首答和辅助后的结果分别保留，错误标明原因 | 本次可重试，下一学习日换材料。仅影响当前能力 |
| 第一次独立通过 | 记材料家族与学习日 | 3 天后 |
| 在不同学习日、不同场景再次独立通过 | 标为可独立使用 | 7 天后 |
| 继续独立通过 | 保留上次有效检查及间隔 | 14 天、30 天，此后每 30 天抽查 |
| 自评、跳过、设备异常、争议 | 已练习或未评估 | 保持原间隔，允许另约，不算答错 |
| 必需材料缺失 | 显示原因和需要的包 | 挂起原到期日，补齐后按日预算恢复 |
| 没有独立新材料 | 显示「复练」 | 允许练习，不推进间隔，列入内容补题需求 |

**计算样例**　周一首次独立听懂 check，周四换场景听懂，下周四再查。周一当天即使跟读 10 次也不提前升级。若下周四只看了文字答案，记录本次需提示，下一学习日再练听辨。周四没有麦克风不影响纯听力题。

### 4.3 判分与 AI 教师

- 先选定唯一主检查目标。日常沟通任务接受自然同义表达，词汇专项检查要求命中指定义项或允许的词形。回答 “The settings are wrong.” 可完成说明设置错误的任务，不能由此推断会使用 configuration。
- 规则优先检查影响沟通的关键信息，如否定、范围、数量、时间、对象与承诺类型。“I'll fix it by four.” 改变了只承诺四点前更新进展的原意，应给纠正提示。“I'll update you by four, but I can't promise a fix.” 不得因出现 fix 就直接判错。
- 口语提交前允许回听、重录和确认转写。静音、识别不确定或语义相互冲突时，优先请求确认。人工改写可得文字反馈，不算独立口语。无可靠评估条件则保留自评，按钮显示能力边界。
- AI 可解释、生成练习和提出纠错建议，不能直接改写正式成绩、生成已审义项或替用户发布内容。仅本机模式不外发查询、录音或待查列表。对判定有异议时可撤销争议证据并重算，不删除历史作答。

## 5　内容生产和本地数据

### 5.1 现状与落点

对照工程基线 8d51468 与上轮审查包中的 1.1.0 教材。以下涉及补丁的代码行为以项目副本为依据，本机是否已经合入需在接手时核对。

| 观察 | 产品影响 | 方案 |
|---|---|---|
| 九包共 208 词头、210 义项，词卡分散在各包中 | 单纯累加包内数量可能重复 | 建立共享的词头与义项登记表，先查已有 ID 再新增 |
| m.update.2 的动词义标为名词，m.work.2 的名词义标为动词 | 词性筛选和专项反馈会混淆 | 保留原 ID，修订义项词性及示例，新增回归用例。附件 legacySenses 保留原值作对照 |
| ContentCatalog.lookup 基于 ID 聚合，AppStore 多处取 entries.first | 选择第二项后仍可能收藏第一项 | 保存选中的 wordId、meaningId 和资源来源。详情、朗读、笔记、复习始终跟随所选义项 |
| LearningService 的手动词汇复习使用 wordId、听力和基础难度 | 词头级记录无法证明每个义项都听懂 | 增加义项级目标和能力参数。旧记录保留词级粒度，未经确认不分摊到新义项 |
| 现有课程包校验要求可学课时 | 纯词典不应增加课程数量 | 新清单显式区分 course 与 dictionary。词典走独立完整性校验，保留旧课程包的约束 |

### 5.2 词条和材料规范

| 对象 | 必需信息 | 规则 |
|---|---|---|
| 词头 | wordId、展示拼写、规范键、语言、词条类型、同形词编号 | 词频排名必须带来源和版本。没有实测排名时留空 |
| 义项 | meaningId、wordId、词性、中文简义、简明英文解释、场景和难度 | 一义一条，明确该场景中的具体用法。名词与动词分开 |
| 变形 | form、wordId、类型、适用词性或义项 | 支持不规则词形和多对多映射。saw 可关联 see 的过去式及工具名词 |
| 发音 | 口音、音标、音频 ID、来源、声音类型、校验值 | 区分录音和合成音。多音词按义项关联，未提供的口音明确缺失 |
| 搭配与句型 | phraseId、关联义项、固定部分、可替换槽位、中文意图 | roll back a change 与 a rollback 区分词类和搭配 |
| 例句与题目 | 场景、原文、译文、音频、角色、目标、材料家族、版本、必要信息和反例 | 教学、检查、归档严格隔离。普通查词只返回教学或例句 |
| 来源 | sourceId、版本或快照、引用位置、许可及署名、审校记录 | 词义、例句、音标、声音分别可追溯。未核准项留候选区 |

**第一批可学标准**　每个目标义项至少 1 个语境简义、1 项可播放示范与对应音标、1 组搭配、1 个双语教学句、1 个独立听辨情境和 1 个输出任务。每个面向正式口语检查的任务须提供必要信息、两个可接受表达和至少一个关键反例。若要在同一能力上进入第二次独立通过，须有另一组未见材料。无对应内容时仅开放可支持的能力。首批 500 词全量发布应逐一满足门槛。

### 5.3 选词和审校

1. 优先取现有课包的目标义项，然后补工作沟通、数字时间、请求澄清、日常沟通及技术场景。附件新编部分按任务编选，未复制外部词表或直接引用外部词频。
2. 后续可按总 PRD 第 5.6 节，把 NGSL-S、NGSL、BSL 等作为候选排序来源，词形和发音资料另行核对 Wiktionary 或 Kaikki 快照。使用前逐项核验版本、署名、许可范围及允许的分发形式，不给未核验资源标记“可发布”。
3. 清洗空白、大小写、连字符和常见拼写变体，保留显示原文。May 与 may、Spring 与 spring、US 与 us 等同形项分义处理。附件仅保留当前入选读法，下一版本补义项时不得直接覆盖。缩写、专名、派生词、固定复数须人工复核，不能把 5,000 个检索头解释成 5,000 个独立词族。
4. 状态依次为候选、编义、补音频与题目、双语审校、授权与技术校验、发布。每次发版保留内容版本与变更记录。个人聊天、内部日志和真实客户信息不得进入公共词库。
5. 每批对照明确的预期清单验词头、义项、词形、资源、错误用例。验收不能依据输入文件自行推导通过值。媒体需检查可解码性，也需实际听审音文一致性。

### 5.4 本地存储、搜索和升级

- **教学数据**　继续使用每个内容包生成的只读 english_content.db。复用 word、word_meaning、word_form、word_phonetic、word_keyword、word_list、word_list_item、word_example、phrase、sentence、resource_source，增加来源映射和资源类型。英文头词、短语和中文关键词应有普通索引可用。
- **个人数据**　english_user.db 继续保存收藏、来源、笔记、作答、掌握度和复习。建议为旧词级目标新增可空义项引用或新增目标类型。唯一活动任务按目标、能力、难度约束，合并时保留较早到期日和全部来源。提交按 attemptId 幂等处理。
- **检索顺序**　完整搭配与精确词头优先，同级优先当前课义项，其次常用变形、中文关键词、前缀和本地近似建议。英文统一空格和引号，中文短词使用关键词索引。全文索引不可用时仍可查精确词。待查词只在本机记录，用户可删除。
- **兼容**　旧课程清单仍按课程处理。新词典包声明格式与最低客户端版本。预检空间、依赖、校验值、语义引用及资源完整性后在临时目录构建，验证通过再切换。作答中固定原版本。教材回退不能覆盖笔记、进度和复习日期。
- **冲突**　同 ID 不同义拒绝激活并报告冲突，同义不同 ID 需人工审定映射。卸载词典保留课程基础词卡，资源缺失的个人任务挂起。恢复备份时对无法映射的词义标记待确认。录音默认本机临时存放，只有用户主动保存才保留。

### 5.5 配套清单的数据契约

JSON 顶层为数组，每条对应一个候选词头，UTF-8 编码。候选 ID 在本版内唯一，后续调整顺序必须保留原编号。它不替代既有 wordId 或 meaningId。旧包音标、音频、题库和答案未打入本清单。

| 字段 | 含义 |
|---|---|
| candidateId、rank、stage | 候选编号、编辑顺序、首次进入的累计批次。rank 不是语料频次 |
| headword、domain、topic | 英文显示形式、主分类、细分场景 |
| gloss、status | 本批中文简义与内容状态。空简义表示待编写。所有状态均需发布审查 |
| sourcePack、legacyId | 原包主题和稳定词条 ID。空值表示新增候选 |
| legacySenses | 旧包原值数组，每项依次为义项 ID、中文解释、词性。修订时保留原始对照 |
| collocations | 旧包搭配数组，每项为英文、中文。未提供时为空数组 |
| example、translation | 首周新编示范及译文，缺失时为空字符串，不作为正式测试题 |

**交给开发时的顺序**　只读解析 JSON，先输出重复、冲突、来源、待补字段报告。试做独立词典小样并验证导入、卸载和备份恢复，再补课包资源。候选文件不直接替换数据库，不作为 .eospack 导入。

## 6　里程碑与可执行验收

| 里程碑 | 产出 | 放行条件 |
|---|---|---|
| M0 数据核对 | 208 词头、210 义项映射表，两个词性回归，50 词小样 | 现有记录可读，同义合并、异义分离、升级回退无损 |
| M1 首周试用 | 60 个教学词、六天任务、一次新情境复测、5 分钟断点 | 离线完成听、答、查、复习。手动改写和跟读不误记独立通过 |
| M2 首批上线 | 500 个达标词头，完整补齐 292 个新词及已有资料缺口 | 100% 目标义项满足首批可学标准，输出缺项与授权清单 |
| M3 扩充 | 1,000 → 2,000 → 3,000 → 5,000，按主题分小包 | 每批独立审校并复跑历史兼容用例。词库仍可分批更新 |
| M4 专题与大词典 | 独立开发、商务、电商专题及可选通用查询包 | 去重、磁盘空间、查询速度、来源和卸载恢复通过验证 |

### 6.1 验收场景

以下为待执行的产品测试，不能由清单完整性检查替代。

| ID | 操作 | 通过条件 |
|---|---|---|
| W01 | 无模型、拒绝麦克风、离线打开 | 可读、可听已装音频、可复习。口语显示自评或文字替代 |
| W02 | 听不出 check，但看词和拼写均正确 | 下次推荐听辨，保留另两项证据 |
| W03 | 从不同材料分别收藏名词 update 两次，再加动词义 | 两个义项，两处名词来源，名词复习不重复 |
| W04 | 选中 work 的名词义后收藏、朗读、重开 | 引用正确义项和词性，动词历史不受影响 |
| W05 | 离线查 checked、检查、check the logs、迁移、随机缺词 | 命中正确结果，缺词可加入待查，无外发 |
| W06 | 普通检索与正式检查期间分别查词 | 未见题原文和参考答案均不可检索，正式检查按帮助类型留痕 |
| W07 | 接连换声线练同一句，再换天换情境 | 同源不重复升级，独立材料按日推进 |
| W08 | 今日预算 60 分钟，已有自动复习 13 分钟，只剩 5 分钟 | 新增自动复习最多 2 分钟，总任务不超 5 分钟 |
| W09 | 提交后崩溃、重开，再次点击提交 | 同一 attemptId 只产生一条有效记录和一次调度 |
| W10 | 口头回答改成手打答案，或取消识别后收到旧结果 | 手改只记文字相关证据，迟到结果不覆盖当前题 |
| W11 | 只承诺进展却回答会修好，再提交带否定的正确表达 | 能区分承诺差异，歧义进入待确认，无关键词误杀 |
| W12 | 包未完整、磁盘不足、同 ID 异义、旧客户端 | 阻止不兼容切换，旧包可用，说明恢复步骤 |
| W13 | 卸载扩展包、重装、回退、恢复旧备份 | 课程基础卡仍在，笔记不断，缺包复习恢复原日期，旧词级证据不扩散 |
| W14 | 同日完成 4 个有效检查和 2 个自评 | 显示次数与 2 次未评估，不显示小样本百分比 |
| W15 | 仅本机模式联网测试，切换正常、缺失、异常模型 | 无远程查询、外发录音或自动下载，失败仍能继续 |
| W16 | 新增纯词典包并重启应用 | 词条可查，课程与正式试题数不增加。缺媒体不得误报可离线 |
| W17 | 关掉全文索引，在 5,000 词样库用中英文混合查询 | 原形、变形、中文关键字及短语查询仍可用。记录设备与耗时 |
| W18 | 先做同义表达任务，再做指定词专项 | 沟通任务和指定词任务各自判定，未使用目标词时不授予该词独立证据 |

### 6.2 成效指标

每周以相近难度的未见材料复测。每项同时显示分子、分母、未评估数和材料覆盖情况。无分母显示暂无数据，正式检查只使用有效首次尝试。需要帮助的首答保留在有效分母内。

- **首听命中率**　未看字幕、未使用关键提示且首次听懂目标义项的次数 ÷ 有效新听辨任务数。
- **主动表达率**　无示范且能独立表达指定义项的次数 ÷ 可可靠评估的首次输出任务数。自评另列。
- **延后迁移率**　到期后在独立新材料中通过的目标数 ÷ 有有效新材料且已完成检查的到期目标数。未做与缺题另列。
- **内容覆盖率**　满足可学标准的目标义项数 ÷ 该版本目标义项总数。查询词库规模、学习候选数、可学数和已掌握数分别显示。
- **建议性能目标**　在标明机型、系统和数据规模的试机上，预热后 100 次离线精确查词的 P95 不超过 200 毫秒。启动、播放与恢复沿用总 PRD 的性能验收，实测后调整。

## 7　评审依据与交接

依据为工程内 EnglishOS-PRD-v1.0.md 第 5.6、10、11、12、19、20、23、25、29 章，EnglishOS-macOS-Technical-Design-v1.0.md 第 5 章，EnglishOS-NEXT.md 里程碑 M2，以及 B01–B08、B15 的 1.1.0 课包。现有 208 个词头、210 个义项来自这些课包。其余候选、中文简义和首周教学脚本为本次编写，尚未通过语言与发布审校。

项目位置为 Docs/v1.2.0/Vocabulary/。本文件可独立评审。配套 HTML 便于内容人员筛选，JSON 用于后续构建工具对照。评审通过后先验证 M0 和 M1，再扩展全量词库。

## 附录 A　首批 500 个词头的完整范围

本附录可独立核对首批制作范围。按场景聚合，每个词只列一次。基础短词在情境里学，已会的词从教学队列跳过。需要按编号、来源或中文检索时使用配套离线词表。

**没听清时追问 · 10**　sorry, repeat, slowly, hear, again, say, mean, spell, check, need

**确认需求与范围 · 10**　confirm, scope, include, exclude, optional, must, first, deadline, by, priority

**站会报进度 · 10**　start, finish, still, yet, ready, progress, today, tomorrow, before, update

**说清异常 · 10**　issue, error, happen, when, only, affect, reason, reproduce, result, fail

**排查与恢复 · 10**　log, service, restart, fix, temporary, try, work, wait, recover, monitor

**文件与消息交接 · 10**　send, file, link, receive, reply, request, report, message, share, later

**第一次回应 · 26**　meeting, move, test, help, time, meet, downstairs, broken, ask, new, open, why, afternoon, lunch, room, upstairs, two, three, four, call, change, instead, sure, let, minute, clock

**团队协作 · 17**　designer, tester, path, responsible, version, attachment, folder, missing, resend, project, customer, document, draft, chart, owner, assign, schedule

**把词组成句 · 17**　developer, team, write, build, desk, office, laptop, mine, manager, partner, where, app, read, key, bag, introduce, question

**服务沟通 · 18**　price, cost, exchange, bill, charge, refund, order, menu, soup, bottle, box, size, small, handle, each, onion, cup, wear

**现在与过去 · 17**　feature, bug, script, migration, deploy, ticket, release, server, rollback, week, find, run, job, plan, pass, task, review

**声音与文字 · 13**　name, letter, code, seat, ship, number, copy, date, visit, address, dot, last, email

**短消息 · 16**　gate, cancel, floor, exit, noon, free, busy, until, print, carry, advice, evening, door, save, page, notice

**订单与交易 · 10**　product, item, seller, buyer, payment, discount, delivery, amount, total, stock

**生活安排 · 18**　wake, breakfast, half, quarter, twice, often, turn, bridge, prefer, quiet, join, weekend, walk, watch, never, park, invite, route

**技术进展 · 23**　outage, configuration, cache, user, access, environment, network, compare, sample, delay, database, permission, queue, approval, timeout, verify, retry, support, region, estimate, investigation, cause, impact

**人称与指代 · 25**　I, you, he, she, it, we, they, me, him, her, us, them, my, your, his, its, our, their, this, that, these, those, anyone, everyone, nothing

**造句骨架 · 34**　be, have, do, can, could, will, would, should, may, might, shall, a, an, the, to, of, for, from, with, without, in, on, at, after, about, as, into, out, up, under, between, during, through, around

**追问与连接 · 30**　what, who, how, which, whose, if, because, but, and, or, so, then, than, also, too, either, both, even, while, though, except, whether, yes, no, not, please, thanks, thank, okay, just

**故障与交付 · 15**　production, data, system, connect, load, download, upload, response, resolve, component, backup, incident, stable, workaround, connection

**日常动作 · 51**　get, give, go, come, make, take, bring, put, keep, leave, stay, stop, look, see, show, listen, speak, talk, tell, understand, know, think, remember, forget, feel, like, want, use, learn, practice, answer, explain, describe, pronounce, translate, follow, expect, allow, choose, add, remove, close, return, pay, buy, arrive, miss, hold, pick, set, seem

**工作协作 · 14**　required, note, status, urgent, clarify, list, step, temporarily, discuss, decision, agree, feedback, pending, action

**时间与数量 · 38**　now, yesterday, day, hour, second, next, early, late, soon, already, always, once, every, one, five, six, seven, eight, nine, ten, eleven, twelve, thirteen, fifteen, twenty, thirty, fifty, zero, more, less, most, few, much, many, some, any, all, enough

**状态与评价 · 35**　good, right, wrong, true, clear, easy, hard, fast, slow, quick, long, short, big, high, low, full, empty, same, different, important, possible, available, necessary, correct, real, fine, happy, tired, well, very, here, there, back, together, away

**人与事物 · 23**　people, person, friend, family, home, house, phone, thing, way, part, place, problem, idea, point, detail, word, English, Chinese, language, example, sentence, sound, side

## 附录 B　首周搭配与句型

每个学习日把三个搭配放进两种可以替换信息的句型。下划线由学习者补充，正式复测需要变化场景与答案条件。

| 日 | 搭配 | 提问或说明 | 追问或承诺 |
|---|---|---|---|
| 1 | repeat the last part · speak more slowly · say that again | Could you ___? | Do you mean ___? |
| 2 | confirm the scope · include the chart · meet the deadline | Should I include ___? | Do you need it by ___? |
| 3 | make progress · be ready · give an update | I'm still working on ___. | I'll give you an update by ___. |
| 4 | reproduce the issue · affect users · get an error | When did ___ start? | Does it only happen on ___? |
| 5 | check the logs · restart the service · monitor the system | Could you try ___? | We'll monitor it for ___. |
| 6 | share a file · send a link · reply to a message | Did you receive ___? | I'll send it after ___. |

**首批内容评审问题**　先对照现有 208 词头和配套的 226 个搭配关联查重。同一个搭配可能关联多个词头，不能把关联数直接记成搭配总数。此处 18 个搭配和 12 个句型进入编辑队列前检查来源、目标义项、表达自然度和复测材料独立性。
