"""G05 check items (20 items, 2 per required section)."""
from .schema import q_choice, q_multi, q_text, q_order
from .parts_s02_g05_a import N, V, ADJ, ADV, PRON, PREP, CONJ, ART, NUM, INT

G05_CHECK = [
    # nouns
    q_text("posTagging", "句中【idea】一词是什么词性？完整句子：Her idea sounds great to me.（用中文、英文全称或缩写作答）",
           N, "idea 前面有物主代词 Her，在句中作主语（指“她的主意”这件事物），后面接系动词 sounds，是名词。",
           sec="nouns", key_point="冠词/物主词后识别名词"),
    q_text("errorCorrection", "改错：句子 The beautiful of this place attracts many visitors. 用错了词性，请写出改正后的完整英文句子。",
           ["The beauty of this place attracts many visitors", "The beauty of this place attracts many visitors."],
           "The 和 of 之间作主语中心词，应填名词 beauty（美丽）；beautiful 是形容词，不能直接放在 The … of 结构中作主语。",
           wrong={"The beautiful of this place attracts many visitors": "此处需要名词 beauty，不能用形容词 beautiful。"},
           sec="nouns", key=True, key_point="形容词改名词作主语"),

    # verbs
    q_text("posTagging", "句中【check】一词是什么词性？完整句子：Check your email before you leave.（注意对比名词 a check，用中文或英文词性名作答）",
           V, "本句是祈使句，句首 check 表示命令/要求“检查邮件”这个动作，后面直接带宾语 your email，因此是动词。",
           sec="verbs", key_point="祈使句中 check 为动词"),
    q_text("fillBlank", "情境：组长询问昨晚的日志有没有人查。填空：Did they ____ the logs last night?（用动词 check 的正确形式填空）",
           "check", "助动词 Did 放在句首构成一般过去时疑问句，后面的实义动词必须用原形 check，不能用 checked。",
           template="Did they ____ the logs last night?",
           sec="verbs", key=True, key_point="Did 后填动词原形 check"),

    # adjectives
    q_text("posTagging", "句中【interesting】一词是什么词性？完整句子：It was an interesting talk.（结合它在句中的位置作答）",
           ADJ, "interesting 位于不定冠词 an 和名词 talk 之间，修饰名词 talk 表示“有趣的谈话”，是形容词。",
           sec="adjectives", key_point="an 后名词前为形容词"),
    q_choice("选正确词性形式填空：This flower smells ___.（意思是“闻起来很香”，选最自然的形容词作表语）",
             ["nicely", "well", "good", "sweetly"], 2,
             "smell（闻起来）在这里是系动词，后面接形容词 good（或 sweet）作表语描述花的气味；nicely、sweetly 是副词，well 作形容词只表“身体健康”不用于描述花香。",
             sec="adjectives", key_point="感官系动词后接形容词 good"),

    # adverbs
    q_text("posTagging", "句中【well】一词是什么词性？完整句子：He plays chess very well.（结合修饰对象判断，用中文或英文词性名作答）",
           ADV, "well 前面有 very 修饰、整体跟在动词 plays 的宾语后说明下棋水平“很好”，修饰动作，因此是副词。",
           sec="adverbs", key_point="well 修饰动作是副词"),
    q_text("errorCorrection", "改错：句子 She sings beautiful. 用错了词性（修饰唱歌这个动作），请写出改正后的完整英文句子。",
           ["She sings beautifully", "She sings beautifully."],
           "sings 是实义动词“唱”，修饰动作方式要用副词 beautifully（beautiful 加 -ly），不能用形容词 beautiful。",
           wrong={"She sings beautiful": "修饰动词 sings 要用副词 beautifully。"},
           sec="adverbs", key=True, key_point="形容词变副词修饰动作"),

    # pronouns
    q_text("posTagging", "句中【hers】一词是什么词性？完整句子：This blue coat is hers.（用中文或英文词性名作答）",
           PRON + ["物主代词"], "hers 放在句末独立表示“她的外套”，后面不接名词，是独立物主代词，属于代词。",
           sec="pronouns", key_point="hers 独立作表语是代词"),
    q_text("translation", "翻译成英文（用 That pen 开头，be 动词用 is，句末用表示“你的（东西）”的独立物主代词）：那支笔是你的。",
           ["That pen is yours", "That pen is yours."],
           "句末没有名词，表示“你的（笔）”用独立物主代词 yours。不要写成 That pen is your（your 后必须接名词）。",
           wrong={"That pen is your": "句末独立使用要用 yours，your 后必须接名词。"},
           sec="pronouns", key=True, key_point="yours 独立使用翻译"),

    # prepositions
    q_text("posTagging", "句中【across】一词是什么词性？完整句子：He walked across the bridge.（用中文、英文全称或缩写作答）",
           PREP, "across 后面紧跟名词短语 the bridge 作宾语，表示“穿过（桥的表面）到另一边”的方位关系，是介词。",
           sec="prepositions", key_point="across 后接名词宾语为介词"),
    q_text("fillBlank", "情境：你看车票确认出发时间。填空：The train leaves ____ 7:30 in the morning.（填时间介词，表示在几点几分）",
           "at", "具体钟点 7:30 前面用介词 at（at 7:30）。on 用于具体星期或日期，in 用于月份年份或泛指的早午晚。",
           template="The train leaves ____ 7:30 in the morning.",
           sec="prepositions", key=True, key_point="钟点前用 at"),

    # conjunctions
    q_text("posTagging", "句中【if】一词是什么词性？完整句子：If it rains tomorrow, we will stay inside.（结合后接成分判断）",
           CONJ, "if 后面接了主语 it 和动词 rains 组成的完整从句，引出条件“如果”，起连接分句作用，是从属连词（连词）。",
           sec="conjunctions", key_point="if 引导条件从句是连词"),
    q_order("按中文意思排列英文词块：你可以喝茶或者咖啡。（用 can 后接动词 have 的结构，表示“或者”的连词放在两种饮品中间）",
            "You can have tea or coffee",
            "主语 You 后接 can 和动词原形 have；tea 和 coffee 两个并列名词用表示选择的连词 or 连接。",
            sec="conjunctions", key_point="or 连接并列名词词组"),

    # articles
    q_text("posTagging", "句中【the】一词是什么词性？完整句子：The moon looks bright tonight.（用中文、英文全称或缩写作答）",
           ART, "the 放在名词 moon 前（moon 是独一无二的事物，前加 the），起限定特指作用，是定冠词（冠词）。",
           sec="articles", key_point="the 在名词前作定冠词"),
    q_choice("句子 I saw ___ eagle in the sky. ___ eagle was flying high. 两个空格依次填哪组冠词最正确？（首次提后用特指）",
             ["an / The", "a / The", "the / An", "an / An"], 0,
             "eagle 以元音音素 /iː/ 开头，第一次提到“一只鹰”用 an eagle；第二次特指刚才那只鹰用 The eagle（句首大写）。",
             sec="articles", key_point="an 首次泛指与 The 再次特指"),

    # numerals
    q_text("posTagging", "句中【nine】一词是什么词性？完整句子：Nine people joined the class today.（用中文或英文词性名作答）",
           NUM + ["基数词"], "nine 放在复数名词 people（单复同形表人）前表示数量“九个人”，是基数词（数词）。",
           sec="numerals", key_point="nine 表数量是数词"),
    q_choice("句子 My office is on the ___ floor of this building.（我的办公室在这栋楼的九楼）括号给数字 9，正确英文形式是？",
             ["nine", "nineth", "ninth", "nines"], 2,
             "表示第几层楼用序数词“第九”：nine 去 e 再加 th 变 ninth（n-i-n-t-h）。nineth 保留了 e 属错误拼写。",
             sec="numerals", key_point="序数词 ninth 拼写"),

    # interjections
    q_text("posTagging", "句中【Ouch】一词是什么词性？完整句子：Ouch! That water is really hot.（用中文或英文词性名作答）",
           INT, "Ouch 独立放在句首加感叹号，表达被烫到的疼痛反应，去掉后 That water is really hot 仍是完整句子，是感叹词。",
           sec="interjections", key_point="Ouch 独立成感叹句"),
    q_text("fillBlank", "情境：你尝了一口热汤被烫到了。填空：____! That soup is really hot.（填入表示“哎哟（疼）”的感叹词，4 个字母，首字母 O）",
           "Ouch", "Ouch 是专门表示疼痛反应的感叹词，4 个字母 O-u-c-h，句首大写后加感叹号独立使用。",
           template="____! That soup is really hot.",
           sec="interjections", key=True, key_point="疼痛感叹词 Ouch 情境运用"),
]
