"""G27 常用句型：请求、确认、建议（每文件不超过 5 个小节）。"""
from .schema import make_section, q_choice, q_multi, q_text, q_order, q_free


G27_A = [
    make_section(
        "G27", "请求", "requests", "请求：把命令换成 Could you 和 Would you mind", order=1,
        objective="学完能用 Could you (please) do...? 和 Would you mind doing...? 提出礼貌请求，分清后面该接动词原形还是 -ing 形式。",
        explanation="直接对同事说 Open the window. 或 Send me the file. 虽然语法是祈使句没错，但在不熟的人或跨部门沟通里听起来像下命令。英语里最常用的软化办法有两个：一是 Could you (please) + 动词原形……? 比如 Could you please open the window? 注意 please 放在 you 后面，后面跟的一定是动词原形 open，不要写成 opening 或 to open。二是 Would you mind + doing……? 字面是“你介意做……吗”，实际意思是“麻烦你帮我做……好吗”，语气更委婉，后面必须接动词 -ing 形式：Would you mind opening the window? 最经典的错误就是 Would you mind to open，因为 mind 后面不接 to do，只接 doing。句尾加上感谢或微笑语气会更自然。",
        why="向同事或客户提需求时，句型太硬容易被认为没礼貌；而混错 mind doing 或 could you 后面的动词形式，会直接暴露语法漏洞。",
        scenarios=["请同事帮忙看一段代码：Could you please review this function?", "请邻座调低说话音量或开门：Would you mind opening the door? It's a bit hot.", "请客服或合作方补发资料：Could you send me the invoice again?"],
        rules=[
            "Could you (please) 后面接动词原形，不加 to、不加 -s、不加 -ing：Could you please check...?",
            "Would you mind 后面只接动词 -ing 形式（doing）：Would you mind closing...? 绝不接 to do。",
            "句末记得加问号，礼貌请求还可以在句尾补一句 like this 或 Thank you，但核心句型不能变。",
        ],
        examples=[
            ("Could you please share the latest slides with me?", "你能把最新的幻灯片分享给我吗？", "Could you please 后接动词原形 share。"),
            ("Would you mind sending me the link?", "麻烦你把链接发给我，好吗？", "mind 是及物动词此处接动名词 sending，不能写 to send。"),
            ("Could you help me with this form?", "你能帮我看看这张表怎么填吗？", "Could you 后接原形 help，句尾不加 please 也礼貌自然。"),
        ],
        contrasts=[
            ("Would you mind to open the door?", "Would you mind opening the door?", "Would you mind 固定搭配动名词 doing，不接动词不定式 to open。"),
            ("Could you please to send the file?", "Could you please send the file?", "Could 是情态动词，后面一律接动词原形，不能加 to。"),
        ],
        mistakes=[
            ("写成 Would you mind to do...", "受中文“介意去做”影响误加 to，英语 mind 后只接 doing。", "看到 mind 立刻联想到后面的动词加 ing"),
            ("Could you please 后加动词第三人称或 ing", "Could 本身是情态助动词，后面的实义动词必须用原形，时间由 Could 承担。", "检查横线上的动词是否去掉 s、to 和 ing"),
        ],
        summary="口诀：Could you please 加原形，Would you mind 加 doing；语气要软句末问号，千万别把 to 往里塞。",
        review_tip="把今天最想请别人帮的三个忙分别用 Could you please... 和 Would you mind... 各写一遍，检查动词形式。",
        prerequisite="建议先掌握 G09 动词原形与 -ing 形式的基本区别。",
        avoid_default="先背句型骨架：Could you 后原形、mind 后 ing，再往里填具体动作。",
        practice=[
            q_choice("用 Would you mind... 礼貌地请同事开门，哪句完全正确？", ["Would you mind to open the door?", "Would you mind open the door?", "Would you mind opening the door?", "Would you mind opens the door?"], 2, "Would you mind 后接动词 -ing 形式 opening；to open 和原形 open、三单 opens 都不符合 mind doing 的结构。", key_point="Would you mind doing", hint="mind 后面跟的是 doing，去掉 to。"),
            q_text("fillBlank", "填空：请对方把音乐声关小一点，Could you please 后面填动词原形。 英文句子：Could you please ____ the music? It's a little loud.", "turn down", "Could you please 后面必须接动词原形，turn down（调低）用原形即可；turning down 或 to turn down 都不对。", template="Could you please ____ the music? It's a little loud.", key_point="Could you please + 动词原形"),
            q_text("sentenceTransform", "句式改写：把生硬的命令句改写成 Could you please...? 开头的礼貌请求句。原句：Send me the updated schedule.", ["Could you please send me the updated schedule?"], "Could you please 后接动词原形 send，宾语和宾补 me the updated schedule 原样保留，句末改成问号；不要加 to send。", key_point="祈使句改 Could you please", wrong={"Could you please to send me the updated schedule": "Could you please 后不加 to，直接接动词原形 send。"}, rules=[(r"\bplease\s+to\s+\w+", "please 后面直接接动词原形，不要加 to。")]),
            q_choice("下面四句请求里，动词形式使用正确的是哪一句？", ["Could you checks my code?", "Would you mind to review my code?", "Could you please to review my code?", "Would you mind reviewing my code?"], 3, "只有 Would you mind reviewing... 符合 mind doing；A 错在 checks（要原形 check），B 和 C 错在 mind to / please to（分别应去 to 或去 to 用原形）。", key_point="请求句动词形式综合辨析"),
            q_multi("（多选）下列哪些句子是语法正确且礼貌的请求表达？", ["Could you please help me with this ticket?", "Would you mind to help me with this ticket?", "Could you help me with this ticket?", "Would you mind helping me with this ticket?"], [0, 2, 3], "Could you (please) + 动词原形 help，以及 Would you mind + helping 都正确；Would you mind to help 的 to help 错误，应改为 helping。", key_point="两种礼貌请求句型辨析"),
            q_text("spelling", "拼写检查：写出礼貌请求中“复查/审阅”的动词原形（Would you mind 后要用它的 -ing 形式 reviewing）。", ["review"], "review 拼写为 r-e-v-i-e-w；在 Could you please review... 中用原形，在 Would you mind reviewing... 中双写规则不适用，直接加 ing 为 reviewing（w 不双写）。", key_point="review 拼写与变形"),
            q_order("按中文意思排列英文词块：麻烦你把窗户打开好吗？（用 Would you mind 开头）", "Would you mind opening the window?", "Would you mind 后接 opening，再接宾语 the window，句末用问号；mind 后不能排 to open。", key_point="Would you mind 词序"),
            q_text("errorCorrection", "改错：写出改正后的完整英文句子。Would you mind to send me the invitation?", ["Would you mind sending me the invitation?"], "Would you mind 后面的动词要用 -ing 形式，把 to send 改成 sending 即可，句末保留问号。", key_point="mind to do 改错", wrong={"Would you mind send me the invitation": "只去掉 to 还不够，mind 后面要接 sending（-ing 形式）。"}, rules=[(r"\bmind\s+to\s+\w+", "mind 后接 doing，把 to do 改为动词 -ing 形式。")]),
        ],
        transfer=[
            q_choice("跨部门同事不太熟，你想请他帮忙确认一份报价单，下面哪句语气最合适？", ["Give me your answer now.", "Could you please check this quote when you have a moment?", "Why don't you check this quote immediately?", "You must check this quote for me."], 1, "Could you please 礼貌委婉，when you have a moment（有空时）进一步给对方缓冲空间；其余三句都是命令或强硬要求。", key_point="跨部门请求语气选择"),
            q_text("fillBlank", '填空：礼貌请求别人把充电器借给你用一小时，横线上填动词 lend（借给）的正确形式。 英文句子：Would you mind ____ me your charger for an hour?', "lending", "lend 表示“借给、借出”，Would you mind 后接动词 -ing 形式，所以填 lending；borrow 是“向人借入”，主语方向不同，且原形 lend 也不符合 mind doing。", template="Would you mind ____ me your charger for an hour?", key_point="Would you mind doing 情境运用"),
            q_text("translation", "翻译：你介意帮我把这个箱子搬下去吗？（用 Would you mind...? 搬写 carry，箱子写 this box，下楼写 downstairs）", ["Would you mind carrying this box downstairs?", "Would you mind helping me carry this box downstairs?"], "Would you mind 后接 carrying 或 helping；若用 helping me carry，help 后面 carry 用原形也符合 help sb. (to) do 的规则，两种写法均自然正确。", key_point="mind doing 情境翻译"),
            q_text("errorCorrection", "改错：写出改正后的完整英文句子。Could you please opening the file and telling me the password?", ["Could you please open the file and tell me the password?"], "Could you please 后接动词原形 open，and 并列第二个动词也用原形 tell，不能用 opening 和 telling。", key_point="并列谓语动词原形改错", wrong={"Could you please open the file and telling me the password": "and 连接并列谓语，tell 也要用原形。"}),
        ],
    ),

    make_section(
        "G27", "确认", "confirmation", "确认：Just to confirm 把误会说在前面", order=2,
        objective="学完能用 Just to confirm、Did I get it right that...、Do you mean... 和 Could you confirm whether... 核对时间、范围和意思。",
        explanation="很多沟通事故不是因为听不懂，而是双方“以为自己听懂了”。确认类句型就是用来把脑中的理解说出来请对方核对。最轻松的开头语块是 Just to confirm, ...（我确认一下……），后面可以直接跟一个一般疑问句，比如 Just to confirm, are we meeting at three? 或者逗号后接陈述内容，但最稳的是接疑问句核对。Did I get it right that...? 意思是“我理解得对吗：……？”，that 后面跟一个陈述句语序的小句，如 Did I get it right that the deadline is Friday? Do you mean...? 用于确认对方具体指什么：Do you mean the blue folder? Could you confirm whether...? 更正式，whether 表示“是否”，后面接陈述语序，不能写成 whether is it。注意：确认句型后接小句时一律用陈述语序（the meeting is...），只有 Just to confirm, 后面可以直接接一般疑问句语序。",
        why="在排期、价格、责任范围上用错确认句式或把从句语序写颠倒，会让对方更糊涂，错失纠正误解的机会。",
        scenarios=["会议约好后发消息核对：Just to confirm, we will meet at 3 p.m. in Room 402.", "客户说“尽快”，你追问确认具体含义：Could you confirm whether you mean this Friday?", "复述需求后核对：Did I get it right that you need only the summary, not the full data?"],
        rules=[
            "Just to confirm, 后面可以直接加一般疑问句（如 are we meeting at three?），语气简洁自然。",
            "Did I get it right that... 和 Do you mean... 后面的从句用陈述语序，主语在前动词在后。",
            "Could you confirm whether... 表示确认“是否……”，whether 从句内同样用陈述语序（whether the price includes tax）。",
        ],
        examples=[
            ("Just to confirm, is the training on Thursday morning?", "我确认一下，培训是在周四上午吗？", "Just to confirm 后用一般疑问句语序 is the training。"),
            ("Did I get it right that the report only covers Asia?", "我理解得对吗：这份报告只覆盖亚洲？", "that 后接陈述语序 the report only covers，不倒装。"),
            ("Do you mean the second version or the third one?", "你的意思是第二个版本还是第三个版本？", "Do you mean 后直接接被询问的名词短语。"),
            ("Could you confirm whether this fee includes shipping?", "你能确认一下这笔费用是否包含运费吗？", "whether 表示是否，从句中 this fee 在前、includes 在后。"),
        ],
        contrasts=[
            ("Could you confirm whether is the price final?", "Could you confirm whether the price is final?", "whether 引导的从句要用陈述语序 the price is，不能写成疑问倒装 is the price。"),
            ("Did I get it right that when is the deadline?", "Did I get it right that the deadline is Friday?", "that 后接被确认的具体陈述内容，不要把特殊疑问句直接塞在 that 后面。"),
        ],
        mistakes=[
            ("whether 从句里倒装：whether does he...", "whether 是从属连词引导宾语从句，宾语从句语序固定为“主语+谓语”。", "把 whether 当成陈述句开头来排词序"),
            ("Just to confirm 后写成 Just confirm", "Just to confirm 是不定式作评注性短语的固定说法，省略 to 就变成命令对方确认了。", "句首固定写 Just to confirm 带逗号"),
        ],
        summary="口诀：Just to confirm 后可直接问；that 和 whether 后不倒装；Do you mean 问指代，确认用对最省心。",
        review_tip="拿刚才确认过的 3 个信息（时间、地点、范围），分别用 Just to confirm 和 Did I get it right that 改写核对。",
        prerequisite="建议熟悉 G09/G10 的一般疑问句语序，并能区分陈述句语序。",
        avoid_default="先判断开头是 Just to confirm 还是 that/whether 从句，再决定要不要倒装。",
        practice=[
            q_choice("你想确认“我们是不是真的改到周五开会”，Just to confirm 开头哪句最自然？", ["Just to confirm, do we change to meet on Friday?", "Just to confirm, are we meeting on Friday instead?", "Just to confirm, that we meet on Friday?", "Just to confirm, whether we meet on Friday?"], 1, "Just to confirm 后直接接一般疑问句 are we meeting on Friday instead（instead 表示改为周五）；A 动词表达别扭，C 缺谓语，D whether 不宜直接这样跟在逗号后。"),
            q_text("fillBlank", '填空：补全确认句型。句意：我确认一下，截止时间是周四下午五点，对吗？ 英文句子：____, is the deadline Thursday at 5 p.m.?', "Just to confirm", "Just to confirm 固定三词（含 to），后面用逗号隔开再接小句；Confirm 首字母大写，opinion 之类无关。", template="____, is the deadline Thursday at 5 p.m.?", key_point="Just to confirm 拼写"),
            q_choice("下面哪句正确表达“我理解得对吗：新功能下周上线”？", ["Did I get it right that the new feature will launch next week?", "Did I get it right that will the new feature launch next week?", "Did I get it right if the new feature next week launch?", "Did I get right it the new feature will launch next week?"], 0, "Did I get it right that 后接陈述语序 the new feature will launch，主语在前助动词在后；B 倒装错误，C 语序乱且连词不当，D 把 right 位置写错。"),
            q_text("sentenceTransform", "句式改写：把不客气的质问「Is the price final or not? Tell me.」改写成 Could you confirm whether...? 开头的正式确认句（价格最终写 the price is final）。", ["Could you confirm whether the price is final?", "Could you confirm whether this price is final?"], "Could you confirm whether 后接陈述语序 the price is final；不要保留 or not 也可以（whether 本身已含“是否”之意），不要倒装成 is the price。", key_point="whether 从句陈述语序改写", wrong={"Could you confirm whether is the price final": "whether 后面不能倒装，应写成 whether the price is final。"}, rules=[(r"\bwhether\s+(is|are|does|did)\b", "whether 引导从句时用陈述语序，主语放在 be/助动词前面。")]),
            q_multi("（多选）当你没听清客户指的是哪个文件，想确认“你是说蓝色的那个文件夹吗？”，下列哪些句子合适？", ["Do you mean the blue folder?", "You mean which folder, say it again.", "Could you confirm whether you mean the blue folder?", "Did I get it right that you mean the blue folder?"], [0, 2, 3], "Do you mean...、Could you confirm whether you mean... 和 Did I get it right that you mean... 都能礼貌确认指代；B 是生硬命令句，不符合礼貌沟通。", key_point="Do you mean 与确认同义句"),
            q_text("errorCorrection", "改错：写出改正后的完整英文句子。Did I got it right that we meet at noon?", ["Did I get it right that we meet at noon?"], "Did 是过去式助动词，后面动词必须用原形 get，不能写 got；that 后 we meet at noon 用陈述语序是正确的。", key_point="Did I get it right 动词原形"),
            q_order("按中文意思排列英文词块：你的意思是需要两份副本吗？（用 Do you mean... 开头）", "Do you mean we need two copies?", "Do you mean 后面接宾语从句用陈述语序 we need two copies，不需要加 that 也可以，句末问号。", extra=["Do you mean that we need two copies?"], key_point="Do you mean 后从句语序"),
            q_text("translation", "翻译：我确认一下，我们要带的是笔记本电脑，不是平板。（用 Just to confirm 开头，后面接一般疑问句：我们要带笔记本电脑吗，用 are we bringing...；平板写 tablets）", ["Just to confirm, are we bringing laptops, not tablets?", "Just to confirm, are we bringing a laptop, not a tablet?"], "Just to confirm 后接一般疑问句语序 are we bringing，宾语 laptops/tablets 单复数合理即可，not tablets 补充排除范围；不要把语序写成 we are bringing 放在逗号后直接当疑问句（若用句点句号才作陈述确认，本题题干要求一般疑问句）。", key_point="Just to confirm 后疑问语序"),
        ],
        transfer=[
            q_choice("合作方说“我们下周处理”，但不清楚是周一还是周五。你想确认范围，哪句最清楚得体？", ["What day exactly? Don't be vague.", "Could you confirm whether you mean by the end of next week?", "Next week is too late, why?", "Did I get right that next week?"], 1, "Could you confirm whether... 礼貌且把模糊的“下周”具体化为“是否指下周末之前”；其余选项语气生硬或语法残缺。", key_point="确认模糊时间表达"),
            q_text("fillBlank", '填空：核对理解——补全“我理解得对吗”句型的中间部分（共三个词，首词是动词原形）。 英文句子：Did I ____ that you are only in charge of the backend part?', "get it right", "固定句型是 Did I get it right that...，横线上填 get it right；注意 get 用原形，it 在 right 前面。", template="Did I ____ that you are only in charge of the backend part?", key_point="Did I get it right 完整短语"),
            q_text("translation", "翻译：你能确认一下我们是否需要在周三前回复吗？（用 Could you confirm whether...? 需要写 need to reply，周三前写 before Wednesday）", ["Could you confirm whether we need to reply before Wednesday?", "Could you confirm whether we need to reply by Wednesday?"], "whether 后接陈述语序 we need to reply，before Wednesday 和 by Wednesday（到周三为止）都能表达“周三前”的常见意思；不要写成 whether do we need。", key_point="Could you confirm whether 翻译"),
            q_text("errorCorrection", "改错：写出改正后的完整英文句子。Just confirm, does the training start at nine or ten?", ["Just to confirm, does the training start at nine or ten?"], "固定开头语块必须带不定式 to，写成 Just to confirm；逗号后的 does the training start... 疑问语序本身是对的。", key_point="Just to confirm 不可省 to"),
        ],
    ),

    make_section(
        "G27", "建议", "suggestions", "建议：Why don't we、How about 与 I suggest 的语气强弱", order=3,
        objective="学完能用 Why don't we...、How about doing...、I suggest doing... 和 We could... 提建议，并根据关系亲疏选择合适语气。",
        explanation="提建议不是下命令，英语用不同句型控制语气的强弱和委婉程度。最轻松随意的是 How about + doing（……怎么样？），如 How about taking a short break? 注意 about 是介词，后面必须接 doing，不能接动词原形（How about take 错）。Why don't we + 动词原形表示“我们为什么不……呢”，听起来热情、带有邀请感，口语里很常用，如 Why don't we try another approach? We could + 动词原形是轻软的试探：“我们可以……呀”，留给对方很大空间，如 We could move the meeting online。I suggest + doing 比较正式、偏正式建议，suggest 后接动名词 doing（不写 suggest to do），如 I suggest postponing the release。强弱大致记：We could（最轻、给选择）≈ How about（随意协商）→ Why don't we（较积极提议）→ I suggest（正式、带个人判断）。如果想加理由，建议句后面用 because 补一句就更有说服力。",
        why="对上级或客户用 Why don't we 有时显得随意，而对朋友用 I suggest 又显得太正式；同时 suggest doing 和 How about doing 的 -ing 极易漏掉。",
        scenarios=["团队头脑风暴时提议：Why don't we start with the simplest feature?", "讨论午休时间时轻松建议：How about ordering lunch together at noon?", "给合作方写正式建议：I suggest reviewing the contract before signing."],
        rules=[
            "How about 后接 doing（How about going...?）；Why don't we 和 We could 后接动词原形（try、move）。",
            "I suggest 后接 doing（I suggest delaying...），不要写 I suggest to delay。",
            "语气由轻到重记：We could（试探给选项）→ How about（随意商量）→ Why don't we（积极提议）→ I suggest（正式明确建议）。",
        ],
        examples=[
            ("Why don't we ask the customer for more details first?", "我们为什么不先向客户多了解一些细节呢？", "Why don't we 后接动词原形 ask，句末用问号。"),
            ("How about meeting online instead of in person?", "改成线上开会而不是线下见面怎么样？", "about 是介词，后接 meeting 动名词形式。"),
            ("We could use a smaller sample for this test.", "我们可以用一个小一点的样本做这个测试。", "We could 语气委婉，只是提出一种可能性供参考。"),
            ("I suggest checking the logs before restarting the server.", "我建议重启服务器前先检查一下日志。", "suggest 后接 checking（-ing 形式），不能用 to check。"),
        ],
        contrasts=[
            ("How about take a taxi to the venue?", "How about taking a taxi to the venue?", "about 是介词，后面动词要用 -ing 形式 taking，不能用原形 take。"),
            ("I suggest to postpone the launch to next Monday.", "I suggest postponing the launch to next Monday.", "suggest 后接动名词 doing，不接 to do 不定式。"),
        ],
        mistakes=[
            ("把 How about 和 Why don't we 后面结构混用", "about 是介词要接 ing；Why don't we 里 don't 是助动词要接原形。", "分别记死：How about doing 与 Why don't we do"),
            ("以为 We could 是强烈命令", "could 在这里是委婉可能性表达，不是 must（必须），语气其实偏轻。", "想要正式明确要求时改用 I suggest，而不是误读 could"),
        ],
        summary="口诀：about 后 ing、why don't 后原形；suggest 后 ing 不带 to；could 最轻留余地，正式建议用 suggest。",
        review_tip="用四个句型对同一个话题（比如“把例会改到下午”）各写一句建议，体会语气差别。",
        prerequisite="建议了解动词原形和 -ing 形式的基本变化，以及情态动词 can/could 后接原形。",
        avoid_default="先确定句型名，再把对应的 doing 或动词原形规则套上去，别混写。",
        practice=[
            q_choice("用 How about 提议“改天再讨论这个问题”，哪句语法正确？", ["How about discuss it another day?", "How about discussing it another day?", "How about to discuss it another day?", "How about we discussing it another day?"], 1, "How about 后接动词 -ing 形式 discussing；原形 discuss 和不定式 to discuss 都不行。", key_point="How about doing 结构"),
            q_text("fillBlank", "填空：补全建议句。句意：我们为什么不把会议移到下午呢？（用 move 的原形） 英文句子：Why don't we ____ the meeting to the afternoon?", "move", "Why don't we 后接动词原形 move；Why don't we 本身已经是否定的疑问形式，不需要再加 do not。", template="Why don't we ____ the meeting to the afternoon?", key_point="Why don't we + 动词原形"),
            q_choice("你想给领导正式提个建议：“我建议在上线前多做一轮测试。” 最贴切的是？", ["How about doing more testing, boss?", "Why don't we do more testing now?", "I suggest doing one more round of testing before the release.", "We could maybe do testing or not."], 2, "I suggest doing 正式、明确表达建议，适合对上级或正式场合；A 对领导叫 boss 太随意，B 较口语，C 最恰当，D 语气含糊不像明确建议。", key_point="I suggest 语气与场合"),
            q_multi("（多选）下面哪些建议句在语法上是正确的？", ["We could extend the deadline by one day.", "I suggest to extend the deadline by one day.", "How about extending the deadline by one day?", "Why don't we extend the deadline by one day?"], [0, 2, 3], "We could + 原形 extend、How about + doing extending、Why don't we + 原形 extend 都正确；只有 I suggest to extend 错误，应为 suggesting 结构 suggest extending。", key_point="四种建议句型后接形式"),
            q_text("sentenceTransform", "句式改写：把命令句「Use a shared folder for these photos.」改写成委婉试探的建议句，以 We could 开头。", ["We could use a shared folder for these photos."], "We could 后接动词原形 use，原句主语省略的部分补成 We，句末改句号；不要写 We could to use 或 using。", key_point="祈使句改 We could 建议"),
            q_text("errorCorrection", "改错：写出改正后的完整英文句子。How about we order some coffee for the team?", ["How about ordering some coffee for the team?", "Why don't we order some coffee for the team?"], "How about 后应接 ordering（动词 -ing）；如果保留 we order，就要把开头换成 Why don't we 或 What if we，但用 How about 时改成 ordering 最简洁。两个等价改写均已收录。", key_point="How about 结构改错"),
            q_order("按中文意思排列英文词块：我建议今晚先关掉这个通知功能。（用 I suggest 开头）", "I suggest turning off this notification feature tonight.", "I suggest 后接动名词 turning，turn off 是可拆短语名词宾语 this notification feature 跟在 off 后没问题，tonight 放句尾。", key_point="suggest doing 词序"),
            q_text("translation", "翻译：我们不如在线开个十五分钟的短会？（用 Why don't we 开头，开个短会写 have a short meeting，线上写 online）", ["Why don't we have a short online meeting?", "Why don't we have a short meeting online?"], "Why don't we 后接动词原形 have；fifteen-minute / short 修饰 meeting 放前面，online 可放 meeting 前或句尾，两种位置均自然。", key_point="Why don't we 建议翻译"),
        ],
        transfer=[
            q_choice("周五下午大家都很累了，你想用轻松随意的语气提议“要不要去楼下喝杯咖啡？”，选哪句？", ["I suggest that all staff consume coffee downstairs.", "How about grabbing a coffee downstairs?", "We must go downstairs for coffee.", "Do you mean going downstairs for coffee?"], 1, "How about grabbing...（grab a coffee 是口语里“顺便喝杯咖啡”的自然说法）轻松随意；A 像公文规定，C 是命令，D 是确认意思不是提建议。", key_point="How about 轻松场合运用"),
            q_text("fillBlank", '填空：同事提议用线上表格协作，你温和地表示“也可以先用简单的 Excel 模板”，填情态动词。 英文句子：We ____ start with a simple Excel template first if everyone prefers.', "could", "We could 表示“我们可以……”，语气轻软、只是提供一种可选方案，符合“温和地补充可选做法”的语境；must 太强，should 带应该的责任感。", template="We ____ start with a simple Excel template first if everyone prefers.", key_point="We could 委婉建议语气"),
            q_text("sentenceTransform", "句式改写：用 I suggest that we... 改写生硬要求，表达“我建议我们在会议前不做任何修改”（不做修改写 do not make any changes，在会前写 before the meeting）。", ["I suggest that we do not make any changes before the meeting.", "I suggest that we don't make any changes before the meeting."], "I suggest 后除了接 doing，还可以接 that + 主语 + 动词原形的从句；否定用 do not make 或 don't make，其中 make 保持原形，不要写 does not makes。", key_point="suggest that 从句运用"),
            q_free("假设你和同事正在讨论如何减少每周例会的时间，请你写两句不同语气的英文建议（例如一句用 Why don't we 或 How about，一句用 We could 或 I suggest），内容合理、动词形式正确。", "Why don't we limit each topic to ten minutes? We could also share a short update document before the meeting.", ["第一句正确使用 Why don't we + 动词原形 或 How about + doing 提建议", "第二句正确使用 We could + 动词原形 或 I suggest + doing 提出另一条具体建议", "两条建议都围绕缩短会议时间或提高会议效率，语义通顺且句末标点正确"], "自由自评题：对照示例看自己是否把介词 about 后写成 doing、Why don't we 后写成原形；只要内容相关、语法合理即可，不必逐字相同。", key_point="建议句型自主迁移", difficulty=2),
        ],
    ),
]
