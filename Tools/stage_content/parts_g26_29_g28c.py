"""G28 翻译与自主造句：第 7–8 小目标（段落、自由表达）。每文件不超过 5 个小节。"""
from .schema import make_section, q_choice, q_multi, q_text, q_order, q_free


G28_C = [
    make_section(
        "G28", "段落", "step-paragraph", "第七步·段落：把三到四句连成有条理的短文", order=7,
        objective="学完能把同一主题的 3–4 句中文要点按时间或逻辑顺序翻成连贯英文句子，并用正确连接词排成清晰的小段落。",
        explanation="这一步只练什么？从“单句”跨到“三四句的小段落”。一个段落不是把四句英文随便堆在一起，而是要有同一主题（只讲一件事，比如昨天故障处理的经过）、清楚的先后顺序（背景/起因 → 采取的行动 → 结果 → 后续或下一步）和衔接词（First 首先、Then 然后、However 然而、Because 因为、Finally 最后、So 所以）。我们会围绕两个典型小主题练：“昨天系统故障处理经过”和“今天的计划”。比如故障经过的四步逻辑：先说发生了什么（Yesterday morning, the payment service stopped working.），再说怎么排查（First, we checked the error logs.），接着说怎么处理恢复（Then, our engineer restarted the server, and the service came back at ten.），最后说收尾与承诺（Finally, we told the customers what happened.）。为什么前一步稳了才走到这里？第六步你已经会用 because、so、when、if、which 在一句内部建立因果和条件关系了；段落则是在“句与句之间”建立同样的顺序和因果，连接词从句内走到了句间，骨架不变、规模变大。这一步先给你排好逻辑顺序的示范句和连接词选项当支架，练习后半段撤掉连接词提示，让你自己把中文要点对应的英文句子排成连贯段落并补全关键衔接句。",
        why="工作汇报里如果只写三四句互不相关的英文短句、没有时间顺序或连接词，读的人很难快速跟上事情的来龙去脉。",
        scenarios=["在站会或群公告里写昨天故障的简要经过（发生→排查→恢复→后续）。", "写今日工作计划小段落（上午做什么→下午做什么→希望何时完成）。"],
        rules=[
            "排段落顺序先找四根桩：起点（背景/问题）→ 过程第一步（First）→ 过程下一步（Then）→ 收尾（Finally / As a result）。",
            "句间连接词放句首大写后通常加逗号（However, / Then, / Finally,）；两句之间也可以用 and 或 so 连接，保持主语清晰。",
            "一段只讲一个主题：如果是“今天的计划”，不要把无关的昨天午餐菜单塞进来打断主线。",
        ],
        examples=[
            ("Yesterday morning, the app crashed. First, we checked the crash logs. Then, we fixed a memory bug and released a hotfix.", "昨天早上应用崩溃了。首先，我们检查了崩溃日志。然后，我们修了一个内存缺陷并发布了热修复版本。", "时间词 Yesterday 定起点，First 和 Then 标记排查与修复的两步推进。"),
            ("Today I will finish the API test. However, I need access to the test server first.", "今天我会完成接口测试。不过，我需要先拿到测试服务器的访问权限。", "However 放在句首加逗号，表示与前一句计划之间的条件/转折关系。"),
            ("The service recovered at noon. As a result, users can place orders normally again.", "服务在中午恢复了。因此，用户现在可以正常下单了。", "As a result 引出前一句动作带来的结果，让两句因果更清楚。"),
        ],
        contrasts=[
            ("Then, we fixed the bug. Yesterday morning, the system crashed. Finally, users could not log in.", "Yesterday morning, the system crashed. First, users reported login failures. Then, we fixed the bug.", "叙事顺序应该“先出问题→再处理修复”，原句把修复放在故障和后果前面，时间线颠倒。"),
            ("However I checked the logs and found the error immediately.（本句前后逻辑是顺承，误用转折词）", "Then, I checked the logs and found the error.", "Then 表示顺承“接着”，However 表示转折“然而”；排查出原因是顺着前句行动的，不能用 However。"),
        ],
        mistakes=[
            ("句首衔接词后忘加逗号或直接硬接错主语", "First, Then, However 等副词性衔接语放句首时习惯用逗号与主句隔开，帮助读者断句。", "把连接词连同后面的逗号作为一个块记"),
            ("中文“首先…然后…最后”直译成 First…And then…And last…混乱叠加", "First / Then / Finally 已经足够清楚，叠用太多连词会显得啰嗦重复。", "一段四句用 2–3 个衔接词点到为止"),
        ],
        summary="口诀：先定主题再排队，起因在前果在后；First、Then、Finally 挂句首，段落读起来不费劲。",
        review_tip="用中文写出自己昨天做的三件小事，再按“起因→经过→结果”配三个英文衔接词排成四句小段落。",
        prerequisite="已完成 G28 第 6 步（step-clause），能正确使用 because、so、when 等连接词造单句复合句。",
        avoid_default="先按中文时间线或“起因—处理—结果”定顺序，再用衔接词把相邻句子粘起来。",
        practice=[
            q_order(
                "下面是关于“昨天系统故障处理经过”的四句中文要点：①昨天上午十点支付服务停了；②我们先查了错误日志找到坏连接；③然后重启服务，十点半恢复；④最后通知客户并发总结。请把对应的四个英文句子按合理顺序排列（每个词块是一句完整英文句子）：",
                [
                    "Yesterday morning at ten, the payment service stopped working.",
                    "First, we checked the error logs and found a broken connection.",
                    "Then, we restarted the service and it recovered at 10:30.",
                    "Finally, we informed the customers and sent a summary.",
                ],
                "这是典型的“问题发生→初步排查→处理恢复→收尾通知”时间线：第一句点出昨天上午十点故障；First 接排查动作；Then 接重启和恢复结果；Finally 放最后讲通知与总结。四句主语清楚、衔接词依次递进。",
                key_point="故障处理段落四步排序", difficulty=2,
            ),
            q_order(
                "中文要点：“今天的计划”——①今天下午四点前发新版报告；②上午先做用户反馈统计；③中午前把统计结果发给经理；④如果时间够，下午再准备答疑文档。请把对应的四句英文按合理顺序排列：",
                [
                    "First, I will analyze user feedback in the morning.",
                    "I will send the summary to my manager before noon.",
                    "Then, I will prepare the new report and send it before 4 p.m.",
                    "Finally, if time allows, I will prepare the Q&A notes in the afternoon.",
                ],
                "第一句用 First 和 in the morning 定早上起点；第二句 before noon（中午前）紧接上午任务之后；第三句 Then 和 before 4 p.m. 推进到下午；最后一句 Finally 与 if time allows 收束弹性任务。",
                key_point="计划类段落时间顺序排序", difficulty=2,
            ),
            q_choice("下面四个选项都是“昨天故障处理经过”的英文段落，哪一段最连贯、逻辑最顺？", [
                "First, we restarted the service. Yesterday evening the system crashed. Then the crash happened because we fixed nothing.",
                "The service crashed yesterday afternoon. Because users could not log in, we checked the logs at once and found a full disk. We cleared the old logs, so the service recovered in twenty minutes.",
                "We went to lunch yesterday. The service crashed yesterday afternoon. Cats like warm keyboards.",
                "The service recovered at last. It crashed first and nobody checked anything.",
            ], 1, "B 按“发生崩溃→影响用户→立即查日志定位磁盘满→清理恢复”的因果与处理顺序展开，because、so 连接清楚；A 时间线颠倒且语义混乱，C 混入午餐和猫跑题，D 先写恢复再写崩溃且没有逻辑连接。", key_point="连贯段落选择"),
            q_choice("为下面两句英文之间选一个最自然的连接词。句意：‘我们已经修好了登录故障。______，部分用户还需要重新登录一次。’（前后是转折补充关系）", ["Therefore", "However", "First", "Because of"], 1, "修好故障与“仍需重新登录”之间存在轻微转折对比，用 However 加逗号最合适；Therefore（因此）和 Because of（由于）表因果，First 表第一步列举，逻辑不对。", key_point="句间连接词 However 辨析"),
            q_text("fillBlank", '填空：补全连接词使下面三句小段落连贯（用 because 或 so 之一，请仔细读逻辑方向）。 英文句子：The disk was full, ____ our nightly backup failed.', "so", "前一句是原因“磁盘满了”，后一句是结果“备份失败”，用 so 引出结果；不能用 because（because 后该接原因，方向反了）。", template="The disk was full, ____ our nightly backup failed.", key_point="段内因果连接 so", wrong={"because": "横线前是原因、横线后是结果，结果用 so 引出，because 方向相反。"}),
            q_text("fillBlank", '填空：补全顺序衔接词（填 First 或 Then 等一个词，要求句首大写），句意：‘首先，我检查工单列表。’ 英文句子：____, I checked the ticket list this morning.', "First", "放在句首表示步骤起点“首先”，首字母大写写成 First；Then 表示“然后”，不用于最开头第一步。", template="____, I checked the ticket list this morning.", key_point="顺序衔接词 First"),
            q_text("translation", "翻译下面两句连贯小段落（要求两句都用一般过去时，用 then 或 and then 连接先后顺序）：‘下午两点服务恢复了。然后，我们给客户发了确认邮件。’（恢复写 recovered，发邮件写 sent them a confirmation email）", ["The service recovered at two in the afternoon. Then, we sent them a confirmation email.", "The service recovered at 2 p.m. Then, we sent them a confirmation email.", "The service recovered at two p.m. and then we sent them a confirmation email."], "前句主语 The service 用过去式 recovered 和两点时间，后句主语 we 用过去式 sent 加宾语 them 和 a confirmation email；用句号加 Then, 或逗号加 and then 连成一句都可以。", key_point="两句连贯段落翻译", difficulty=2),
            q_multi("（多选）下面哪些句子适合放在同一段“今天的计划”里，而不跑题？", ["I will finish the budget sheet before lunch.", "After lunch, I will call the vendor about delivery.", "Yesterday's concert was great, wasn't it?", "I plan to review the design draft at three."], [0, 1, 3], "A 上午做预算表、B 午饭后联系供应商、D 三点看设计稿都围绕“今天的工作计划”；C 突然聊昨天的演唱会，偏离段落主题。", key_point="段落主题一致性判断"),
        ],
        transfer=[
            q_order(
                "情境：一段“昨天的客户投诉处理经过”，中文要点：①昨天下午收到客户投诉页面打不开；②我们先在手机上复现了问题；③发现是缓存配置写错后改好了配置；④晚上八点客户确认可以正常使用。把对应的四个英文句子排成连贯段落：",
                [
                    "We received a customer complaint about the broken page yesterday afternoon.",
                    "First, we reproduced the problem on our phones.",
                    "After finding a wrong cache setting, we corrected it right away.",
                    "By eight in the evening, the customer confirmed everything worked well.",
                ],
                "按事件链推进：先收到投诉（起点）→ First 说明第一步在手机上复现 → After finding... 说明定位与修改 → By eight... 以最终客户确认收尾。时间与逻辑环环相扣。",
                key_point="新情境叙事段落排序", difficulty=3,
            ),
            q_choice("给下面这段英文选最合适的标题（标题）：First, I replied to urgent emails. Then, I had a short meeting with the design team. In the afternoon, I will test the new login page.", ["昨天晚上的聚餐菜单", "今天的工作安排", "上个月的故障报告", "公司打印机使用说明"], 1, "段落以 First、Then、In the afternoon 串起回复邮件、设计组短会和下午测试登录页，都是今天的工作安排；不是菜单、上月故障或打印机说明。", key_point="概括段落主旨选标题"),
            q_text("fillBlank", '补全过渡句使上下文通顺：上一句说“团队完成了新版本开发”，下一句说“不过，我们决定再多测一天”。中间需要填表示转折的副词（句首大写，后带逗号，本题填单词本身）。 英文句子：The team finished the new build. ____, we decided to test it for one more day.', "However", "前句是完成开发的顺利进展，后句“多测一天”与预期直接上线形成转折，用 However 最合适；Therefore 表结果、Also 表并列补充均不如 However 贴切。", template="The team finished the new build. ____, we decided to test it for one more day.", key_point="However 段落转折衔接"),
            q_text("translation", "翻译这两句连贯小段（指定用一般现在时 will 表计划）：‘今天上午我们会开三十分钟的站会。会后，我会把行动清单发给大家。’（站会写 stand-up meeting，行动清单写 action list）", ["This morning we will have a thirty-minute stand-up meeting. After that, I will send the action list to everyone.", "This morning, we will have a 30-minute stand-up meeting. After the meeting, I will send the action list to everyone.", "This morning we will have a 30-minute stand-up meeting, and after that I will send the action list to everyone."], "时间 This morning 放句首，will have 接会议；第二句用 After that 或 After the meeting 承接前句会议，will send 接宾语 the action list 和对象 everyone。", key_point="计划小段落英文翻译", difficulty=2),
        ],
    ),

    make_section(
        "G28", "自由表达", "step-message", "第八步·自由表达：写清问题、影响和下次更新时间的消息", order=8,
        objective="学完能在不看示例的工作沟通情境里，用书面英文独立写出一条同时包含问题、影响和下次更新时间三要素的清楚消息。",
        explanation="这一步只练什么？前面七步从词、短语、短句、时态、句型、复句走到段落，到这里我们要撤掉大部分脚手架，独立完成真实工作里最常见的一种书面沟通：突发状况同步消息（incident/status message）。一条合格的消息不用华丽辞藻，但必须把三件事写清楚，缺一件对方就会追着追问：第一，问题（Problem）——出了什么状况、什么时候开始或现在什么状态，比如 The checkout service is returning errors since 10:15. 或 The login page is currently unavailable.；第二，影响（Impact）——这对用户或业务造成了什么具体后果，比如 Users cannot complete payments right now. 或 About 20% of customers are affected.；第三，下次更新时间（Next update time）——你什么时候再给大家同步进展，比如 We will post our next update here by 11:30. 或 I will update you again in one hour.（by + 具体时刻表示“最晚到那个时候之前”，in + 时长表示“过多少分钟之后”）。为什么前一步稳了才走到这里？第七步你已经会按顺序组织段落、保持句子连贯了，自由消息本质就是一个“有固定功能模块的三句小段落”，只是把对象从叙述过去换成向同事/客户交代当下。这一步在 practice 里先用半开放填空和选择题帮你把问题句、影响句、时间句各自打磨成地道英文，再把三句串起来；到了 transfer 最后一题，示例也撤掉了，请你自己面对完整情境写出整条书面英文消息（允许合理表达，自由题采用自评对照，不做逐字字符串判分）。",
        why="只报故障不写影响和下次更新时间，会让干等的用户和同事焦虑并反复催问；三要素齐全能减少大量无效追问。",
        scenarios=["在工作群里同步线上服务异常，让大家知道现状、波及范围和下一次跟进时刻。", "给客户发简短进展通告：承认当前问题、说明对交付的影响、承诺下一次同步的具体时间。"],
        rules=[
            "问题句写清“什么东西怎么了”（主语+问题谓语），避免只写 It's broken. 让人不知道坏的是哪个服务。",
            "影响句写具体后果（cannot log in / cannot pay / delayed by two hours 等），最好加范围或用户感受，不空喊很严重。",
            "下次更新时间句给一个明确时间锚点：by 11:30（最晚 11:30 前，含提前）或 in 45 minutes（45 分钟后），不要只写 later（稍后，太模糊）。",
        ],
        examples=[
            ("The order database is responding slowly since 9:40.", "从 9:40 起订单数据库响应变慢。", "问题要素：点明具体系统 order database 和异常表现。"),
            ("As a result, some users are seeing timeout errors when placing orders.", "因此，部分用户下单时会看到超时错误。", "影响要素：As a result 连接问题句，具体说明用户受到的影响。"),
            ("We will give our next update by 11:00 a.m.", "我们会在上午 11:00 前给出下一次进展更新。", "下次更新时间要素：We will give/update... + by + 明确钟点。"),
        ],
        contrasts=[
            ("The system has a problem. Please wait patiently.", "The payment API is timing out right now. Users cannot complete checkout, and we will update you again by 4:30 p.m.", "原句只有笼统的“有问题”和“请耐心等”，缺具体影响范围和下次更新时间，读者仍然两眼一抹黑。"),
            ("There is no problem, everything is fine. We will update never.", "The reporting service is temporarily unavailable. Scheduled reports are delayed, and our next update will be at 2:00 p.m.", "报喜不报忧或写 never（永不更新）都不符合同步消息的诚实与确定性要求；应如实说明问题、影响和明确下次时间。"),
        ],
        mistakes=[
            ("只写现象不写影响", "同事看到“接口超时”不知道是否影响付款，会反复来问业务能不能用。", "写完问题句后强迫自己加一句 Users cannot... 或 ...is delayed"),
            ("把“下次更新时间”写成动作完成承诺", "写 I will fix it by 3 p.m. 是承诺三点修好；若不确定能否修好，写下次同步时间用 update 更稳妥诚实。", "没把握修好就写 We will update you by 3 p.m.，不随便打包票"),
        ],
        summary="口诀：先点问题哪个坏，再写影响谁受阻；最后一句报下次（by 钟点或 in 分钟），三句成信心里稳。",
        review_tip="今天下班前挑一件手头的真实小延误，按问题、影响、下次更新时间三句模板写一条英文消息并自查三要素是否齐全。",
        prerequisite="已完成 G28 第 1–7 步，能拼写常用词、写正确时态短句并用连接词组织两三句话。",
        avoid_default="写完逐句对照检查：有没有具体故障对象？有没有受影响的人/事？有没有明确的下次更新时间点？",
        practice=[
            q_choice("半开放拼装·第 1 步写“问题”。情境：从上午十点起，登录服务一直返回错误。下面哪句问题描述最清楚准确？", ["Something is wrong somewhere.", "The login service has been returning errors since 10 a.m.", "Users are sad today.", "The weather is bad for servers."], 1, "B 明确写出具体对象 The login service 和异常 has been returning errors 及起始时间 since 10 a.m.；A 太笼统，C 说用户心情不好不是故障本身，D 谈天气跑题。", key_point="问题要素句式选择"),
            q_text("fillBlank", '半开放拼装·补全“问题”句。横线上填两个词，表示“目前无法使用”（用 be 动词正确形式 + unavailable）。 英文句子：The payment page ____ right now.', ["is unavailable"], "主语 The payment page 是单数，所以 be 用 is，加上形容词 unavailable 组成 is unavailable；只填 unavailable 会缺谓语动词，用 are unavailable 则主谓不一致。", template="The payment page ____ right now.", key_point="问题句主系表表达", wrong={"are unavailable": "主语 The payment page 是单数，be 动词要用 is 而不是 are。"}),
            q_choice("半开放拼装·第 2 步写“影响”。承接“登录服务出错”，哪句具体写清了用户受到的影响？", ["The server has some logs.", "As a result, users cannot log in to their accounts.", "We have many computers.", "The office is on the third floor."], 1, "影响句要回答“这事让谁干不成什么了”，B 用 As a result 承接问题并点明 users cannot log in to their accounts，具体清楚；其余选项与影响无关。", key_point="影响要素句式选择"),
            q_text("fillBlank", '半开放拼装·补全“影响”句（用情态动词的否定形式，一个单词缩写或完整形式均可）。句意：受故障影响，客户现在无法提交订单。 英文句子：Customers ____ submit their orders right now.', ["cannot", "can't"], "主语 customers 后用 cannot 或 can't 表示“不能”，后接动词原形 submit；不能写 don't can 或 cannot to submit。", template="Customers ____ submit their orders right now.", key_point="影响句 cannot + 动词原形"),
            q_choice("半开放拼装·第 3 步写“下次更新时间”。下面哪句最清楚地承诺“下一次同步的时间”（且没夸口说一定修好了）？", ["We will update you again by 3 p.m.", "We will fix everything in five seconds, trust me.", "We will tell you later someday.", "No news from us."], 0, "We will update you again by 3 p.m. 明确给出下次同步的最晚时间点，且承诺的是 update（更新进展）而不是盲目保证修好；B 夸口轻诺，C 的 later someday 太模糊，D 拒绝沟通。", key_point="下次更新时间要素表达"),
            q_text("fillBlank", '半开放拼装·补全“下次更新时间”句里的时间介词。句意：我们再过三十分钟会再给大家一次更新（in + 时间段表示“过多久之后”）。 英文句子：We will post another update ____ thirty minutes.', "in", "in thirty minutes 表示“三十分钟后”，介词用 in；on 用于星期日期，at 用于具体时刻点（如 at 3 p.m.）。", template="We will post another update ____ thirty minutes.", key_point="in + 时间段表多久后"),
            q_text("fillBlank", '把三句要素组合成一条连贯消息（按模板填中间那句“影响”的连接开头两词，用 As a result 表示“结果/因此”）。 英文句子：The search service is down. ____, shoppers cannot find products. We will update you by noon.', "As a result", "As a result 是衔接前句问题与后句影响的常用短语，首字母 A 大写；填上后模板展开为完整三句，前后逗号和标点已固定。", template="The search service is down. ____, shoppers cannot find products. We will update you by noon.", key_point="问题与影响之间的衔接"),
            q_order(
                "把下面三句功能不同的英文句子按“问题→影响→下次更新时间”的顺序排成一条完整工作消息（每个词块是一整句）：",
                [
                    "The email server is currently offline.",
                    "This means our team cannot send external messages.",
                    "We will share our next update in forty minutes.",
                ],
                "第一句点明问题（邮件服务器离线）；第二句用 This means... 具体说明影响（团队发不了外部邮件）；第三句给出下次更新时间（四十分钟后同步）。这正对应沟通时先讲清事实、再讲后果、最后给预期的自然顺序。",
                key_point="三要素消息顺序组合", difficulty=2,
            ),
        ],
        transfer=[
            q_choice("综合迁移·情境：在线文档系统从下午两点起无法打开，编辑团队无法协作写稿，技术组预计一小时后再同步进展。哪条消息把三个要素都写全了？", ["The docs tool is annoying. Everyone is complaining. It will be back eventually.", "Since 2 p.m., our online document system has been unavailable. The editorial team cannot edit or publish articles right now. We will post our next update in one hour.", "Our editorial team cannot work today. We don't know why and don't know when it will end.", "We will update you at three. Also, something broke somewhere."], 1, "B 第一句写清问题（在线文档系统自两点不可用），第二句写清影响（编辑团队无法编辑或发布文章），第三句写清下次更新时间（一小时后同步）；A 含糊抱怨、C 两要素缺失且绝望口吻、D 缺影响且信息太碎。", key_point="完整消息三要素识别", difficulty=2),
            q_text("sentenceTransform", "组合迁移：把三句要素写成一条连贯英文消息（可分三句或用 and 连后两句）。第一句问题已给：The reporting tool is down since 8 a.m. 第二句写影响“客户收不到早报”（customers cannot receive their morning reports）；第三句写下次更新时间“我们会在中午十二点前更新”（用 We will update you by noon 或 by 12:00 p.m.）。", ["The reporting tool is down since 8 a.m. Customers cannot receive their morning reports. We will update you by 12:00 p.m.", "The reporting tool is down since 8 a.m. Customers cannot receive their morning reports. We will update you by noon.", "The reporting tool is down since 8 a.m. Customers cannot receive their morning reports, and we will update you by 12:00 p.m.", "The reporting tool is down since 8 a.m. Customers cannot receive their morning reports, and we will update you by noon."], "第一句保留原问题句；第二句用 Customers cannot receive their morning reports 说明影响；第三句用 We will update you by 12:00 p.m. 给出下次更新时间。注意 by 后直接接时刻点 12:00 p.m. 或 noon。", key_point="三要素消息半开放组合", difficulty=3),
            q_text("errorCorrection", "改错：下面这条消息缺 be 动词且“下次更新时间”表达不通顺，请写出改正后的完整英文消息（保持三句结构，时间 noon 保留）。The VPN is unavailable. Users cannot connect remote office. We will update you in noon.", ["The VPN is unavailable. Users cannot connect to the remote office. We will update you by noon.", "The VPN is unavailable. Users cannot connect to the remote office. We will update you before noon."], "原句第二句 connect 后漏了介词 to（connect to the remote office 连接到远程办公系统）；第三句时间介词用错，noon 是具体时刻点，表示“中午前更新”要用 by noon 或 before noon，in noon 不成立。", key_point="消息中的介词与表达准确性改错", difficulty=3),
            q_multi("（多选）在正式故障同步消息里，哪两种做法更专业、更符合三要素要求？", ["写清楚问题开始的准确时间，如 since 9:15 a.m.", "写 We will update you by 4 p.m. 给对方确定的预期", "写 I promise it will be fixed in five minutes! 即使没有把握", "写 The impact is unknown and we have nothing to say."], [0, 1], "精确起点时间（since 9:15 a.m.）让问题更具体，承诺下次更新时间（by 4 p.m.）给出确定预期；C 无把握却做夸张保证不专业，D 完全不给读者有用信息。", key_point="专业同步消息表达策略"),
            q_free(
                "不看示例，独立完成书面英文写作：你在项目组里负责客户支持。今天下午 2:20，订单查询接口突然大量超时；这导致大约四分之一（about 25%）的客户在 App 里查不到自己的订单；你们正在排查，并计划在下午 3:00 前给客户/群里发下一次进展更新。请用英文写一条包含“问题、影响、下次更新时间”三要素的完整书面消息（建议 3 句，自评对照，合理表达均可）。",
                "At 2:20 p.m., the order inquiry API started timing out heavily. Because of this, about 25% of our customers cannot view their orders in the app. We are investigating now and will send our next update by 3:00 p.m.",
                [
                    "问题要素：明确写出出了什么问题（订单查询接口/相关服务超时或异常，点明具体对象而非只写 something is wrong）",
                    "影响要素：明确写出造成的具体后果（约 25% 的客户在 App 里无法查看/查询订单，后果清楚可感）",
                    "下次更新时间要素：明确写出下一次同步的时间点或期限（如 by 3:00 p.m. 或 in 40 minutes 等具体可核对的时间表达）",
                    "基本语法与可读性：每句都有清晰主语和谓语，动词时态合理（过去起始用过去时或完成时、当前影响用一般现在时、未来更新用 will），无妨碍理解的拼写错误，句子读起来连贯自然",
                    "允许合理表达：只要意思准确覆盖三要素且英文自然，用词和句型不必与示例逐字相同",
                ],
                "这是一道自评对照题（不计客观唯一字符串分）。对照示例看自己有没有把三件事各用一句完整英文说清楚：第一句答“什么坏了/怎么了”，第二句答“影响了谁、影响多大”，第三句答“下一次什么时候再同步”。如果你的句子更简洁但三要素齐全、语法通顺，同样优秀；不要为了追求复杂句型而漏掉三要素之一。",
                key_point="G28 自由消息综合应用：问题+影响+下次更新时间",
                difficulty=3,
            ),
        ],
    ),
]
