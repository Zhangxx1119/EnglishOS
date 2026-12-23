"""G13 sections 1-3: third-person singular, plural/uncountable subjects, proximity agreement."""
from .schema import make_section, q_choice, q_multi, q_tf, q_text, q_order, q_free


G13_THIRD_SINGULAR = make_section(
    "G13", "第三人称单数", "third-singular",
    "第三人称单数：-s/-es/-ies 拼写与 does/doesn't 后动词还原",
    order=1,
    objective="学完能判断一般现在时里什么时候动词要加三单词尾（-s/-es/-ies），并能正确使用 does/doesn't 后接动词原形的规则。",
    explanation=(
        "“主谓一致”最核心的一条就是：谓语动词要跟着真正的主语变。在一般现在时的肯定句里，如果主语是 he、she、it，或者是单个人名（Tom）、单个事物（the server、this app），谓语实义动词就要变成“第三人称单数形式”（简称三单）。"
        "三单拼写分三类：大多数直接加 -s（work→works, check→checks）；以 -s、-x、-ch、-sh、-o 结尾的加 -es（watch→watches, fix→fixes, wash→washes, go→goes, do→does）；"
        "辅音字母加 y 结尾的把 y 变 i 再加 -es（study→studies, carry→carries），注意元音字母加 y 直接加 s（play→plays）。还有三个特殊变化：have→has（不是 haves），be 的三单是 is（不是 bes）。"
        "一旦变成否定句或疑问句，三单标记就“搬家”到助动词 does / doesn't 上，后面的实义动词必须还原成原形：She checks it. → She doesn't check it. / Does she check it? 绝对不要写 doesn't checks 或 Does she checks（s 只用一次，已经在 does 里了）。"
        "遇到 Did 也照同一个思路想：Did 是 do 的过去式，它后面同样接动词原形（Did she send...?），did 本身已经表达了“过去”，后面不能再写 sent。"
    ),
    why=(
        "日常沟通里描述一个人或一台机器经常做什么（He works, She checks, It runs）几乎天天都要用。漏掉 s 或写出 does she checks，句子结构就散了，别人听着会卡住。"
    ),
    scenarios=[
        "描述同事、上司或一位朋友每天固定的工作习惯",
        "说明一台设备、一个软件或一项服务多久执行一次动作",
        "询问或否定他人是否做某件事（Does he... / She doesn't...）",
    ],
    rules=[
        "一般现在时肯定句中，主语是 he/she/it、单个人名或单数可数名词时，实义动词加 -s 或 -es。",
        "词尾是 -s、-x、-ch、-sh、-o 加 -es（watch→watches, go→goes）；辅音+y 变 y 为 i 加 -es（study→studies）；元音+y 直接加 s（play→plays）。",
        "have 的三单是 has，be 动词在第三人称单数后用 is（不是动词加 s 的规则能套的）。",
        "句中出现 does 或 doesn't 时，后面的实义动词一律还原为原形：Does she check...? / She doesn't check...。",
        "句中出现 did 或 didn't 时，后面的动词也用原形（Did she send...?），过去意义已经由 did 承担。",
    ],
    examples=[
        ("He always checks the logs at nine.", "他总是在九点检查日志。", "主语 He 是三单，实义动词 check 加 -s"),
        ("The clock on the wall goes faster than mine.", "墙上的钟比我的走得快。", "go 以 o 结尾，加 -es 变成 goes"),
        ("She doesn't study French; she studies English.", "她不学法语，她学英语。", "doesn't 后用原形 study；肯定句主语 She 用 studies"),
        ("Does your manager work from home today?", "你的经理今天在家办公吗？", "Does 已经带三单标记，后面 work 用原形"),
    ],
    contrasts=[
        ("She doesn't checks her messages on Sunday.", "She doesn't check her messages on Sunday.", "doesn't 已经包含了三单和否定标记，后面动词要用原形 check，不能再加 s。"),
        ("Does Tom goes to work by bus?", "Does Tom go to work by bus?", "疑问句把三单标记放在句首 Does 上，后面的动词 goes 要还原成原形 go。"),
        ("He have a meeting at ten.", "He has a meeting at ten.", "主语 He 是第三人称单数，have 的特殊三单形式是 has，不能写 have 或 haves。"),
    ],
    mistakes=[
        ("doesn't studies / Does she goes", "只记住了动词要三单变化，忘了 does 已经把 s 拿走了", "见到 does 或 doesn't 就大声默念“后面动词还原原形”"),
        ("watchs / gos / studys", "把 -es 规则（-s/-x/-ch/-sh/-o 结尾）和 -ies 规则（辅音+y）当成直接加 s", "默写前先扫一眼词尾字母属于哪一类再选后缀"),
        ("Did she sent the email?", "did 已经表示过去，后面又写了过去式 sent", "记住 do/does/did 三兄弟后面都只跟动词原形"),
    ],
    summary="三单口诀：he/she/it 肯定句动词加 s；s、x、ch、sh、o 加 es，辅音 y 尾改 ies；一遇到 does，动词就还原。",
    review_tip="复习时拿同一个动词（如 check）连写四句：He checks it. / He doesn't check it. / Does he check it? / Did he check it?，检查 s 只出现一次。",
    prerequisite="能区分人称代词 I/you/we/they 与 he/she/it，知道什么是名词单复数。",
    avoid_default="先找主语是不是 he/she/it 或单数名词，再看句里有没有 does/did：有 does/did 就用原形。",
    practice=[
        q_choice(
            "选择正确的动词形式填空 — The server ____ well most of the time.",
            ["run", "runs", "runes", "running"], 1,
            "主语 The server（这台服务器）是单数事物，属于第三人称单数，一般现在时肯定句中谓语 run 要加 -s 变成 runs。run 是原形，runes 不是 run 的正确变形，running 前面必须有 am/is/are 才能作谓语，这里单独用不完整。",
            hint="主语是一台服务器（it），句中没有 does 也没有 is",
            avoid="判断主语后先确认句型：肯定句无助动词，三单动词直接加后缀。",
            key_point="单数事物主语的三单形式",
        ),
        q_text(
            "spelling",
            "拼写练习：写出动词 watch 的第三人称单数形式（一个英文单词）",
            "watches",
            "watch 以字母组合 ch 结尾，属于 -s/-x/-ch/-sh/-o 这一类特殊词尾，三单要加 -es，拼作 watches。watchs 只加了 s 漏了 e，属于典型拼写错误。",
            hint="watch 结尾是 ch，要加 -es 而不是 -s",
            avoid="记住 ch、sh、s、x、o 结尾的词加 es，写完检查词尾是 -ches。",
            key_point="三单 -es 拼写（watch）",
            wrong={"watchs": "以 ch 结尾的动词变三单要加 -es，不是只加 s。"},
        ),
        q_text(
            "verbForm",
            "词形转换：写出动词 study 的第三人称单数形式（只写一个英文单词）",
            "studies",
            "study 末尾是辅音字母 d 加 y（辅音+y），三单变化要把 y 改成 i 再加 -es，得到 studies。不能写 studys（没改 y 也没加 es），也不能写 studyes。",
            hint="词尾是辅音字母加 y，先把 y 变成 i",
            avoid="对比 play→plays（元音+y）和 study→studies（辅音+y），先看 y 前是什么字母。",
            key_point="三单 -ies 拼写（study）",
        ),
        q_choice(
            "选择正确的动词形式填空 — Does your brother ____ in the city center?",
            ["work", "works", "worked", "working"], 0,
            "句首已经有助动词 Does，它承担了第三人称单数的标记，后面的实义动词必须还原成原形 work。works 多了一个 s，worked 是过去式，working 不能单独跟在 does 后面。",
            hint="看到句首的 Does，立刻想到“后面动词还原”",
            avoid="做完 Does/Doesn't 题后，用手指盖住 does 检查后面动词是不是词典原形。",
            key_point="does 后接动词原形",
        ),
        q_text(
            "errorCorrection",
            "改错：下面句子有一处错误，请写出改正后的完整句子 — She doesn't likes spicy food.",
            ["She doesn't like spicy food.", "doesn't like", "like"],
            "doesn't 是 does not 的缩写，已经带上了第三人称单数的 -s，所以后面的动词 likes 要去掉 s 还原成 like。正确句子是 She doesn't like spicy food。",
            hint="句子里只能有一个三单标记 s，看看 s 已经在哪里了",
            avoid="把 doesn't + 动词原形当成一个固定整体块来记。",
            key_point="doesn't 后动词还原",
        ),
        q_text(
            "fillBlank",
            "填空：用括号内 have 的正确形式填空（写出第三人称单数形式，只填一个词）— My manager ____ a short meeting every morning at nine. (have)",
            "has",
            "主语 My manager（我的经理）是单个人，谓语要用三单；have 的三单是不规则特殊形式 has，不能写 haves 或 have。句意是每天上午九点有短会，用一般现在时。",
            hint="have 的三单变化很特殊，不是简单加 s",
            avoid="把 have→has 和 do→does 作为两个特殊变化单独记牢。",
            key_point="have 的三单 has", template="My manager ____ a short meeting every morning at nine.",
        ),
        q_choice(
            "对比两个问句，选出两个空格都正确的一组 — ① Does she ____ the email every day? ② Did she ____ the email yesterday?",
            ["sends; send", "send; sends", "sends; sent", "send; send"], 3,
            "①的 Does 是现在时三单助动词，②的 Did 是过去式助动词，它们的后面都接动词原形 send，所以两组空格都填 send。A 第一空多了 s，B 第二空多了 s（Did 后不能跟 sends），D 第二空写成了过去式 sent（过去意义已经由 Did 和 yesterday 表达，did 后面要用原形）。",
            hint="记住口诀：do、does、did 都是“帮手”，帮手一出现，后面动词现原形",
            avoid="区分过去式（自己单独作谓语用 sent）和助动词后（Did she... 后用 send）。",
            key_point="Does 与 Did 后动词原形辨析",
        ),
        q_multi(
            "下列哪些主语后面的一般现在时实义动词要变成第三人称单数形式？（多选）",
            ["Tom", "My parents", "The cat", "You and I"],
            [0, 2],
            "Tom 是一个人名（he），The cat 是单只动物（it），都属于第三人称单数主语，动词要加 -s/-es。My parents 是两个人（复数），You and I 是“你和我”两个人（复数），它们后面的实义动词都用原形。",
            hint="把每个主语换成 he/she/it（单数）还是 they（复数）",
            avoid="注意 You and I 虽然用了单数代词 you 和 I，但加起来是两个人。",
            key_point="识别第三人称单数主语",
        ),
    ],
    transfer=[
        q_text(
            "fillBlank",
            "填空：用括号内动词的正确三单形式填空（只填一个词）— My colleague ____ difficult requests to the support team. (pass)",
            "passes",
            "主语 My colleague（我的同事）是单数第三人称，动词 pass 以字母 s 结尾，三单要加 -es，拼成 passes（pass + es）。不能写 passs（漏了 e 还多加了 s），也不能用原形 pass。",
            hint="pass 的结尾字母是 s，属于加 -es 的一类",
            avoid="以 s 结尾的词加 es 后会看到双 s（ss），检查字母顺序 p-a-s-s-e-s。",
            key_point="三单 -es 迁移（pass）", template="My colleague ____ difficult requests to the support team.",
        ),
        q_text(
            "errorCorrection",
            "改错：下面句子有一处错误，请写出改正后的完整句子 — The printer doesn't works well today.",
            ["The printer doesn't work well today.", "doesn't work", "work well"],
            "doesn't 已经表达了三单否定，后面的动词 works 必须去掉 s 还原为 work。正确句子是 The printer doesn't work well today。",
            hint="doesn't 里面已经有一个 s 了，后面的动词该用什么形",
            avoid="否定句写完读一遍：doesn't 后面那个词一定能在词典里原样查到。",
            key_point="doesn't 后还原迁移（work）",
        ),
        q_text(
            "sentenceTransform",
            "句型转换：把下面的肯定句改成一般疑问句（用 Does 开头，句末用问号）— Emma checks the schedule every morning.",
            ["Does Emma check the schedule every morning?"],
            "原句谓语是实义动词 checks，主语 Emma 是第三人称单数，改一般疑问句要把 Does 放在句首（首字母大写），原动词 checks 去掉 s 还原成 check，其余部分照抄并在句末加问号。",
            hint="把 Does 提到 Emma 前面后，checks 要变回什么形式",
            avoid="疑问句开头写了 Does，动词末尾千万别留 s。",
            key_point="三单陈述句变一般疑问句",
        ),
        q_free(
            "用英文写一句话介绍一位同事或家人的日常习惯（写完后对照自评）：主语用 he 或 she（或具体人名），谓语用一个实义动词（如 read、cook、run、work），可以加一个频率副词。",
            "She reads the news before breakfast every day.",
            ["主语是第三人称单数（he/she/单个人名）", "肯定句中的实义动词正确加了三单 -s 或 -es（如 reads/cooks）", "如果有频率副词，位置放在正确的地方（如实义动词前）", "句子完整且句首大写"],
            "自评时先圈主语确认是不是 he/she 或一个人，再看动词词尾有没有加对后缀（尤其 -es 和 -ies）。参考句 She reads... 中 read 加了 s，频率状语放在后面。",
            hint="最简单的骨架：She + 动词三单 + 宾语 + 时间", avoid="不要写出 She read（漏 s）或 She is read（多 is）。",
            key_point="三单陈述句自主造句",
        ),
    ],
)


G13_PLURAL = make_section(
    "G13", "复数", "plural-subjects",
    "复数与不可数名词：复数用 are/do，不可数用 is/does，防 of 短语迷惑",
    order=2,
    objective="学完能正确判断复数主语、不可数名词主语（information/news/advice/work）以及 of 修饰短语的真正中心词，选对谓语单复数。",
    explanation=(
        "先看复数主语：当主语是两个及以上的人或物（they, two apps, the services, my friends），谓语要用“复数形式”——be 动词用 are，实义动词用原形不加 s，助动词用 do。"
        "这里最容易搞反的一点是：**名词后面加了 s 变成复数，谓语动词反而用原形不加 s**！对比 The service runs fast.（一个服务，名词无 s，动词有 s：runs）和 The services run fast.（多个服务，名词有 s，动词无 s：run）。"
        "第二类是不可数名词：像 information（信息）、news（新闻）、advice（建议）、water（水）、money（钱）、work（工作）、homework（作业）这些词没法直接数个数，作主语时永远按单数处理——be 用 is，实义动词加 s，助动词用 does（The information is useful.）。"
        "特别注意：news 虽然结尾有个 s，但它是不可数名词，要说 The news is good，不能说 The news are good；information 和 advice 也不能加 s（没有 informations、advices）。"
        "第三类考试和阅读里最常见的陷阱是 of 短语迷惑：比如 The list of items is... 里，离谓语最近的是 items（复数），但 items 只是跟在 of 后面修饰 list 的，真正的主语是单数 list！做题三步走：① 找到 of；② 把 of 连同后面的名词（of items）用手盖住不看；③ 看露出来的中心词（The list），中心词是单数就用 is、三单，是复数就用 are、动词原形。反过来 The colors of the wall are... 中心词是复数 colors，即使 of 后是单数 wall 也用 are。"
    ),
    why=(
        "读英文需求文档、报错日志或邮件时，句子里常常夹着一长串 of 修饰（the list of changes, the color of the icons）。如果被离得近的名词带跑，谓语就判错；把不可数 information 当成复数也是职场消息的高频错误。"
    ),
    scenarios=[
        "阅读技术文档里“……的列表/……的价格”这类带 of 的长主语",
        "回复客户或同事时正确使用 information、news、advice 等不可数词",
        "对比单个服务和多个服务的运行状态（the service runs / the services run）",
    ],
    rules=[
        "复数主语（they、复数名词）配复数谓语：be 用 are，实义动词用原形不加 s，助动词用 do。",
        "不可数名词（information, news, advice, water, money, work, homework）作主语永远按单数：be 用 is，实义动词加 s，助动词用 does。",
        "news 以 s 结尾但不可数（用 is）；information 和 advice 永远不加 s（不用 informations / advices）。",
        "主语里有 of 短语时，忽略 of 及其后面的名词，只看 of 前面的中心名词决定谓语单复数（The list of items is...）。",
    ],
    examples=[
        ("The information is useful.", "这些信息很有用。", "information 是不可数名词，谓语用单数 is"),
        ("The services run well, and they do not crash.", "这些服务运行得很好，而且不会崩溃。", "services 是复数，run 用原形不加 s"),
        ("The list of items is on the desk.", "那张物品清单在桌子上。", "盖住 of items，真正主语是单数 The list，所以用 is"),
        ("The advice from my manager helps me a lot.", "我经理给我的建议帮了我大忙。", "advice 不可数按单数算，谓语动词 help 加 s"),
    ],
    contrasts=[
        ("The information are useful.", "The information is useful.", "information 是不可数名词，不能配复数 be 动词 are，要按单数用 is。"),
        ("The services runs every day.", "The services run every day.", "主语 services 已经是复数（词尾有 s），谓语动词要用原形 run，不再加 s。"),
        ("The list of items are on the table.", "The list of items is on the table.", "主语中心词是单数 list，items 只是 of 短语里的修饰成分，谓语要跟 list 一致用 is。"),
    ],
    mistakes=[
        ("informations / advices / homeworks", "把英语里常用的信息、建议、作业当成可数名词加了 s", "在脑子里给 information、advice、news 贴上“不可数”标签"),
        ("看到 items 复数就选 are（忽略 of）", "被离谓语最近的 of 后名词吸引，没找主语中心词", "做题先找 of，盖住 of 后面部分再选 is/are"),
        ("The news are good.", "误以为词尾带 s 的 news 是复数名词", "单独记：news 虽带 s，意思是“新闻”不可数，永远跟 is"),
    ],
    summary="主谓一致口诀：复数主语动词原形（名词 s 动词不加 s），不可数主语当作单；of 短语先盖住，中心词里定乾坤。",
    review_tip="复习时把 service runs 与 services run、information is 与 items are 两组对比各读三遍，再找三个带 of 的句子练习“盖住 of 后名词”判断 is/are。",
    prerequisite="认识常见名词的单复数（service/services），学过基本 be 动词 is/are 和助动词 do/does。",
    avoid_default="先盖住 of 后面的修饰词找中心词；再检查主语是可数复数（are/动词原形）还是不可数（is/动词加 s）。",
    practice=[
        q_choice(
            "选择正确的动词形式填空（run 的变化）— The services ____ smoothly together every day.",
            ["runs", "running", "run", "runned"], 2,
            "主语 The services 以 s 结尾，是复数名词，谓语实义动词 run 用原形不加 s，所以选 run。runs 是三单形式（配单数 service），running 单独作谓语缺少 be 动词，runned 是错误拼写（run 的过去式是 ran）。",
            hint="名词 services 已经有 s 了，谓语动词还要不要 s",
            avoid="牢记口诀“名词复数加 s，动词原形不加 s”，别再写成 services runs。",
            key_point="复数主语谓语用原形（services run）",
        ),
        q_choice(
            "选择正确的 be 动词填空 — The information on this page ____ very useful for new users.",
            ["is", "are", "am", "be"], 0,
            "information 是不可数名词，作主语时按单数处理，be 动词用 is。are 配复数主语不对，am 只配 I，be 是原形不能直接跟在单数主语后作谓语。",
            hint="information 是不可数名词，想想它该配 is 还是 are",
            avoid="把 The information is... 当成整体句型记住。",
            key_point="不可数 information 用 is",
        ),
        q_text(
            "fillBlank",
            "填空：be 动词用 is 还是 are？只填一个词 — The news from the head office ____ good.",
            "is",
            "news（新闻、消息）虽然以字母 s 结尾，但它是不可数名词，不是复数，作主语时谓语用单数 is。后面 from the head office 只是补充说明来源的短语，不影响主语性质。",
            hint="别被 news 末尾的 s 骗了，news 是可数还是不可数",
            avoid="牢记特殊词 news：拼写有 s，语法当单数（The news is...）。",
            key_point="news 作不可数单数用 is", template="The news from the head office ____ good.",
        ),
        q_text(
            "errorCorrection",
            "改错：下面句子有一处错误，请写出改正后的完整句子 — The two servers runs fast.",
            ["The two servers run fast.", "run fast", "run"],
            "主语 The two servers（两台服务器）是复数，谓语实义动词 run 要用原形，不能加 s 写成 runs。改成 The two servers run fast 即可。",
            hint="two 已经告诉你主语不止一个了",
            avoid="看到 two、three、many 等复数数量词，马上检查动词词尾不要加 s。",
            key_point="复数主语动词去 s",
        ),
        q_text(
            "fillBlank",
            "填空：先找真正的主语中心词（忽略 of 短语），填入 is 或 are（只填一个词）— The list of items ____ on the desk.",
            "is",
            "把 of items 盖住不看，剩下的主语是 The list（这张清单），list 是单数名词，所以谓语用 is。items 在 of 短语里只是说明清单的内容，不能决定谓语用 are。",
            hint="of items 只是修饰 list 的，真正主语是 list",
            avoid="做 of 短语题先盖住 of 到名词结尾的部分，再看剩下词的单复数。",
            key_point="of 短语干扰找中心词 list", template="The list of items ____ on the desk.",
        ),
        q_choice(
            "选择正确的 be 动词填空 — The colors of this old wall ____ bright and warm.",
            ["is", "was", "are", "has"], 2,
            "of this old wall 是修饰 colors 的介词短语，真正的主语中心词是复数 colors，所以 be 动词用复数 are（这里描述颜色常态，用一般现在时 are）。is/was 是单数，has 后面不能接 bright 形容词作表语。",
            hint="盖住 of this old wall，看看剩下的 colors 是单数还是复数",
            avoid="不要只看 of 后面的单数 wall 就选 is，谓语永远跟最前面的中心词。",
            key_point="中心词为复数的 of 短语（are）",
        ),
        q_text(
            "errorCorrection",
            "改错：下面句子有一处错误，请写出改正后的完整句子 — My homework are difficult today.",
            ["My homework is difficult today.", "homework is", "is difficult"],
            "homework（家庭作业）是不可数名词，不能加 s，作主语时 be 动词要用单数 is。把 are 改成 is，得到 My homework is difficult today。",
            hint="homework 能不能数成“两份作业”直接加 s",
            avoid="把 homework 和 information、advice 归进“不可数三兄弟”，谓语用 is。",
            key_point="不可数 homework 用 is",
        ),
        q_multi(
            "下列哪些名词是不可数名词（单独作主语时谓语用单数 is）？（多选）",
            ["information", "books", "water", "advice"],
            [0, 2, 3],
            "information（信息）、water（水）、advice（建议）都不可数，作主语用 is。books 是可数名词 book 的复数形式，作主语要用 are，不能归进不可数里。",
            hint="想想哪些可以直接数“一个、两个”，哪些要先说 a piece of 或 a bottle of",
            avoid="注意别只选单个正确答案，多选题把三个不可数词都选全。",
            key_point="识别不可数名词",
        ),
    ],
    transfer=[
        q_text(
            "sentenceTransform",
            "句型转换：下面句子以 the service 作主语。现在把主语换成复数 the services，并把动词改成正确形式，写出改写后的完整句子（句末加句号）— The service runs fast.",
            ["The services run fast."],
            "把单数主语 the service 换成复数 the services 后，谓语动词反而要从三单 runs 改回动词原形 run，因为复数主语要求实义动词用原形。正确结果是 The services run fast.。",
            hint="主语换成复数 services 后，runs 要减掉字母 s",
            avoid="不要两个地方都加 s（写成 services runs 就错了）。",
            key_point="单复数主语改写 run/runs",
        ),
        q_choice(
            "选择正确的动词填空 — A box of apples ____ on the kitchen floor.",
            ["are", "is", "were", "have"], 1,
            "盖住 of apples，真正的主语是 A box（一个箱子），属于单数，所以谓语用 is。apples 虽然复数且在谓语旁边，但它在 of 短语里不作主语。were 是过去式复数也不合适。",
            hint="先盖住 of apples，看剩下的 A box 是单还是复",
            avoid="训练视觉习惯：眼睛自动跳过 of 短语，直盯句首中心词。",
            key_point="A box of ... 中心词为单数",
        ),
        q_text(
            "translation",
            "把「这条建议帮了我很多忙。」翻译成英文，限定句首用 The advice，句中动词用 help 的正确形式，句尾用 me，「很多忙」用 a lot",
            "The advice helps me a lot",
            "advice（建议）是不可数名词，不能写 advices；作主语按第三人称单数处理，谓语动词 help 要加 s 变成 helps。句型 The advice helps me a lot 表示这条建议帮了我很多忙。",
            hint="advice 不可数，所以 help 要变成三单形式",
            avoid="检查三个点：advice 没加 s、动词 help 加了 s、句尾是 me 不是 I。",
            key_point="不可数主语动词三单翻译",
            wrong={"the advices help me a lot": "advice 是不可数名词不能加 s，且谓语要用三单 helps。"},
        ),
        q_free(
            "用英文写两句话描述你的工作或学习环境（写完后对照自评）：第一句以复数名词（如 the computers / the apps）作主语，第二句以不可数名词（如 the information / the work）作主语。",
            "The computers run fast. The information on the screen is clear.",
            ["第一句是复数主语，正确使用了 are 或动词原形（不带 s）", "第二句是不可数主语，正确使用了 is 或动词三单（带 s）", "两句话意思清楚、没有给不可数名词误加 s", "句首大写、句末标点正确"],
            "自评时重点看两句的动词词尾是不是刚好相反：复数主语 computers 配原形 run，不可数主语 information 配 is。你也可以把第一句换成 are 结构（如 The computers are new）。",
            hint="第一句用 are + 形容词最稳，第二句用 is + 形容词最稳", avoid="检查不可数名词（information/work）有没有手滑加 s。",
            key_point="复数与不可数主语对比造句",
        ),
    ],
)


G13_PROXIMITY = make_section(
    "G13", "就近干扰词", "proximity-agreement",
    "就近、就远与特殊结构：there be、either...or、together with、each 与 and",
    order=3,
    objective="学完能分清就近原则（there be、either...or、neither...nor、not only...but also）与就远原则（together with、as well as），并掌握 each/every 和 and 的一致规则。",
    explanation=(
        "当主语由几个名词拼在一起时，不要慌，先把结构分成两个阵营来记："
        "【第一阵营：就近原则——谓语跟谁走？跟离它最近的那个名词走】适用四种结构："
        "① there be：看 be 后面紧挨着的第一个名词，There is a desk and two chairs...（is 后面是单数 a desk 用 is），调换顺序成 There are two chairs and a desk...（最近的是复数 two chairs 就用 are）；"
        "② either A or B（要么 A 要么 B）：看 or 后面的 B，离谓语近；③ neither A nor B（A 和 B 都不）：看 nor 后面的 B；④ not only A but also B（不仅 A 而且 B）：看 but also 后面的 B。口诀：“or / nor / but also / there be，盯着离谓语最近的那个词”。"
        "【第二阵营：就远原则——谓语跟最前面的主语 A 走，不理中间插进来的人】适用 A together with B 和 A as well as B（以及 with / along with）。together with 和 as well as 后面接的只是“随同、陪衬”，真正主语是它们前面的 A。"
        "技巧：把 together with... 或 as well as... 整段用括号括起来删掉再读，比如 The manager (together with two assistants) is here —— 删掉括号里的话只剩 The manager 是单数，所以用 is。"
        "另外还有两条单独记：一是 each / every 后面接单数名词，谓语一律用单数（Each student has...；each of + 复数名词也按单数：Each of us has a key），意思是“每一个”强调的是单个个体；"
        "二是 and 连接两个独立的人或物作主语时，谓语通常用复数（Tom and Mary are... / My phone and my laptop are...），因为是两个人或两样东西合在一起。"
    ),
    why=(
        "写团队通知、描述多人状态或排座位时经常用到“和某人一起”“不是 A 就是 B”“每个成员”这类表达。如果跟着紧挨谓语的随从名词（with 后的人）跑，或者以为 each 后面人多就用复数，句子就会犯低级一致错误。"
    ),
    scenarios=[
        "写通知说明“经理和助理们都在场”或“不是客服就是技术支持来处理”",
        "描述房间里有哪些物品（There is/are ... and ...）时选对 is 还是 are",
        "表达“每个人都要带工牌”（Each/Every ...）或“两个人都不……”（Neither ... nor ...）",
    ],
    rules=[
        "就近原则用于 there be、either...or、neither...nor、not only...but also：谓语单复数由最靠近谓语的那个名词决定。",
        "就远原则用于 A together with B、A as well as B：把 together with / as well as 后面部分盖住，只看最前面的主语 A 定谓语。",
        "each、every 加单数名词（以及 each of the + 复数名词）作主语时，谓语按单数处理（Each student has...）。",
        "两个独立主语用 and 连接时，谓语通常用复数（A and B are / have / 动词原形）。",
    ],
    examples=[
        ("There is a chair and two desks in the room.", "房间里有一把椅子和两张桌子。", "there be 就近：is 后面紧挨 a chair 单数"),
        ("Either the manager or the developers are responsible for it.", "要么经理、要么开发团队对此负责。", "either...or 就近：离谓语近的是复数 developers，用 are"),
        ("The manager, together with his assistants, is in Room 302.", "经理和他的助理们都在 302 房间。", "together with 就远看 A：主语是单数 The manager，用 is"),
        ("Each employee has a badge, and Tom and Mary are employees.", "每位员工都有一张工牌，汤姆和玛丽都是员工。", "each 用单数 has；and 连接两人用复数 are"),
    ],
    contrasts=[
        ("The teacher together with two students are here.", "The teacher together with two students is here.", "together with 后面只是随同的人，真正主语是前面的 The teacher（单数），所以用 is。"),
        ("Each student have a card.", "Each student has a card.", "each 强调每一个个体，加单数名词作主语时谓语用单数 has，不能用原形 have。"),
        ("There are a sofa and two tables in the lobby.", "There is a sofa and two tables in the lobby.", "there be 按就近原则看紧挨着 be 的第一个名词：a sofa 是单数，所以用 is 不用 are。"),
    ],
    mistakes=[
        ("together with 后面是复数就跟着用 are", "把就远结构当成就近结构，看了中间的随从名词", "看到 together with 就把 with 到句中停顿处整段盖住"),
        ("混淆 either...or 和 together with 的规则", "一个看后面（就近），一个看前面（就远），记反了", "成对背口诀：or/nor 看后面；together with/as well as 看前面"),
        ("each of the students have", "看到 students 是复数就忽略前面的 Each", "见到句首是 Each/Every，直接当单数处理"),
    ],
    summary="就近就远口诀：there be、or、nor、but also 看近邻；together with、as well as 看前门（最前主语）；each/every 永远单，两人 and 用复数。",
    review_tip="复习时做一张四列表：结构名、盖住哪一段/看哪个词、看单数例子（is/has）、看复数例子（are/have），每个结构自己口头造一句。",
    prerequisite="已掌握第三人称单数（is/has/动词加 s）与复数（are/have/动词原形）的基本区别。",
    avoid_default="先判断结构属于“就近派”还是“就远派”，再圈出该看的那个名词核对单复数。",
    practice=[
        q_choice(
            "选择正确的 be 动词填空 — There ____ a pen and three notebooks on the desk.",
            ["are", "be", "am", "is"], 3,
            "there be 句型按就近原则，看 be 后面紧挨着的第一个名词：a pen 是单数（一支钢笔），所以用 is。后面 three notebooks 是复数，但离 be 远，不影响这里的选择。",
            hint="看紧挨在横线后面的第一个名词是 a pen 还是 three notebooks",
            avoid="there be 不要只看整串物品总数，只看离 be 最近的第一个名词。",
            key_point="there be 就近原则（单数在前）",
        ),
        q_choice(
            "选择正确的 be 动词填空 — There ____ two big boxes and a bag in the corner.",
            ["is", "are", "am", "be"], 1,
            "there be 遵循就近原则，紧挨着横线的第一个名词是复数 two big boxes，所以 be 动词用 are。后面的 a bag 是单数，但它排在后面不影响 are 的选择。",
            hint="交换物品顺序后谓语跟着变，这次离 be 最近的是复数",
            avoid="对比上一句型：There is + 单数，There are + 复数（就近看第一个）。",
            key_point="there be 就近原则（复数在前）",
        ),
        q_text(
            "fillBlank",
            "填空：按就近原则用 is 或 are 填空（只填一个词）— Either the manager or the developers ____ in the meeting room now.",
            "are",
            "either A or B 按就近原则决定谓语：离空格最近的名词是 developers（复数），所以填 are。前面的 the manager 是单数，但离谓语较远，不作为决定依据。",
            hint="either...or 看靠近空格的那一边：or 后面是谁",
            avoid="先画箭头从空格指向最近的 developers，再判断单复数。",
            key_point="either...or 就近原则", template="Either the manager or the developers ____ in the meeting room now.",
        ),
        q_choice(
            "选择正确的动词形式填空 — Neither his friends nor Tom ____ the answer to this question.",
            ["know", "knowed", "knows", "to know"], 2,
            "neither A nor B 用就近原则，nor 后面的 Tom 最靠近谓语，Tom 是第三人称单数，所以实义动词 know 用三单形式 knows。know 是原形（配复数），knowed 不是正确过去式，to know 不能单独作谓语。",
            hint="neither...nor 看 nor 后面的词：这次是 Tom",
            avoid="就近题每次都要确认离谓语最近的名词到底是谁，别只看 A。",
            key_point="neither...nor 就近原则（三单）",
        ),
        q_text(
            "errorCorrection",
            "改错：下面句子有一处错误，请写出改正后的完整句子 — The manager together with two assistants are here today.",
            ["The manager together with two assistants is here today.", "is here", "is"],
            "together with two assistants 是插在中间的随同成分，按就远原则真正主语是句首的 The manager（单数）。把谓语 are 改成单数 is，即 The manager together with two assistants is here today。",
            hint="把 together with two assistants 盖住，剩下哪个主语",
            avoid="看到 together with 先找句首主语 A，把 A 的数写在草稿上再选动词。",
            key_point="together with 就远原则改错",
        ),
        q_text(
            "fillBlank",
            "填空：用 be 动词的正确形式（is 或 are）填空（只填一个词）— The players as well as the coach ____ happy about the result.",
            "are",
            "as well as 遵循就远原则，谓语跟最前面的主语 The players（复数）保持一致，as well as the coach 只是补充说明“以及教练”。所以用 are，不能用单数 is。",
            hint="as well as 和 together with 同属就远派，看最前面的 players",
            avoid="对比本节前一句 manager...is：这次最前面的主语换成复数了，谓语要跟着换 are。",
            key_point="as well as 就远原则（复数 A）", template="The players as well as the coach ____ happy about the result.",
        ),
        q_choice(
            "选择正确的 be 动词填空 — Not only the students but also the teacher ____ in the classroom now.",
            ["are", "be", "am", "is"], 3,
            "not only A but also B 按就近原则，离谓语最近的是 but also 后面的 the teacher（单数），所以 be 动词用 is。前面的 the students 是复数，但位置离谓语远。",
            hint="not only...but also 属于就近派，看 but also 后面的名词",
            avoid="把 not only...but also 和 neither...nor 归到“看后面”的就近派。",
            key_point="not only...but also 就近原则",
        ),
        q_choice(
            "选择正确的 be 动词填空 — My brother and I ____ in the same company.",
            ["are", "am", "is", "be"], 0,
            "My brother and I（我哥哥和我）用 and 连接两个独立的人，指的是两个人（相当于 we），作主语时谓语用复数 are。am 只配 I 单独一个，is 是单数，be 不能直接作谓语。",
            hint="数一数主语有几个人：弟弟/哥哥加上我，一共几个人",
            avoid="不要被句里出现的 I 误导而选 am，and 连着两个人要看整体复数。",
            key_point="and 连接两个主语用复数",
        ),
    ],
    transfer=[
        q_text(
            "fillBlank",
            "填空：用 have 的正确形式填空（根据主语判断用 have 还是 has，只填一个词）— Each of the team members ____ a company laptop.",
            "has",
            "虽然 Each of 后面跟的 team members 是复数，但主语核心词是 Each（每一个），each of + 复数名词在语法上按单数处理，所以谓语用三单 has，不用 have。",
            hint="别被 members 的 s 迷惑，看到最前面的 Each 就按单数算",
            avoid="把 each of... 和 every one of... 都当成单数信号词来记。",
            key_point="each of 后谓语用单数", template="Each of the team members ____ a company laptop.",
        ),
        q_text(
            "errorCorrection",
            "改错：下面句子有一处错误，请写出改正后的完整句子 — Every student have a locker at school.",
            ["Every student has a locker at school.", "has a locker", "has"],
            "every 加单数名词 student 作主语时，强调每一个个体，谓语要用单数形式。句中 have 是原形（复数用法），要改成第三人称单数 has。",
            hint="every student 意思是“每一个学生”，主语是单数",
            avoid="把 every + 单数名词和 each + 单数名词画等号，谓语一律用单数。",
            key_point="every + 单数名词配三单",
        ),
        q_multi(
            "下列哪些句子的谓语动词形式符合主谓一致规则？（多选）",
            [
                "Either the teachers or the principal is in the office.",
                "The teacher, together with the students, are in the office.",
                "There are two chairs and a table in the room.",
                "Neither the manager nor the workers knows the rule.",
            ],
            [0, 2],
            "A 正确：either...or 就近看 principal（单数）用 is。C 正确：there be 就近看 two chairs（复数）用 are。B 错：together with 就远应看 The teacher（单数），谓语该用 is 而不是 are。D 错：neither...nor 就近应看 workers（复数），动词用原形 know 而不是 knows。",
            hint="先给每个句子标上它属于“就近派”还是“就远派”",
            avoid="遇到多选逐项独立判断：圈结构词→找对应名词→核对动词单复数。",
            key_point="综合辨析就近与就远结构",
        ),
        q_free(
            "用英文写一句描述房间或教室里物品的句子（写完后对照自评）：用 There is / There are 开头，句中用 and 连接两样物品，并正确利用就近原则选择 is 还是 are。",
            "There are two computers and a printer on the table.",
            ["以 There is 或 There are 开头（首字母大写）", "用了 and 连接两样不同的物品", "is/are 的选择与紧挨在它后面的第一个物品单复数一致", "句末标点正确，介词短语自然"],
            "自评时用手指盖住 and 后面的第二个物品，只看 be 动词后面紧挨的第一个物品：如果是单数就核对句里是不是 There is，是复数就核对是不是 There are。",
            hint="先决定第一个物品写单数（用 is）还是复数（用 are）", avoid="不要写了 There is 后面紧跟复数名词（如 There is two books 就错了）。",
            key_point="there be 就近原则自主造句",
        ),
    ],
)


G13_SECTIONS = [G13_THIRD_SINGULAR, G13_PLURAL, G13_PROXIMITY]
