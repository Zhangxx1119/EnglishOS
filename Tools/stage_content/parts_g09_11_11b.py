'第 11 关 sections 5-7 (物主与反身代词、冠词、数量词).'
from .schema import (
    make_section, q_choice, q_multi, q_text, q_order, q_free,
)

G11_SECTIONS_B = [
    make_section(
        "G11", "物主与反身代词", "possessive-reflexive-pronouns",
        "物主与反身代词：后面有没有名词是关键", order=5,
        objective="学完能分清形容词性物主代词（后必须接名词）与名词性物主代词（后不接名词），写对 its/it's 和常见反身代词，并根据主语选对反身形式。",
        explanation=(
            "这一节解决中文都翻译成“我的、你的、它的、我自己”的一堆词。先记住一个万能问题：空格后面还有没有名词？"
            "第一组叫形容词性物主代词（像形容词一样当“标签”贴在名词前）：my（我的）, your（你的/你们的）, his（他的）, her（她的）, its（它的）, our（我们的）, their（他们的）。它们后面必须接名词！"
            "比如 my book（我的书）、her bag（她的包）、their office（他们的办公室）。你绝不能说 This is my.（这是-我的-什么？话没说完）。"
            "第二组叫名词性物主代词（它自己就是一个“名词整体”，不用再拖名词）：mine（我的东西）, yours（你的东西）, his（他的东西）, hers（她的东西）, ours（我们的东西）, theirs（他们的东西）。它们后面不接名词！"
            "比如 This is my bag. = This bag is mine.（mine 在这里 = my bag）。两个易错点：① 注意 hers 有 s 而 his 还是 his（不加 hes）；② its 没有这种独立使用的名词性形式（不会说 This book is its.，想表达“它的……”就说完整 its + 名词）。"
            "还有一个天天考的细节：its（它的，没有撇号）和 it's（it is 的缩写“它是”，有撇号）完全是两码事！Its color is red.（它的颜色是红的）对照 It's a cat.（它是一只猫）。"
            "第三组是反身代词（意思是“……自己”），一共 8 个标准形式，按人称跟主语配对：myself（我自己，配 I）、yourself（你自己，配单数 you）、himself（他自己，配 he）、herself（她自己，配 she）、itself（它自己，配 it）、ourselves（我们自己，配 we）、yourselves（你们自己，配复数 you）、themselves（他们自己，配 they）。"
            "用法记两种最日常的：① 强调“亲自、独自”：I can do it myself.（我自己就能做）He made it by himself.（他一个人做的，by oneself 表示独自）；② 动作弹回到主语自己身上：She hurt herself.（她伤到了自己，hurt 受伤）Help yourself!（请自便/请随便用！）"
            "拼写雷区要避开：没有 hisself（要用 himself），也没有 theirselves 或 themself（他们自己是 themselves，以 them 开头加 -selves），ourself 也错（我们用复数 ourselves）。"
        ),
        why="This is mine book 和 This is my 属于中国人说英语最高频的两类残缺/冗余句；写代码注释或文档把 its 写成 it's 也会让读者把“它的”误读成“它是”。",
        scenarios=[
            "指认东西是谁的（这是你的伞吗？是的，是我的 mine）",
            "对比两个人的物品（他的车在这儿，他们的在那边）",
            "表达“我亲自来”“请自便”“他们能照顾好自己”",
        ],
        rules=[
            "形容词性物主代词 my/your/his/her/its/our/their 后面必须接名词（my bag）；后面不接名词时换名词性物主代词 mine/yours/his/hers/ours/theirs（The bag is mine）。",
            "名词性物主代词后不接名词：不写 mine book / yours bag，要么说 my book / your bag，要么说 This book is mine。its 不单独作名词性物主代词使用。",
            "its（无撇号）表示“它的”且后接名词，it's = it is 表示“它是”：The dog is happy. Its tail is moving.（狗尾巴动）与 It's a dog（它是一条狗）要分清。",
            "反身代词看主语配对人称（I-myself, he-himself, she-herself, we-ourselves, they-themselves），拒绝 hisself / theirselves / themself 这些自创拼写。",
        ],
        examples=[
            ("This is my bag.", "这是我的包。", "my 是形容词性物主代词，后面紧跟名词 bag。"),
            ("This bag is mine.", "这个包是我的。", "mine 是名词性物主代词，相当于 my bag，后面不能再加名词。"),
            ("Their room is big, and ours is small.", "他们的房间大，我们的房间小。", "their 后接名词 room；ours 单独使用相当于 our room，后不接名词。"),
            ("It's a cat, and its name is Mimi.", "它是一只猫，它的名字叫咪咪。", "It's 是 It is（它是）；its 是“它的”（无撇号），后面接名词 name。"),
            ("I can finish it myself.", "我自己能完成它。", "myself 与主语 I 对应，放在句末强调“我自己亲自”。"),
        ],
        contrasts=[
            ("This is mine book.", "This is my book.", "mine 是名词性物主代词后面不接名词；接 book 要用形容词性的 my（或说 This book is mine）。"),
            ("Is this yours bag?", "Is this your bag?", "yours 后面不能接名词 bag，前面有名词 bag 时用 your；也可以调整语序说 Is this bag yours?"),
            ("He hurt hisself yesterday.", "He hurt himself yesterday.", "英语里没有 hisself 这个词，he 对应的反身代词是 himself。"),
        ],
        mistakes=[
            ("It's name is Tom.", "把 it's（it is 它是）当成“它的”来用，后面又接了名词 name。", "后面接名词表“它的”用无撇号的 its：Its name is Tom。"),
            ("They can help theirselves.", "把 their（形容词性物主代词）直接拼上 self 造出了 theirselves。", "they 的反身代词固定是 themselves（them + selves），整词背诵。"),
            ("This book is her.", "想表达“这本书是她的”，却用了 her（她的……接名词 / 她宾格）。", "单独放句末表示“她的东西”要用名词性 hers：This book is hers。"),
        ],
        summary="口诀：形物代（my/her/their）后面必须有名词，名物代（mine/hers/theirs）后头光光不接名；it's 是“它是”、its 是“它的”；反身跟主语，-self 单数 -selves 复数。",
        review_tip="画一张三行对照表（人称 | 形物代 | 名物代/反身），盖住其中两列互相默写；再用 its 和 it's 各造一个句子对比。",
        prerequisite='已学第 11 关主宾格小节，知道人称代词主格与宾格。',
        practice=[
            q_choice(
                "选出空格处正确的词：This is ____ book.（这是我的书，book 是名词）",
                ["mine", "my", "me", "I"],
                1,
                "空格后面有名词 book，必须用形容词性物主代词 my（my book 我的书）。mine 是名词性物主代词后面不接名词，me 是宾格，I 是主格。",
                key_point="my 后必须接名词", difficulty=1,
            ),
            q_choice(
                "选出空格处正确的词：Is this pen ____?（这支钢笔是你的吗？pen 钢笔，空格后面没有名词了）",
                ["your", "yours", "you", "yourself"],
                1,
                "空格在句末、后面没有任何名词，表示“你的（钢笔）”要用名词性物主代词 yours（= your pen）。your 后面必须接名词，you 是人称代词不表归属，yourself 是你自己。",
                key_point="yours 后不接名词", difficulty=1,
            ),
            q_text(
                "fillBlank",
                "填空（用 they 的形容词性物主代词填空）：____ books are on the desk.（他们的书在桌上）",
                "Their",
                "空格后面有复数名词 books，要用形容词性物主代词 Their（他们的，首字母大写）。their 接名词，theirs 是名词性物主代词后面不接名词，they're 是 they are。",
                template="____ books are on the desk.",
                key_point="their 与 theirs 区分", difficulty=1,
            ),
            q_text(
                "errorCorrection",
                "改错：This is mine bike. 请写出改正后的完整句子（bike 自行车；可以改成 This is... 后接名词，也可以改成 This bike is...）。",
                ["This is my bike.", "This bike is mine."],
                "mine 是名词性物主代词，后面不能直接跟名词 bike。两种改法都对：要么把 mine 换成形容词性的 my（This is my bike.），要么调整语序让 mine 放句末（This bike is mine.）。",
                wrong={
                    "This mine is bike.": "只是把 mine 往前挪了但没有改变结构，mine 不能这样插在冠词/主谓之间，按两种正确句式写。",
                },
                key_point="mine 误接名词改错", difficulty=2,
            ),
            q_multi(
                "下面哪些句子是正确的？（多选。注：color 颜色，black 黑色，cat 猫，clean 清洁）",
                [
                    "Its color is black.",
                    "This is ours car.",
                    "The cat cleaned itself.",
                    "This is their.",
                ],
                [0, 2],
                "A 中 Its（它的，无撇号）后接名词 color，正确；C 中 cat 自己清洁自己，主语 The cat 对应反身代词 itself（它自己），正确。B 错在 ours 后面接了名词 car（应用 our car）；D 错在 their 后面缺名词（应写 their car 或 theirs）。",
                key_point="its/ours/反身综合判断", difficulty=2,
            ),
            q_choice(
                "选出正确的词：They can take care of ____.（他们能照顾好自己；take care of 是固定短语“照顾”）",
                ["them", "themselves", "theirselves", "theirself"],
                1,
                "句意是“照顾他们自己”，主语是 They（复数他们），反身代词用 themselves（them + selves）。them 是宾格“他们”（指别人）不是“他们自己”，theirselves 和 theirself 都是错误拼写。",
                key_point="反身代词 themselves 搭配", difficulty=2,
            ),
            q_text(
                "fillBlank",
                "填空（写反身代词）：He made this cake by ____.（这块蛋糕是他独自做的，by oneself 表示“独自”；cake 蛋糕，made 是 make 的过去式）",
                "himself",
                "by + 反身代词表示“独自、不靠别人”。主语 He 对应的反身代词是 himself（him + self），所以填 himself，不能用 himself 写成 hisself。",
                template="He made this cake by ____.",
                key_point="by himself 独自", difficulty=2,
            ),
            q_text(
                "translation",
                "翻译：这本书是我的。（本题指定用 mine，写出 This book is... 开头的完整英文句子）",
                ["This book is mine."],
                "mine 是名词性物主代词，放在 is 后面作表语，相当于 my book，后面不接名词：This book is mine.。按题目要求用 mine，不写 This is my book。",
                wrong={
                    "This book is my.": "my 后面必须接名词，不能单独放在 is 后面；句末要用 mine。",
                },
                key_point="mine 表语翻译", difficulty=1,
            ),
        ],
        transfer=[
            q_choice(
                "选出正确的句子（描述小狗和它的碗；dog 狗，hungry 饿的，bowl 碗，empty 空的）：",
                [
                    "The dog is hungry. It's bowl is empty.",
                    "The dog is hungry. Its bowl is empty.",
                    "The dog is hungry. Its' bowl is empty.",
                    "The dog is hungry. It bowl is empty.",
                ],
                1,
                "第二句想说“它的碗是空的”，“它的”用无撇号的 Its 修饰名词 bowl。A 的 It's 是 It is（它是碗？意思不通），C 的 Its' 这种撇号写法不存在，D 的 It 后面接名词表示所属是错误的。",
                key_point="its 与 it's 场景辨析", difficulty=2,
            ),
            q_text(
                "fillBlank",
                "填空：We enjoyed ____ at the party last night.（我们昨晚在聚会上玩得很开心，enjoy oneself 表示“玩得开心”；party 聚会，enjoyed 是 enjoy 的过去式）",
                "ourselves",
                "enjoy oneself 表示“玩得愉快”，主语是 We（我们），对应的复数反身代词是 ourselves（our + selves），词尾是 -selves 不是 -self。",
                template="We enjoyed ____ at the party last night.",
                key_point="enjoy ourselves 固定搭配", difficulty=2,
            ),
            q_text(
                "errorCorrection",
                "改错：Is this yours umbrella?（这是你的雨伞吗？umbrella 雨伞）请写出正确的英文问句（两种改法都对，已收录）。",
                ["Is this your umbrella?", "Is this umbrella yours?"],
                "yours 后面不能直接接名词 umbrella。改法一：换成形容词性的 your，保留 Is this your umbrella?；改法二：调整语序让 yours 独立放在句末：Is this umbrella yours? 两种都正确。",
                key_point="yours 语序改错迁移", difficulty=2,
            ),
            q_free(
                "自由造句（自评）：请写两句关于你和家人的句子：第一句用名词性物主代词（如 mine / ours）表示“这个东西是我们的”，且句末不接名词；第二句用反身代词表示“她能自己做这件事”或“我妈妈自己做饭”（cook 做饭）。",
                "This house is ours. My mother cooks dinner by herself.",
                [
                    "第一句正确使用名词性物主代词（mine/ours/yours 等）且后面没有多接名词。",
                    "第二句反身代词与句子人物一致（如 she/My mother 对应 herself），没有拼成 her self 或 hisself。",
                    "两句英文语法完整、拼写标点无误，意思清楚。",
                ],
                "第一句考“后不接名词的名词性物主代词”，第二句考“与主语同人的反身代词（by herself 强调独自）”。对照检查拼写里的 self/selves。",
                key_point="物主与反身代词综合造句", difficulty=3,
            ),
        ],
    ),

    make_section(
        "G11", "冠词", "articles",
        "冠词：a/an 听声音，the 指那个，零冠词表泛指", order=6,
        objective="学完能按“看读音不看字母”正确选用 a 或 an（如 an hour、a university、a user、a useful app），并初步掌握 the 特指和零冠词的常见用法。",
        explanation=(
            "冠词是戴在最前面的小帽子，主要给名词短语当“开场白”。三类帽子分工很清楚："
            "第一类：a / an（不定冠词），意思是“一个、某个”，只戴在可数名词单数头上（一本书 a book、一个应用 an app），不能戴在复数或不可数名词头上（不能说 a books、a water）。"
            "a 和 an 怎么选？只看一条铁律：看紧跟在它后面的那个词的“第一个读音（音素）”，不要看第一个字母！"
            "如果发音以元音开头（听起来像 a/e/i/o/u 的元音起头）用 an：an apple（苹果）、an app、an error（错误），还有最著名的 an hour（一个小时）——hour 里的 h 根本不发音！hour 读作 /aʊər/，第一个音是元音 /aʊ/，虽然拼写以辅音字母 h 开头，也照样用 an！"
            "如果发音以辅音开头用 a：a book、a user（用户）——user 虽然以字母 u（元音字母）开头，但它读 /ˈjuːzər/，第一个音是“犹”的音 /j/（辅音 /j/），所以是 a user！同样的道理，a university（一所大学，university 读 /ˌjuːnɪˈvɜːrsəti/，开头也是 /juː/），以及 a useful app（一个有用的应用，useful“有用的”也读 /ˈjuːsfəl/ 开头是 /j/）。"
            "还有一个进阶小细节：如果冠词和名词中间夹了一个形容词，就看紧跟在帽子后面的那个形容词怎么读！比如 an old app（一个旧应用，old 元音开头用 an）对比 a useful app（useful 辅音 /j/ 开头用 a）；an hour 对比 a university。"
            "第二类：the（定冠词），意思是“这个、那个、我们都知道的那个”，表示“特指”。什么时候用？① 前面刚提过一遍（第一次用 a 随便介绍，第二次用 the 锁定它：I saw a dog. The dog is black. 我看到一只狗，那只狗是黑色的）；② 现场双方都明确知道的那一个（Please open the door. 请开那扇门——就指眼前这扇）；③ 世界上独一无二的（the sun 太阳）。the 后面单数复数、可数不可数都能跟（the books / the water 特指那些水）。"
            "第三类：零冠词（什么都不戴，像没戴帽子一样）。最常见的三种情况：① 复数名词泛指“这一类事物”（Books are useful. 书（这类东西）是有用的——不是指某几本书，不加 the）；② 不可数名词泛指（Water is important. 水很重要；I need water. 我需要水）；③ 人名和大多数地名/城市名前不加（Tom is my friend. I live in Beijing. 不能写 The Tom）。"
        ),
        why="把 an hour 写成 a hour、把 a university 写成 an university，是只背“元音字母前用 an”造成的典型后遗症；记住看“读音”而不是看“字母”，这类题就永远不会错。",
        scenarios=[
            "第一次向别人提起一样东西（我有一个新应用 I have a new app）",
            "接着上一句话特指刚才提到的那个东西（那个应用很好用 The app is great）",
            "表达时间长度（一小时 an hour）或谈论一般常识（水很重要 Water is important）",
        ],
        rules=[
            "a/an 看紧跟后词的读音不看字母：元音音素开头用 an（an hour、an app、an error），辅音音素开头用 a（a user、a university、a book，因为 u 读 /juː/ 开头是辅音 /j/）。",
            "冠词与名词中间夹形容词时看那个形容词的读音：an old app（old 元音开头）对比 a useful app / a new user（useful、new 辅音开头）。",
            "the 用于特指：上文提过同一个事物再次提到用 the（a book → the book）、双方都清楚的特定对象（the door）、独一无二的事物（the sun）。",
            "零冠词（不填）用于：复数名词泛指一类（Books are useful）、不可数名词泛指（Water is important）、人名与常见城市名前（Tom、Beijing）。",
        ],
        examples=[
            ("It takes an hour to walk there.", "走路到那里要花一个小时。", "hour 的 h 不发音，读音以元音 /aʊ/ 开头，所以用 an hour。"),
            ("He studies at a university.", "他在一所大学读书。", "university 以元音字母 u 拼写，但读音开头是 /juː/（辅音 /j/），所以用 a university。"),
            ("A new user wants an app for work.", "一位新用户想要一个工作用的应用。", "new 辅音开头、app 元音开头；注意若直接写 a user，user 开头 /juː/ 也用 a。"),
            ("I have a dog. The dog is very cute.", "我有一只狗。这只狗很可爱。", "第一次提到用 a dog，第二次特指同一只狗用 the dog。"),
            ("Books are useful.", "书是有用的（泛指书籍这一类东西）。", "复数名词 books 泛指一类事物，前面用零冠词，不加 a 也不用 the。"),
        ],
        contrasts=[
            ("It takes a hour.", "It takes an hour.", "hour 的 h 不发音，开头是元音音素，必须用 an 不能用 a。"),
            ("He wants to go to an university.", "He wants to go to a university.", "university 读音以 /juː/ 开头（/j/ 是辅音音素），字母 u 不代表元音音开头，要用 a。"),
            ("He is an user.", "He is a user.", "user（用户）发音以辅音 /j/ 开头（/juːzər/），前面用 a 不用 an。"),
        ],
        mistakes=[
            ("an useful tool", "看到 useful 是字母 u 开头就选了 an，忽略了 u 发的是 /juː/（辅音 /j/ 开头）。", "大声拼读首音：读“犹”的音（useful/university/user）一律配 a。"),
            ("The Tom is here.", "在人名 Tom 前面多加了定冠词 the。", "人名、城市名前面一般戴“零冠词”，直接写 Tom is here。"),
            ("I like the apples.（泛指苹果这类水果）", "只是想说我喜欢苹果这类东西，却加了 the 变成特指某几个苹果。", "泛指一类事物且是复数名词时去掉 the，说 I like apples.（特指那盘苹果才加 the）。"),
        ],
        summary="口诀：a/an 不看字母看首音，/juː/ 开头用 a（user/university/useful）、h 哑元音开头用 an（hour）；特指双方都知道用 the，泛指复数、不可数和人名用零冠词。",
        review_tip="把 an hour、a university、a user、an app、a useful app、the sun 六组写在纸上，盖住英文看中文默写，再解释每一组为什么选它。",
        prerequisite='已学第 11 关单复数与可数性小节，知道可数单数与不可数的区别。',
        practice=[
            q_choice(
                "选出正确的词：It takes ____ hour to finish this task.（完成这项任务要花一个小时，task 任务）",
                ["a", "an", "the", "零冠词"],
                1,
                "hour（小时）里的 h 不发音，读音以元音 /aʊ/ 开头，所以“一个小时”用 an hour。hour 是可数名词单数，这里表示花一个小时（泛指时长）不能用 the 或零冠词。",
                key_point="an hour 看读音不看字母 h", difficulty=1,
            ),
            q_choice(
                "选出正确的词：He is ____ university student.（他是一名大学生，university 大学）",
                ["an", "the", "a", "零冠词"],
                2,
                "university 虽然字母 u 开头，但读音是 /ˌjuːnɪˈvɜːrsəti/，第一个音是辅音 /j/，所以前面用 a：a university student。不能用 an。",
                key_point="a university 辅音音开头", difficulty=1,
            ),
            q_choice(
                "选出正确的词：This is ____ useful app, and it is free.（这是一个有用的应用，useful 有用的，free 免费的）",
                ["an", "a", "零冠词", "the"],
                1,
                "空格后面紧跟的是形容词 useful（有用的），读音以 /juː/（辅音 /j/）开头，尽管字母 u 是元音字母，这里仍然用 a：a useful app。对比如果是 old（元音开头）就要用 an old app。",
                key_point="冠词后紧跟形容词的读音", difficulty=2,
            ),
            q_text(
                "fillBlank",
                "填空（只填 a 或 an）：I need ____ umbrella.（我需要一把伞，umbrella 雨伞读音以元音开头）",
                "an",
                "umbrella 读音以元音音素 /ʌ/ 开头，不定冠词要用 an：I need an umbrella.。不能填 a（辅音音开头才用 a）。",
                template="I need ____ umbrella.",
                key_point="an umbrella 填空", difficulty=1,
            ),
            q_text(
                "errorCorrection",
                "改错：She is an university student. 写出改正后的完整句子。",
                ["She is a university student."],
                "university 开头读 /juː/（辅音 /j/），前面的不定冠词要用 a 不能用 an。把 an 改成 a 即可：She is a university student.。",
                wrong={
                    "She is an university students.": "除了 an 要改 a，student 是单数也不能加 s（一位大学生）。",
                },
                key_point="an university 改错", difficulty=1,
            ),
            q_multi(
                "下面哪些名词短语的冠词用得正确？（多选。注：hour 小时，university 大学，tool 工具，user 用户）",
                [
                    "an hour",
                    "an university",
                    "a useful tool",
                    "an user",
                ],
                [0, 2],
                "an hour（h 不发音，元音开头用 an）和 a useful tool（useful 以 /juː/ 辅音 /j/ 开头用 a）都正确。an university 和 an user 都错把字母 u 当成了元音音开头，应该改成 a university、a user。",
                key_point="读音定 a/an 多选", difficulty=2,
            ),
            q_order(
                "按中文意思排列英文词块：请打开那扇门。（door 门；这里指双方都知道的特定那扇门，要加定冠词）",
                "Please open the door.",
                "Please 开头，动词 open（打开）用原形，特指双方都知道的那扇门用 the door，连起来就是 Please open the door.。",
                key_point="the door 特指词序", difficulty=1,
            ),
            q_text(
                "translation",
                "翻译：我一小时后有空。（“一小时后”用 in an hour，free 表示“有空的”，主语用 I，写出完整英文句子）",
                ["I am free in an hour."],
                "主语 I 配 am，free（有空的）作表语，“一小时后”固定短语是 in an hour（hour 元音音开头用 an）：I am free in an hour. 不能写 in a hour。",
                key_point="in an hour 时间表达翻译", difficulty=2,
            ),
        ],
        transfer=[
            q_choice(
                "根据对话情境选出空格最合适的词：— I have a new pen. — Can you show me ____ pen?（对方想看的正是你刚提到的这支笔，show 给……看）",
                ["the", "a", "an", "零冠词"],
                0,
                "pen 已经在上一句提到过（a new pen），第二句再问“这支笔”是特指双方都知道的那一个，用定冠词 the：show me the pen。再用 a/an 会变成“另外一支任意的笔”，不合语境。",
                key_point="第二次提到用 the 特指", difficulty=2,
            ),
            q_text(
                "fillBlank",
                "填空（只填 a 或 an）：He is ____ new user.（他是一位新用户，new 新的，user 用户）",
                "a",
                "冠词和名词 user 之间夹了形容词 new，看紧跟在空格后的 new 的读音：new 读 /njuː/，以辅音 /n/ 开头，所以用 a（a new user）。同时 user 本身读 /juː/ 也是用 a。",
                template="He is ____ new user.",
                key_point="a new user 形容词读音", difficulty=2,
            ),
            q_text(
                "errorCorrection",
                "改错：The Tom is my teacher.（人名 Tom 前面的冠词多余了）写出改正后的完整句子。",
                ["Tom is my teacher."],
                "人名、城市名等专有名词前通常用零冠词（不加冠词），直接把 The 删掉：Tom is my teacher.。如果加 the 在特定句子会表示“那个叫汤姆的人”，不符合本题语境。",
                key_point="人名用零冠词改错", difficulty=2,
            ),
            q_free(
                "自由造句（自评）：请用英语写一个完整的陈述句，必须同时包含这三组词组：a user（一个用户）、an app（一个应用）和 the issue（那个问题，特指大家都知道的问题）。大意参考：一个用户在某个应用里发现了那个问题（“发现”用 find 的过去式 found，“在……里”用 in）。",
                "A user found the issue in an app.",
                [
                    "句中包含 a user（用 a 而不是 an），且 user 拼写正确。",
                    "句中包含 an app（用 an 而不是 a），an 后紧跟 app 或紧跟元音开头的修饰词。",
                    "句中使用了 the issue 表示特指“那个问题”，句子语法完整、句首大写句末标点正确。",
                ],
                "这句把本关应用目标里的三组核心搭配 a user、an app、the issue 串成了一句真实可用的英文！检查三个帽子有没有各自戴对。",
                key_point="a user/an app/the issue 综合造句", difficulty=3,
            ),
        ],
    ),

    make_section(
        "G11", "数量词", "quantifiers",
        "数量词：先看名词可数，再看句子肯否疑", order=7,
        objective="学完能按名词可数性与句意选对 some/any/many/much/a few/few/a little/little/a lot of/each/every，并掌握 few/little 自带否定、each/every 接单数的搭配。",
        explanation=(
            "数量词放在名词前面告诉你“有多少”，别靠感觉蒙，按两步决策：第一步看后面的名词是可数复数还是不可数，第二步看句子的语气（肯定还是否定疑问，以及你想说“还有一点”还是“几乎没有”）。"
            "第一队：只跟可数复数（books, apples, friends, emails）玩的：many（许多）、a few（有几个、一些——注意带 a 是“肯定语气”，意思是虽然不多但确实有！）、few（很少、几乎没有——不带 a 是“否定语气”，带一点惋惜）。对比 I have a few friends here.（我在这儿有几个朋友，挺好的）和 I have few friends here.（我在这儿几乎没朋友，有点孤单）。"
            "第二队：只跟不可数（water, time, money 钱, advice 建议, work 工作）玩的：much（许多——初中级阶段先记它最常出现在否定句和疑问句：don't have much time 没多少时间、How much... 注意问不可数数量用 how much）、a little（有一点——带 a 是肯定语气，还有点救）、little（很少/几乎没有——不带 a 是否定语气）。对比 There is a little water left.（瓶里还剩一点水，可以喝）和 There is little water left.（几乎没水了！）。注意 little 名词小意思的形容词“小的”也很常见（a little boy 一个小男孩），本关只学数量词用法。"
            "第三队：左右逢源、可数复数和不可数都能跟的：some（一些——主要用于肯定句，如 some books / some water）、any（一些/任何——主要用于疑问句和否定句，如 Do you have any questions? / I don't have any water.）、a lot of（许多——日常口语最百搭！不管可数复数还是不可数都能接：a lot of books、a lot of water、a lot of time，肯定句想表达“很多”时优先想到它，免得在 many 和 much 之间纠结）。"
            "第四队：each 和 every，两个后面都只能接“可数名词单数”，后面的动词用单数：Each student has a book. / Every student is here. 区别在眼神：each 是一个一个盯着看（着眼于每个个体，两个或两个以上都能用，比如路的两边 each side 每一边），every 是把大家捆在一起看整体（着眼于全部无一例外，只能用于三个或以上，如 every student 全体学生每一个人）。"
        ),
        why="把 a few friends（有几个朋友）说成 few friends（几乎没朋友），意思从开心变成卖惨；在不可数 water 前用 many、在疑问句里只认 some，都会让日常对话听起来别扭。",
        scenarios=[
            "购物或点餐时说水不多了、还有一点时间（a little / little）",
            "询问或否认有没有问题、意见（any questions）以及有没有一些文件（some）",
            "描述数量（很多邮件 many emails、很少朋友 few friends、每位学生 each student）",
        ],
        rules=[
            "先看可数性：many / a few / few 只接可数复数；much / a little / little 只接不可数名词；some / any / a lot of 两种都能接。",
            "再看肯定否定疑问：some 主要用于肯定句（some books / some water），any 主要用于疑问句和否定句（any questions / any water）；a lot of 在肯定句里表“许多”很百搭。",
            "带 a 和去掉 a 意思相反：a few（有几个，肯定）对比 few（几乎没有，否定）；a little（有一点，肯定）对比 little（几乎没有，否定）。few/little 本身含否定意思，前面一般不再加 not。",
            "each 和 every 后面永远跟可数名词单数（each book / every student，不用复数）：each 强调一个个的个体（可用在两者），every 强调整体全部无一例外（用于三个或以上）。",
        ],
        examples=[
            ("There are a few apples on the table.", "桌上有几个苹果。（虽然不多，但确实有）", "a few 接可数复数 apples，肯定语气。"),
            ("There is little water in the bottle.", "瓶子里几乎没水了。", "little 接不可数 water 且不带 a，表示否定“几乎没有”；句中没有再加 not。"),
            ("Do you have any questions? I don't have any.", "你有什么问题吗？我没有。", "any 在疑问句和否定句里表“一些/任何”，questions 是复数而第二句 any 单独作代词。"),
            ("He doesn't drink much coffee.", "他不怎么喝咖啡。", "much 接不可数 coffee，常用于否定句（don't/doesn't ... much）。"),
            ("Each child has a book, and every child is happy.", "每个孩子都有一本书，而且所有孩子都很开心。", "each 和 every 后面都接单数可数名词 child，不能写复数 children。"),
        ],
        contrasts=[
            ("I have a few money.", "I have a little money.", "money（钱）是不可数名词，a few 只能接可数复数；接不可数表“有一点钱”用 a little。"),
            ("He has few time to rest.", "He has little time to rest.", "time（时间）是不可数名词，表示“时间很少”用 little，few 只能修饰可数复数名词。"),
            ("Every students has a book.", "Every student has a book.", "every 后面必须接单数可数名词 student（同时谓语 has 用单数），不能用复数 students。"),
        ],
        mistakes=[
            ("much books", "把只能修饰不可数名词的 much 放到了可数复数 books 前面。", "修饰复数名词用 many 或 a lot of：many books / a lot of books。"),
            ("I don't have little water.", "little 本身已经表示“几乎没有”的否定意思，前面再加 don't 就变成双重否定混乱了。", "肯定句说几乎没水直接写 I have little water.；想用 don't 就说 I don't have much water。"),
            ("Some 用在所有疑问句里", "以为 some 哪儿都能用，把普通的 Are there some questions? 当唯一标准答案（普通疑问句更常用 any）。", "先按默认规则练：肯定句 some、疑问和否定句 any；礼貌邀请期待对方说好的特殊问句以后再学。"),
        ],
        summary="口诀：many/few 跟复数，much/little 跟不可数，some/any/a lot of 两头顾；some 肯定 any 否疑，带 a 有剩不带 a 无；each/every 后面永远单数名词。",
        review_tip="画一张 2×3 表格（可数复数 / 不可数 两列；肯定多、肯定有一点、否定几乎没有 三行），把 11 个词填进各自格子里，隔一天默填一遍。",
        prerequisite='已学第 11 关可数性小节（能分清复数可数名词和不可数名词），以及第 10 关一般疑问句与否定句。',
        practice=[
            q_choice(
                "选出正确的词：We don't have ____ time before the meeting starts.（会议开始前我们没多少时间了，time 时间不可数）",
                ["many", "much", "a few", "few"],
                1,
                "time（时间）是不可数名词，排除只能接可数复数的 many/a few/few；否定句（don't have）里表示“许多时间”用 much：don't have much time。",
                key_point="much 接不可数用于否定", difficulty=1,
            ),
            q_choice(
                "选出最符合句意的词：I am glad I have ____ good friends here.（我很高兴在这儿有几个好朋友；glad 高兴的）",
                ["few", "a few", "a little", "little"],
                1,
                "friends 是可数复数，排除修饰不可数的 a little / little。句意关键词是 glad（高兴的），说明“有朋友”是件好事、语气肯定，用带 a 的 a few（有几个朋友）。若选 few 则表示“几乎没朋友”，与高兴矛盾。",
                key_point="a few 与 few 语气区别", difficulty=2,
            ),
            q_choice(
                "选出正确的短语完成句子（还有一点儿水，够喝一口）：There is ____ water in the glass.",
                ["a little", "little", "a few", "few"],
                0,
                "water 是不可数名词，排除 a few / few；括号说明“还有一点水”（肯定语气，表示有剩余），所以用带 a 的 a little（a little water 还有一点水）。little 表示“几乎没水了”。",
                key_point="a little 接不可数表肯定", difficulty=2,
            ),
            q_text(
                "fillBlank",
                "填空（填 some 或 any）：Are there ____ new students in your class today?（你们班今天有新学生吗？）",
                "any",
                "这是一句普通的一般疑问句（问有没有），疑问句里表示“一些”通常用 any：Are there any...? 按本关规则这里不填 some（some 主要用于肯定句）。",
                template="Are there ____ new students in your class today?",
                key_point="疑问句用 any", difficulty=1,
            ),
            q_multi(
                "下面哪些名词与数量词的搭配是正确的？（多选。注：emails 邮件复数，water 水，advice 建议）",
                ["many emails", "a lot of water", "few water", "some advices"],
                [0, 1],
                "many emails（many 接可数复数）和 a lot of water（a lot of 接不可数也正确）都成立。few water 错在 few 只能接可数复数（应写 a little/little water）；some advices 错在 advice 不可数不能加 s（some 搭配 advice 没问题，错在词尾 s）。",
                key_point="数量词具体名词搭配多选", difficulty=2,
            ),
            q_text(
                "errorCorrection",
                "改错：Each students has a key in our class.（我们班每个学生都有一把钥匙，key 钥匙为可数名词）写出改正后的完整句子。",
                ["Each student has a key in our class."],
                "each 后面必须跟可数名词单数，所以把复数 students 改成单数 student；谓语 has 保持单数正好匹配：Each student has a key in our class.。",
                wrong={
                    "Each students have a key in our class.": "each 后不能用复数 students，就算动词改成 have 也错了，核心是把名词改成单数 student。",
                },
                key_point="each 后接单数名词", difficulty=2,
            ),
            q_choice(
                "选出空格处正确的词：I have ____ good news for you.（我有个好消息要告诉你，news 消息为不可数名词；本句是肯定句，想表达“一些”）",
                ["any", "a few", "some", "many"],
                2,
                "news（消息/新闻）是不可数名词，排除 a few 和 many（它们只能接可数复数）。句子是肯定句表示“一些好消息”，用 some news（some 肯定句里可数不可数都能接）。any 多用于疑问和否定句。",
                key_point="some 接不可数用于肯定", difficulty=2,
            ),
            q_text(
                "translation",
                "翻译：你有很多问题吗？（many 许多，questions 问题为复数，主语用 you，用 have 写出完整的一般疑问句）",
                ["Do you have many questions?"],
                "have 表示“有”是实义动词，一般疑问句请 Do 开头（主语 you 配 Do），many questions 表示许多问题：Do you have many questions? many 在疑问句里完全可以正常使用。",
                wrong={
                    "Have you many questions?": "现代日常英语里“拥有”的疑问句通常用 Do you have... 开头，按本题练 do 结构写 Do you have...",
                },
                key_point="many questions 疑问句翻译", difficulty=2,
            ),
        ],
        transfer=[
            q_choice(
                "选出最合适的一组词填进两个空：① There are two teachers at the door. ____ teacher is holding a book.（两位老师人手拿一本书，强调各自）② ____ student in our class is here today; nobody is absent.（全班没人缺席）",
                ["Every; Each", "Every; Every", "Each; Each", "Each; Every"],
                3,
                "① 门口只有两位老师（两者范围），强调每一位个体用 Each（each 可用于两者）；② 后句 nobody is absent（没人缺席）强调全班整体一个不落（三个以上），用 Every。两个词后面都跟单数名词 teacher/student。",
                key_point="each 个体两者与 every 整体", difficulty=3,
            ),
            q_text(
                "fillBlank",
                "填空（填 few 或 very few）：He is new here, so he has ____ friends in this city.（他刚来这里，所以在这儿几乎没什么朋友，填表示否定语气的词）",
                ["few", "very few"],
                "句意“所以几乎没朋友”是否定语气；friends 是可数复数，修饰可数复数表“几乎没有”用 few（也可加强语气写 very few），不能写 a few（a few 是有几个朋友）也不需要加 not。",
                template="He is new here, so he has ____ friends in this city.",
                key_point="few 表否定迁移", difficulty=2,
            ),
            q_text(
                "errorCorrection",
                "改错：I don't have much books to read.（我没多少书可读，books 是可数名词复数）写出改正后的完整句子。",
                ["I don't have many books to read."],
                "books 是可数名词复数，前面不能用只修饰不可数名词的 much，应该改成 many：I don't have many books to read.（many 用在否定句里非常自然）。",
                wrong={
                    "I don't have much book to read.": "只把 books 改成了单数，却留下 much 且没考虑句意；表达“没多少本书”用 many books。",
                },
                key_point="much/many 改错迁移", difficulty=2,
            ),
            q_free(
                "自由造句（自评）：周末你在整理书桌和书包，请写三句英语描述数量：第一句用 a lot of 描述一样很多的东西（如很多文件 a lot of files 或很多时间 a lot of time）；第二句用 a little 说瓶子里还有一点水；第三句用 some 或 any 造一个肯定句（some）或疑问句（any）搭配具体名词（如 some emails 一些邮件 / any questions 任何问题）。",
                "I have a lot of files on my desk. There is a little water in the bottle. I have some new emails.",
                [
                    "第一句正确使用 a lot of + 可数复数名词或不可数名词，名词拼写和数一致。",
                    "第二句用 a little + 不可数名词（water）表达“还有一点”，没有漏掉 a 或误加 s。",
                    "第三句 some 搭配肯定句、any 搭配疑问句（句尾问号），后面的名词形式正确（some+复数/不可数，any+复数/不可数）。",
                ],
                "这三句覆盖了通吃的 a lot of、不可数专属的 a little，以及肯否疑分流的 some/any。写完自问一句：空格后的名词是可数复数还是不可数？",
                key_point="数量词真实场景造句", difficulty=3,
            ),
        ],
    ),
]
