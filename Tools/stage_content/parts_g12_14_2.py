"""G12 sections 4-7: manner, time prepositions, place prepositions, dates & timezones."""
from .schema import make_section, q_choice, q_multi, q_tf, q_text, q_order, q_free


G12_MANNER = make_section(
    "G12", "方式", "manner",
    "方式副词：形容词加 -ly，good→well 与 hard/hardly 辨析",
    order=4,
    objective="学完能用形容词加 -ly 的方式副词说明动作怎么做，正确处理 carefully、well、hard/hardly 以及 fast/early/late 同形现象。",
    explanation=(
        "先分清一句话想说什么：如果想说明“人、东西是什么样的”，用形容词；如果想说明“动作做得怎么样”，通常用方式副词，放在动词或宾语后面。"
        "比如描述一次查询：The query is slow.（这次查询很慢——slow 是形容词，说明查询这个东西慢）和 The query runs slowly.（查询运行得很慢——slowly 是副词，修饰动词 runs）。"
        "规则拼写：一般形容词直接加 -ly（quick→quickly, slow→slowly）；careful 本身以字母 l 结尾，再加 ly 会出现两个 l，写成 carefully（最易漏写一个 l！）；"
        "辅音+y 结尾把 y 变 i 加 -ly（easy→easily, happy→happily）；不发音 e 结尾一般保留 e（nice→nicely）。"
        "几组特殊词必须单独记：good（好的）对应的副词是 well（好地），He plays well；hard 本身就是副词，意思是“努力地”（work hard），而 hardly 意思是“几乎不”（I can hardly hear you），两者意思完全不同；"
        "fast、early、late 是“同形词”——形容词和副词长得一模一样：a fast car / He runs fast；an early bus / We arrived early；a late train / He came late。注意 fastly 不存在，lately 意思是“最近”而不是“迟到”。"
    ),
    why=(
        "描述软件跑得快不快、同事做事细不细心、指令有没有被执行好，都要区分形容词和方式副词。写 He works hardly（他几乎不工作）和 He works hard（他工作很努力）意思正好相反，职场沟通很容易闹误会。"
    ),
    scenarios=[
        "在反馈里说明某个功能运行得快还是慢（slow query / runs slowly）",
        "评价同事做事是否认真仔细（do the work carefully）",
        "说明某人英语或某项技能掌握得好不好（speak English well）",
    ],
    rules=[
        "修饰动作“怎么做”用方式副词，通常放在动词或宾语后面：The app runs quickly. / She did the work carefully.",
        "修饰名词或跟在 be 后说明事物性质用形容词：a slow query / The query is slow，不要用 slow 去修饰 runs。",
        "一般加 -ly（quick→quickly）；l 结尾再加 ly 双写 l（careful→carefully）；辅音+y 变 y 为 i（easy→easily）。",
        "good 变副词用 well：He is a good singer. 对比 He sings well.（不能写 sings good）。",
        "hard 是“努力地”，hardly 是“几乎不”；fast、early、late 作副词时不加 -ly（没有 fastly，lately 意为“最近”）。",
    ],
    examples=[
        ("The query is slow, so it runs slowly.", "这次查询很慢，所以它运行得慢。", "前句 is slow 用形容词说明 query；后句 runs slowly 用副词说明动作"),
        ("She closed the door quietly.", "她轻轻地关上了门。", "quiet→quietly，放在动词和宾语后面"),
        ("He is a good driver, and he drives carefully.", "他是个好司机，开车很小心。", "good 修饰名词 driver；carefully 注意两个 l"),
        ("We arrived early, but the shop was still closed.", "我们到得很早，但店还没开门。", "early 既是形容词也是副词，这里作副词不加 ly"),
    ],
    contrasts=[
        ("The new app runs quick.", "The new app runs quickly.", "runs 是动作，说明“运行得怎么样”要用方式副词 quickly；quick 是形容词，只能修饰名词或放在 be 后。"),
        ("She did the work good.", "She did the work well.", "修饰动作 did 要用 good 对应的副词 well；good 是形容词，不能这样修饰动词。"),
        ("He works hardly every day and finishes first.", "He works hard every day and finishes first.", "hardly 意思是“几乎不”，与后半句“最先完成”矛盾；表示“努力地工作”要用 hard。"),
        ("He runs very fastly, and we arrive earlily.", "He runs very fast, and we arrive early.", "fast 和 early 本身就是副词形式，直接放在动词后使用，英语里没有 fastly 或 earlily。"),
    ],
    mistakes=[
        ("carefuly（只写一个 l）", "忘记 careful 末尾已经有一个 l，加 -ly 要保留原 l 再加 ly", "把 careful + ly = carefully 当整体拼写背下来"),
        ("goodly 或 sings good", "不知道 good 对应的副词是 well，或以为形容词能直接修饰动作", "一见到修饰动作“做得好”就条件反射写 well"),
        ("把 hardly 当成“努力地”", "被词尾的 -ly 误导，其实 hardly 已经变成“几乎不”", "把 hard（努力）和 hardly（几乎不）对比中文记牢"),
    ],
    summary="方式副词口诀：修饰动作加 -ly，careful 双 l 别漏掉；good 变 well 要牢记，hard 努力 hardly 几乎不，fast/early/late 不变形。",
    review_tip="复习时写两组小对比：slow query / runs slowly，good worker / works well，再默写 carefully、easily、hardly 三个词的中文意思。",
    prerequisite="认识常见形容词（quick, slow, careful, good, easy）和句子的基本动作动词。",
    avoid_default="先看空格修饰的是名词还是动作：修饰动作才考虑方式副词，再检查拼写特殊词。",
    practice=[
        q_choice(
            "选择正确的词形填空 — Please speak ____ so everyone can understand you.",
            ["slow", "slowerly", "slowness", "slowly"], 3,
            "空格修饰动词 speak（说），要用方式副词；slow 加 -ly 变 slowly。slow 是形容词不能直接修饰 speak，slowerly 不存在，slowness 是名词“缓慢”的意思。",
            hint="空格说明“说”这个动作的方式，用形容词 slow 加后缀", avoid="判断修饰谁：修饰动词用副词，修饰名词才用形容词。",
            key_point="形容词加 -ly 变方式副词",
        ),
        q_text(
            "spelling",
            "拼写练习：写出形容词 careful 对应的方式副词（认真地、仔细地，一个英文单词）",
            "carefully",
            "careful 末尾已经有一个字母 l，再加后缀 -ly 时要保留原来的 l，所以 carefully 中间有两个连续的 l：careful + ly = carefully。只写一个 l 的 carefuly 是最高频的拼写错误。",
            hint="careful 本身以 l 结尾，后面接 ly 时 l 不能合并", avoid="默写时先写完整单词 careful，再往后接 ly。",
            key_point="carefully 双 l 拼写",
            wrong={"carefuly": "careful 末尾的 l 要保留，再加 -ly，所以 carefully 有两个 l。"},
        ),
        q_choice(
            "选择正确的词填空 — She did well on the test because she answered the questions ____.",
            ["careful", "careless", "carefully", "carefuly"], 2,
            "answered 是实义动词，用副词修饰“回答得很仔细”，careful 加 -ly 得到 carefully（两个 l）。careful 是形容词，careless 是形容词“粗心的”，carefuly 少写了一个 l。",
            hint="修饰 answered 用副词，而且 careful 加 ly 要留两个 l", avoid="写完 carefully 后数一数中间是不是有两个 l。",
            key_point="carefully 在句中的运用",
        ),
        q_text(
            "fillBlank",
            "填空：用括号内 easy 的正确副词形式填空（只填一个词）— The instructions were clear, and we finished the task ____. (easy)",
            "easily",
            "修饰动词 finished 要用副词；easy 是辅音字母 s 加 y 结尾，变副词先把 y 改成 i 再加 -ly，得到 easily。不能写 easyly（没把 y 变 i），也不能用形容词 easy。",
            hint="easy 以辅音字母加 y 结尾，先变 y 为 i 再加 ly", avoid="和 easy→easier 一样先变 y 为 i，只是后缀换成 -ly。",
            key_point="辅音+y 变副词 easily", template="The instructions were clear, and we finished the task ____.",
        ),
        q_choice(
            "选择正确的词填空 — Tom is a good cook. He cooks really ____.",
            ["well", "good", "goodly", "best"], 0,
            "第二句 cooks 是实义动词，要用 good 对应的副词 well 来修饰“做饭做得好”。good 是形容词只能修饰 cook（名词），goodly 不是“做得好”的副词，best 是最高级这里没有比较范围。",
            hint="good 的副词兄弟是一个很短的常用词（不是加 -ly）", avoid="记住固定搭档：a good cook = cooks well。",
            key_point="good 的副词形式 well",
        ),
        q_choice(
            "选出意思为「我工作很努力」的一句英文：",
            ["I work hardly.", "I hardly work.", "I work hard.", "I hardly work hard."], 2,
            "work hard 表示“工作努力”，hard 在这里是副词不加 ly，正确句子是 I work hard。I work hardly 搭配不当；I hardly work 意思是“我几乎不工作”；I hardly work hard 意思变成“我几乎不努力”。",
            hint="“努力地”就是 hard 本身，千万不要加 -ly", avoid="把 hardly 直接翻译成中文“几乎不”再读句子，看意思通不通。",
            key_point="hard（努力地）与 hardly 区别",
        ),
        q_text(
            "errorCorrection",
            "改错：下面句子有一处错误，请写出改正后的完整句子 — He runs very fastly, so he wins the race.",
            ["He runs very fast, so he wins the race.", "runs very fast", "fast"],
            "fast 表示“快地”时副词形式就是 fast 本身，不存在 fastly 这个词。把 fastly 改成 fast 即可，放在动词 runs 后面修饰跑得快。",
            hint="fast 是形容词和副词同形的词，不需要加 -ly", avoid="把 fast、early、late 三个同形副词放在一起记，都不加 -ly。",
            key_point="fast 副词同形不加 -ly",
        ),
        q_tf(
            "判断正误：句子「We arrived early for the meeting.（我们开会到得很早）」中 early 的用法是正确的。",
            True,
            "这句话完全正确。early 作副词表示“早、提前”，直接放在动词 arrived 后面修饰到达的时间，不需要也不能加 -ly（earlily 不存在）。",
            hint="想想 early 是不是形容词与副词同形的词", avoid="看到 early、late、fast 先检查句意，它们本身就能作副词。",
            key_point="early 同形副词用法",
        ),
    ],
    transfer=[
        q_choice(
            "选择正确的词组填空，区分形容词和副词 — The old printer is very ____, so it prints pages ____.（又慢/很慢地）",
            ["slowly; slow", "slow; slowly", "slow; slow", "slowly; slowly"], 1,
            "第一空跟在 is 后面说明打印机这个东西“很慢”，用形容词 slow；第二空修饰动词 prints（打印）说明动作慢，用副词 slowly。正确组合是 slow; slowly。",
            hint="第一空形容机器本身，第二空形容打印动作", avoid="先判断空格前是 is/are（用形容词）还是动作动词（用副词）。",
            key_point="slow 与 slowly 的句中分工",
        ),
        q_text(
            "errorCorrection",
            "改错：下面句子想表达「他说英语说得很好」，但写错了一个词，请写出改正后的完整句子 — He speaks English very good.",
            ["He speaks English very well.", "speaks English very well", "very well"],
            "修饰动词 speaks 要用副词 well，good 是形容词不能修饰 speaks。保留原句其他部分，改成 He speaks English very well 即可（very well 表示“很好”）。",
            hint="句尾想说的是“说得很好”，修饰动词 speaks 要用哪个词", avoid="听到或写到“做得好/说得好”时，先写 well 再检查主谓。",
            key_point="语境中正确使用 well",
        ),
        q_order(
            "排列词块组成英文句子：「她小心地打开了那个盒子」（打开用 opened，盒子用 box，小心的用 careful）",
            "She opened the box carefully.",
            "方式副词 carefully 放在动词短语 opened the box 后面，说明“怎样打开盒子”。不要把 carefully 塞进 opened 和 the box 中间（She opened carefully the box 不是基础规范语序）。",
            hint="先排完整动作 She opened the box，最后放方式副词", avoid="方式副词放句末最稳，避免插在动词和宾语之间。",
            key_point="方式副词置于句末的语序",
        ),
        q_free(
            "用英文写两句话对比同一件事的名词描述和动作描述（写完后对照自评）：选 slow 或 quick，写一句「……很慢/很快」和一句「……运行/做得很慢/很快」。",
            "The app is slow. It runs slowly.",
            ["第一句用形容词（slow/quick）跟在 be 动词后描述事物", "第二句用对应的方式副词（slowly/quickly）修饰动作动词", "两句意思连贯，没有混用形容词修饰动作", "拼写和标点正确"],
            "自评时检查两对搭档有没有配对正确：be + 形容词（The app is slow）对应的是 动作动词 + 副词（It runs slowly）。参考句用 slow/slowly，你也可以用 quick/quickly 写一组新的。",
            hint="第一句用 is + 形容词，第二句用 runs/does + 副词", avoid="第二句动词后不要再用形容词原级。",
            key_point="形容词与方式副词对比造句",
        ),
    ],
)


G12_TIME_PREP = make_section(
    "G12", "时间", "time-prepositions",
    "时间介词：in/on/at 与 since/for/until/by",
    order=5,
    objective="学完能按时间范围大小选用 in/on/at（含 on Monday morning、at noon/night），并区分 since/for、until/by 的基础用法。",
    explanation=(
        "in、on、at 可以按“时间跨度从大到小”来记：in 管大范围——年（in 2026）、月（in December）、季节（in winter），以及**泛指的**早上、下午、晚上（in the morning, in the afternoon, in the evening）；"
        "on 管具体某一天——星期几（on Monday）、几月几号（on December 23），只要早中晚被具体某天限定了，也用 on：on Monday morning（星期一早上）；"
        "at 管精确的时间点——几点几分（at 3:00 p.m., at 8:30），还有固定搭配 at noon（中午十二点）和 at night（在夜里）。特别注意：in the evening 用 in，但 at night 用 at，这是固定搭配。"
        "另外四个介词：since 后接时间**起点**（since Monday, since 2022，“自……以来”），for 后接时间**长度**（for two hours, for three years，“持续多久”），两者常和 have/has 连用表示持续到现在（G19 会细讲现在完成时，这里先抓介词后的词是起点还是长度）；"
        "until 表示“一直持续到某一刻才停”（The shop is open until 9 p.m. 一直开到九点才关门），by 表示“不迟于、最晚在……之前完成”（Please reply by Friday. 最晚周五前回复，不用等到周五）。"
        "小提醒：this morning、tomorrow、next Monday 前面不用介词（写 next Monday，不写 on next Monday）。"
    ),
    why=(
        "约会议、定截止时间、跨时区沟通全靠时间介词。把 on Monday morning 写成 in Monday morning、把 deadline（截止时间）的 by Friday 写成 until Friday，都可能让别人错过截止期限或扑空。"
    ),
    scenarios=[
        "在日历邀请里写清会议星期、日期和几点几分开始",
        "和海外同事约定资料最晚什么时候发（by）或值班到几点（until）",
        "说明一件事从什么时候开始持续到现在（since/for）",
    ],
    rules=[
        "in 接年、月、季节和泛指的早中晚：in 2026, in May, in summer, in the morning/afternoon/evening。",
        "on 接具体某天、星期、日期，以及具体某天的早中晚：on Monday, on December 23, on Monday morning。",
        "at 接精确时刻和固定点：at 9:30, at 3:00 p.m., at noon（中午）, at night（夜里，固定用 at）。",
        "since 后接起点（since 2022 / since Friday），for 后接时长（for three years / for two hours）。",
        "until 强调动作或状态持续到某时：open until 10 p.m.；by 强调截止期限最晚某时前完成：send it by 5 p.m.。",
        "this / next / last / tomorrow / yesterday 修饰时间词时前面不加介词：写 next Monday、tomorrow morning。",
    ],
    examples=[
        ("We usually do sports in the evening, but today we meet at 6:30.", "我们通常在傍晚锻炼，但今天六点半见面。", "泛指晚上用 in the evening；精确时刻 6:30 用 at"),
        ("The meeting is on Monday morning, not on Sunday.", "会议在星期一早上，不在星期天。", "morning 前有 Monday 限定，用 on Monday morning"),
        ("She has worked here since 2023.", "她自 2023 年起就在这里工作。", "2023 是起始年份（起点），前面用 since"),
        ("He has lived in Shanghai for three years.", "他在上海住了三年（到现在共三年时长）。", "three years 是时间长度，前面用 for"),
        ("The shop is open until 10 p.m., so come back by 9:30.", "商店营业到晚上十点，所以请在九点半前回来。", "until 强调营业状态持续到十点；by 强调不晚于九点半"),
    ],
    contrasts=[
        ("We have a meeting in Monday morning.", "We have a meeting on Monday morning.", "morning 前面有具体星期 Monday 限定，指星期一早上这个具体时段，要用 on 而不是 in。"),
        ("The train leaves in 7:30 a.m.", "The train leaves at 7:30 a.m.", "7:30 是精确时刻，几点几分前用介词 at；in 用在年份、月份或泛指的早中晚前。"),
        ("She has worked here for 2022.", "She has worked here since 2022.", "2022 是起始年份（时间点），表示从哪年开始用 since；for 后面要接 three years 这样的时间长度。"),
        ("Please send me the report until Friday.", "Please send me the report by Friday.", "发送报告是限期完成的任务，表示最晚周五前用 by；until 表示动作一直持续到某时才停，不适合一次性提交动作。"),
    ],
    mistakes=[
        ("at night 写成 in the night（表达夜里固定习惯时）", "at night 是固定搭配用 at，而 in the morning/afternoon/evening 用 in", "单独背固定短语：at noon、at night；其余早中晚用 in the"),
        ("on next Monday / in tomorrow morning", "next、tomorrow、this、last 前面已经能直接定位时间，不需要介词", "看到时间词前是 next/this/last/tomorrow 就不放介词"),
        ("by 和 until 混用导致期限误解", "by 是最晚期限（之前完成即可），until 是持续终点（到点才结束）", "问自己动作是一次性完成（用 by）还是一直持续（用 until）"),
    ],
    summary="时间介词口诀：大用 in、天用 on、点用 at；早中晚泛称 in the，具体某天用 on，noon/night 找 at；since 起点 for 段长，until 持续到 by 期限前。",
    review_tip="复习时在纸上画三个圈：大圈写 in 的例子，中圈写 on 的例子（特别写 on Monday morning），小圈写 at 的例子（at noon, at night），再默写 since/for/until/by 各一句。",
    prerequisite="认识星期、月份和基本时间表达（Monday, morning, 3:00 p.m.）。",
    avoid_default="先看时间词跨度：年月泛称用 in，具体某天用 on，时刻点用 at；since/for 看是起点还是时长。",
    practice=[
        q_choice(
            "选择正确的介词填空（不使用 Roadmap 示范句语境）— My flight to Shanghai leaves ____ December 23.",
            ["on", "at", "in", "by"], 0,
            "December 23 是具体的某一天（12月23日），具体日期前面用介词 on。in 用在月份 in December 或年份 in 2026 前，at 用在几点几分前，by 表示截止期限不符合句意。",
            hint="December 23 有具体的“日”，属于哪一天", avoid="月份前用 in，月份加具体几号后用 on。",
            key_point="具体日期前用 on",
        ),
        q_choice(
            "选择正确的介词填空 — We have a team stand-up ____ Monday morning.",
            ["in", "at", "on", "for"], 2,
            "虽然早上泛称用 in the morning，但这里 morning 前面有 Monday（星期一）限定，指“星期一早上”这个具体某天的时段，要用 on：on Monday morning。",
            hint="morning 前面多了 Monday 这个具体星期限定", avoid="看到早中晚先往后看有没有星期或日期修饰：有就用 on。",
            key_point="on Monday morning 结构",
        ),
        q_text(
            "fillBlank",
            "填空：填入正确的时间介词（只填一个词）— The bookstore opens at 10 a.m. and closes ____ 9:30 p.m.（一直营业到晚上九点半才关门）",
            "until",
            "句意强调商店“一直营业、持续到晚上九点半才停止”，until 表示持续到某个时间点为止，正好符合句意和语境。by 是“最晚在九点半前关门（完成动作）”语义别扭，since/for 后接起点或时长也不符。",
            hint="表示“一直开到……才关门”用哪个表示持续终点的词", avoid="翻译时把 until 直接对应成中文“直到……为止”。",
            key_point="until 表示持续到某时", template="The bookstore opens at 10 a.m. and closes ____ 9:30 p.m.",
        ),
        q_choice(
            "选择正确的介词填空 — We meet ____ noon, right at twelve o'clock.",
            ["in", "on", "by", "at"], 3,
            "at noon 是固定搭配，表示在中午十二点这个精确时间点。noon 前用 at，不用 in 或 on；by noon 虽语法存在但意思是“中午前”，与后面 right at twelve o'clock（就在十二点）冲突。",
            hint="中午十二点的固定短语是 ____ noon", avoid="把 at noon 和 at night 一起作为固定搭配背下来。",
            key_point="固定搭配 at noon",
        ),
        q_text(
            "fillBlank",
            "填空：根据括号里的词判断填 since 还是 for（只填一个词）— I have worked in this office ____ ten years, and I still enjoy it. (ten years)",
            "for",
            "ten years 是一段持续的时间长度（十年），前面用 for 表示“持续十年”。since 后面要接时间起点（如 since 2016 或 since Monday），不能接 ten years。",
            hint="看横线后面的 ten years 是一个时长还是一个起点", avoid="记住判断口诀：for 后数长短（多久），since 后看何时（哪天/哪年）。",
            key_point="for 后接时间长度", template="I have worked in this office ____ ten years, and I still enjoy it.",
        ),
        q_choice(
            "选择正确的介词填空 — She has lived in this city ____ 2021.（从 2021 年住到现在）",
            ["since", "for", "at", "by"], 0,
            "2021 是一个具体的起始年份（时间点），表示“自 2021 年以来”用 since，常和 have/has 连用表示持续到现在。for 后要接 for four years 这样的时长，at 接时刻，by 表示不晚于。",
            hint="2021 是起点年份，不是时间长度", avoid="区分 for four years（时长）和 since 2021（起点）。",
            key_point="since 后接时间起点",
        ),
        q_text(
            "fillBlank",
            "填空：根据中文「泛指的下午」填入介词（只填一个词）— I usually take a walk in the park ____ the afternoon.",
            "in",
            "泛指的早上、下午、晚上用 in the morning / in the afternoon / in the evening，所以空格填 in。这里 afternoon 前面只有 the，没有 Monday 之类的具体某天限定，因此不用 on。",
            hint="in the morning / in the afternoon 的固定搭配", avoid="区分 in the afternoon（泛指下午）和 on Monday afternoon（周一下午）。",
            key_point="in the afternoon 泛指时段", template="I usually take a walk in the park ____ the afternoon.",
        ),
        q_choice(
            "选择正确的介词填空 — You can submit the application ____ Friday.（最晚周五交，周五前哪天交都行）",
            ["until", "since", "by", "in"], 2,
            "括号说明“最晚周五前完成、提前交也可以”，这是典型的截止日期概念，用 by Friday。until Friday 表示“一直持续到周五才交/才停”，与“提前交也行”不符；since 和 in 都不符合语境。",
            hint="抓住关键词“最晚……之前完成”，不是“持续到……才停”", avoid="截止日期（deadline）前优先想到 by。",
            key_point="by 表示截止期限",
        ),
    ],
    transfer=[
        q_order(
            "排列词块组成英文句子：「晚会七点半开始」（开始用 starts）",
            "The party starts at 7:30 p.m.",
            "7:30 p.m. 是精确时刻，前面必须用介词 at；句子主干是 The party starts，再接时间状语 at 7:30 p.m.。不要写 in 7:30 或 on 7:30。",
            hint="先排主语 The party 和动词 starts，再把时刻放最后", avoid="时刻前加 at，不要漏掉介词。",
            key_point="精确时刻前用 at",
        ),
        q_text(
            "errorCorrection",
            "改错：下面句子有一处错误，请写出改正后的完整句子 — We will meet on next Tuesday at the office.",
            ["We will meet next Tuesday at the office.", "next Tuesday"],
            "next、this、last 修饰时间词时前面不加介词，写 next Tuesday 即可，把多余的 on 删掉。后半句 at the office 的地点介词 at 本身是对的。",
            hint="看看 Tuesday 前面的 next 是不是已经确定了时间", avoid="养成看到 next/this/last 就把介词擦掉的习惯。",
            key_point="next 前不用介词",
        ),
        q_text(
            "translation",
            "翻译成英文：会议在星期二晚上七点开始。（会议用 The meeting，开始用 starts，晚上七点这个具体时刻用 7 p.m.）",
            ["The meeting starts at 7 p.m. on Tuesday evening.", "The meeting starts on Tuesday evening at 7 p.m."],
            "七点用精确时刻介词 at：at 7 p.m.；星期二晚上是具体某天的晚上，用 on Tuesday evening。英文里多个时间短语连用时，通常先写小的时间点（at 7 p.m.）再写大的某天（on Tuesday evening），两种顺序都自然可接受，所以两种答案都算对。",
            hint="七点用 at，星期二晚上用 on Tuesday evening", avoid="不要写 in Tuesday evening，也不要把介词 on 漏掉。",
            key_point="具体时间+星期晚上的双介词",
        ),
        q_free(
            "用英文写一句你下周的真实安排（写完后对照自评）：写出哪天（含早/下午/晚上）、几点开始，正确用上 on 和 at（用 will 或直接说安排均可，参考句给出简单写法）。",
            "My English class is on Friday evening at 7:00 p.m.",
            ["星期或具体某天用了介词 on（如 on Friday evening）", "具体时刻用了介词 at（如 at 7:00 p.m.）", "语序自然（时刻和日期顺序合理），没有给 next/this 加多余介词", "句子完整易读"],
            "参考句 My English class is on Friday evening at 7:00 p.m. 把 on Friday evening（哪天晚上）和 at 7:00 p.m.（几点）都写对了。你可以换成自己的星期和时间，对照四项标准检查介词。",
            hint="套公式：活动 + is + on 星期 evening/morning + at 时刻", avoid="检查具体星期几的早中晚有没有用 on。",
            key_point="综合运用 on/at 写时间安排",
        ),
    ],
)


G12_PLACE_PREP = make_section(
    "G12", "位置", "place-prepositions",
    "位置介词：in/on/at、上下方、两者之间与对面",
    order=6,
    objective="学完能正确使用 in/on/at 以及 under/over/between/among/next to/across from 描述物品、建筑和人物的位置关系。",
    explanation=(
        "位置介词先看“空间关系”：in 强调“在里面”（in the box 盒子里、in the drawer 抽屉里，房间和大城市也用 in：in the office, in Shanghai）；"
        "on 强调“贴在表面上”（on the desk 桌面上、on the wall 墙面上挂画、on the second floor 二楼）；"
        "at 把地方当成一个“点”（at the bus stop 公交站、at the door 门口、at the gate 大门口）——对比 She is in the office（她在办公室里面）和 Let's meet at the office gate（我们在办公室大门见）。"
        "接下来六个方位词：under 在正下方（under the table 桌底下）；over 在上方（常指悬在上方或横跨上方、不贴表面，如 a lamp over the desk 桌子上方悬着的灯，对比 on the desk 放在桌面上的灯）；"
        "between 在两者之间，固定搭配 between A and B（两端用 and 连接）；among 在一群（三者以上或不确定个体的群体）之中（among the trees 树林中、popular among students 学生中很受欢迎）；"
        "next to 紧挨着旁边（The printer is next to the computer）；across from 在……正对面（隔着街或桌子面对面：The bank is across from the school）。next to 是并排挨着，across from 是隔着空间面对面，千万别混。"
    ),
    why=(
        "告诉快递员包裹放哪儿、给同事指路去哪个会议室、描述办公室里物品的位置都离不开位置介词。把 across from（对面）说成 next to（旁边），同事可能会走到马路另一边去。"
    ),
    scenarios=[
        "指路告诉别人银行、咖啡馆、地铁站在哪条街对面或哪个建筑旁边",
        "找东西时说明物品在抽屉里、桌子下面、书架上方还是两本书中间",
        "描述座位安排：谁坐谁旁边（next to）、谁坐谁正对面（across from）",
    ],
    rules=[
        "内部用 in（in the box/drawer），表面接触用 on（on the desk/wall），地点当“点”用 at（at the door/bus stop）。",
        "under 在下方（桌底），over 在上方（悬于上方或横跨上方，不接触表面）；接触桌面用 on，悬在上方用 over。",
        "between A and B 表示在 A 和 B 两者之间（连词固定用 and）；among 后接复数群体，表示在一大片之中。",
        "next to 表示紧挨着（并排相邻），across from 表示在对面（隔街、隔走廊或隔桌子相望）。",
        "楼层和墙面固定用 on：on the third floor（在三楼）、on the wall（在墙面上）。",
    ],
    examples=[
        ("The charger is under the table, next to my bag.", "充电器在桌子底下，紧挨着我的包。", "under 表示在下方；next to 表示紧挨着"),
        ("There is a lamp over the desk and a photo on the wall.", "书桌上方有一盏灯，墙上有一张照片。", "over 悬在上方不接触桌面；on the wall 挂在墙表面"),
        ("The pharmacy is between the bank and the cafe.", "药店在银行和咖啡馆之间。", "between A and B 固定用 and 连接两个地点"),
        ("He sits across from me, among the new team members.", "他坐在我对面，周围都是新团队成员。", "across from 正对面；among 在群体之中"),
    ],
    contrasts=[
        ("There is a picture in the wall.", "There is a picture on the wall.", "画挂在墙面外表面用 on the wall；in the wall 指嵌进墙体内部（如墙里的洞），用来描述挂画不合适。"),
        ("The shop is between the bank or the cafe.", "The shop is between the bank and the cafe.", "between 表示在两者之间时固定搭配 between A and B，两端之间用 and 连接，不用 or。"),
        ("My office is in the third floor.", "My office is on the third floor.", "在第几层楼用 on（on the third floor），因为楼层被看作一个层面；in 强调封闭空间内部。"),
        ("He is waiting in the bus stop.", "He is waiting at the bus stop.", "公交站被当成线路上的一个地点“点”，固定用 at the bus stop；in 强调在立体内部。"),
    ],
    mistakes=[
        ("between ... or ...", "between 固定要求用 and 连接两端", "写 between 时顺手在两端中间写 and"),
        ("把 across from（对面）当成 next to（旁边）", "across from 隔着空间面对面，next to 是紧贴着并排", "记 cross（穿过）→ 穿过马路到对面就是 across from"),
        ("把悬在上方不接触的 over 写成 on", "on 要求物体和表面接触，灯悬在天花板下没碰桌面", "想象手摸一摸：摸得到桌面接触用 on，隔着空气上方用 over"),
    ],
    summary="位置口诀：里 in 面 on 点 at；under 在下 over 上；between 两端用 and，among 群中来环绕；next to 紧相邻，across from 正对面。",
    review_tip="复习时看着自己的书桌说五句话：用 on、in（抽屉）、under、next to、over 各说一句真实物品的位置，再换办公室周边练 between 和 across from。",
    prerequisite="认识常见场所与物品名词（table, desk, box, bank, school, door, office）。",
    avoid_default="先想空间画面：是贴着表面、装在内部、正下方、旁边还是隔着街对面，再选对应介词。",
    practice=[
        q_choice(
            "选择正确的介词填空 — Please put the dishes ____ the table, right on top of the wood.",
            ["in", "on", "under", "between"], 1,
            "right on top of the wood 提示盘子直接放在木质桌面上，和桌面接触用 on（on the table）。in 是在里面，under 是在下面（和 on top of 相反），between 要接 A and B 两端。",
            hint="提示词 on top of 说明东西直接放在桌面上", avoid="on the table 是桌面接触，under the table 是桌底，别混淆。",
            key_point="表面接触用 on",
        ),
        q_choice(
            "选择正确的介词填空 — I put my passport back ____ the drawer after checking it.",
            ["at", "on", "in", "over"], 2,
            "抽屉（drawer）是一个有内部空间的容器，护照放进抽屉里面用 in（in the drawer）。on 是放在抽屉外表面上，at 用于门口站点等“点”，over 是悬在上方。",
            hint="drawer 是抽屉，东西装在里面", avoid="容器类名词（box, bag, drawer, room）内部都用 in。",
            key_point="内部空间用 in",
        ),
        q_choice(
            "选择正确的介词填空 — Let's meet ____ the bus stop at five, and then take the No. 2 bus.",
            ["at", "in", "on", "under"], 0,
            "bus stop（公交站）在线路图上看作一个地点“点”，固定用 at the bus stop。in 强调在里面（公交站通常露天），on 贴表面，under 在下面都不合适。",
            hint="公交站、机场、门口这类地点“点”常用哪个小介词", avoid="记固定搭配：at the bus stop / at the door / at the airport。",
            key_point="地点点用 at（at the bus stop）",
        ),
        q_text(
            "fillBlank",
            "填空：从 in / on / under / over 中选一个填入（只填一个词）— A lamp hangs ____ my desk. It is above the desk in the air, not touching it.",
            "over",
            "灯悬在书桌上方空气中、没有碰到桌面（above ... in the air, not touching it），这种上方关系用 over（over my desk）。on 必须接触桌面，under 是下方，in 是内部。",
            hint="above in the air（在空中上方）提示用 over 还是 on", avoid="记住 over 是上方不接触，on 是接触表面。",
            key_point="over 表示上方不接触", template="A lamp hangs ____ my desk. It is above the desk in the air, not touching it.",
        ),
        q_text(
            "fillBlank",
            "填空：填入正确的介词补全短语 between A and B（只填一个词）— The bakery is ____ the post office and the flower shop.（在邮局和花店两者之间）",
            "between",
            "句意是“在邮局和花店两者之间”，且空格后用了 A and B 结构（the post office and the flower shop），正好填 between。among 后接群体不这样接两端，under 和 on 不符句意。",
            hint="看见后面的 and 连接两个地点，想到“两者之间”", avoid="between 后面检查有没有 and，不要写成 or。",
            key_point="between A and B", template="The bakery is ____ the post office and the flower shop.",
        ),
        q_choice(
            "选择正确的介词填空 — Our small cabin is ____ tall pine trees, surrounded by a whole forest.",
            ["among", "between", "on", "at"], 0,
            "cabin 是小木屋，周围是 tall pine trees（一大片高松树组成的群体，surrounded by a whole forest 说明被森林环绕），在群体之中用 among。between 强调明确的两者之间，on 在表面，at 在点都不符合被树林环绕的画面。",
            hint="surrounded by（被……环绕）加上复数 trees，想到群体之中", avoid="看到复数群体 + 被环绕的感觉，用 among；看到 A and B 用 between。",
            key_point="among 在群体之中",
        ),
        q_order(
            "排列词块组成英文句子：「打印机紧挨着电脑」（打印机 printer，电脑 computer）",
            "The printer is next to the computer.",
            "“紧挨着”用固定短语 next to，三个词不能拆开也不能换顺序。句子结构是 The printer（主语）+ is（系动词）+ next to the computer（地点表语）。",
            hint="先写主语 The printer 和 is，最后写表示“紧挨着”的词组", avoid="next to 三个词连写在一起，中间不要插形容词。",
            key_point="next to 的语序与用法",
        ),
        q_choice(
            "选择正确的介词短语填空 — The bank is ____ our office. You just cross the street to get there.",
            ["next to", "in", "under", "across from"], 3,
            "cross the street（穿过这条街）提示银行在我们办公室的正对面（隔街相望），用 across from our office（在我们办公室对面）。next to 是紧挨着（不用过马路），in 是在里面，under 是在下面，都不符合场景。",
            hint="cross the street 提示要穿过街道才能到，说明在对面", avoid="分清 next to（并排挨着）和 across from（隔街或隔桌对面）。",
            key_point="across from 表示在对面",
        ),
    ],
    transfer=[
        q_multi(
            "下列关于位置介词的说法或搭配，哪些是正确的？（多选）",
            [
                "on the wall 可以表示画挂在墙面上",
                "between A and B 用 and 连接两端",
                "across from 的意思和 next to 完全一样，都表示紧挨着",
                "under the table 表示在桌子下面",
            ],
            [0, 1, 3],
            "A、B、D 都对：on the wall 挂画、between A and B 连接两端、under the table 在桌下。C 错在 across from 意思是“在……对面”（隔街或隔桌相望），紧挨着旁边应该用 next to，两者不能混为一谈。",
            hint="逐个回忆每个短语的汉语意思，特别小心 C 里的两个短语", avoid="把 next to（旁边）和 across from（对面）画成并排的点和面对面的点来区分。",
            key_point="综合辨析位置短语",
        ),
        q_text(
            "translation",
            "把「我的包在她的包旁边（紧挨着）」翻译成英文，必须用 next to（包用 bag；可用 hers 或 her bag 结尾）",
            ["My bag is next to hers", "My bag is next to her bag"],
            "主语“我的包”用 My bag，系动词用 is，“紧挨着”用 next to，后面接 hers（等于 her bag）或 her bag 指代她的包。注意不要写成 next hers（漏掉 to），也不要用 across from（那是“在对面”）。",
            hint="句型是 My bag is next to + 她的包", avoid="next to 的 to 不能省略；比较对象两边都是 bag。",
            key_point="next to 翻译与物主代词呼应",
        ),
        q_text(
            "errorCorrection",
            "改错：根据常识（桥在水面上方跨过河流）改正下面句子的介词错误 — There is a bridge under the river.",
            ["There is a bridge over the river.", "over the river"],
            "under the river 是“在河底下”（那是隧道 tunnel），桥是横跨在河面上方的，要用 over（在上方、跨越上方），所以改成 There is a bridge over the river。",
            hint="想想桥和河面的上下位置关系：桥在河上面还是下面", avoid="over 不仅有正上方，还有“横跨上方”的意思（桥跨河、桥跨路）。",
            key_point="over 表示横跨上方",
        ),
        q_free(
            "用英文写三句话描述你桌上或房间里的真实物品位置（写完后对照自评）：至少用到三个不同的位置介词（如 on、in、under、next to、between）。",
            "My notebook is on the desk. My pen is next to my notebook. My bag is under the chair.",
            ["至少用了三个不同的位置介词，且空间关系真实准确", "每个句子都有正确的 be 动词（is/are）", "between 后面若有多个对象正确使用了 A and B 结构", "句首大写、句末标点正确"],
            "自评时逐句核对介词画面：on 是贴着表面，in 是装在容器里，under 是在正下方，next to 是紧挨着。参考句用了 on、next to、under 三个不同介词，你可以完全换成自己身边的物品。",
            hint="用句型「My + 物品 + is + 介词 + 地点」逐句写", avoid="不要三句都用同一个介词 on，试着换三个角度写。",
            key_point="自主运用多个位置介词造句",
        ),
    ],
)


G12_DATES_TZ = make_section(
    "G12", "日期和时区", "dates-timezones",
    "日期和时区：on December 23、序数词与 UTC+8 写法",
    order=7,
    objective="学完能用美式（on December 23、12/23）和英式（on the 23rd of December）写日期，正确写 23rd 等序数词后缀，并用 UTC+8 / Beijing time 写清跨时区时间。",
    explanation=(
        "日期写法主要有两套，介词都用 on（因为是具体某一天）："
        "第一套是美式常见写法「月份 + 数字」：on December 23（也可以写 December 23rd，正式写作常直接写 December 23），读的时候读成 December (the) twenty-third；"
        "第二套是英式常见写法「the + 序数词 + of + 月份」：on the 23rd of December，注意里面既有 the 又有 of。"
        "序数词后缀看数字的个位：1 用 st（1st, 21st, 31st），2 用 nd（2nd, 22nd），3 用 rd（3rd, 23rd, 33rd），其他大多用 th（4th, 5th, 12th, 20th, 30th）。所以 23 是 23rd（twenty-third），绝不能写 23th！"
        "数字简写要小心：美式 12/23 是“月/日”（12月23日），英式 23/12 才是“日/月”（也是12月23日）——看到 3/4 这种两个数字都小于 12 的写法，跨国沟通时先确认对方用美式还是英式，或者直接写全 December 23 最稳妥。"
        "时区方面：UTC 是协调世界时（国际通用标准），GMT 是格林尼治标准时间，日常写法 UTC+8 和 GMT+8 基本通用，表示“UTC 时间加 8 小时就是本地时间”。北京时间写作 Beijing time (UTC+8) 最清楚。"
        "写进句子里最稳的格式是「at + 具体时刻 + 时间说明」，例如：The meeting starts at 3:00 p.m. Beijing time.（会议在北京时间下午 3 点开始——时刻前用 at，Beijing time 直接放在后面，中间不加 in 或 on）。也可以写 at 3:00 p.m. Beijing time (UTC+8)。"
    ),
    why=(
        "跨时区约会是远程工作最容易出事故的地方：12/05 在美式和英式里能差一个月，漏写时区会让旧金山同事和你差 16 个小时开会。写准日期后缀和 UTC+8，别人一看就能准时上线。"
    ),
    scenarios=[
        "在跨国会议邀请里写清日期和带时区的开会时间（如 Beijing time (UTC+8)）",
        "在邮件或订单里写交付日期（12月23日）并避免数字简写歧义",
        "看到海外的 12/23 或 23/12 日期格式能正确判断是哪一天",
    ],
    rules=[
        "具体日期前介词用 on：on December 23 或 on the 23rd of December（英式写法保留 the 和 of）。",
        "美式顺序是“月在前、日在后”：December 23，数字简写 12/23；英式数字简写常是“日在前、月在後”如 23/12。",
        "序数词后缀看个位：1→st, 2→nd, 3→rd（23→23rd, 21→21st, 22→22nd），其余大多数用 th（12th, 20th）。",
        "时区偏移写法：UTC+8 或 GMT+8 表示北京时间（比 UTC 早 8 小时）；西五区写 UTC-5（比 UTC 晚 5 小时）。",
        "完整时间句用 at + 时刻 + Beijing time 或 Beijing time (UTC+8)：The meeting starts at 3:00 p.m. Beijing time.（time 后不加 in/on）。",
    ],
    examples=[
        ("The deadline is on December 23.", "截止日期是 12 月 23 日。", "美式常用写法：on + 月份 + 数字"),
        ("Her birthday is on the 23rd of December.", "她的生日是 12 月 23 日（英式写法）。", "the + 序数词 23rd + of + December，结构完整"),
        ("The call starts at 9:30 a.m. Beijing time (UTC+8).", "电话会议在北京时间上午九点半开始。", "at + 具体时刻 + Beijing time (UTC+8)，清楚无歧义"),
        ("When it is 3:00 p.m. in Beijing (UTC+8), it is 7:00 a.m. in London (UTC+0).", "北京时间下午三点时，按 UTC+0 计算伦敦是早上七点。", "15:00 减 8 小时 = 7:00 UTC，伦敦用 UTC+0 就是早上 7 点"),
    ],
    contrasts=[
        ("The meeting is in December 23.", "The meeting is on December 23.", "December 23 是具体某一天，前面用介词 on；in 用在月份或年份前（如 in December、in 2026）。"),
        ("My birthday is on the 23th of December.", "My birthday is on the 23rd of December.", "23 的个位是 3，序数词后缀要用 rd（23rd，读 twenty-third），不能写 23th。"),
        ("The call is at 9:00 a.m. in Beijing time.", "The call is at 9:00 a.m. Beijing time.", "表示北京时间直接在时刻后写 Beijing time 即可，中间不加介词 in；具体时刻前用 at。"),
    ],
    mistakes=[
        ("23th / 21th / 22th", "以为所有序数词都加 th，忽略了 1、2、3 的特殊后缀", "记住 1st、2nd、3rd 家族：21st、22nd、23rd 跟着个位走"),
        ("把 12/23 和 23/12 不看格式直接当月/日读", "美式是月/日，英式常是日/月，两个都小于 12 时极易看错月份", "正式跨国沟通直接写 December 23 或 23 December，少用纯数字"),
        ("写 UTC+8 时方向搞反，用 UTC 减 8 算北京时间", "UTC+8 的含义是“本地时间 = UTC + 8 小时”", "记东加西减：北京在东边是 UTC+8，用北京时间求 UTC 反而减 8"),
    ],
    summary="日期时区口诀：具体某天前面用 on；美式 December 23（12/23），英式 the 23rd of December；个位 1、2、3 配 st、nd、rd；北京 UTC+8，时刻后面直接写 Beijing time。",
    review_tip="复习时把 1、2、3、4、12、13、21、22、23、31 写成序数词后缀各一遍，再用 on 写两个日期，最后抄一遍 The meeting starts at 3:00 p.m. Beijing time. 的格式并换两个时间。",
    prerequisite="认识十二个月份英文名称（至少能认出 December）和基本数字 1–31。",
    avoid_default="写日期先看介词是不是 on、后缀是不是 rd/nd/st；写时区把 UTC+8 或 Beijing time 写完整。",
    practice=[
        q_choice(
            "选择正确的介词和日期格式 — Our office party is ____.",
            ["on December 23", "in December 23", "at December 23", "in the December 23"], 0,
            "December 23 是具体日期（12月23日），介词用 on，美式写法直接 December 23，所以 on December 23 正确。in 用于月份或年份，at 用于具体时刻，in the December 23 不是规范表达。",
            hint="具体某一天的介词只有一个（o 开头）", avoid="月份单独用 in，月份后带几号就换成 on。",
            key_point="on December 23 格式",
        ),
        q_text(
            "fillBlank",
            "填空：补全英式日期写法（空格处填 the、序数词和 of 三部分）— The exam is on ____ December.（考试在 12 月 23 日；英式结构：on + the + 序数词 + of + 月份）",
            "the 23rd of",
            "英式写法是 on the 23rd of December，句中已有 on 和 December，所以空格处填 the 23rd of。23 的个位是 3，序数词后缀用 rd 不用 th（不能写 23th），of 也不能漏掉。",
            hint="英式结构是 on + the + 23rd + of + 月份，注意 23 的后缀", avoid="检查 23rd 有没有写错成 23th，of 有没有写全。",
            key_point="英式日期 the 23rd of December", template="The exam is on ____ December.",
        ),
        q_choice(
            "看美式日期简写判断日期 — An American colleague writes: Deadline: 12/23/2026. Which date is it?",
            ["December 23, 2026", "December 12, 2026", "November 12, 2026", "October 23, 2026"], 0,
            "题目明确说是美式（American）简写，美式顺序是“月/日/年”，所以 12/23/2026 是 12 月 23 日（December 23, 2026）：12 是月份 December，23 是日期。B 把数字颠倒理解成了 12 日，C 月份理解错，D 把 12 月误当成了 10 月。",
            hint="美式数字日期的顺序是月在前、日在后、年在最后", avoid="看到 12/23 这种月份>12 或一边超 12 的写法可以先验证哪边是月份。",
            key_point="美式 12/23 日期顺序",
        ),
        q_text(
            "spelling",
            "拼写练习：写出数字 23 的序数词后缀写法（数字加后缀，如 1st 的形式，共三个字符）",
            "23rd",
            "23 的个位数字是 3，序数词后缀用 rd，所以写成 23rd（完整读法是 twenty-third）。不能写 23th，因为 th 只用于个位非 1/2/3 的普通数字。",
            hint="3 对应的后缀是 r 开头还是 t 开头", avoid="把 1st、2nd、3rd 和 21st、22nd、23rd 对比写一遍。",
            key_point="23rd 序数词拼写",
        ),
        q_choice(
            "选择正确的时区写法填空 — Beijing is eight hours ahead of UTC, so Beijing time can be written as ____.",
            ["UTC+8", "UTC-8", "UTC+12", "GMT-8"], 0,
            "“北京比 UTC 快/早 8 小时”用正号加八表示：UTC+8（GMT+8 也可以表示同一偏移）。UTC-8 是比 UTC 晚 8 小时，方向反了；UTC+12 偏移小时数不对。",
            hint="东八区比 UTC 早八小时，用加号 +", avoid="记“东加西减”：UTC+8 就是 UTC 时间加 8 小时等于北京时间。",
            key_point="UTC+8 的含义",
        ),
        q_choice(
            "选择正确的完整表达填空 — Please join the online meeting at 10:30 a.m. ____.（请加入北京时间上午十点半的线上会议）",
            ["in Beijing time", "on Beijing time (UTC+8)", "Beijing time (UTC+8)", "at UTC+8"], 2,
            "时刻 10:30 a.m. 前面已经有 at 了，时区说明直接写 Beijing time (UTC+8) 放在后面即可，不需要再加介词 in、on 或 at。Beijing time (UTC+8) 同时写清中文名和标准偏移，跨国沟通最清楚。",
            hint="时刻前已经有 at，时区名直接放在句末", avoid="不要写 in Beijing time；Beijing time 直接跟在时刻后。",
            key_point="Beijing time (UTC+8) 用法",
        ),
        q_text(
            "errorCorrection",
            "改错：下面句子有一处错误，请写出改正后的完整句子 — The training starts on 3:00 p.m. Beijing time.",
            ["The training starts at 3:00 p.m. Beijing time.", "at 3:00 p.m."],
            "3:00 p.m. 是精确时刻，时刻前的介词要用 at，不能用 on（on 用于具体某天）。句尾的 Beijing time 写法是对的，保留即可。",
            hint="句首的 3:00 p.m. 是几点几分，不是哪一天", avoid="时刻找 at，日期找 on，不要混用。",
            key_point="时刻前 at 与北京时间表达",
        ),
        q_choice(
            "算时区：北京时间是 UTC+8。当北京是中午 12:00（12:00 p.m.）时，同一时刻 UTC 标准时间是几点？",
            ["晚上 8:00 (20:00)", "早上 4:00 (4:00 a.m.)", "早上 6:00 (6:00 a.m.)", "下午 4:00 (16:00)"], 1,
            "北京 UTC+8 表示本地时间 = UTC + 8 小时。已知北京是中午 12:00，反求 UTC 要减 8：12 - 8 = 4，所以 UTC 是早上 4:00（4:00 a.m.）。加 8 得到 20:00 是方向弄反了。",
            hint="本地 = UTC + 8，反过来求 UTC 要减 8", avoid="在草稿上写公式：本地时间 = UTC + 偏移量，再把数字代进去。",
            key_point="UTC 时区换算基础",
        ),
    ],
    transfer=[
        q_text(
            "translation",
            "翻译成英文：电话会议在北京时间上午 10 点开始。（电话会议用 The conference call，开始用 starts，上午十点用 10:00 a.m.，句型用 The conference call starts at ...）",
            ["The conference call starts at 10:00 a.m. Beijing time.", "The conference call starts at 10:00 a.m. Beijing time (UTC+8)."],
            "具体时刻前用 at（at 10:00 a.m.），句末直接写 Beijing time 或 Beijing time (UTC+8)，中间不加 in 或 on。两种答案都把时间和时区交代得很清楚。",
            hint="先写 The conference call starts at 10:00 a.m.，再在末尾加北京时间", avoid="Beijing time 前不要画蛇添足加 in 或 on。",
            key_point="带北京时间的完整英文句",
        ),
        q_text(
            "errorCorrection",
            "改错：下面句子的日期序数词后缀写错了，请写出改正后的完整句子 — The workshop is on the 21th of May.",
            ["The workshop is on the 21st of May.", "the 21st of May"],
            "21 的个位数字是 1，序数词后缀要用 st（21st，读 twenty-first），不能写 21th。句子其余部分 on the ... of May 的英式结构是对的。",
            hint="21 的个位是 1，想想 1 的后缀是什么", avoid="后缀只看个位：21st、22nd、23rd、31st 一起记。",
            key_point="21st 序数词后缀",
        ),
        q_multi(
            "下列哪些写法能正确且清楚地表达「12 月 23 日」（多选）：",
            [
                "on December 23",
                "on the 23rd of December",
                "on the 23th of December",
                "December 23（美式月日顺序，不带介词时作名词短语）",
            ],
            [0, 1, 3],
            "A 是标准美式日期写法，B 是标准英式写法（the + 23rd + of + December），D 是不带介词的名词短语写法（如 Deadline: December 23），都对。C 错在把 23rd 写成了 23th，个位 3 应该用 rd。",
            hint="注意检查每个选项里的序数词后缀和介词搭配", avoid="凡是看到 23th、22th、21th 都可以直接判错。",
            key_point="日期多种正确表达辨析",
        ),
        q_free(
            "用英文写一句会议时间通知（写完后对照自评）：日期定在 12 月 23 日，时间定在下午 3:30，使用北京时间格式 Beijing time (UTC+8)。",
            "The meeting starts at 3:30 p.m. on December 23 Beijing time (UTC+8).",
            ["正确使用了日期介词 on（如 on December 23）", "正确使用了时刻介词 at（at 3:30 p.m.）", "清楚写出了 Beijing time (UTC+8) 且前面没有多余介词", "句首大写，表达完整自然"],
            "参考句把 at 3:30 p.m.（时刻）、on December 23（日期）、Beijing time (UTC+8)（时区）三个块串在 starts 后面。顺序上写成 The meeting starts at 3:30 p.m. Beijing time on December 23 也可以，只要介词和时区写法正确。",
            hint="按 开始句 + at 时刻 + on 日期 + 北京时间 拼接", avoid="检查日期是 on December 23，时刻是 at 3:30 p.m.，两个介词别写反。",
            key_point="综合写日期时刻与时区",
        ),
    ],
)


G12_SEC_4_7 = [G12_MANNER, G12_TIME_PREP, G12_PLACE_PREP, G12_DATES_TZ]
