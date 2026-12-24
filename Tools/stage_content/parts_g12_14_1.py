"""G12 sections 1-3: comparative, superlative, frequency adverbs."""
from .schema import make_section, q_choice, q_multi, q_tf, q_text, q_order, q_free


G12_COMPARATIVE = make_section(
    "G12", "比较级", "comparative",
    "比较级：两者相比用 -er 或 more，than 前后要对等",
    order=1,
    objective="学完能写出常见形容词和副词的规则比较级（-er、双写、y 变 i、more）与不规则比较级，并用 than 写出两边对象对等的比较句。",
    explanation=(
        "比较级用来把两样东西放在一起比，句型骨架是「A + 谓语 + 比较级 + than + B」。先看词形怎么变："
        "大多数短词直接加 -er（tall→taller, fast→faster）；以不发音 e 结尾只加 -r（nice→nicer）；"
        "像 big、hot、thin 这种短元音后面只跟一个辅音字母的短词，要先把末尾字母双写再加 -er（big→bigger, hot→hotter）；"
        "末尾是辅音字母加 y 的，把 y 改成 i 再加 -er（happy→happier, heavy→heavier, easy→easier）。"
        "较长的多音节词在前面加 more：more beautiful（更漂亮）、more important（更重要），注意不能 more 和 -er 一起用。"
        "几个最常用的不规则词单独记：good/well→better，bad→worse，many/much→more，far→farther（也可写 further）。"
        "最后检查 than 两边是不是同一类事物：拿我的包和你的包比，后面用 yours（等于 your bag）或 that one，不要写成 than you（变成和“你这个人”比）。"
    ),
    why=(
        "购物比价、评估两台电脑速度、对比两个方案好坏时都要用比较级。写错形式（如 more easier）或比较错对象（电脑比人），会让别人误解你的意思，显得很吃力。"
    ),
    scenarios=[
        "对比两台手机或电脑的价格、重量与运行速度",
        "比较今天和昨天的天气、通勤时间或工作量",
        "说明改进后的新版本比旧版本更快、更稳定",
    ],
    rules=[
        "单音节短词一般加 -er：tall→taller；以 e 结尾加 -r：nice→nicer。",
        "短元音加单辅音结尾的短词双写末尾字母：big→bigger, hot→hotter, thin→thinner。",
        "辅音字母加 y 结尾先变 y 为 i 再加 -er：happy→happier, heavy→heavier, easy→easier。",
        "多音节形容词用 more：more beautiful, more important；绝不写 more easier 这种双重比较。",
        "不规则比较级单独记：good/well→better, bad→worse, many/much→more, far→farther (further)。",
        "句型 A 比较级 than B 中，than 前后必须是同类对象，指代物品可用 yours 或 that one。",
    ],
    examples=[
        ("This bag is heavier than that one.", "这个包比那个包重。", "heavy 辅音+y→y 变 i 加 er；that one 指代另一个包，同类对等"),
        ("My new laptop is faster than my old one.", "我的新电脑比我的旧电脑快。", "fast 直接加 -er；old one 指代旧电脑"),
        ("She is happier now than last year.", "她今年比去年更开心了。", "happy→happier；than 后接比较的时间点"),
        ("Your idea is better than mine.", "你的想法比我的好。", "good 的比较级是不规则 better，mine = my idea"),
    ],
    contrasts=[
        ("My bag is more heavier than yours.", "My bag is heavier than yours.", "heavier 已经带了比较级后缀 -er，前面再加 more 就是重复标记，两种写法只能留一种。"),
        ("My computer is faster than you.", "My computer is faster than yours.", "than 两边要比同一类东西：前面是电脑，后面也要指电脑（yours 等于 your computer），不能拿电脑和人比。"),
        ("This bag is expensiver than that one.", "This bag is more expensive than that one.", "expensive 是多音节形容词，不能直接加 -er，要在前面加 more 构成比较级。"),
    ],
    mistakes=[
        ("more easier / more happier", "误以为更强调就要同时加 more 和 -er，其实两者重复", "看到短词先想 -er 形式，写完检查前面有没有多写 more"),
        ("biger / happyer", "big 忘记双写末尾字母 g，happy 忘记把 y 变成 i", "默念双写词 big-hot-thin，y 尾词先把 y 改 i"),
        ("My bag is heavier than you.", "把物品和“你这个人”作比较，对象不对等", "比物品时用 yours（你的那个）或 that one 对齐对象"),
    ],
    summary="比较级口诀：两者相比用 -er 或 more，y 变 i、短词双写别忘记；句中连接用 than，前后比较同品类。",
    review_tip="第二天复习时盖住比较级列，只看原词（big, happy, beautiful, good, far）口头想出变化并各写一句含 than 的新句子。",
    prerequisite='建议先掌握第 11 关名词单复数与基本形容词，知道句子里的主语是谁。',
    avoid_default="比较级检查两步：先看词形拼写对不对，再看前面有没有多写 more、than 两边是否同类。",
    practice=[
        q_choice(
            "选择正确的词形填空 — This suitcase is ____ than mine.",
            ["more heavy", "heaviest", "heavyer", "heavier"], 3,
            "heavy 末尾是辅音字母 v 加 y，比较级先把 y 变 i 再加 -er，得到 heavier。more heavy 用错了比较方式，heaviest 是最高级用于三者以上，heavyer 没有把 y 变成 i。",
            hint="heavy 是辅音字母加 y 结尾，先把 y 变 i", avoid="遇到辅音+y 词，先在草稿上写 y→i 再加后缀。",
            key_point="辅音+y 变比较级", wrong={"heavyer": "happy/heavy 这类词变比较级要把 y 改成 i，不是直接加 er。"},
        ),
        q_text(
            "verbForm",
            "词形转换：写出形容词 big 的比较级形式（只写一个英文单词）",
            "bigger",
            "big 是短元音 i 后面只跟一个辅音字母 g 的短词，变比较级要先双写 g 再加 -er，所以是 bigger。写成 biger 是漏了双写，不能写 more big。",
            hint="big 末尾只有一个辅音字母 g，前面是短元音 i", avoid="背下双写三兄弟 big→bigger、hot→hotter、thin→thinner。",
            key_point="双写加 -er", wrong={"biger": "big 变比较级要双写 g，正确拼写是 bigger。"},
        ),
        q_text(
            "spelling",
            "拼写练习：写出 happy 的比较级（一个英文单词）",
            "happier",
            "happy 是辅音字母 p 加 y 结尾，变比较级要把 y 改成 i 再加 -er，拼作 happier。happyer 没有改 y，more happy 也不是基础阶段的标准比较级写法。",
            hint="先把词尾的 y 换成 i，再想加什么后缀", avoid="默写时边写边念：h-a-p-p-i-e-r，i 替换了原来的 y。",
            key_point="辅音+y 变 i 加 -er", wrong={"happyer": "y 前面是辅音字母 p，变比较级必须先把 y 改成 i。"},
        ),
        q_choice(
            "选择正确的词填空，让比较对象对等 — My new phone is much lighter than ____.",
            ["you", "yours", "your", "yourself"], 1,
            "句子比较的是“我的新手机”和“你的手机”，than 后用名词性物主代词 yours（等于 your phone）指代你的手机。you 是人导致对象不对等，your 后面必须接名词，yourself 是反身代词意思不符。",
            hint="空格后面没有名词了，需要一个能自己代替“你的手机”的词", avoid="than 后若用 your 必须接名词，不接名词就改用 yours。",
            key_point="比较对象对等（yours）", wrong={"you": "you 指人，前面是手机，手机和人不属于同类比较对象。"},
        ),
        q_text(
            "errorCorrection",
            "改错：下面句子有一处错误，请写出改正后的完整句子 — This book is more easier than that one.",
            ["This book is easier than that one.", "easier"],
            "easy 是辅音+y 结尾的形容词，比较级是 easier；前面再加 more 就变成 more 和 -er 双重比较。把 more 删掉、保留 easier 就对了。",
            hint="easier 本身已经是比较级了，看看它前面多了什么", avoid="写完比较句后扫一眼，比较级前绝不能出现 more。",
            key_point="避免双重比较", wrong={"more easier": "more 不能和 -er 比较级连用，删去 more 保留 easier。"},
        ),
        q_text(
            "fillBlank",
            "填空：用括号内 beautiful 的正确形式填空（只填比较级部分）— The blue bag is ____ than the black one. (beautiful)",
            "more beautiful",
            "beautiful 有三个音节（beau-ti-ful），属于多音节形容词，比较级要在前面加 more，写成 more beautiful。英语里没有 beautifuler 这种拼法。",
            hint="beautiful 是较长的多音节形容词，不能在词尾加 -er", avoid="先数音节：三个音节以上的形容词优先用 more 加原形。",
            key_point="多音节形容词比较级 more", template="The blue bag is ____ than the black one.",
        ),
        q_text(
            "sentenceTransform",
            "句型转换：用比较级和 than 把下面两句合成一句 — My bag is light. Your bag is heavy.（以 My bag 开头，用 light 的比较级）",
            ["My bag is lighter than yours.", "My bag is lighter than your bag."],
            "原句主语是 My bag，light 的比较级是 lighter，than 后用 yours（等于 your bag）或 your bag 与前面的 My bag 对等比较。不要写成 more light，也不要只写 than your（your 后缺名词）。",
            hint="light 是短词直接加 -er，后面指代你的包可以用 yours", avoid="转换句型时保留原主语 My bag，只在形容词上变比较级。",
            key_point="原级句合并为比较级句",
        ),
        q_choice(
            "选择正确的比较级形式 — After taking the medicine, he feels ____ today than yesterday.",
            ["gooder", "best", "more good", "better"], 3,
            "表示身体或状态“好”，good 的比较级是不规则变化 better，不是 gooder 或 more good。best 是最高级，用于三者及以上，这里 than yesterday 是两者比较所以用 better。",
            hint="good 的比较级是不规则变化，和“较好”对应", avoid="把 good→better→best 和 bad→worse→worst 两组一起背熟。",
            key_point="不规则比较级 good→better",
        ),
    ],
    transfer=[
        q_text(
            "translation",
            "翻译成英文：今天比昨天冷。（冷用 cold，句型固定用 Today is ... than yesterday.）",
            "Today is colder than yesterday",
            "cold 是单音节短词，比较级直接加 -er 得到 colder，句型 Today is colder than yesterday 表示今天比昨天冷。不要写 more cold（cold 不用 more），也不要漏掉 than。",
            hint="cold 是单音节词，比较级直接在后面加 -er", avoid="翻译后检查 than 有没有拼对（不要写成 then）。",
            key_point="比较级翻译 colder than",
            wrong={"today is more cold than yesterday": "cold 是单音节形容词，比较级加 -er 变 colder，不用 more cold。"},
        ),
        q_choice(
            "选择正确的形式填空 — My home is ____ from the office than yours, so I always take the subway.",
            ["far", "farther", "farthest", "more far"], 1,
            "far 的比较级是不规则变化 farther（距离更远，也常见 further），句中有 than yours 表示两者比较。far 是原级，farthest 是最高级，more far 属于错误的比较结构。",
            hint="far 是常见不规则词，它的比较级不是 farer", avoid="把 far→farther (further)→farthest (furthest) 成串记忆。",
            key_point="不规则比较级 far→farther",
        ),
        q_order(
            "排列词块组成英文句子：「她的新电脑比我的运行得快」（运行用 run，快用 fast）",
            "Her new computer runs faster than mine.",
            "runs 是实义动词，说明“运行得快”用副词 fast，比较级是 faster；than 后接 mine（等于 my computer），和前面的 Her new computer 同类对等。语序是主语 + runs + faster + than + mine。",
            hint="先把主语 Her new computer 放最前，动词 runs 紧随其后", avoid="注意副词比较级 faster 紧跟在动词 runs 后面，mine 不要写成 my。",
            key_point="比较级句子的语序",
        ),
        q_free(
            "用英文写一句你自己的比较句（写完后对照自评）：比较两种交通工具、两种饮品或两个季节，句中必须含有一个 -er 比较级和 than。",
            "The subway is faster than the bus.",
            ["用了正确的 -er 比较级形式，没有同时加 more", "用了 than 引出比较的另一方", "than 两边比较的是同一类事物（如两种交通工具）", "有清楚的谓语动词（如 is）且句首大写"],
            "自由造句重在把句型骨架搭对：A + be/动词 + 比较级 + than + B。参考句 The subway is faster than the bus 用 faster 比较两种交通工具，than 两边对等。对照自评标准逐项打勾，拼错 -er 或漏 than 就重写一遍。",
            hint="先想两个同类名词作主语和宾语，再在形容词后加 -er", avoid="不要拿人和物品混比；写完后读一遍确认 than 两边对称。",
            key_point="自主运用比较级造句",
        ),
    ],
)


G12_SUPERLATIVE = make_section(
    "G12", "最高级", "superlative",
    "最高级：三者以上排第一，用 the 加 -est 或 most",
    order=2,
    objective="学完能写出规则与不规则最高级（-est、双写、-iest、most、best/worst/most/farthest），并在句子中正确使用 the 和 in/of 范围。",
    explanation=(
        "最高级表示在三个或更多对象里“最……的那一个”，结构口诀是「the + 最高级 + 范围」。"
        "词形变化和比较级很像，只是把 -er 换成 -est、more 换成 most：短词加 -est（tall→tallest）；不发音 e 结尾加 -st（nice→nicest）；"
        "big、hot 这类短词双写末尾字母再加 -est（big→biggest, hot→hottest）；辅音+y 结尾变 y 为 i 加 -est（happy→happiest, easy→easiest）；"
        "多音节词前面加 most（most beautiful, most important, most careful）。"
        "不规则变化要熟记：good/well→best，bad→worst，many/much→most，far→farthest 或 furthest。"
        "两个最容易漏的地方：一是形容词最高级前面的定冠词 the 一般不能省（She is the tallest girl in our class）；"
        "二是范围介词：in 后接群体或地点（in our team, in the world, in China），of 常接 of the week, of all, of the three 这类整体范围。"
    ),
    why=(
        "推荐最好的餐厅、指出最贵或最慢的环节、描述团队里最能干的同事都要用最高级。漏掉 the 或写错不规则最高级（如 baddest），会让句子听起来不像英语。"
    ),
    scenarios=[
        "向别人推荐城市里最好吃的一家面馆或评价最高的一部电影",
        "在项目复盘里指出最慢的一个步骤或最常见的一类错误",
        "在团队或班级里说明谁来得最早、谁的任务最多",
    ],
    rules=[
        "短词最高级加 -est：fast→fastest；以 e 结尾加 -st：nice→nicest。",
        "短元音加单辅音短词双写末尾字母再加 -est：big→biggest, hot→hottest。",
        "辅音字母+y 结尾变 y 为 i 加 -est：happy→happiest, heavy→heaviest, easy→easiest。",
        "多音节形容词前加 most：the most beautiful, the most important，不能加 -est。",
        "不规则最高级记牢：good/well→best, bad→worst, many/much→most, far→farthest/furthest。",
        "形容词最高级前通常加 the，并用 in（地点/群体）或 of（整体范围）说明比较范围。",
    ],
    examples=[
        ("She is the tallest girl in our class.", "她是我们班最高的女孩。", "the + tallest + in our class 范围"),
        ("This is the most beautiful park in the city.", "这是这座城市里最漂亮的公园。", "多音节 beautiful 用 most，前面有 the"),
        ("January is the coldest month of the year.", "一月是一年中最冷的月份。", "of the year 表示全年这个整体范围"),
        ("He has the most experience on our team.", "他在我们团队里经验最丰富。", "experience 此处作不可数名词，many/much 对应最高级 most"),
    ],
    contrasts=[
        ("She is tallest girl in our class.", "She is the tallest girl in our class.", "形容词最高级前面通常要加定冠词 the，只写 tallest 漏掉 the 不符合规范。"),
        ("This is the most cheapest bag here.", "This is the cheapest bag here.", "cheap 是单音节形容词，最高级用 cheapest 即可，不能再加 most 造成重复。"),
        ("Today is the baddest day of my week.", "Today is the worst day of my week.", "bad 的最高级是不规则变化 worst，不能按普通规则加 -est 写成 baddest。"),
    ],
    mistakes=[
        ("漏掉 the（如 He is best in class.）", "只记住了加 -est 或 most，忽略了形容词最高级前的定冠词", "背最高级时把 the 和词形绑在一起记成 the best"),
        ("bigest / happyest", "和比较级一样，最高级也要双写或变 y 为 i，不是直接加 est", "先写对比较级 bigger/happier，再把 -er 换成 -est"),
        ("in the week 表示一周里某一天排第一", "of the week 才表示一周这个整体范围，in 后多接地点和群体", "地点群体用 in，一周或三天这种范围优先用 of"),
    ],
    summary="最高级口诀：三者以上比第一，the 字当头别忘记；-est 配短词、most 配长词，best、worst、most 要牢记。",
    review_tip="复习时画一张两列表：左边写比较级（better, worse, happier, bigger），右边自己补出最高级和 the，再各造一句带 in 或 of 范围的句子。",
    prerequisite="先学完本关第 1 小节比较级，熟悉 -er、双写和 y 变 i 规则。",
    avoid_default="检查最高级三件事：词形对不对、前面有没有 the、后面有没有写清比较范围。",
    practice=[
        q_choice(
            "选择正确的词组填空 — Mount Everest is ____ mountain in the world.",
            ["high", "higher", "most high", "the highest"], 3,
            "in the world 给出了三者以上的范围，要用最高级；high 是短词加 -est 变 highest，前面还要加定冠词 the。high 和 higher 级别不对，most high 也不能修饰单音节词 high。",
            hint="in the world 是全世界范围，且别忘了最高级前的冠词", avoid="看到 in the world / in China 这类大范围，立刻想到 the + 最高级。",
            key_point="最高级结构 the + -est",
        ),
        q_text(
            "spelling",
            "拼写练习：写出形容词 big 的最高级形式（一个英文单词）",
            "biggest",
            "big 是短元音 i 后接单个辅音字母 g 的短词，最高级先双写 g 再加 -est，拼作 biggest。bigest 漏了双写，most big 不符合短词变化规则。",
            hint="和 bigger 一样要双写 g，只是后缀换成 -est", avoid="记住 -er 变 -est 的对应关系：bigger 对应 biggest。",
            key_point="双写加 -est",
        ),
        q_text(
            "fillBlank",
            "填空：用括号内 busy 的最高级形式填空（要带上 the，空格处共写两个词）— Monday is ____ day of the week. (busy)",
            "the busiest",
            "busy 是辅音字母 s 加 y 结尾，最高级先把 y 变 i 再加 -est 得到 busiest，形容词最高级前要加 the，所以填 the busiest。不能写 the busyest（y 没变 i），也不能漏掉 the。",
            hint="busy 变 y 为 i 加 -est，前面再加上定冠词", avoid="先写 busiest，再习惯性在前面补上 the。",
            key_point="辅音+y 最高级 the busiest", template="Monday is ____ day of the week.",
        ),
        q_choice(
            "选择正确的最高级形式 — I have a terrible cold today. It is the ____ day of my week.",
            ["worse", "worst", "baddest", "bad"], 1,
            "bad 的最高级是不规则变化 worst，空格前已有 the、句后有 of my week 范围，正好用 the worst day。worse 是比较级只能两者比，baddest 是不存在的错误形式，bad 是原级。",
            hint="bad→worse→____，第三个词要填最高级", avoid="把 good/better/best 与 bad/worse/worst 对照着背，别写成 baddest。",
            key_point="不规则最高级 bad→worst",
        ),
        q_text(
            "errorCorrection",
            "改错：下面句子有一处错误，请写出改正后的完整句子 — She is most beautiful girl in our class.",
            ["She is the most beautiful girl in our class.", "the most beautiful"],
            "beautiful 是多音节形容词，最高级用 most beautiful 没问题，但形容词最高级前面通常要加定冠词 the，原句漏了 the。正确写法是 the most beautiful，不能加 -est。",
            hint="most beautiful 用对了，检查它前面还少了哪个小词", avoid="写多音节最高级时按 the + most + 形容词原级 三步写全。",
            key_point="最高级前的定冠词 the", wrong={"most beautiful": "只保留 most beautiful 仍漏了定冠词，要写 the most beautiful。"},
        ),
        q_text(
            "verbForm",
            "词形转换：写出形容词 happy 的最高级形式（-est 变化，只写一个英文单词）",
            "happiest",
            "happy 是辅音+y 结尾，最高级先把 y 改成 i 再加 -est，得到 happiest。注意不要写 happyest（y 没变 i），也不用写 most happy。",
            hint="先把 y 改成 i，再加上 est", avoid="检查拼写末尾是不是 -iest，中间有字母 i。",
            key_point="最高级 -iest 拼写",
        ),
        q_text(
            "fillBlank",
            "填空：many 的最高级是什么？补全句子（只填一个词）— Jack has the ____ books in his class.（杰克在班里书最多）",
            "most",
            "many（修饰可数名词复数 books）的最高级是 most，句中已有 the，所以只填 most 即可。more 是比较级 many→more→most 里的第二格，manyest 不是正确英文。",
            hint="many 的三级变化是 many → more → ____", avoid="区分 many→more→most 三格，别把中间格 more 填进最高级。",
            key_point="不规则最高级 many→most", template="Jack has the ____ books in his class.",
        ),
        q_choice(
            "选择正确的词组填空 — This is ____ restaurant I know. Everything here tastes wonderful.",
            ["good", "better", "best", "the best"], 3,
            "空格后 I know 限定了“我所知道的所有餐厅”这个三者以上范围，要用 good 的最高级 best 并加 the，即 the best。better 是比较级，best 单独用漏了 the，good 是原级。",
            hint="good 的最高级是 best，前面还需要一个定冠词", avoid="见到最高级先把 the 写下去，再填 best。",
            key_point="good 的最高级 the best",
        ),
    ],
    transfer=[
        q_text(
            "translation",
            "翻译成英文：她是她们团队里最细心的人。（细心用 careful，团队用 team，句型参考 She is ... in her team）",
            ["She is the most careful in her team", "She is the most careful person in her team"],
            "careful 是多音节形容词，最高级是 most careful，前面加 the，范围用 in her team。可以写成 She is the most careful in her team，也可以加上 person 变成 She is the most careful person in her team。careful 不能加 -est。",
            hint="careful 是多音节词，用 most careful，别忘加 the", avoid="不要写 the carefulest；范围“在她的团队里”用 in her team。",
            key_point="多音节最高级翻译 most careful",
        ),
        q_order(
            "排列词块组成英文句子：「星期一是一周里最长的一天」（长用 long）",
            "Monday is the longest day of the week.",
            "long 的最高级是 longest，前面加 the，再接名词 day；“一周里”这个整体范围用 of the week。排列顺序为 Monday → is → the → longest → day → of → the week。",
            hint="先排主干 Monday is the longest day，再接范围", avoid="不要把范围写成 in the week；最高级 longest 前要有 the。",
            key_point="最高级句序与 of the week",
        ),
        q_text(
            "errorCorrection",
            "改错：下面句子有一处错误，请写出改正后的完整句子 — This is the most cheapest shop on this street.",
            ["This is the cheapest shop on this street.", "cheapest", "the cheapest"],
            "cheap 是单音节形容词，最高级直接加 -est 变 cheapest，前面已经有 the 了，不能再写 most。把 most 删掉，保留 the cheapest 就是正确的最高级结构。",
            hint="句中已经有 the 了，看看 cheapest 和 most 是否重复", avoid="单音节词用 the -est，多音节词用 the most，两套体系不混用。",
            key_point="纠正最高级重复标记",
        ),
        q_free(
            "用英文写一句最高级句子（写完后对照自评）：推荐你最喜欢的一家店、一部电影或一座城市，用「最……的」表达并写出范围（in... 或 of...）。",
            "This noodle shop is the best in my city.",
            ["正确使用了最高级（如 the best 或 the most beautiful）", "形容词最高级前面有定冠词 the", "写出了清楚的比较范围（如 in my city）", "句子语法完整且句首大写"],
            "自由造句建议先选一个你有话说的对象，再想它的最高级：规则词加 -est（the nicest），多音节加 most（the most beautiful），不规则词用 best/worst/most。对照参考句检查 the 和范围介词是否齐全。",
            hint="用 the best 或 the most + 形容词最容易写对", avoid="别漏掉 the，也别用 better 代替 best 表示最。",
            key_point="自主运用最高级造句",
        ),
    ],
)


G12_FREQUENCY = make_section(
    "G12", "频率", "frequency",
    "频率副词：五个常用频率词的位置与 hourly/daily 等硬频率词",
    order=3,
    objective="学完能按频率高低区分 always、usually、often、sometimes、never，把它们准确放在 be 后或实义动词前，并把 hourly/daily/weekly/monthly 放在合适位置。",
    explanation=(
        "频率副词回答“多久做一次”。先看五个常用词的频率梯度：always（总是，约 100%）> usually（通常，大部分时候）> often（经常）> sometimes（有时，偶尔几次）> never（从不，0%）。"
        "位置规则先看句子里有没有 be 动词（am/is/are/was/were）：有 be 动词时，频率副词放在 be 动词**后面**，比如 He is always late.（他总迟到）。"
        "如果句子里没有 be 动词、只有实义动词（check, work, come），频率副词放在实义动词**前面**，比如 He always checks.（他总是检查）、She often calls me.。"
        "两个例外要记牢：never 本身已经是否定词，前面不能再加 not/don't（说 They never come，不说 They don't never come）；sometimes 比较灵活，还可以放句首 Sometimes we eat out.，而 always 一般不放句首或句尾。"
        "另一类“硬频率词”hourly（每小时一次）、daily（每天一次）、weekly（每周一次）、monthly（每月一次）说的是固定周期，最常见、最自然的位置是**句末**：We back up the data daily. / The system checks hourly."
    ),
    why=(
        "约好同事多久同步一次进度、描述故障多久发生一次、说明自己是不是总迟到，都靠频率词。位置放错（如 He always is late、She checks always）会让英文听起来很别扭，never 配 don't 更是意思全反。"
    ),
    scenarios=[
        "在站会上说明服务报错的频率（从不报错、有时报错、总是报错）",
        "描述自己的作息与学习习惯（通常早起、有时加班）",
        "说明系统备份或数据同步的执行周期（每天、每周、每月一次）",
    ],
    rules=[
        "be 动词后面放频率副词：He is always late. / She is never late.（不要说成 He always is late 的基础陈述句语序）。",
        "实义动词前面放频率副词：He always checks. / She often runs.（不要插进动词和宾语中间写 checks always it）。",
        "never 已含否定意义，前面不再用 not/don't/doesn't：写 He never comes，不写 He doesn't never come。",
        "sometimes 可放句中（We sometimes walk）也可放句首（Sometimes we walk）；always 优先放在句中固定位置。",
        "hourly、daily、weekly、monthly 表示固定周期，通常放在句子末尾：We meet weekly. / They check hourly.，它们本身不加 -ly 到 often 上（没有 oftenly）。",
    ],
    examples=[
        ("He is always late, but she is never late.", "他总是迟到，但她从不迟到。", "两句都有 be 动词 is，always/never 紧跟在 is 后面"),
        ("He always checks the logs before work.", "他上班前总是检查日志。", "checks 是实义动词，always 放在它前面"),
        ("Sometimes we work from home.", "有时我们在家办公。", "sometimes 放在句首作频率状语，后面直接接主语 we"),
        ("The system backs up the data daily and checks hourly.", "系统每天备份一次数据，每小时检查一次。", "daily 和 hourly 都放在句末说明执行周期"),
    ],
    contrasts=[
        ("He always is late for work.", "He is always late for work.", "普通陈述句里频率副词放在 be 动词后面最自然规范，应写 is always，而不是把 always 放在 is 前面。"),
        ("She checks always her email.", "She always checks her email.", "实义动词 checks 带宾语 her email 时，频率副词放在动词前面（always checks），不要插在动词和宾语中间。"),
        ("They don't never come early.", "They never come early.", "never 本身已经表示“从不”，不能和 don't 叠用造成双重否定，去掉 don't 即可。"),
        ("We monthly have a review meeting.", "We have a review meeting monthly.", "monthly 表示每月一次的固定周期，通常放在句末，不插在主语 We 和动词 have 之间。"),
    ],
    mistakes=[
        ("He is never not late 或 He doesn't never come", "以为 never 只是普通副词，又在句里加了 not 或 don't", "句里用了 never 就把 not、don't、doesn't 全部删掉"),
        ("She always is happy 之外的位置乱插（如 She always is checks）", "分不清 be 动词和实义动词，把两套规则混在一起", "先圈出句中动词：只有 is/are 就放它后面；只有实义动词就放它前面"),
        ("把 hourly、daily 当成形容词塞进名词前或动词后别扭位置（如 We daily have a meeting）", "硬频率副词最常放在句末说明频率周期", "先正常写完整个句子，再把 hourly/daily/weekly/monthly 加在最后"),
    ],
    summary="频率口诀：be 后实前记心间（He is always late / He always checks），never 不带 not；每时每天每周每月，句末一站最自然。",
    review_tip="复习时把 He / is / always / late 和 He / always / checks 两组卡片打乱重排各三次，再用 hourly、daily、weekly 各造一个句末短句。",
    prerequisite="能分清句子里用的是 be 动词（is/are/am）还是普通实义动词（check, go, eat）。",
    avoid_default="先判断谓语是 be 还是实义动词，再决定频率词放它后面还是前面；用了 never 就别再用 not。",
    practice=[
        q_choice(
            "选择正确的语序补全句子 — He ____ late for class.",
            ["always is", "does always", "always does", "is always"], 3,
            "late 在这里是形容词，前面要用 be 动词 is 构成 is late，频率副词 always 放在 be 动词后面，所以是 is always late。always is 不符合普通陈述句常规语序，does 后面不能直接接形容词 late。",
            hint="late 是形容词，先找 be 动词 is，再把 always 放在它后面", avoid="看到空格后是形容词（late, busy, happy），先用 is/are 再紧跟频率副词。",
            key_point="频率副词放在 be 动词后",
        ),
        q_choice(
            "选择正确的语序补全句子 — She ____ the server logs before lunch.（她总是在午饭前检查服务器日志）",
            ["checks always", "always checks", "is always checks", "always check"], 1,
            "checks 是实义动词，频率副词 always 放在它前面，主语 She 是第三人称单数用 checks，所以是 always checks。checks always 把副词放在宾语前不对，is always checks 混用了 be 动词，always check 漏了三单的 s。",
            hint="句中没有形容词，直接修饰动词 checks；主语是 She", avoid="实义动词前放频率词后，别忘了检查动词本身的三单变化。",
            key_point="频率副词放在实义动词前",
        ),
        q_text(
            "fillBlank",
            "填空：根据中文「从不」填入正确的频率副词（只填一个词）— He ____ eats breakfast, so he is hungry at ten.",
            "never",
            "句意是“他从不吃早餐，所以十点就饿了”，“从不”用 never，放在实义动词 eats 前面。always 或 usually 都与“十点就饿”的语境不符。",
            hint="后一句说他十点就饿了，说明他不吃早餐", avoid="把 never 当作整体否定词，放在 eats 前即可，不要加 doesn't。",
            key_point="never 的词义与位置", template="He ____ eats breakfast, so he is hungry at ten.",
        ),
        q_choice(
            "根据频率含义选句：「我有时坐地铁上班」（一周大概去两三次，不是每天）",
            ["I always take the subway to work.", "I never take the subway to work.", "I usually take the subway to work.", "I sometimes take the subway to work."], 3,
            "一周只去两三次属于“有时”，对应 sometimes，且 sometimes 放在实义动词 take 前面完全正确。always 是总是、usually 是通常（频率太高，接近每天），never 是从不（与会去两三次矛盾）。",
            hint="抓住括号里的频率线索：一周两三次，既不是从不，也不是天天", avoid="在 always 和 never 之间先确定是不是 0% 或 100%，不是就往中间频率找。",
            key_point="区分 often/sometimes/usually 频率",
        ),
        q_text(
            "errorCorrection",
            "改错：下面句子有一处错误，请写出改正后的完整句子 — They don't never arrive on time.",
            ["They never arrive on time.", "never arrive on time", "never arrive"],
            "never 本身就有“从不”的否定含义，前面再加 don't 就变成双重否定（意思变成“并非从不”，很别扭）。去掉 don't，让 never 直接放在实义动词 arrive 前面即可。",
            hint="never 自己就能表示否定，句子里不需要第二个否定词", avoid="用 never 造否定句时，直接「主语 + never + 动词原形/三单」。",
            key_point="never 不与 don't 连用",
        ),
        q_order(
            "排列词块组成英文句子：「我们通常在办公室吃午饭」（吃午饭用 have lunch）",
            "We usually have lunch in the office.",
            "have 在这里是实义动词（吃午饭），频率副词 usually 放在实义动词 have 前面，所以是 We usually have lunch。地点短语 in the office 放在后面。",
            hint="主语 We 放最前，频率副词放在 have lunch 前面", avoid="不要把 usually 放在 have 和 lunch 中间拆开词组。",
            key_point="频率副词语序组句",
        ),
        q_choice(
            "选择正确的词填空 — The IT team updates the security list ____.（每天更新一次）",
            ["week", "daily", "day", "oftenly"], 1,
            "表示“每天一次”的固定周期副词用 daily，放在句末最自然。week 和 day 是名词，不能单独这样表示频率（要说 every week / every day）；oftenly 不存在，often 本身就是副词不加 ly。",
            hint="每天一次的副词是 daily，注意它不是 day", avoid="记住周期四兄弟：hourly（每小时）、daily（每天）、weekly（每周）、monthly（每月）。",
            key_point="硬频率词 daily 的词义与位置",
        ),
        q_text(
            "fillBlank",
            "填空：根据中文提示写出正确的频率词（只填一个词）— This machine makes a report every hour, so it reports ____.（每小时一次）",
            "hourly",
            "前一句已经说明 every hour（每小时），对应“每小时一次”的副词是 hourly，放在句末修饰 reports。weekly 是每周一次，monthly 是每月一次，daily 是每天一次，周期都不对。",
            hint="hour 是小时，表示“每小时一次”在后面加 -ly", avoid="区分 hour→hourly（每小时）与 day→daily（每天）的拼写。",
            key_point="硬频率词 hourly", template="This machine makes a report every hour, so it reports ____.",
        ),
    ],
    transfer=[
        q_text(
            "sentenceTransform",
            "改写句子：把频率副词 often 放进句中正确的位置，写出完整句子 — My manager replies to emails quickly.",
            "My manager often replies to emails quickly",
            "replies to emails 是实义动词短语，频率副词 often 要放在实义动词 replies 前面，同时保留后面的 quickly（方式副词放句末）。正确句子是 My manager often replies to emails quickly。",
            hint="找到句子的核心动词 replies，often 放在它前面", avoid="不要把 often 插在 replies 和 to emails 中间，保持动词短语完整。",
            key_point="在陈述句中插入频率副词",
        ),
        q_choice(
            "选出最符合「我们每月开一次总结会」自然语序的一句英文：",
            [
                "We monthly have a review meeting.",
                "We have monthly a review meeting.",
                "We have a review meeting monthly.",
                "Monthly we are have a review meeting.",
            ], 2,
            "monthly 表示每月一次的固定频率，放在句末最自然：We have a review meeting monthly。前两项把 monthly 生硬地插在动词前或动词与宾语中间；最后一项多了 are 造成语法错误。另外口语里也可以说 We have a monthly review meeting（monthly 作形容词修饰 meeting）。",
            hint="先写完整主干 We have a review meeting，再想 monthly 的位置", avoid="记住硬频率副词作句末状语最稳妥，不要拆开 have 和宾语。",
            key_point="monthly 作频率副词的位置",
        ),
        q_text(
            "translation",
            "把「她从来不迟到。」翻译成英文（迟到用 be late，从不用 never，写成简短陈述句）",
            "She is never late",
            "迟到用 be late 表示，主语是 She 所以 be 用 is；never 放在 be 动词后面，得到 She is never late。不要写 She never is late（普通陈述句里频率词放在 be 后），也不能写 She is not never late（双重否定）。",
            hint="先写 She is late，再把 never 插到 is 后面", avoid="翻译 never 句时记住公式：主语 + be + never + 表语。",
            key_point="含 be 动词的 never 句翻译",
            wrong={"she never is late": "普通陈述句中频率副词放在 be 动词后面，标准语序是 She is never late。", "she is not never late": "never 本身是否定词，不需要再加 not。"},
        ),
        q_free(
            "用英文写一句介绍你自己习惯的话（写完后对照自评）：从 always、usually、often、sometimes、never 中任选一个，写一句关于你学习或上班状态的句子。",
            "I usually review English words after dinner.",
            ["从五个频率副词中选了一个且意思与句意相符", "频率副词位置正确（be 后或实义动词前）", "主谓一致正确（如主语是 I 时动词用原形）", "句子完整、拼写与标点正确"],
            "自评时先确认你选的频率词符合真实频率（never 是从不，always 是总是），再检查它的位置：如果句里有 am/is/are 就放在后面，如果是普通动词（如 read, run, study）就放在前面。",
            hint="选自己最有把握的动词短语（如 check email、drink tea）来写", avoid="如果主语用 he 或 she，实义动词别忘加 s；用 I 写最简单。",
            key_point="自主运用频率副词造句",
        ),
    ],
)


G12_SEC_1_3 = [G12_COMPARATIVE, G12_SUPERLATIVE, G12_FREQUENCY]
