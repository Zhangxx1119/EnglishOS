"""G27 常用句型：说明原因、礼貌催办（每文件不超过 5 个小节）。"""
from .schema import make_section, q_choice, q_multi, q_tf, q_text, q_order


G27_B = [
    make_section(
        "G27", "说明原因", "reasons", "说明原因：because、because of 与 The reason is that", order=4,
        objective="学完能用 because + 完整句子、because of / due to + 名词短语、The reason is that... 和 This is because... 清楚说明原因，不再混用 because 和 because of。",
        explanation="解释原因时最核心的一条分界线是：后面接的是“完整小句（主语+动词）”还是“名词（短语）”。because 是连词，后面接完整小句：We cancelled the outdoor event because it rained heavily.（rained 是动词）；because of 是复合介词短语，后面只能接名词或名词短语：...because of the heavy rain.（the heavy rain 是名词短语，不能说 because of it rained）。due to 意思接近 because of，语气稍正式，后面也接名词：The flight was delayed due to bad weather。如果要正式汇报原因，可以用 The reason is that + 完整小句：The reason is that our supplier delayed the shipment. 注意 that 不能省成 because 混写成 The reason is because（正式写作里更推荐 that）。另一个好用句型是先说结果再说原因：This is because... 比如 The cost increased. This is because material prices went up. 这里 This 指代前面那个结果，because 后面接解释原因的完整句子，别写成 because of。",
        why="解释延期或故障原因时写错 because of 后的小句结构，会让逻辑关系断裂；而用对句型能把责任与事实说清楚，减少误解。",
        scenarios=["给客户解释延期：The delivery is delayed because one part is out of stock. / ...due to a shortage of parts.", "复盘问题时说明因果：The page loaded slowly. This is because too many images were uncompressed.", "在邮件中正式陈述理由：The reason is that our test environment needs an upgrade."],
        rules=[
            "看横线后面有没有谓语动词：有主谓结构用 because，只有名词或名词短语用 because of 或 due to。",
            "正式句型 The reason is that... 后面接完整句子（主语+动词），不要写成 The reason is that because...。",
            "This is because... 通常放在另一句陈述结果的话之后，用来解释前一句结果的原因。",
        ],
        examples=[
            ("I was late for the call because the meeting room was occupied.", "我电话会迟到是因为会议室被占用了。", "because 后接完整小句 the meeting room was occupied。"),
            ("The call started late because of a network problem.", "因为网络问题，电话会议推迟开始了。", "because of 后接名词短语 a network problem，没有独立谓语动词。"),
            ("The reason is that we changed the supplier last month.", "原因是我们上个月换了供应商。", "The reason is that 后接完整陈述句 we changed...。"),
            ("The system is slow today. This is because many users logged in at once.", "系统今天很慢。这是因为很多用户同时登录了。", "This 指代前句结果，because 后解释具体原因。"),
        ],
        contrasts=[
            ("The project was delayed because of the client changed the requirements.", "The project was delayed because the client changed the requirements. / ...because of the client's new requirements.", "the client changed... 有主语和动词，是完整小句，要用 because；用 because of 就得改成名词短语。"),
            ("The reason is that because the server was down.", "The reason is that the server was down.", "that 后面直接接陈述句主语 the server，不要再叠一个 because。"),
        ],
        mistakes=[
            ("because of 后接完整句子：because of we forgot", "because of 是介词性质短语，后面只能跟名词性成分，不能跟主谓句。", "发现后面有动词谓语，立刻去掉 of 用 because"),
            ("混淆 This is because 和 This is why", "This is because 后讲原因（为什么发生）；This is why 后讲结果（所以导致了什么）。", "先问自己后面那半句是原因还是结果，原因用 because"),
        ],
        summary="口诀：有主有谓用 because，只有名词 of 来跟（because of / due to）；the reason 配 that，前果后因 This is because。",
        review_tip="把今天遇到的两个工作延期原因分别用 because 和 because of 各写一句，对照检查后面是否完整句。",
        prerequisite="建议掌握 G06 主语、谓语的基本概念，能判断一个小句有没有谓语动词。",
        avoid_default="先找横线后面的动词，有谓语动词选 because，纯名词选 because of / due to。",
        practice=[
            q_choice("选择正确的连词或短语：The delivery was delayed ____ the truck broke down on the highway.", ["because", "because of", "due to", "because for"], 0, "横线后 the truck broke down 有主语 the truck 和谓语动词 broke down，是完整句子，所以用连词 because；because of 和 due to 后面只能接名词短语。", key_point="because 后接完整句"),
            q_text("fillBlank", '填空：由于突发停电，数据中心启动了备用电源。横线上填两个词表示“由于”，后面接名词短语 the sudden power outage。 英文句子：The data center switched to backup power ____ the sudden power outage.', "because of", "后面 the sudden power outage 是名词短语没有谓语动词，表示“由于”用 because of（或 due to，但答案指定两词 because of 时填它）；because 后不能直接接名词短语。", template="The data center switched to backup power ____ the sudden power outage.", key_point="because of + 名词短语", wrong={"because": "横线后只有名词短语没有谓语动词，用 because 不完整，要用 because of。"}),
            q_choice("下面哪句正确使用了 due to？", ["The meeting was cancelled due to the storm.", "The meeting was cancelled due to it rained heavily.", "The meeting was cancelled due to heavy rained.", "We stayed home because due to the snow."], 0, "due to 后接名词短语 the storm；B 后接了完整小句 it rained heavily 错误，C 中 heavy 是形容词不能修饰动词过去式 rained（应为 raining 或名词 storm/rain），D 重复叠加 because 和 due to。", key_point="due to + 名词搭配"),
            q_text("sentenceTransform", "句式改写：用 The reason is that... 改写下面的句子。原句：We paused the campaign because the budget ran out.", ["The reason we paused the campaign is that the budget ran out.", "The reason is that the budget ran out."], "The reason (we paused the campaign) is that 后接完整结果原因句；最贴近题干开头指令的是把主句换为 The reason is that the budget ran out，若保留原主句细节可写 The reason we paused the campaign is that...。不要写成 The reason is that because...。", key_point="The reason is that 句型改写"),
            q_multi("（多选）下面哪些句子语法正确、原因表达清楚？", ["We stayed home because of the heavy rain.", "We stayed home because it rained heavily.", "We stayed home because of it rained heavily.", "The reason is that we had no internet access."], [0, 1, 3], "A 的 because of 接名词短语 the heavy rain 正确，B 的 because 接完整小句 it rained heavily 正确，D 的 The reason is that 接完整句正确；C 错在 because of 后接了完整小句。", key_point="because 与 because of 混合辨析"),
            q_text("errorCorrection", "改错：写出改正后的完整英文句子。The reason is because we forgot to renew the domain name.", ["The reason is that we forgot to renew the domain name."], "正式规范句型是 The reason is that...，不是 The reason is because...；把 because 换成 that 即可，后面 we forgot... 是完整小句不用动。", key_point="The reason is that 改错"),
            q_order("按中文意思排列英文词块：这次价格上涨是因为原材料成本增加了。（用 This is because 开头，原材料成本写 material costs）", "This is because material costs have increased.", "This is because 后接完整解释原因的句子，主语 material costs 在前，谓语 have increased 在后。", extra=["This is because material costs increased."], key_point="This is because 后接陈述语序"),
            q_text("translation", "翻译：航班因为大雾延误了。（用 due to 和 the flight，延误写 was delayed，大雾写 heavy fog）", ["The flight was delayed due to heavy fog.", "Due to heavy fog, the flight was delayed."], "due to 后接名词短语 heavy fog；due to 短语放句尾不加逗号，放句首用 Due to heavy fog 加逗号再接主句，两种位置都正确。", key_point="due to 原因短语翻译"),
        ],
        transfer=[
            q_choice("你在解释为什么这次测试没通过，想说“因为没有足够的测试数据”，后面给的是名词短语 enough test data，应写：", ["because enough test data", "because of enough test data", "because of there were not enough test data", "due to not enough of test data"], 1, "enough test data 是名词短语，用 because of 连接；A 缺谓语不成完整句，C 在 because of 后塞了完整 there be 句，D 的 of 位置错误。", key_point="按后接成分选 because of"),
            q_text("fillBlank", '填空：用户今天登录不上，因为密码重置服务暂时不可用。后面是完整句子 the password reset service is down，用连词填空。 英文句子：Users cannot log in today ____ the password reset service is temporarily down.', "because", "横线后是完整小句（主语 service + 谓语 is），所以用连词 because；不能用 because of。", template="Users cannot log in today ____ the password reset service is temporarily down.", key_point="because 接主谓句迁移"),
            q_text("translation", "翻译：演示推迟了，这是因为投影仪驱动出了问题。（分两句写：第一句 The demo was delayed. 第二句用 This is because...，驱动写 the projector driver）", ["The demo was delayed. This is because there was a problem with the projector driver.", "The demo was delayed. This is because the projector driver had a problem.", "The demo was delayed. This is because something went wrong with the projector driver."], "第二句用 This is because 解释前一句结果，because 后接完整句子（there was a problem... 或 the driver had... 都有谓语）；不能写 This is because of there was...。", key_point="This is because 书面因果表达"),
            q_text("sentenceTransform", "句式改写：用 because of 改写下面的句子，保持意思不变。原句：The outdoor concert was cancelled because it snowed heavily.（提示：把 because 从句改成“大雪”这个名词短语，大雪写 the heavy snow）", ["The outdoor concert was cancelled because of the heavy snow."], "原 because 后 it snowed heavily 是主谓句，改成 because of 后必须换成名词短语 the heavy snow；主句部分保持不变。", key_point="because 从句转 because of 名词短语"),
        ],
    ),

    make_section(
        "G27", "礼貌催办", "follow-up", "礼貌催办：跟催进度而不催人急眼", order=5,
        objective="学完能用 Could you give me an update on...、Just following up on...、When do you expect to... 和 A gentle reminder that... 礼貌催办，并能说清为什么 Hurry up! 和 Why haven't you...? 显得生硬。",
        explanation="催办最忌讳两件事：一是只喊 Hurry up!（快点！），二是用质问句 Why haven't you finished it yet?（你怎么还没做完？）。为什么这两句生硬？因为它们只指责对方“慢”或“没做到”，暗含责备，让对方觉得被怀疑能力和态度，容易引发抵触情绪，而且没说清你具体催的是哪件事、什么时候要。地道的礼貌催办是把焦点放在“事情进展”而不是“人的过失”上：1）Could you give me an update on + 事项? 礼貌询问最新进展；2）Just following up on + 事项/邮件 开头（意思是“跟进一下之前说的……”，完整句可以写 I'm just following up on... 或 Just following up on... 作邮件开头省略句），语气轻、不带情绪；3）When do you expect to + 动词原形...? 询问对方预计什么时候能完成，把焦点放在可预期的安排上，比命令对方立刻做完有效得多；4）A gentle reminder that...（温馨提醒……）后接完整句子提醒截止时间，如 A gentle reminder that the form is due tomorrow。",
        why="职场催办既要拿到结果又要维护合作关系。用对催办句型能让对方清楚截止时间并愿意配合，而不是感到被冒犯。",
        scenarios=["给客户催合同签署：A gentle reminder that we need the signed contract by Thursday.", "向设计同事询问海报进度：Could you give me an update on the poster design?", "跟进上周发的报价邮件：Just following up on my email from last Tuesday."],
        rules=[
            "用 update on + 具体事项询问进展，或用 expect to + 动词原形问预计完成时间，不直接指责对方慢。",
            "Just following up on 后接名词或名词短语（如 my previous email、the quote），不要接完整小句。",
            "避免用 Hurry up! 和 Why haven't you...? 单独催促：前者像发号施令，后者暗含质问责备；改用 gentle reminder 加明确截止时间。",
        ],
        examples=[
            ("Could you give me an update on the payment status?", "你能给我同步一下付款的最新进展吗？", "update on 固定搭配，on 后接询问进展的具体事项。"),
            ("Just following up on the quote I sent last week.", "跟进一下我上周发的那份报价。", "just following up on 是邮件常见省略开头，on 后接名词短语 the quote。"),
            ("When do you expect to finish the first draft?", "你预计什么时候能完成初稿？", "expect to 后接动词原形 finish，询问预期时间而不是命令。"),
            ("A gentle reminder that tomorrow is the last day to register.", "温馨提醒：明天是报名的最后一天。", "A gentle reminder that 后接完整陈述句提醒截止时间。"),
        ],
        contrasts=[
            ("Hurry up! Send it to me now!", "Could you give me an update on the report and let me know when you can send it?", "Hurry up 只一味催促施压且语气强硬，换成询问进展和预计发送时间更尊重对方。"),
            ("Why haven't you replied to my email yet?", "Just following up on my email from yesterday. When do you expect to reply?", "Why haven't you...? 是质问对方为何没做，容易激起抵触；用 following up on 加询问预期时间更建设性。"),
        ],
        mistakes=[
            ("把催办写成情绪化指责", "质问句把焦点放在对方“没做到”的错误上，对方容易产生防御心理。", "把“你怎么还没做”换成“进展如何/预计何时完成”"),
            ("A gentle reminder that 后接短语而非句子", "that 在这里引导同位语从句说明提醒的具体内容，后面需要一个完整句子。", "检查 that 后是否有主语和谓语动词，如 the form is due..."),
        ],
        summary="口诀：问进展 update on，跟邮件 following up on；问时间 expect to 加原形，温柔提醒 gentle reminder that；少喊 Hurry up，别问 Why haven't you。",
        review_tip="写一条明天就能用到的真实催办消息，检查里面有没有明确事项和礼貌询问，删掉命令式口吻。",
        prerequisite="建议已掌握 G27 请求小节的 Could you... 礼貌请求句型。",
        avoid_default="把焦点放在事情和预期时间上：先点明事项，再礼貌询问进展或给出温馨提醒。",
        practice=[
            q_choice("你想礼貌地询问供应商“关于订单的最新进展”，下面哪句最得体？", ["Hurry up with my order!", "Why haven't you shipped my order?", "Could you give me an update on the order?", "Give me the order update immediately."], 2, "Could you give me an update on... 是礼貌询问进展的标准句型；A、B、D 都带有命令或质问意味，容易让合作方不适。", key_point="礼貌询问进展句型选择"),
            q_text("fillBlank", '填空：用介词补全短语。句意：我能了解一下预算审批的最新进展吗？（用 an update on 结构） 英文句子：Could you give me an update ____ the budget approval?', "on", "an update on... 是固定搭配，on 后面接需要了解进展的具体事项；不用 in 或 about。", template="Could you give me an update ____ the budget approval?", key_point="an update on 介词搭配"),
            q_choice("Just following up on 后面应该接什么？下面哪句填空后语法正确？", ["Just following up on yesterday's meeting notes, have you had a chance to review them?", "Just following up on I sent you yesterday, have you replied?", "Just following up on did you read my email?", "Just following up on because the deadline is near."], 0, "Just following up on 后接名词短语 yesterday's meeting notes；B、C、D 横线处后面接的都是完整句子或疑问句，不能跟在介词 on 后面。", key_point="Just following up on 后接名词性成分"),
            q_text("sentenceTransform", "句式改写：把生硬的质问「Why haven't you sent the invoice?」改写成以 When do you expect to... 开头的礼貌询问句（寄出发票用 send the invoice）。", ["When do you expect to send the invoice?"], "When do you expect to 后接动词原形 send，再加宾语 the invoice 和问号；不要写成 expect to sending。", key_point="质问句改 expect to 礼貌问句", wrong={"When do you expect to sending the invoice": "expect to 后接动词原形，不能加 -ing。"}, rules=[(r"\bexpect\s+to\s+\w+ing\b", "expect to 是不定式结构，后面接动词原形，不加 ing。")]),
            q_multi("（多选）下列哪些句子属于礼貌且有效的催办表达？", ["A gentle reminder that the survey closes at noon today.", "Why haven't you done this simple task yet?", "Could you let me know when we can expect the final version?", "Just following up on my message from Monday."], [0, 2, 3], "A gentle reminder that...、礼貌询问何时能收到最终版、Just following up on... 都是建设性催办；B 用 Why haven't you... 指责对方连简单任务都没做，语气生硬。", key_point="礼貌催办语气判断"),
            q_text("errorCorrection", "改错：把这句过软的缺项句改通顺——原句想表达“温馨提醒：付款截止日期是周五”，但写成了 A gentle reminder that the payment due on Friday. 请写出改正后的完整英文句子。", ["A gentle reminder that the payment is due on Friday."], "that 后面的从句里 payment 是主语，due 是形容词（到期的），中间必须加 be 动词 is 才能构成完整句子 is due on Friday；介词 on Friday 原本就是对的。", key_point="A gentle reminder that 后完整句结构"),
            q_order("按中文意思排列英文词块：温馨提醒：报告需要在今天下午五点前提交。（用 A gentle reminder that 开头，提交写 is due）", "A gentle reminder that the report is due by 5 p.m. today.", "A gentle reminder that 后接完整句 the report is due，时间 by 5 p.m. today 放句尾。", key_point="A gentle reminder that 词序"),
            q_tf("当同事已经答应周二交材料但没交时，直接发“Why haven't you sent it?”通常比“Could you give me an update on the material?”更容易让对方感到被指责。", True, "Why haven't you... 聚焦对方未完成的行为，带有质问色彩；询问 update 则聚焦事情进展本身，更容易得到平和回应。", key_point="催办语气背后的心理原因"),
        ],
        transfer=[
            q_choice("同事拖了两天的接口文档还没给你，你既要催进度又不想伤和气，选哪句？", ["You always delay everything. Send the doc now.", "Could you give me an update on the API doc? If it's blocked, happy to help. We need it for Friday's test.", "Why haven't you written a single page yet?", "Where is my document? You forgot it again."], 1, "这句先礼貌问进展，再询问是否遇到阻碍并表示愿意帮忙，最后给出明确时间锚点（周五测试需要），既坚定又合作；其余三句都在指责人。", key_point="带同理心与时间锚点的催办"),
            q_text("fillBlank", '填空：礼貌询问对方预计何时给出反馈，在横线上填一个助动词。 英文句子：When ____ you expect to share your feedback with the team?', "do", "expect 在这里是实义动词“预计”，主语是 you 的一般现在时疑问句要借助助动词 do，不能用 are，也不能省略。", template="When ____ you expect to share your feedback with the team?", key_point="When do you expect to 结构", wrong={"are": "expect 是实义动词，疑问句要借助助动词 do，不能用 are you expect。"}),
            q_text("translation", "翻译：我想跟进一下周一发的那封邮件。你预计什么时候能回复？（分两句：第一句 Just following up on...，第二句用 When do you expect to reply?）", ["Just following up on my email from Monday. When do you expect to reply?", "Just following up on the email I sent on Monday. When do you expect to reply?"], "following up on 后接名词短语（my email from Monday 或 the email I sent on Monday）；第二句用 When do you expect to reply，reply 保持动词原形。", key_point="following up 与 expect to 组合翻译"),
            q_text("errorCorrection", "改错：把下面生硬的句子改写成以 Just following up on 开头的礼貌句子（只需写出含这个开头的完整一句，跟催上周的报价单，报价单写 the quotation from last week）：Hurry up and send me the quote!", ["Just following up on the quotation from last week.", "I am just following up on the quotation from last week."], "Just following up on 后接名词短语 the quotation from last week 即可构成自然的邮件催办开头，前面加 I am 变成完整句也都正确；不要保留 Hurry up 这种命令词。", key_point="Hurry up 改写为 following up 句型"),
        ],
    ),
]
