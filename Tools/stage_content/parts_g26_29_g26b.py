'第 26 关高频短语：固定搭配、常见语块（每文件不超过 5 个小节）。'
from .schema import make_section, q_choice, q_multi, q_text, q_order


G26_B = [
    make_section(
        "G26", "固定搭配", "collocations", "固定搭配：make、do、take、have 与 pay 的习惯组合", order=3,
        objective="学完能按英语习惯选出 make/do/take/have 的正确搭配，避免把 make a decision 写成 do a decision，并掌握 pay attention to。",
        explanation="固定搭配就是母语者长期形成的“习惯配对”，不能按中文直译。比如中文都说“做”，英语里却分得很清楚：make 强调做出结果或创造，所以用 make a decision（做决定）、make a mistake（犯错）、make a plan（订计划）；do 强调执行任务或动作，用 do homework（做作业）、do a favor（帮忙，注意 a 不能漏，也不写 do favor）、do the dishes（洗碗）。take 常表示“拿走/占用/采取”：take a break（休息一下）、take notes（记笔记，notes 常用复数）、take action（采取行动）；have 常表示“拥有/进行”：have a meeting（开会）、have lunch（吃午饭，三餐前一般不加 a）。另外 pay attention to（注意……）里的 to 是介词，pay 要用过去式 paid 时表示“过去很注意”。这一节不要逐条死背中文，要把“动词+名词”整块读熟。",
        why="写邮件或报告时把 make a mistake 写成 do a mistake，或者把 take notes 写成 make notes（除非是乐谱/笔记特定语境），都会暴露搭配不地道。",
        scenarios=["会议结束前总结：Let's take action and make a decision today.（今天我们采取行动并做个决定。）", "同事辛苦时安慰：You did a great job. Take a break and have some lunch.", "提醒新人注意格式要求：Please pay attention to the date format."],
        rules=[
            "make 搭配结果与创造：make a decision、make a mistake、make a plan；do 搭配任务与帮忙：do homework、do a favor。",
            "take 常搭 break/notes/action：take a break、take notes（常用复数）、take action；have 搭活动与三餐：have a meeting、have lunch。",
            "pay attention to 中 to 是介词，后面接名词或代词宾格，如 pay attention to the details。",
        ],
        examples=[
            ("We need to make a decision before Friday.", "我们需要在周五前做个决定。", "decision 是可数名词单数，前面要加 a，动词用 make。"),
            ("Everyone makes mistakes, so don't be afraid to try.", "每个人都会犯错，所以别怕尝试。", "mistake 的固定搭档是 make，不是 do。"),
            ("Could you do me a favor and take notes for me?", "你能帮我个忙，替我记一下笔记吗？", "do sb. a favor 表示帮某人一个忙；take notes 中 notes 用复数。"),
            ("Let's have a meeting after lunch to review the data.", "午饭后我们开个会过一下数据。", "have a meeting 有冠词 a，have lunch 不加冠词。"),
        ],
        contrasts=[
            ("We should do a decision today.", "We should make a decision today.", "decision（决定）的固定动词是 make，不用 do。"),
            ("He did a mistake in the report and forgot to pay attention on the numbers.", "He made a mistake in the report and forgot to pay attention to the numbers.", "犯错用 make a mistake；pay attention to 固定用介词 to 不用 on。"),
            ("Can you make me a favor? We need to do a meeting.", "Can you do me a favor? We need to have a meeting.", "帮忙固定用 do me a favor，不用 make；开会固定用 have a meeting，不用 do a meeting。"),
        ],
        mistakes=[
            ("按中文“做”一律用 do：do a mistake、do a plan", "英语里 decision、mistake、plan 习惯上归 make 管，do 主要接具体任务。", "把 make 想成“造出一个结果”，把 do 想成“完成一项任务”"),
            ("把 have lunch 写成 have a lunch 或 take lunch", "表示吃正餐用 have lunch/dinner，通常不加冠词 a，也不和 take 搭配。", "三餐名词前记一句口诀：have 加三餐，中间不加 a"),
        ],
        summary="口诀：决定犯错用 make，作业帮忙用 do；休息笔记行动 take，开会吃饭 have；注意后面跟 to。",
        review_tip="列一张四栏表（make/do/take/have），每栏默写三个搭配并各读一遍例句，隔天抽查中文意思。",
        prerequisite='建议已学过第 11 关名词单复数与冠词，知道可数名词单数前要加 a/an。',
        avoid_default="先判断名词属于“结果”“任务”“休息笔记”还是“活动三餐”，再选动词。",
        practice=[
            q_choice("我们需要尽快做一个决定。哪句英文搭配最地道？", ["We need to do a decision soon.", "We need to make a decision soon.", "We need to take a decision for soon.", "We need to have a decision doing soon."], 1, "做决定固定用 make a decision；do a decision 是中式搭配错误，take a decision 在英式正式语体偶见但日常通用规则是 make，其余选项结构不成立。", key_point="make a decision 搭配", hint="想一想 decision（决定）属于“创造结果”，用哪个动词？"),
            q_choice("Don't worry about making a mistake. 这句话是什么意思？", ["别担心订计划", "别担心犯错误", "别担心开会", "别担心记笔记"], 1, "make a mistake 是固定搭配表示犯错、犯错误；注意不是 make a decision（做决定）。", key_point="make a mistake 词义"),
            q_text("spelling", "拼写练习：补全短语“记笔记” take n____（请写出完整的四个或五个字母的复数名词，常用形式为复数）。", ["notes"], "记笔记常用 take notes，notes 是 note 的复数形式，拼写 n-o-t-e-s；不要漏掉末尾的 s，也不要和笔记软件名混淆。", key_point="take notes 复数拼写", hint="单数 note 末尾加 s 变成复数，指多行笔记内容。"),
            q_multi("（多选）下面哪些表达是正确的固定搭配？", ["do homework", "make homework", "do a favor", "do favor"], [0, 2], "do homework（做作业）和 do a favor（帮忙）是正确搭配；homework 的动词要用 do 不是 make；do a favor 中冠词 a 不能省略。", key_point="do homework / do a favor", hint="找两个含 do 的选项，再检查 favor 前有没有 a。"),
            q_text("fillBlank", "填空：连续工作两小时了，我们休息十分钟吧。用正确动词填空（原形）。 英文句子：We have worked for two hours. Let's ____ a break.", "take", "休息一下固定说 take a break，横线上填动词原形 take（前面有情态/祈使语境 Let's，let's 后接动词原形）；不用 do 或 make。", template="We have worked for two hours. Let's ____ a break.", key_point="take a break 搭配", wrong={"do": "休息不说 do a break，固定搭配是 take a break。"}),
            q_text("fillBlank", "填空：午饭后我们要和供应商开个会。用正确动词填空（原形）。 英文句子：After lunch, let's ____ a meeting with the supplier.", "have", "开会固定搭配 have a meeting，let's 后填动词原形 have；make a meeting 不是习惯搭配。", template="After lunch, let's ____ a meeting with the supplier.", key_point="have a meeting 搭配"),
            q_text("errorCorrection", "改错：请写出改正后的完整英文句子。She pays a lot of attention in small details, so she often takes notes and does a favor well.", ["She pays a lot of attention to small details, so she often takes notes and does a favor well."], "句中只有 pay attention to 的介词错了，attention 固定和 to 搭配不用 in；后半句 takes notes 和 does a favor 都是正确的，不要误改。", key_point="pay attention to 精准改错"),
            q_order("按中文意思排列英文词块：我们应该立即采取行动。（采取行动用 take action）", "We should take action right now.", "主语 We 后接情态动词 should，should 后接动词原形 take，再排宾语 action 和时间状语 right now。", key_point="take action 句中位置"),
        ],
        transfer=[
            q_choice("同事请你帮忙调一下投影仪，客气地开场可以说哪句？", ["Could you do a favor for me?", "Could you make a favor for me?", "Could you take a favor for me?", "Could you have a favor for me?"], 0, "帮忙固定用 do a favor（do sb. a favor 或 do a favor for sb.）；make/take/have 都不与 a favor 搭配。", key_point="do a favor 情境迁移"),
            q_text("fillBlank", "填空：做作业的时间到了，用正确动词原形填空。 英文句子：It's seven o'clock. It's time to ____ your homework.", "do", "做作业固定搭配 do one's homework，所以横线填 do；homework 是不可数名词，不要说 do a homework，动词也不用 make。", template="It's seven o'clock. It's time to ____ your homework.", key_point="do homework 搭配", wrong={"make": "homework 的固定动词是 do，不是 make。"}),
            q_text("translation", "翻译：昨天我们开了一个会，并做了两个决定。（开会用 have a meeting 过去式 had，做决定用 make 过去式 made）", ["Yesterday we had a meeting and made two decisions.", "We had a meeting yesterday and made two decisions."], "have 的过去式是 had，make 的过去式是 made，两个都是不规则变化；two 后面的 decision 要用复数 decisions。", key_point="have/make 过去式搭配翻译", wrong={"Yesterday we had a meeting and maked two decisions": "make 是不规则动词，过去式是 made 不是 maked。"}, rules=[(r"\bmaked\b", "make 的过去式是不规则变化 made。")]),
            q_text("errorCorrection", "改错：写出改正后的完整英文句子。He didn't pay attention to his homework, so he did three mistakes yesterday.", ["He didn't pay attention to his homework, so he made three mistakes yesterday."], "didn't 和 pay attention to 都正确；错在“犯三个错误”要用 make three mistakes，did 要改成 made（因为 yesterday 用一般过去时）。", key_point="make mistakes 过去时改错"),
        ],
    ),

    make_section(
        "G26", "常见语块", "chunks", "常见语块：让句子衔接自然的整块表达", order=4,
        objective="学完能在邮件和口语化书面消息中正确使用 as soon as possible、in my opinion、on the other hand、by the way、in terms of、at least、for example、in general、a kind of 九块常用语块。",
        explanation="语块就是一串固定搭配的小词，像积木一样整块用，不用现场拼语法。这一节九块按功能分成四组来记最省力：第一组讲时间急迫——as soon as possible（尽快，缩写 ASAP 常见于邮件主题或短句，但正式邮件写全称更礼貌）；第二组表达观点与对比——in my opinion（在我看来）、on the other hand（另一方面）、in general（总的来说）；第三组补充与举例——by the way（顺便说一下）、for example（例如）；第四组限定与范围——in terms of（在……方面/就……而言）、at least（至少）、a kind of（一种/某种，语气不太确定或泛指类别）。注意 in terms of 里的 terms 要加 s，at least 不要写成 at last（at last 是“终于”）。",
        why="用对这些小块，一句话就能显得有条理、有礼貌；混错 in terms of 或把 at least 写成 at last 则会让读者误以为意思完全变了。",
        scenarios=["给客户回消息承诺进度：We will reply to you as soon as possible.", "开会委婉表达不同看法：In my opinion, this plan is safer. On the other hand, it costs more time.", "写方案对比优缺点时举例：In terms of cost, option A is better. For example, ..."],
        rules=[
            "按功能选语块：催进度求快用 as soon as possible；发表看法用 in my opinion；转折对比用 on the other hand。",
            "补充新话题用 by the way（顺便说一下）；举例用 for example，例如后面跟具体例子，可用逗号隔开。",
            "拼写细节要盯紧：in terms of 有 s，at least 是“至少”别写成 at last（终于），a kind of 后面接单数名词（如 a kind of tool）。",
        ],
        examples=[
            ("Please send me the updated file as soon as possible.", "请尽快把更新后的文件发给我。", "as soon as possible 整块放在句末表示“尽快”，as...as 结构不用变形。"),
            ("In my opinion, this tool is useful. On the other hand, it is quite expensive.", "在我看来这个工具很有用。另一方面，它相当贵。", "两个语块放句首都用逗号与主句隔开，形成观点加转折。"),
            ("By the way, the meeting time has changed.", "顺便说一下，会议时间改了。", "by the way 引出顺便补充的信息，语气轻松自然。"),
            ("In terms of quality, this model is good, and we have at least ten options.", "在质量方面这个型号不错，而且我们至少有十个选择。", "in terms of 接名词短语 quality；at least 放在数词 ten 前表示至少。"),
        ],
        contrasts=[
            ("We have at last ten computers in the room.", "We have at least ten computers in the room.", "at least 是“至少”，at last 是“终于”，数量前要用 at least。"),
            ("In term of price, which plan is better?", "In terms of price, which plan is better?", "in terms of 是固定复数形式 terms，不能写成单数 term。"),
        ],
        mistakes=[
            ("把 a kind of 和 kind of（有点儿）混淆", "a kind of 后接名词表示“一种……”（如 a kind of software）；kind of 后面常接形容词表示“有点”（如 kind of tired）。", "看后面接的是名词还是形容词再决定加不加 a"),
            ("把 in my opinion 写成 in my opinions", "opinion 表示个人观点时这个固定短语用单数 opinion，不加 s。", "整块背诵 In my opinion, 带逗号一起记"),
        ],
        summary="口诀：尽快 ASAP 全称写，观点 opinion 单数记；on the other hand 表对比，by the way 补一句；terms 带 s，least 非 last，a kind of 接名词。",
        review_tip="把九个语块做成中文提示卡，看到“尽快、另一方面、顺便、至少、一种”三秒内说出英文整块。",
        prerequisite='建议掌握第 26 关前面三节的常见短语，并具备基本的逗号停顿意识。',
        avoid_default="语块整体记拼写和逗号，不要凭中文逐词拼凑或增减 s。",
        practice=[
            q_choice("客户问什么时候能收到报价，你想表达“我们会尽快回复”，最地道的是哪句？", ["We will reply as soon as possible.", "We will reply as possible as soon.", "We will reply at soon as possible.", "We will reply as last as possible."], 0, "尽快固定结构是 as soon as possible，三个词的位置不能调换，介词是 as 不是 at。", key_point="as soon as possible 结构", hint="两个 as 包住 soon，最后用 possible 收尾。"),
            q_choice("你想在群聊里表达个人观点“在我看来，方案 B 更稳妥”，句首语块用哪个？", ["In my opinion,", "By the way,", "In terms of,", "A kind of"], 0, "In my opinion 表示“在我看来/依我看”，用于引出个人观点；By the way 是顺便说，In terms of 后面要接名词方面，A kind of 后面接单数名词。", key_point="in my opinion 功能辨析"),
            q_text("fillBlank", "填空：补充一个刚才差点忘了说的事情——顺便问一下，周五的活动改到几点？用三词语块填空。 英文句子：____, what time is Friday's event now?", "By the way", "By the way 表示“顺便说一下/顺便问一句”，放在句首后加逗号；注意首字母大写（句首），介词是 By 不是 In。", template="____, what time is Friday's event now?", key_point="by the way 语块填空"),
            q_text("spelling", "拼写练习：写出语块“至少”中缺少的单词（不要写成表示“最后”的词）。句意：这个包至少要五十美元。句：The bag costs at ____ $50.", ["least"], "at least 表示“至少”；least 拼写 l-e-a-s-t，和 last（最后）只中间字母不同，数量前用 least。", key_point="at least 与 at last 拼写区分", template="The bag costs at ____ $50.", wrong={"last": "at last 意思是“终于”，表示数量至少要用 at least。"}),
            q_multi("（多选）下面哪些句子中的语块用得正确？", ["For example, we can test it on Monday.", "On the other hand is, this plan costs more.", "This is a kind of new material.", "We usually start early. In general, it saves time."], [0, 2, 3], "for example（例如）、a kind of（一种，接名词 material）、in general（总的来说）用法都正确；on the other hand 放在句首后面直接加逗号接句子，不能写成 On the other hand is。", key_point="语块句法位置辨析"),
            q_choice("句意：“在成本方面，这个方案更便宜。” 用 in terms of 表达时，哪个句子正确？", ["In term of cost, this plan is cheaper.", "In terms of cost, this plan is cheaper.", "In terms for cost, this plan is cheaper.", "In a terms of cost, this plan is cheaper."], 1, "固定搭配是 In terms of，terms 有 s、介词是 of、前面不加 a；后面接名词 cost，用逗号隔开主句。", key_point="in terms of 拼写细节"),
            q_text("errorCorrection", "改错：写出改正后的完整英文句子。On the other hands, we have at least twenty chairs.", ["On the other hand, we have at least twenty chairs."], "on the other hand 是固定语块，hand 用单数不加 s；后面逗号和 at least twenty chairs 都是正确的，不要多改。", key_point="on the other hand 单数形式改错"),
            q_order("按中文意思排列英文词块：例如，我们可以在周五前测试这个功能。（用 For example 开头）", "For example, we can test this feature before Friday.", "For example 放句首作插入语后用逗号隔开，主句用 we can test + 宾语 this feature + 时间短语 before Friday。", key_point="for example 举例语序"),
        ],
        transfer=[
            q_choice("同事说：“总的来说，这次发布比上次顺利。” 英文哪句最自然？", ["In general, the release went more smoothly this time.", "In terms of, the release went more smoothly this time.", "By the way of, the release went more smoothly this time.", "At least of, the release went more smoothly this time."], 0, "In general 表示“总的来说、一般而言”，放在句首后加逗号最贴切；其他选项后面都需要接具体对象或根本不是语块。", key_point="in general 迁移运用", hint="“总的来说”对应哪个含 general 的语块？"),
            q_text("fillBlank", '填空：这种设备是一种新型传感器。用三个词的语块填空。 英文句子：This device is ____ new sensor.', "a kind of", "a kind of 表示“一种……”，后接名词短语 new sensor；注意中间有 a，不要写成 kind of（kind of 常接形容词表“有点”）。", template="This device is ____ new sensor.", key_point="a kind of 后接名词"),
            q_text("translation", "翻译：另一方面，这个方案能帮助更多人。（用 On the other hand 开头）", ["On the other hand, this plan can help more people.", "On the other hand, this plan will help more people."], "On the other hand 整块放句首，hand 用单数，逗号后接主语 this plan，谓语 can help 或 will help 都可以。", key_point="on the other hand 翻译运用"),
            q_text("errorCorrection", "改错：写出改正后的完整英文句子。In my opinions, this is a kind of good solution in terms of speed.（提示：只需改一个词）", ["In my opinion, this is a kind of good solution in terms of speed."], "固定短语 in my opinion 用单数 opinion 不加 s；后面的 a kind of（一种）和 in terms of speed（在速度方面）都正确，别误改。", key_point="in my opinion 单数改错"),
        ],
    ),
]
