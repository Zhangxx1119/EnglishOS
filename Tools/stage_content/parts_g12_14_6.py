"""G14 sections 1-3: base form, third-person singular form, past tense."""
from .schema import make_section, q_choice, q_multi, q_text, q_free


G14_BASE_FORM = make_section(
    "G14",
    "原形",
    "base-form",
    "原形：动词最初的样子与五种形式总表",
    order=1,
    objective="学完能默写 work、go、write、send、be 的五种形式对照表，并能在助动词 do/does/did、情态动词 can/will 和祈使句后面正确使用动词原形。",
    explanation=(
        "每个动词都有一组固定的“五种形式”：原形、第三人称单数（三单）、过去式、过去分词、现在分词。"
        "先把最常用的五个词整张表看熟（顺序：原形 / 三单 / 过去式 / 过去分词 / 现在分词）：\n"
        "work：work / works / worked / worked / working\n"
        "go：go / goes / went / gone / going\n"
        "write：write / writes / wrote / written / writing\n"
        "send：send / sends / sent / sent / sending\n"
        "be：be / is (am, are) / was (were) / been / being\n"
        "其中 be 比较特殊：它的三单按主语分成 am（配 I）、is（配 he/she/it 和单数名词）、are（配 you 和复数名词），"
        "过去式分成 was（配 I/he/she/it）和 were（配 you 和复数），但说到“be 动词的原形”，答案永远是 be。\n"
        "这一节重点解决第一个形式——原形什么时候出场。记住五个最常见的位置：① 一般现在时里主语是 I、you、we、they 或复数名词（I work, They go）；"
        "② 助动词 do、does、did 后面（Does he work? He doesn't go. Did you write?），注意 does/did 自己变了形式，后面的动词必须还原成原形；"
        "③ 情态动词 can、will、must、should 后面（You can go. We will send it.）；"
        "④ 祈使句开头表示命令或请求（Write it down. Be quiet.），否定祈使句是 Don't + 原形（Don't be late.）；"
        "⑤ 不定式 to 后面（to work, to be）。一句话判断：句子里已经有助动词或情态动词替它“值班”，后面的动词就保持原形。"
    ),
    why="写邮件、发消息、提需求时，写出 Did you went 或 can sends 会让对方立刻觉得句子不通；先把原形出场的五个位置记牢，后面所有时态和句型转换都不容易乱。",
    scenarios=[
        "用英语给同事发消息提请求，比如 Can you send me the file?（你能把文件发我吗）",
        "回答一般疑问句或否定别人说的话，如 No, I don't work on Sundays.",
        "写操作步骤或提醒便签，如 Be careful with the glass.（小心玻璃）",
        "查词典或背不规则动词表时，确认第一个形式（词条领头那个词）就是原形",
    ],
    rules=[
        "一般现在时中，I/you/we/they 和复数名词作主语，实义动词用原形（We go, They work）。",
        "do、does、did（包括否定 doesn't、didn't）后面一律接动词原形，三单或过去的变化只交给助动词。",
        "can、will、must、should 等情态动词后面接动词原形，如 can write、will send、must be。",
        "祈使句直接用原形开头（Come here.），否定用 Don't + 原形；be 动词在祈使句里也用原形 be（Be quiet. / Don't be late.）。",
    ],
    examples=[
        ("I work from home on Fridays.", "我星期五在家办公。", "主语 I 后面的一般现在时实义动词用原形 work"),
        ("Does she write the report every week?", "她每周都写这份报告吗？", "句首 Does 承担三单变化，后面 write 用原形"),
        ("We will send the package tomorrow.", "我们明天会寄出这个包裹。", "will 后面接原形 send，不能用 sends 或 sent"),
        ("Please be quiet in the library.", "在图书馆请安静。", "祈使句用原形 be，不能用 is 或 are"),
        ("They don't go to the office on Saturday.", "他们星期六不去办公室。", "don't 后面接原形 go"),
        ("be / is (am, are) / was (were) / been / being", "be 动词的五种形式依次是：原形 be、三单 is（还有 am/are）、过去式 was（还有 were）、过去分词 been、现在分词 being。", "be 的五种形式最需要单独背熟"),
    ],
    contrasts=[
        ("Did you went home early?", "Did you go home early?", "Did 后面要用原形 go，went 不能跟在 Did 后面"),
        ("She doesn't likes apples.", "She doesn't like apples.", "doesn't 已经表示三单否定，like 要还原成原形"),
        ("You can to write it here.", "You can write it here.", "情态动词 can 后面直接接原形 write，不加 to"),
        ("Don't to be late.", "Don't be late.", "Don't 后面直接接动词原形 be，中间不能加 to"),
    ],
    mistakes=[
        ("Did she wrote a letter?", "Did 后面误用了过去式 wrote，助动词后必须还原", "默念“did 后原形”，把 wrote 换成 write"),
        ("He will goes with us.", "情态动词 will 后误加了三单 -es", "看到 will/can 就先写动词原形 goes→go"),
        ("Don't is late.", "祈使句否定里把 be 写成了 is", "祈使句只用原形，be 动词的原形就是 be"),
        ("I am go to school by bus.", "一般现在时里误把 am 和 go 叠在一起当谓语", "be 动词和实义动词原形不混用，这里直接用 I go"),
    ],
    summary="口诀：五种形式记成一行——原形、三单、过去式、过去分词、现在分词；助动词 do/does/did、情态动词 can/will 和祈使句后面，动词统统回到原形。",
    review_tip="把 work、go、write、send、be 的五形表抄在卡片上每天默写一遍，再各造一句带 doesn't 和 can 的句子检查还原是否正确。",
    prerequisite="建议先掌握 G13 主谓一致里第三人称单数的基本概念，知道三单指什么。",
    avoid_default="做题先找助动词或情态动词，它们后面一律接动词原形。",
    practice=[
        q_choice(
            "对照五种形式表，选出 work 的原形、三单、过去式、过去分词、现在分词顺序完全正确的一组",
            [
                "work / works / worked / worked / working",
                "work / works / worked / written / working",
                "work / works / working / worked / worked",
                "work / workes / worked / worked / working",
            ],
            0,
            "work 是规则动词：三单 works，过去式和过去分词都是 worked，现在分词 working。第二组把过去分词误写成了 write 的过去分词 written，第三组把现在分词和过去式顺序颠倒，第四组 workes 拼写错误（work 直接加 -s）。",
            hint="work 是规则动词，过去式和过去分词相同，都是 worked",
            avoid="背五形表时按固定顺序默背，不要把 working 和 worked 的位置弄反。",
            key_point="work 五种形式全表", sec="base-form",
        ),
        q_choice(
            "选择正确的动词形式填空 — He doesn't ____ to work on Sundays.",
            ["goes", "go", "went", "going"],
            1,
            "空格前有助动词否定形式 doesn't，后面的实义动词必须还原成原形 go。goes 是三单形式、went 是过去式，它们的变化都已经由 doesn't 承担了，不能再用。",
            hint="看到 doesn't，后面的动词要回到哪个形式？",
            avoid="否定句里先把 doesn't 圈出来，再检查动词有没有误加 -s 或 -ed。",
            key_point="doesn't 后接原形 go", sec="base-form",
            wrong={"goes": "doesn't 后要用原形 go，不能用 goes。"},
        ),
        q_text(
            "verbForm",
            "动词形式转换：给出过去式 went，请写出它的原形（只写一个英文单词）",
            ["go"],
            "went 是动词 go 的过去式（不规则变化），它的原形是 go。注意 went 对应的过去分词是 gone，而原形是 go。",
            hint="went 来自“去”这个动作，写出它的基本形式",
            avoid="不规则动词按“原形—过去式—过去分词”一组三个一起背，go—went—gone。",
            key_point="went 还原为原形 go", sec="base-form",
            wrong={"gone": "gone 是过去分词，go 才是原形。"},
        ),
        q_text(
            "fillBlank",
            "填空：用括号内动词的正确形式填空（只填一个词）— He doesn't ____ emails after nine at night. (write)",
            "write",
            "句中有否定助动词 doesn't，后面的实义动词用原形 write，不能写 writes 或 wrote。句意是“他晚上九点以后不写邮件”。",
            hint="doesn't 后面直接写 write 的基本形式",
            avoid="填空前先看句中有没有 do/does/did，有就把动词还原。",
            key_point="doesn't + 原形 write", template="He doesn't ____ emails after nine at night.", sec="base-form",
        ),
        q_text(
            "errorCorrection",
            "改错：下面句子有一处错误，请写出改正后的完整句子 — She didn't went to the office yesterday.",
            ["She didn't go to the office yesterday.", "go", "didn't go"],
            "yesterday 表示过去时间，但否定句已经用了助动词 didn't，谓语动词必须还原成原形 go，所以 went 要改成 go。时间词保留不变。",
            hint="didn't 已经表达了过去时间，后面的动词该用什么形式？",
            avoid="yesterday 只在提示用过去时，真正的谓语形式由 didn't 决定：didn't + 原形。",
            key_point="didn't + 原形（went→go）", sec="base-form", difficulty=2,
        ),
        q_text(
            "sentenceTransform",
            "句型转换：把下面的肯定句改成否定句（用 doesn't，其余意思不变，写出完整句子）— He works from home.",
            ["He doesn't work from home.", "He does not work from home."],
            "原句谓语 works 是三单形式，改成否定句时借助 doesn't，同时 works 要还原成原形 work，其余部分 from home 照抄，得到 He doesn't work from home。",
            hint="works 变否定时，三单的 s 要交给 doesn't，动词还原",
            avoid="改成否定句后检查动词后面是不是还多留着一个 s。",
            key_point="肯定句改否定句（works→doesn't work）", sec="base-form", difficulty=2,
        ),
        q_choice(
            "选出正确的祈使句否定形式（意思是“开会别迟到”）",
            ["Don't being late for the meeting.", "Don't is late for the meeting.", "Don't been late for the meeting.", "Don't be late for the meeting."],
            3,
            "祈使句的否定结构是 Don't + 动词原形，be 动词的原形就是 be，所以写 Don't be late for the meeting。being 是现在分词，is 是三单形式，been 是过去分词，都不能直接跟在 Don't 后面。",
            hint="Don't 后面要接动词原形，想想 be 的原形是什么",
            avoid="把 Don't be late 当成一个整块句型背下来，开会提醒别人时直接套用。",
            key_point="Don't be + 形容词祈使句", sec="base-form",
        ),
        q_multi(
            "下列哪些位置后面必须接动词原形？（多选）",
            [
                "can、will 等情态动词后面",
                "does、did 等助动词后面",
                "has、have 后面（构成完成时）",
                "祈使句的开头",
            ],
            [0, 1, 3],
            "can/will 等情态动词后、does/did 等助动词后、祈使句开头都要用动词原形。而 have/has 表示完成时（have done）时后面接的是过去分词，不是原形，例如 have written，所以排除“has、have 后面”。",
            hint="想想 have done 结构里动词用的是什么形式",
            avoid="把 have 后面接过去分词单独记，别和 have to（不得不）后接原形混淆。",
            key_point="动词原形的出场位置归纳", sec="base-form", difficulty=2,
        ),
    ],
    transfer=[
        q_text(
            "fillBlank",
            "填空：用括号内动词的正确形式填空（只填一个词）— They will ____ the results tomorrow. (send)",
            "send",
            "will 是一般将来时的助动词，后面接动词原形 send。tomorrow 表示明天，但也不需要把 send 变成过去式 sent，因为 will 已经表达了将来。",
            hint="will 后面的动词用原形",
            avoid="will 后不能加 to，也不能把 send 变成 sends 或 sent。",
            key_point="will + 原形 send", template="They will ____ the results tomorrow.", sec="base-form",
        ),
        q_text(
            "translation",
            "把「请把报告发给我。」翻译成英文祈使句：用 Please 开头，动词用 send，后面依次接 the report 和 to me",
            ["Please send the report to me.", "Please send the report to me!"],
            "Please 开头的祈使句，动词直接用原形 send；宾语是 the report，“给我”用介词 to 加宾格 me，即 Please send the report to me。不能写成 Please sends 或 Please sending。",
            hint="Please 后面直接跟动词原形 send",
            avoid="句首已经有 Please，不要在 send 前面再加 to。",
            key_point="Please + 原形祈使句翻译", sec="base-form",
            wrong={"Please sends the report to me.": "Please 后面的动词用原形 send，不加 s。"},
        ),
        q_text(
            "errorCorrection",
            "改错：下面句子有一处错误，请写出改正后的完整句子 — You can writes the code after lunch.",
            ["You can write the code after lunch.", "write", "can write"],
            "情态动词 can 后面接动词原形，所以把三单形式 writes 改成 write。情态动词本身没有三单变化，后面的实义动词也不加 -s。",
            hint="情态动词 can 后面的动词要不要加 s？",
            avoid="记住“情态动词后一律原形”，不受主语 you 或 he 影响。",
            key_point="can + 原形（writes→write）", sec="base-form",
        ),
        q_free(
            "用动词原形写两句英文（写完后对照自评）：第一句以 We 开头写一句每天做的常规动作（实义动词用原形），第二句用 Please 或 Don't 开头写一句办公室提醒（谓语用动词原形）。",
            "We start work at nine every day. Please be quiet in the meeting room.",
            [
                "第一句主语是 We，谓语实义动词用了原形且语义通顺",
                "第二句是祈使句（Please 或 Don't 开头），紧跟的动词是原形",
                "没有用 goes、works、is 等变形动词放在 Please/Don't 后面",
            ],
            "这两句分别对应原形的两个核心位置：复数主语 We 后的一般现在时实义动词（We start），以及 Please/Don't 开头的祈使句（Please be quiet）。写完后检查每个动词是不是字典词条领头的那种基本形式。",
            hint="参考 work、go、write、send、be 这几个词的原形来造句",
            avoid="写完逐句问自己：这句话里有没有助动词或情态动词要求后面用原形？",
            key_point="原形综合造句自评", sec="base-form",
        ),
    ],
)

G14_THIRD_PERSON = make_section(
    "G14",
    "三单",
    "third-person-form",
    "三单：动词加 -s 的形式与拼写",
    order=2,
    objective="学完能准确写出规则动词和特殊动词的三单形式（works、watches、studies、goes、does、has），并理解它在五种形式表中的位置。",
    explanation=(
        "五种形式里的第 2 个就是“第三人称单数形式”，简称三单。它只在一般现在时里用：当主语是 he、she、it 或单个的人/物（如 my boss、the server），"
        "而且谓语是实义动词时，动词要变成三单形式。be 动词的三单特殊写成 is，have 特殊写成 has。\n"
        "拼写分三条线：① 大多数动词直接在词尾加 -s：work→works、write→writes、read→reads、come→comes、make→makes（以不发音 e 结尾的直接加 s，不用再去 e）；"
        "② 以 -s、-x、-ch、-sh 或字母 o 结尾的动词加 -es：watch→watches、wash→washes、fix→fixes、go→goes、do→does；"
        "③ 以“辅音字母 + y”结尾的把 y 变 i 再加 -es：study→studies、carry→carries、fly→flies；但元音字母 + y 不变，直接加 -s：play→plays、enjoy→enjoys。\n"
        "最容易漏掉的是：三单形式只在肯定句的一般现在时里出现。一旦变成疑问句或否定句，用了 does 或 doesn't，后面的动词就要回到原形"
        "（Does she work? 而不是 Does she works?）。也就是说，“三单”这个标记在一个动词短语里只出现一次。"
    ),
    why="三单是英语日常写作里最高频的变化：写自我介绍、产品说明、工作习惯几乎句句用到。把 -s/-es/-ies 写错（如 go 写成 gos、study 写成 studys），句子会显得很不地道。",
    scenarios=[
        "介绍同事或家人的日常工作，如 She checks emails every morning.（她每天早上查邮件）",
        "描述机器、软件、服务的状态，如 The app runs fast.（这个应用运行很快）",
        "写产品说明书或功能介绍，如 This button opens the menu.（这个按钮打开菜单）",
        "把复数主语的句子改成单数主语，动词跟着从原形变成三单",
    ],
    rules=[
        "一般动词加 -s（work→works，write→writes）；以 s、x、ch、sh、o 结尾加 -es（watch→watches，go→goes，do→does）。",
        "辅音字母 + y 结尾变 y 为 i 加 -es（study→studies），元音字母 + y 直接加 -s（play→plays）。",
        "特殊三单单独记：be→is（am/are 对应其他主语），have→has。",
        "疑问句用 Does、否定句用 doesn't 时，后面的实义动词还原成原形，不再加 -s 或 -es。",
    ],
    examples=[
        ("She works in a software company.", "她在一家软件公司上班。", "work 直接加 -s 变 works，主语 she 是三单"),
        ("My father watches TV after dinner.", "我爸爸晚饭后看电视。", "watch 以 -ch 结尾，加 -es 变 watches"),
        ("He studies English on the subway.", "他在地铁上学英语。", "study 是辅音字母 d 加 y，变 y 为 i 加 -es"),
        ("The bus goes to the airport every hour.", "公交车每小时有一班去机场。", "go 以 o 结尾加 -es 变 goes"),
        ("She has two brothers.", "她有两个哥哥。", "have 的三单是不规则的 has"),
        ("Does he do his homework at night?", "他晚上做作业吗？", "Does 承担了三单标记，后面的 do 用原形"),
    ],
    contrasts=[
        ("She go to work by bike.", "She goes to work by bike.", "she 是三单主语，go 以 o 结尾要加 -es 成 goes"),
        ("He study math at night.", "He studies math at night.", "study 辅音加 y 结尾，三单要把 y 变 i 加 -es"),
        ("Does she watches TV?", "Does she watch TV?", "Does 后面用原形 watch，watches 里的 -es 多余"),
        ("My boss have a meeting now.", "My boss has a meeting now.", "have 的三单形式是 has，不能写成 haves"),
    ],
    mistakes=[
        ("gos / dos", "以为 go、do 直接加 s，忽略了 o 结尾要加 -es", "记住 go→goes、do→does 成对背"),
        ("studys / flys", "看到 y 就直接加 s，没看 y 前面是辅音还是元音", "先找 y 前面的字母：d、f 是辅音就变 ies"),
        ("haves", "把 have 按普通规则加 -s", "have 的三单永远写 has，单独记"),
        ("Does he plays?", "疑问句里 Does 和动词三单同时用了", "圈出句首 Does，立刻把 plays 改回 play"),
    ],
    summary="三单口诀：一般加 s，s/x/ch/sh/o 后加 es，辅音加 y 变 ies；have 变 has，be 变 is；Does 或 doesn't 一出场，动词立刻还原形。",
    review_tip="复习时拿 10 个动词做“原形→三单”快写，再写 3 个 Does 开头的问句检查动词是否还原。",
    prerequisite="建议先掌握本节关联的原形（base-form）概念，知道什么是动词原形。",
    avoid_default="先判断主语是不是第三人称单数，再看动词词尾该加 -s 还是 -es。",
    practice=[
        q_text(
            "verbForm",
            "动词形式转换：写出 go 的第三人称单数形式（只写一个英文单词）",
            ["goes"],
            "go 以元音字母 o 结尾，第三人称单数要加 -es，写成 goes。直接加 -s 写成 gos 是错误的拼写。",
            hint="go 末尾是字母 o，属于要加 -es 的一类",
            avoid="go、do 结尾是 o，三单加 es，把它们放在一起记。",
            key_point="go→goes 拼写", sec="third-person-form",
        ),
        q_text(
            "spelling",
            "拼写练习：写出 wash 的第三人称单数形式（一个英文单词）",
            ["washes"],
            "wash 以 -sh 结尾，第三人称单数加 -es，所以是 washes（读音末尾多出一个音节 /ɪz/）。只写 washs 漏掉了元音字母 e。",
            hint="wash 以 -sh 结尾，词尾要加 -es",
            avoid="看到 -ch、-sh 结尾，先想到“加 es”，不要只加一个 s。",
            key_point="wash→washes 拼写", sec="third-person-form",
        ),
        q_text(
            "fillBlank",
            "填空：用括号内动词的正确形式填空（只填一个词）— She ____ to the gym after work. (go)",
            "goes",
            "主语 She 是第三人称单数，after work 表示日常习惯，用一般现在时，go 的三单是 goes。全句意思是“她下班去健身房”。",
            hint="主语是 She，go 的三单要加 -es",
            avoid="主语是 she/he/it 时，谓语动词不能照抄原形 go。",
            key_point="句中三单 goes", template="She ____ to the gym after work.", sec="third-person-form",
        ),
        q_text(
            "spelling",
            "特殊三单拼写：写出 have 的第三人称单数形式（只写一个英文单词）",
            ["has"],
            "have 的第三人称单数是不规则变化 has，不是 haves。类似的特殊变化还有 be 的三单 is（I 用 am，you/复数用 are）。",
            hint="这个词不以加 -s 的方式变化，尾音变成 /z/，拼写只有两个字母加一个 s",
            avoid="have→has、be→is 单独列一张小卡片背，不按规则套。",
            key_point="have→has 特殊变化", sec="third-person-form",
            wrong={"haves": "have 的三单是不规则形式 has，不能写成 haves。"},
        ),
        q_choice(
            "选出 study、do、go 三个动词的三单形式组合完全正确的一组",
            ["studys / does / goes", "studies / dos / goes", "studies / do's / goes", "studies / does / goes"],
            3,
            "study 是辅音字母 d 加 y，三单变 y 为 i 加 -es 成 studies；do 以 o 结尾加 -es 成 does；go 以 o 结尾加 -es 成 goes。studys、dos 漏了 e，do's 里误加了撇号（撇号表示所有格或缩写，不能用来构成动词三单）。",
            hint="回忆三条规则：辅音加 y、字母 o 结尾分别怎么处理",
            avoid="三单拼写永远不需要撇号 '，看到 do's 这类写法直接排除。",
            key_point="studies/does/goes 拼写辨析", sec="third-person-form", difficulty=2,
        ),
        q_text(
            "errorCorrection",
            "改错：下面句子有一处错误，请写出改正后的完整句子 — My sister study English every night.",
            ["My sister studies English every night.", "My sister studies English every night", "studies"],
            "主语 My sister 是第三人称单数，every night 表示经常动作，study 要变成三单 studies（辅音加 y 变 i 加 -es），所以把 study 改成 studies。",
            hint="My sister 是单数第三人称，study 的三单怎么写？",
            avoid="找主语再看动词：先确定 sister 是单数，再写对 studies 的拼写。",
            key_point="句中改三单 study→studies", sec="third-person-form",
        ),
        q_text(
            "sentenceTransform",
            "句型转换：把下面句子的主语 They 换成 My uncle，并把动词改成正确形式（写出改写后的完整句子）— They live near the river.",
            ["My uncle lives near the river.", "My uncle lives near the river"],
            "They 是复数，live 用原形；换成单数第三人称 My uncle 后，谓语要用三单 lives（live 以 e 结尾，直接加 -s）。其余 near the river 不变。",
            hint="live 以字母 e 结尾，三单直接加 s",
            avoid="改主语时同步检查动词：主语从复数变单数三单，动词就要加 -s。",
            key_point="主语替换带动词变三单（lives）", sec="third-person-form", difficulty=2,
        ),
        q_multi(
            "下列选项中，哪些动词的第三人称单数拼写完全正确？（多选）",
            ["does", "haves", "watches", "flys"],
            [0, 2],
            "does（do 加 -es）和 watches（watch 加 -es）拼写正确。have 的三单是不规则形式 has，不是 haves；fly 是辅音字母 l 加 y 结尾，三单要把 y 变 i 加 -es 成 flies，不是 flys。",
            hint="逐个对照 have 和辅音加 y 的特殊规则",
            avoid="遇到不常见的拼写，先问自己“y 前面是什么字母”“这个词是不是不规则”。",
            key_point="三单拼写正误辨析", sec="third-person-form", difficulty=2,
        ),
    ],
    transfer=[
        q_text(
            "verbForm",
            "词形转换练习：写出 do 的第三人称单数形式（只写一个英文单词）",
            ["does"],
            "do 以字母 o 结尾，三单加 -es 变成 does（注意 does 作助动词“Does he...?”时也是同一个词，这里读 /dʌz/，拼写完全一样）。",
            hint="do 和 go 的三单变化规则相同",
            avoid="do→does 和 go→goes 一起记，都不要写成 dos/gos。",
            key_point="do→does", sec="third-person-form",
        ),
        q_text(
            "fillBlank",
            "填空：用括号内动词的正确形式填空（只填一个词）— The bus ____ at 8:15 every morning. (leave)",
            "leaves",
            "主语 The bus 是单数事物，属于第三人称单数；leave 以不发音的 e 结尾，三单直接在词尾加 -s，变成 leaves。不能去掉 e 写成 laves。",
            hint="leave 末尾已经有 e，直接加 s 即可",
            avoid="以不发音 e 结尾的动词（leave, make, write），三单只加 -s，不去 e。",
            key_point="e 结尾动词三单 leaves", template="The bus ____ at 8:15 every morning.", sec="third-person-form",
        ),
        q_text(
            "errorCorrection",
            "改错：下面句子有一处错误，请写出改正后的完整句子 — It don't rain much here in autumn.",
            ["It doesn't rain much here in autumn.", "It doesn't rain much here in autumn", "doesn't"],
            "主语 It 是第三人称单数，实义动词 rain 的否定要借助 doesn't（does not 的缩写），don't 只能配 I、you、we、they 和复数名词。doesn't 后面的 rain 保持原形不变。",
            hint="主语是 It，否定助动词要用 do 的哪个三单形式？",
            avoid="否定句先看主语：It/he/she 配 doesn't，I/you/we/they 配 don't。",
            key_point="doesn't 与主语一致", sec="third-person-form", difficulty=2,
        ),
        q_free(
            "用三单形式写三句英文描述你熟悉的一位家人或朋友（写完后对照自评）：主语用 He 或 She，三句分别用 work/go/study（或你自选的其他实义动词）的三单形式描述日常习惯。",
            "He works in a bank. He goes to work by bus. He studies English at night.",
            [
                "三句的主语都是第三人称单数（He/She 或人名）",
                "三个谓语动词都正确变成了三单形式（如 works、goes、studies）",
                "没有写出 goes 漏 e 或 studys 这类拼写错误，句末有标点",
            ],
            "三单造句的关键是主语锁定为 He 或 She 后，每个实义动词都记得加 -s 或 -es。写完可以把主语换成 They 再读一遍，对比动词从三单回到原形的变化，加深印象。",
            hint="可以参考 She works... / He goes... / She studies... 的句型框架",
            avoid="不要第一句写了 He works，第二句就忘了 s 写成 He go。",
            key_point="三单连续造句自评", sec="third-person-form",
        ),
    ],
)

G14_PAST_TENSE = make_section(
    "G14",
    "过去式",
    "past-tense",
    "过去式：独立表示过去发生的动作",
    order=3,
    objective="学完能写出规则动词过去式（worked、played、studied、stopped、planned）和常见不规则过去式（went、wrote、sent），并能在 did/didn't 后正确还原成原形。",
    explanation=(
        "五种形式里的第 3 个是“过去式”。它的核心任务是：在一般过去时里**独立作谓语**，表示过去某个时间发生并已经结束的动作。"
        "常见信号词有 yesterday（昨天）、last night / last week（昨晚/上周）、two days ago（两天前）、in 2020（在 2020 年）。"
        "例如 I worked at home yesterday.（我昨天在家办公）——worked 自己就能当谓语，前面不需要加 have 或 did。\n"
        "规则动词过去式的拼写分四种：① 一般直接加 -ed：work→worked、play→played、visit→visited；"
        "② 以不发音 e 结尾只加 -d：live→lived、use→used、close→closed；"
        "③ 辅音字母 + y 结尾变 y 为 i 加 -ed：study→studied、carry→carried（元音 + y 不变：play→played、enjoy→enjoyed）；"
        "④ 重读闭音节词尾是“单个元音字母 + 单个辅音字母”时双写末尾辅音再加 -ed：stop→stopped、plan→planned。"
        "注意 open→opened、visit→visited 不双写，因为重音在第一个音节（细节见后面 -ed 与 -s 一节）。\n"
        "不规则动词的过去式要专门记：go→went、write→wrote、send→sent、have→had、make→made、see→saw、do→did。"
        "另外 be 动词的过去式分两种：am/is 变 was（配 I/he/she/it 和单数名词），are 变 were（配 you 和复数名词），如 She was happy. They were tired.\n"
        "最重要的句法规则：过去时疑问句和否定句里，助动词 did / didn't 一出场，后面的实义动词一律还原成原形！"
        "所以是 Did you go? 和 She didn't go.，绝不能写 Did you went 或 didn't went。只有 be 动词的过去式特殊：疑问句直接把 was/were 提前（Were you at home?），不用 did。"
    ),
    why="聊昨天的会议、上周末的行程、刚发出去的邮件都离不开过去式。把 went 和 gone 搞混，或者写出 Did you went，会让简单句立刻出错。",
    scenarios=[
        "汇报昨天完成的工作，如 I finished the report yesterday.（我昨天完成了报告）",
        "周末聊天问对方去了哪里，如 Where did you go last weekend?（你上周末去哪儿了）",
        "说明过去的状态或地点，如 The shop was closed last night.（这家店昨晚关门）",
        "解释某封邮件为什么没有发，如 Sorry, I didn't send the email.（抱歉，我没发那封邮件）",
    ],
    rules=[
        "规则动词过去式：一般加 -ed（worked），e 结尾加 -d（lived），辅音加 y 变 i 加 -ed（studied），重读闭音节双写末尾辅音加 -ed（stopped、planned）。",
        "过去式可以独立作谓语（I saw him yesterday），前面不加 have/has，也不需要 did。",
        "did、didn't 后面必须用动词原形（Did you go? / He didn't come.），过去时的任务已经由 did/didn't 完成。",
        "be 动词的过去式不用 did 提问或否定：was/were 直接提前变疑问句，后面加 not 变否定句。",
    ],
    examples=[
        ("We worked late last night.", "我们昨晚工作到很晚。", "worked 是规则过去式，直接作谓语"),
        ("She played tennis on Sunday.", "她星期天打了网球。", "play 是元音加 y，过去式直接加 -ed"),
        ("He studied hard for the test.", "他为了考试努力学习。", "study 辅音加 y，变 i 加 -ed 成 studied"),
        ("The rain stopped at noon.", "雨在中午停了。", "stop 重读闭音节，双写 p 成 stopped"),
        ("Were you at home yesterday evening?", "你昨天傍晚在家吗？", "be 动词过去式 were 直接提前，不用 Did"),
        ("Did you write to her last week?", "你上周给她写信了吗？", "句首 Did 承担过去时，write 用原形"),
    ],
    contrasts=[
        ("Did you went to work yesterday?", "Did you go to work yesterday?", "Did 后面必须接原形 go，went 是独立谓语用的过去式"),
        ("I didn't watched TV last night.", "I didn't watch TV last night.", "didn't 后面的动词还原成原形 watch"),
        ("I have went to Beijing last year.", "I went to Beijing last year.", "明确的过去时间 last year 用过去式 went 独立作谓语，前面不加 have"),
        ("They was happy yesterday.", "They were happy yesterday.", "主语 They 是复数，be 的过去式用 were"),
    ],
    mistakes=[
        ("stoped", "stop 是重读闭音节词，过去式要双写 p", "单音节词看“短元音+单辅音”结构，记得双写"),
        ("studyed", "辅音字母加 y 结尾不能只在后面加 -ed", "先把 y 变成 i 再加 -ed，得 studied"),
        ("Did she bought...?", "did 后面误用了不规则过去式 bought", "口诀“Did 后用原形”，bought 还原成 buy"),
        ("He don't went there.", "否定助动词 don't 没跟着过去时间变成 didn't，went 也没还原", "过去否定用 didn't + 动词原形"),
    ],
    summary="过去式口诀：过去时间用过去式，它自己就能作谓语；规则 -ed 记双写和变 y，不规则 went/wrote/sent 要硬背；did 和 didn't 后面一律还原形。",
    review_tip="用 yesterday 和 last week 各造三句肯定句，再把它们分别改成否定句和 Did 开头的疑问句，专练“did 后还原”。",
    prerequisite="先掌握本节第 1 节原形的位置规则，明白助动词后为什么用原形。",
    avoid_default="看到过去时间先想到过去时，再检查句中有没有 did/didn't 决定动词用过去式还是原形。",
    practice=[
        q_text(
            "verbForm",
            "动词形式转换：写出 work 的过去式（只写一个英文单词）",
            ["worked"],
            "work 是规则动词，过去式直接在词尾加 -ed，写成 worked。它的过去分词同样是 worked。",
            hint="work 是规则变化动词，直接在后面加两个字母",
            avoid="规则动词过去式加 -ed，注意别只写一个字母 d 成 workd。",
            key_point="work→worked", sec="past-tense",
        ),
        q_text(
            "spelling",
            "拼写练习：写出动词 study 的过去式（一个英文单词）",
            ["studied"],
            "study 以辅音字母 d 加 y 结尾，变过去式要把 y 改成 i 再加 -ed，写成 studied。studyed 没有变 y，studies 则是第三人称单数形式。",
            hint="先判断 study 末尾 y 前面的字母是元音还是辅音",
            avoid="辅音加 y 变 ied，元音加 y（如 play→played）才直接加 ed。",
            key_point="study→studied 拼写", sec="past-tense",
            wrong={"studyed": "辅音字母加 y 结尾要把 y 变 i 加 -ed，即 studied。"},
        ),
        q_text(
            "spelling",
            "拼写挑战：写出动词 plan 的过去式（一个英文单词）",
            ["planned"],
            "plan 是单音节词，词尾是短元音 a 加单个辅音字母 n，属于重读闭音节，变过去式要双写末尾字母 n 再加 -ed，所以是 planned。planned 与 plains 等无关，planed 漏了双写（planed 是另一个词 plane 的过去式形式）。",
            hint="plan 的 a 是短元音，后面只有一个辅音字母 n",
            avoid="背 stop→stopped 时把 plan→planned 一起带上，都是双写型。",
            key_point="plan→planned 双写规则", sec="past-tense", difficulty=2,
        ),
        q_text(
            "fillBlank",
            "填空：用括号内动词的正确形式填空（只填一个词）— We ____ the project two days ago. (finish)",
            "finished",
            "时间状语 two days ago（两天前）明确表示过去发生并已结束的动作，谓语用过去式；finish 以 -sh 结尾不影响过去式（-sh 加 -es 是三单规则），过去式直接加 -ed 成 finished。",
            hint="two days ago 提示用过去式，finish 直接加 -ed",
            avoid="不要把三单的 -es 规则和过去式的 -ed 规则混在一起。",
            key_point="过去时间信号 + finished", template="We ____ the project two days ago.", sec="past-tense",
        ),
        q_choice(
            "选择正确的 be 动词过去式填空 — Where ____ you last night?",
            ["is", "was", "were", "are"],
            2,
            "last night 表示过去时间，要用 be 的过去式；主语是 you，对应的过去式是 were（am/is→was，are→were，you 永远配 were）。was 配 I/he/she/it 和单数名词。",
            hint="先看主语是 you，再看时间是 last night",
            avoid="be 动词过去式记口诀“我他她单用 was，你复都用 were”。",
            key_point="you + were 过去式", sec="past-tense",
        ),
        q_text(
            "errorCorrection",
            "改错：下面句子有一处错误，请写出改正后的完整句子 — Did you went to the library last Saturday?",
            ["Did you go to the library last Saturday?", "Did you go to the library last Saturday", "go"],
            "句首的 Did 已经把动词变成了过去时，后面的实义动词必须用原形 go，所以把 went 改成 go。last Saturday 是时间状语，照抄不动。",
            hint="句首的 Did 已经表示“过去”了，动词 went 该变成什么？",
            avoid="写一般过去时疑问句，套用“Did + 主语 + 动词原形”框架。",
            key_point="Did you go（不写 Did you went）", sec="past-tense", difficulty=2,
        ),
        q_text(
            "sentenceTransform",
            "句型转换：把下面句子改成昨天发生的一次动作（把 every Friday 换成 yesterday，动词改成正确形式，写出完整句子）— She writes a report every Friday.",
            ["She wrote a report yesterday.", "She wrote a report yesterday", "Yesterday she wrote a report."],
            "every Friday 表示每周重复的习惯，用一般现在时 writes；换成 yesterday 后，动作发生在过去，write 要变成不规则过去式 wrote。主语 She、宾语 a report 保持不变。",
            hint="write 的过去式是不规则变化，不是 writed",
            avoid="时间词换成 yesterday 后，记得把动词从三单改成过去式。",
            key_point="writes→wrote 时间改写", sec="past-tense", difficulty=2,
        ),
        q_choice(
            "下列哪个时间状语最常和一般过去时的动词过去式连用？",
            ["every morning", "right now", "last weekend", "tomorrow morning"],
            2,
            "last weekend（上周末）是已经过去的具体时间，常配动词过去式，如 We visited my grandma last weekend。every morning 配一般现在时，right now 常配现在进行时，tomorrow morning 配一般将来时。",
            hint="找那个已经结束的过去时间段",
            avoid="先看时间词，再决定动词用哪种形式，这是做动词题第一步。",
            key_point="过去时间信号识别", sec="past-tense",
        ),
    ],
    transfer=[
        q_text(
            "fillBlank",
            "填空：用括号内动词的正确形式填空（只填一个词）— They ____ basketball after school yesterday. (play)",
            "played",
            "yesterday 明确指向过去，谓语动词用过去式。play 以元音字母 a 加 y 结尾，y 不变，直接加 -ed 成 played。",
            hint="play 末尾是元音字母 a 加 y，直接加 -ed",
            avoid="play→played 不要变成 plaied，元音加 y 直接加 -ed。",
            key_point="play→played 句中运用", template="They ____ basketball after school yesterday.", sec="past-tense",
        ),
        q_text(
            "verbForm",
            "词形转换专项：写出 send 的过去式（它是不规则变化，只写一个英文单词）",
            ["sent"],
            "send 是不规则动词，属于 ABB 型（原形、过去式、过去分词后两者相同）：send—sent—sent。它的过去式是 sent，不能写成 sended。",
            hint="send 的过去式和过去分词相同，都是 s 开头 t 结尾的短词",
            avoid="send—sent—sent 和 spend—spent—spent 一起记。",
            key_point="send→sent", sec="past-tense",
            wrong={"sended": "send 是不规则动词，过去式是 sent，不是 sended。"},
        ),
        q_text(
            "errorCorrection",
            "改错：下面句子有一处错误，请写出改正后的完整句子 — He didn't played soccer last week.",
            ["He didn't play soccer last week.", "He didn't play soccer last week", "play"],
            "否定助动词 didn't 已经表示过去，后面的动词要用原形 play，所以把 played 改成 play。last week 照抄。",
            hint="didn't 后面的动词用原形还是过去式？",
            avoid="写完 didn't 后马上检查后面的动词有没有多余的 -ed。",
            key_point="didn't + 原形（played→play）", sec="past-tense",
        ),
        q_free(
            "用动词过去式写两句你昨天真实做过的事（写完后对照自评）：两句至少用两个不同的动词过去式（可以规则也可以不规则），句中包含 yesterday、last night 等过去时间词。",
            "I cleaned my room yesterday. Then I watched a movie with my family.",
            [
                "每句谓语动词都用了过去式形式（如 cleaned、watched 或 went）",
                "句子里有明确的过去时间词（如 yesterday、last night）",
                "过去式拼写正确（该双写的双写，该变 y 的变 y），没有用 didn't 加过去式的错误",
            ],
            "这类句子用“主语 + 动词过去式 + 其他成分 + 过去时间词”的框架就能写对。注意过去式在这里独立作谓语，前面不要加 have 或 did。",
            hint="可以从 clean、watch、play、work、go、have 里挑你会变的动词",
            avoid="写完每句核对一遍：动词是过去式，且拼写末尾的 -ed 没有漏字母。",
            key_point="过去式描述昨日活动自评", sec="past-tense",
        ),
    ],
)

G14_SEC_1_3 = [G14_BASE_FORM, G14_THIRD_PERSON, G14_PAST_TENSE]
