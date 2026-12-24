'第 10 关 sections 5-7 (祈使、感叹、there be).'
from .schema import (
    make_section, q_choice, q_multi, q_text, q_order, q_free,
)

G10_SECTIONS_B = [
    make_section(
        "G10", "祈使", "imperative",
        "祈使句：动词原形打头，否定用 Don't", order=5,
        objective="学完能用动词原形开头的祈使句表达指令、请求和建议，正确使用 Don't + 动词原形构成否定祈使，以及用 Let's 发出一起行动的邀请。",
        explanation=(
            "祈使句就是直接告诉对方“做什么”或“别做什么”的句子，用来下指令、提请求、给建议或指路。它最大的特点是：主语 you 通常省略不说，直接由动词原形开头！"
            "比如 Open the door.（把门打开。）Sit down, please.（请坐。）Check the report first.（先检查报告。）想客气一点，就在句首加 Please，或者句末加 please。"
            "注意千万不要在祈使句开头加 To（不写 To open the door），也别给动词加 s 或 -ing（不写 Opens the door / Opening the door）。"
            "否定祈使句记死一个模子：Don't + 动词原形！比如 Don't touch it.（别碰它。）Don't be late.（别迟到。）即使后面的动词是 be，前面也用 Don't be，不要写 Aren't late 或 Not be。单独一个 Not 放在句首不能构成标准的祈使否定句。"
            "日常超高频的邀请句型是 Let's + 动词原形！Let's 是 let us 的缩写，意思是“咱们一起……吧”，里面已经包含了对方：Let's go.（咱们走吧。）Let's start the meeting.（咱们开始开会吧。）"
            "Let's 后面也是直接跟动词原形，不加 to（不写 Let's to go），也别漏掉撇号（lets 是动词 let 的三单“允许”，不是“咱们”）。想劝大家“咱们别做某事”，说 Let's not + 动词原形，例如 Let's not be late.（咱们别迟到。）"
        ),
        why="在工作群里发一句 Please check the file 很得体，写成 To check the file 或 Opening the file 就会让同事愣住；祈使句也是日常最高频、最容易立刻用起来的句型。",
        scenarios=[
            "在工作群里请同事帮忙查一下文件、把报告发过来",
            "提醒别人别迟到、别碰某个开关或别关电脑",
            "开会或讨论时提议大家一起开始、一起看屏幕",
        ],
        rules=[
            "肯定祈使句用动词原形开头、省略主语 you；客气请求在句首加 Please 或句末加 please，不用 to do 或动词加 s。",
            "否定祈使句一律用 Don't + 动词原形，be 动词也不例外（Don't be late），不要单独用 Not 放在句首。",
            "Let's 表示“咱们一起”，后面紧跟动词原形（Let's go / Let's start），不写 Let's to go；劝止用 Let's not + 动词原形。",
            "祈使句中文常译为“请……”“别……”或“咱们……吧”，语气强用感叹号，一般请求用句号即可。",
        ],
        examples=[
            ("Please send me the file.", "请把文件发给我。", "动词原形 send 开头（前面加客气词 Please），主语 you 省略。"),
            ("Don't touch that red button.", "别碰那个红色按钮。", "否定祈使用 Don't + 动词原形 touch。"),
            ("Let's start the meeting now.", "咱们现在开始开会吧。", "Let's = let us，后面直接接动词原形 start。"),
            ("Don't be late for school.", "上学别迟到。", "即使动词是 be，祈使否定仍然用 Don't be，不能写 Not be。"),
        ],
        contrasts=[
            ("Not touch the screen.", "Don't touch the screen.", "否定祈使句要用 Don't 开头，不能只用 Not 接动词原形。"),
            ("Let's to go to the park.", "Let's go to the park.", "Let's 后面直接接动词原形 go，不加 to。"),
            ("Opens the window, please.", "Open the window, please.", "祈使句省略主语 you，动词用原形 open，不加三单 s。"),
        ],
        mistakes=[
            ("Don't to close the door.", "把祈使句和不定式 to do 混在一起，在 Don't 后多加了 to。", "牢记 Don't 后面直接跟动词原形，不加 to 也不加 s。"),
            ("Aren't late.", "把陈述句 be 的否定 Aren't 搬到了祈使句里，祈使否定不用 Aren't。", "祈使句否定统一用 Don't，所以写 Don't be late。"),
            ("Let's goes home.", "给 Let's 后面的动词加了三单 s，误以为 go 要变化。", "Let's 后面固定接动词原形 go，因为 let us 后接原形。"),
        ],
        summary="口诀：祈使动词原形当头站，客气加个 Please 在旁边；否定开头 Don't 加原形（be 也用 Don't be），咱们一起 Let's 加原形。",
        review_tip="复习时对着家里的物品说 5 条英文指令（开、关、拿、放），再各配一句 Don't... 和一句 Let's...，检查动词全是原形。",
        prerequisite='已掌握动词原形的概念（第 9 关）和一般现在时基本结构。',
        practice=[
            q_choice(
                "选出正确的祈使句（你想让朋友把门打开）：",
                ["To open the door.", "Open the door, please.", "Opening the door, please.", "Opens the door, please."],
                1,
                "祈使句直接用动词原形 Open 开头，句末加 please 表示礼貌。A 多加了 to，C 用了 -ing 形式，D 错加了三单 s。",
                key_point="祈使句动词原形开头", difficulty=1,
            ),
            q_text(
                "fillBlank",
                "填空（填 Don't）：____ touch the machine.（别碰这台机器）",
                "Don't",
                "祈使句否定要用 Don't + 动词原形（touch 是原形），所以填 Don't（句首大写）。Do 是肯定强调，单独 No 不能直接修饰这里的动词原形 touch。",
                template="____ touch the machine.",
                key_point="Don't 引导否定祈使", difficulty=1,
            ),
            q_text(
                "sentenceTransform",
                "句型转换：把肯定祈使句 Close the window. 改成否定祈使句（写出完整英文句子）。",
                ["Don't close the window."],
                "祈使句改否定祈使，直接在原句动词原形 close 前面加上 Don't：Don't close the window. 后面的 close 保持原形不动。",
                wrong={
                    "Not close the window.": "不能用 Not 直接放在祈使句开头，必须用 Don't。",
                    "Don't closing the window.": "Don't 后面要用动词原形 close，不能用 -ing 形式。",
                },
                key_point="祈使句改否定祈使", difficulty=1,
            ),
            q_text(
                "fillBlank",
                "填空（填 Let's）：____ check the code together.（咱们一起检查代码吧）",
                "Let's",
                "表示“咱们一起……吧”用 Let's（let us 的缩写），后面接动词原形 check：Let's check the code together. 注意大写 L 和撇号。",
                template="____ check the code together.",
                key_point="Let's 邀请句型", difficulty=1,
            ),
            q_text(
                "errorCorrection",
                "改错：Let's to start the meeting now. 写出改正后的完整句子。",
                ["Let's start the meeting now."],
                "Let's 后面必须直接跟动词原形，原句在 start 前多加了 to。去掉 to 就是 Let's start the meeting now.。",
                key_point="Let's 后不加 to 改错", difficulty=1,
            ),
            q_order(
                "按中文意思排列英文词块：别迟到。（用 Don't 开头，be late）",
                "Don't be late.",
                "否定祈使句结构是 Don't + 动词原形，be 动词的原形就是 be（不用 is 或 are），后面接形容词 late：Don't be late.。",
                key_point="Don't be late 排列", difficulty=1,
            ),
            q_choice(
                "坐车时你觉得司机开得太快，想客气地请他开慢一点（提示：用 drive slowly 表示“开得慢”），选出最合适的一句：",
                ["Not drive so fast.", "Drive slowly, please.", "Drives slowly, please.", "To drive slowly, please."],
                1,
                "祈使句用动词原形 drive 开头，slowly（慢地）修饰动词放在后面，句末加 please 表示客气：Drive slowly, please.。A 否定误用 Not 开头，C 加了 s，D 多了 to。",
                key_point="生活请求祈使句运用", difficulty=2,
            ),
            q_text(
                "translation",
                "翻译：别在教室里吃东西。（用 Don't 开头，eat 表示吃，in the classroom 表示在教室里，写出完整句子）",
                ["Don't eat in the classroom.", "Don't eat in class."],
                "否定祈使用 Don't + 动词原形 eat，地点状语 in the classroom 放句尾：Don't eat in the classroom.。in class 表示“在课堂上”也可以接受。",
                wrong={
                    "Not eat in the classroom.": "不能用 Not 直接放在祈使句开头，要用 Don't。",
                    "Don't eats in the classroom.": "Don't 后面必须用动词原形 eat，不能加 s。",
                },
                key_point="否定祈使句翻译", difficulty=2,
            ),
        ],
        transfer=[
            q_choice(
                "开会时投影仪连不上，你想跟同事说“咱们换个房间吧”（change the room 换房间），选出正确的一句：",
                ["Let's to change the room.", "Let's change the room.", "Let's changing the room.", "We let's change the room."],
                1,
                "提议大家一起做某事用 Let's + 动词原形 change：Let's change the room.。A 多了 to，C 用了 -ing，D 多加了主语 We 又重复 Let's。",
                key_point="Let's 新场景提议", difficulty=1,
            ),
            q_text(
                "sentenceTransform",
                "句型转换：把祈使句 Open the box.（打开盒子）改成否定祈使句（写出完整英文句子）。",
                ["Don't open the box."],
                "肯定祈使句 Open the box. 变成否定祈使句，只在动词原形 open 前加 Don't：Don't open the box. 不加主语 You，也不加 to。",
                wrong={
                    "You don't open the box.": "祈使句否定直接用 Don't 开头，不用陈述句主语 You 开头。",
                },
                key_point="祈使句否定转换迁移", difficulty=2,
            ),
            q_multi(
                "下面哪些句子是语法正确的祈使句或 Let's 句？（多选）",
                [
                    "Keep quiet, please.",
                    "Don't be late for work.",
                    "To be on time.",
                    "Let's not open the window.",
                ],
                [0, 1, 3],
                "A（Keep quiet 请安静）和 B（Don't be late 别迟到）都是标准祈使句；D 的 Let's not + 动词原形 open 表示“咱们别开窗……”，也正确。C 用 To be 开头是不定式短语，不能单独作祈使句。",
                key_point="祈使句多形式正误判断", difficulty=3,
            ),
            q_free(
                "自由造句（自评）：假如你要给一位来你家做客的朋友留一张便条，请用英语写三条祈使句：第一条请他随便坐（sit down）；第二条提醒他别碰桌上的杯子（cup）；第三条提议你们下午一起去散步（walk in the park 用 Let's）。",
                "Please sit down. Don't touch the cup on the table. Let's walk in the park this afternoon.",
                [
                    "第一条用 Please sit down 或 Sit down...，sit 用动词原形。",
                    "第二条用 Don't touch... 开头否定祈使，touch 用原形不加 s 也不加 to。",
                    "第三条用 Let's + 动词原形（如 Let's walk...）表达邀请，撇号和大写正确。",
                ],
                "三条便条分别对应肯定祈使、否定祈使、Let's 邀请三种功能。检查每句第一个动词（或 Don't/Let's 后的动词）是不是清一色的原形。",
                key_point="便条场景祈使句写作", difficulty=2,
            ),
        ],
    ),

    make_section(
        "G10", "感叹", "exclamation",
        "感叹句：What 抱名词，How 抱形副", order=6,
        objective="学完能区分 What + (a/an) + 名词短语 和 How + 形容词/副词 两种感叹句结构，写对单复数与不可数搭配，并避免感叹句误倒装。",
        explanation=(
            "感叹句用来表达强烈的感情，比如惊喜、赞叹或遗憾，中文常说“多么……啊！”“真……啊！”，句末用感叹号。英语最常用的两大开头是 What 和 How，选谁不看后面的形容词多漂亮，而看后面跟的核心是不是名词："
            "第一种：What + (a/an) + 名词短语（后面还可以接主语和动词，但经常省略）。"
            "如果核心是单数可数名词，前面必须带上 a 或 an（a/an 的选择照旧看紧跟着的读音）：What a good idea!（多好的主意！）What an interesting story!（多有趣的故事！interesting 元音音开头用 an）。"
            "如果核心是复数名词或不可数名词，就不加 a/an：What nice flowers!（多漂亮的花！flowers 复数）What bad weather!（多糟糕的天气！weather 不可数）What good news!（多好的消息！news 消息不可数）。"
            "第二种：How + 形容词或副词（后面再接主语 + 动词，或不接）：How nice!（真好！）How beautiful the garden is!（这个花园多美啊！garden 花园）How fast he runs!（他跑得多快啊！fast 在这里是副词）。"
            "最容易错的地方是 How 和 What 分不清以及漏 a：比较 What a nice day! 和 How nice the day is! ——前一句 nice 后面还跟着名词 day，整体是“名词短语”，所以用 What 并加 a；后一句 nice 后面直接是 the day is（主语+动词），nice 单独当形容词感叹，用 How。"
            "还有一个细节：感叹句里主语和动词用正常的陈述语序、不倒装！要说 How fast he runs!，不要说成 How fast does he run!（那是问句 How fast does he run? 的语序，问句才用助动词 does 且用问号）。"
        ),
        why="看到别人晒娃、晒花、夸饭菜好吃，想说“What a nice”结果漏了名词或漏了 a，或者把 How 和 a 搭在一起，都是中文母语者最常踩的坑。",
        scenarios=[
            "看到美丽的风景、漂亮的花或可爱的宠物时发出赞叹",
            "吃到好吃的饭菜或听到好消息时表达惊喜",
            "夸别人跑得快、工作干得好（How + 副词）",
        ],
        rules=[
            "感叹核心是名词或名词短语用 What：单数可数名词配 a/an（What a good idea），复数或不可数名词不加 a（What nice flowers / What bad weather）。",
            "感叹核心是形容词或副词（后面直接跟主谓或独立成句）用 How：How nice! / How fast he runs! / How happy they are!，How 后面绝不加 a。",
            "快速判断看后面有没有名词：形容词后紧接名词（nice day）走 What a/an + ...；形容词后直接是主语（nice the day is）走 How。",
            "感叹句语序是“What/How 短语 + 主语 + 谓语”的正常顺序，不用 do/does 倒装，句末写感叹号 !。",
        ],
        examples=[
            ("What a good idea!", "多好的一个主意啊！", "What + a + 形容词 good + 单数名词 idea，省略了 it is。"),
            ("What nice weather we have today!", "今天天气多好啊！", "weather 是不可数名词，所以 What 后面不加 a；we have today 主谓不倒装。"),
            ("How beautiful this park is!", "这个公园多漂亮啊！", "How + 形容词 beautiful，后接正常主谓语序 this park is。"),
            ("How quickly she works!", "她工作得多快啊！", "How + 副词 quickly（修饰 works），主语 she 和动词 works 不倒装。"),
        ],
        contrasts=[
            ("How a good idea!", "What a good idea!", "good idea 是名词短语，感叹用 What 引导并保留冠词 a；How 后面不能直接加 a。"),
            ("What nice day!", "What a nice day!", "day 是可数名词单数，What 感叹句里不能漏掉冠词 a。"),
            ("How fast does he run!", "How fast he runs!", "感叹句用正常主谓语序（he runs）不倒装，句末用感叹号而不是问号。"),
        ],
        mistakes=[
            ("What beautiful day it is!", "可数名词单数 day 前面漏掉了 a，写成 What beautiful day 就缺了冠词。", "单数可数名词前默念“a 不能丢”：What a beautiful day!"),
            ("What a nice weather!", "weather（天气）是不可数名词，前面不能加 a。", "记常见不可数感叹词 weather、news，前面用 What 直接接形容词，不加 a。"),
            ("How happily does she sing!", "把疑问句的助动词 does 倒装搬进了感叹句。", "感叹句用陈述语序：How happily she sings!（主语 she 紧跟谓语动词）。"),
        ],
        summary="口诀：名词短语找 What（单数带 a/an，复数不可数光着它），形副单独找 How；后面跟主谓不倒装，句末一个感叹号！",
        review_tip="隔天看三张图片或窗外景象，各用 What a/an、What（无 a）、How 写一句感叹句，写完检查名词数和倒装问题。",
        prerequisite='已学名词单复数与形容词、副词的基本概念（冠词 a/an 在第 11 关还会细练读音规则）。',
        practice=[
            q_choice(
                "选出空格处应填的词组：____ good idea!（多么好的一个主意啊！idea 是可数名词单数）",
                ["How", "What", "What a", "How a"],
                2,
                "空格后是形容词 good 加单数可数名词 idea，核心是个名词短语，要用 What 引导，并且单数可数名词前必须加 a：What a good idea! 不能选 How，也不能漏 a。",
                key_point="What a + 单数名词短语", difficulty=1,
            ),
            q_choice(
                "选出空格处应填的词：____ fast she runs!（她跑得多快啊！runs 是动词 run 的三单）",
                ["How", "What a", "What", "How a"],
                0,
                "fast 在这里是副词“快地”修饰动词 runs，后面紧跟 she runs（主谓），感叹副词用 How，且 How 后面不加 a：How fast she runs!",
                key_point="How + 副词感叹", difficulty=1,
            ),
            q_text(
                "fillBlank",
                "填空（填 What 或 How）：____ bad weather today!（今天的天气真糟糕！weather 是不可数名词）",
                "What",
                "weather 是不可数名词，bad weather 整体是名词短语，感叹名词短语用 What，不可数前面不加 a：What bad weather today! 如果填 How 后面应该直接接 bad（How bad the weather is!）。",
                template="____ bad weather today!",
                key_point="What + 不可数名词感叹", difficulty=2,
            ),
            q_text(
                "errorCorrection",
                "改错：How a beautiful flower! 请写出用 What 开头的正确感叹句（写不写后面的 it is 均可）。",
                ["What a beautiful flower!", "What a beautiful flower it is!"],
                "flower（花）是单数可数名词，beautiful flower 是名词短语，感叹句应用 What a beautiful flower!（带不带后面的 it is 都对）。How 后面不能直接加 a。",
                wrong={
                    "What beautiful flower!": "改对了 What 却把冠词 a 丢了，单数可数名词 flower 前必须有 a：What a beautiful flower!。",
                },
                key_point="How a 误用改 What", difficulty=2,
            ),
            q_text(
                "sentenceTransform",
                "句型转换：把 The story is interesting.（这个故事很有趣）改写成感叹句（要求用 What 开头并包含 story，interesting 是元音音素开头，写不写 it is 均可）。",
                ["What an interesting story!", "What an interesting story it is!"],
                "题目要求带上名词 story，就要走 What + (a/an) + 名词短语 结构。story 是单数可数名词，interesting 以元音音素 /ɪ/ 开头，所以冠词用 an：What an interesting story!",
                wrong={
                    "What a interesting story!": "interesting 以元音音素开头，前面的冠词要用 an 不能用 a。",
                    "How interesting story!": "story 是名词，单独 How interesting 后面不能直接接 story 名词短语，要用 What an。",
                },
                key_point="What + an + 名词短语转换", difficulty=3,
            ),
            q_multi(
                "下面哪些感叹句是正确的？（多选。注：music 音乐为不可数名词；flower 花为可数名词）",
                [
                    "What nice music!",
                    "How a tall boy!",
                    "How happy they are!",
                    "What beautiful flower!",
                ],
                [0, 2],
                "A（What nice music 音乐真好听）中 music 不可数不加 a，正确；C（How happy they are）How 接形容词 happy 且主谓不倒装，正确。B 错在 How a 搭配；D 错在单数名词 flower 前漏了 a。",
                key_point="感叹句正误多选辨析", difficulty=2,
            ),
            q_order(
                "按中文意思排列英文词块：今天的天气多好啊！（提示：weather 天气是不可数名词，用 nice 表示好，并把 it is 也排进去）",
                "What nice weather it is today!",
                "weather 是不可数名词，所以 What 后面不加 a，直接接形容词 nice 和 weather，然后按正常主谓语序排 it is，最后时间词 today：What nice weather it is today!",
                key_point="不可数名词感叹语序", difficulty=2,
            ),
            q_text(
                "translation",
                "翻译：他跑得真快啊！（用 How fast 开头，主语用 he，谓语用 run 的正确三单形式，句末用感叹号）",
                ["How fast he runs!"],
                "How fast 感叹副词，后面接主语 he 和动词三单 runs（不倒装），写成 How fast he runs!。注意不能写成 How fast does he run!。",
                rules=[
                    (r"how fast does he run", "感叹句不用 does 倒装，用陈述语序 How fast he runs!。"),
                ],
                key_point="How 感叹句翻译不倒装", difficulty=2,
            ),
        ],
        transfer=[
            q_choice(
                "朋友轻松通过了很难的考试，你想感叹“他真聪明！”（clever 是形容词“聪明的”），选出正确的感叹句：",
                ["What a clever!", "How clever he is!", "What clever he is!", "How a clever he is!"],
                1,
                "clever 是形容词，后面直接跟主谓 he is，感叹形容词用 How：How clever he is! A 的 What a 后面缺了名词；C 的 What 后面不能直接接形容词加主谓（需接名词短语）；D 的 How a 搭配错误。",
                key_point="How + 形容词感叹迁移", difficulty=2,
            ),
            q_text(
                "errorCorrection",
                "改错：What a good news!（多好的消息啊！news 是“消息、新闻”，为不可数名词）写出正确的感叹句。",
                ["What good news!", "What good news it is!"],
                "news 是不可数名词，前面不能加冠词 a，所以应改为 What good news!（或加上正常语序 What good news it is!）。",
                wrong={
                    "What a good news it is!": "只保留了 it is 却没删掉 a，news 不可数，a 必须去掉。",
                },
                key_point="news 不可数感叹改错", difficulty=2,
            ),
            q_text(
                "sentenceTransform",
                "句型转换：把 The flowers in the garden are beautiful.（花园里的花很漂亮）改写成 How 引导的感叹句（用 How beautiful 开头，主语保留 the flowers，带不带 in the garden 均可）。",
                ["How beautiful the flowers are!", "How beautiful the flowers in the garden are!"],
                "How 后接形容词 beautiful，接着按陈述句语序写主语 the flowers（原句 are 保持复数不变），地点 in the garden 写或不写都可以，句末感叹号。",
                wrong={
                    "How beautiful are the flowers!": "感叹句主谓不倒装，不能说 are the flowers，要说 the flowers are。",
                },
                key_point="How 感叹句语序转换", difficulty=2,
            ),
            q_free(
                "自由造句（自评）：请用英语写三句感叹句夸一夸你身边的东西：第一句用 What a/an 夸一个单数物品（如 a nice bag 一个好看的包）；第二句用 What（不加 a）夸一样不可数的东西（如 nice tea 好茶，tea 不可数）或复数物品；第三句用 How 夸一个人跑得快或学得好（如 How well he learns! well 是副词“好”）。",
                "What a nice bag! What good tea! How well she learns!",
                [
                    "第一句用 What a/an + 形容词 + 单数可数名词，冠词选择符合读音规则。",
                    "第二句用 What + 形容词 + 不可数名词（或复数名词），前面没有多写 a。",
                    "第三句用 How + 副词（如 well / fast / quickly）+ 主语 + 动词，主谓没有倒装。",
                ],
                "三句分别覆盖了 What a/an、What（无 a）、How 三种结构。自评时重点核对：第一句有没有 a/an，第二句是不是真的没有 a，第三句是不是陈述语序。",
                key_point="感叹句三结构综合造句", difficulty=3,
            ),
        ],
    ),

    make_section(
        "G10", "there be", "there-be",
        "there be 句型：某地有某物，别跟 have 混", order=7,
        objective="学完能用 there is / there are 表达某地存在某人某物，按就近原则选对单复数，掌握基本否定疑问，并坚决不写 There have / There has。",
        explanation=(
            "there be 句型专门用来表示“某个地方有（存在着）某人或某物”，结构是 There + be + 名词 + 地点（或时间）。这里的 there 先别翻译成“那里”，它只是个开场引导词，真正的主语在它后面的名词那里！"
            "be 用 is 还是 are，看紧跟在 be 后面的第一个名词：是单数可数名词或不可数名词就用 is（There is a book on the desk. 桌上有一本书。There is some water. 有一些水）；是可数复数名词就用 are（There are two books on the desk. 桌上有两本书）。"
            "如果后面跟了好几个名词（A and B），用“就近原则”：be 跟谁离得最近就跟谁一致。比如 There is a chair and three desks in the room.（紧跟的是单数 a chair，所以用 is）和 There are three desks and a chair in the room.（紧跟的是复数 three desks，所以用 are）——两句只是换了一下名词顺序，is 就变成 are。"
            "铁律警告：there be 绝对不和 have/has 混用！表达“某地有”，绝不能说 There have a book 或 There has many people（中文“有”字害人最深）。对比一下：I have a book. 是“我拥有这本书”（人作主语用 have），There is a book on the desk. 是“桌上存在一本书”（there be 句型）。"
            "因为句子里有 be，否定和疑问也走“有 be 用 be”的老规矩：否定在 be 后加 not（There isn't... / There aren't...），一般疑问把 be 提到 there 前面（Is there...? / Are there...?）。另外过去时把 is/are 换成 was/were 即可（There was a meeting yesterday. 昨天有个会），后面细时态再展开。"
        ),
        why="中国学习者说“这里有很多机会”极易脱口而出 There have many...，这在英语里是硬错误；用对 there is/are 能让你把环境描写说得地道又准确。",
        scenarios=[
            "描述办公室、教室、冰箱里有什么东西（桌上有一本书、屋里有两把椅子）",
            "告诉同事今天会议室有空位，或者路上堵车有很多车",
            "问某个地方有没有人、有没有热水（Is there... / Are there...）",
        ],
        rules=[
            "there be 看后面紧跟的第一个名词定 is/are：单数或不可数用 is（There is a book），复数用 are（There are two books）；A and B 并列时按就近原则选。",
            "表达“某地存在”只能用 there is/are（过去时 there was/were），严禁写 There have 或 There has；表示“某人拥有”才用主语 + have/has（I have...）。",
            "there be 的否定在 be 后加 not（isn't / aren't），一般疑问句把 be 提到 there 前面（Is there...? / Are there...?），回答用 Yes, there is. / No, there aren't. 与之对应。",
            "不要写成 Here have 来表“这里有”，而且 there 别和 their（他们的）或 they're（他们是）拼错。",
        ],
        examples=[
            ("There is a book on the desk.", "桌上有一本书。", "a book 是单数名词，紧跟的 be 用 is，on the desk 说明地点。"),
            ("There are two books on the desk.", "桌上有两本书。", "two books 是复数，紧跟的 be 用 are。"),
            ("There is a chair and three desks in the room.", "房间里有一把椅子和三张桌子。", "A and B 就近原则：离 be 最近的是单数 a chair，所以用 is。"),
            ("Is there a problem with the server?", "服务器有问题吗？", "一般疑问句把 be 动词 is 提到 there 前面，a problem 是单数。"),
        ],
        contrasts=[
            ("There have a book on the desk.", "There is a book on the desk.", "表达某地存在某物用 there be 句型，不能用 There have。"),
            ("There are a book on the desk.", "There is a book on the desk.", "紧跟在 be 后面的 a book 是单数，be 动词要用 is 而不是 are。"),
            ("There has many people in the room.", "There are many people in the room.", "there 句型不能与 has 混用；many people 是复数概念，用 There are。"),
        ],
        mistakes=[
            ("There have many flowers in the park.", "把中文“公园里有花”的“有”直接译成 have，忘了 there be 的固定句型。", "看到“某地有……”就写 There，紧接着写 is 或 are，绝不写 have。"),
            ("There is two books.", "只看意思觉得是两本书该用 is，没注意离 be 最近的 two books 是复数。", "be 后面紧跟复数名词就把 is 改成 are，别往后看更远的词。"),
            ("Is there two chairs?", "疑问句只是把 are 忘了提前或错用了 is，与复数 two chairs 不匹配。", "先确定后面名词复数用 are，再把 are 提到句首：Are there two chairs?"),
        ],
        summary="口诀：某地存在用 there be，后面单数或不可数用 is、复数用 are（并列名词就近看）；只认 be 不认 have，否定加 not 疑问提 be。",
        review_tip="复习时看一眼自己的书桌，用 There is 和 There are 各写两句实话，再把你写的句子改成一般疑问句自问自答一遍。",
        prerequisite='已掌握第 8 关 be 动词单复数（is/are）与第 10 关的 be 否定、疑问规则。',
        practice=[
            q_choice(
                "选出空格处正确的词：There ____ a book and two pens on the desk.",
                ["is", "are", "have", "has"],
                0,
                "there be 表示“桌上有”，不能用 have/has；be 后面紧跟的是单数 a book（后面才是 two pens），按就近原则用 is：There is a book and two pens...",
                key_point="there be 就近原则（is）", difficulty=1,
            ),
            q_choice(
                "选出空格处正确的词：There ____ two pens and a book on the desk.",
                ["is", "has", "are", "be"],
                2,
                "同样用 there be 不用 have/has；这次离 be 最近的两个词是复数 two pens（a book 在更远的位置），所以用 are：There are two pens and a book...。",
                key_point="there be 就近原则（are）", difficulty=1,
            ),
            q_text(
                "fillBlank",
                "填空（填 is 或 are）：There ____ some milk in the glass.（杯子里有一些牛奶，milk 是不可数名词）",
                "is",
                "some milk 里的 milk 是不可数名词，不可数名词作 there be 主语时谓语用单数 is：There is some milk in the glass.。some 不代表这里用 are。",
                template="There ____ some milk in the glass.",
                key_point="不可数名词用 there is", difficulty=2,
            ),
            q_text(
                "errorCorrection",
                "改错（想表达“桌上有一台电脑”，表示存在不能用 have）：There have a computer on the desk. 写出正确的完整句子。",
                ["There is a computer on the desk."],
                "原句把 there be 和 have 混成了 There have，必须改掉 have。a computer 是单数名词，所以用 There is a computer on the desk.（缩写 There's 系统也认可）。",
                wrong={
                    "There has a computer on the desk.": "There has 也是错误混用，there be 句型只用 be 动词，单数用 is。",
                },
                key_point="禁止 There have 改错", difficulty=1,
            ),
            q_text(
                "sentenceTransform",
                "句型转换：把 There is a book on the desk. 改成一般疑问句（写出完整英文问句）。",
                ["Is there a book on the desk?"],
                "there be 句中有 be 动词 is，一般疑问句直接把 is 提到 there 前面、首字母大写：Is there a book on the desk? 答句可以是 Yes, there is.。",
                wrong={
                    "Does there have a book on the desk?": "there be 不能改成 do/does have 句型，直接把 is 提前即可。",
                },
                key_point="there be 一般疑问句", difficulty=1,
            ),
            q_text(
                "sentenceTransform",
                "句型转换：把 There are two books on the desk. 改成否定句（在 are 后加 not 的缩写，写出完整英文句子）。",
                ["There aren't two books on the desk."],
                "有 be 用 be，are 的否定是 are not（缩写 aren't），后面 two books on the desk 照写：There aren't two books on the desk.（桌上没有两本书）。",
                key_point="there be 否定句", difficulty=1,
            ),
            q_multi(
                "下面哪些句子是正确的？（多选。注：server 服务器为可数名词单数）",
                [
                    "There is an error in the code.",
                    "There have many people in the room.",
                    "Are there any questions?",
                    "There are a server in the office.",
                ],
                [0, 2],
                "A（代码里有一个错误，an error 单数用 is）和 C（Are there...? 问“有什么问题吗”，any questions 复数疑问句结构正确）都对。B 错在 There have 混用；D 错在 a server 是单数却用了 are。",
                key_point="there be 正误综合判断", difficulty=2,
            ),
            q_text(
                "translation",
                "翻译：教室里有三把椅子。（用 there be 句型，chair 椅子是可数名词，three chairs 三把椅子，in the classroom 在教室里，写出完整句子）",
                ["There are three chairs in the classroom."],
                "表示“教室里有”用 There be 句型，three chairs 是复数所以 be 用 are，加上地点 in the classroom：There are three chairs in the classroom. 不能写 There have。",
                wrong={
                    "There have three chairs in the classroom.": "禁止 There have，表示存在要用 There are。",
                    "There is three chairs in the classroom.": "three chairs 是复数，be 动词要用 are 不能用 is。",
                },
                key_point="there are 翻译", difficulty=2,
            ),
        ],
        transfer=[
            q_choice(
                "昨晚办公室里有一场大型聚会。选出正确的句子：",
                [
                    "There is a big party in our office last night.",
                    "There were a big party in our office last night.",
                    "There was a big party in our office last night.",
                    "There has a big party in our office last night.",
                ],
                2,
                "last night（昨晚）是过去时间，be 动词用过去式；a big party 是单数，所以用 was：There was a big party...。A 时态错（is 表现在），B 的 were 配了单数，D 错用 There has。",
                key_point="there was 过去时迁移", difficulty=2,
            ),
            q_order(
                "按中文意思排列英文词块：冰箱里有一些牛奶吗？（fridge 冰箱，milk 牛奶为不可数名词，疑问句里“一些”用 any）",
                "Is there any milk in the fridge?",
                "一般疑问句把 Is 提到 there 前面，不可数名词 milk 用 any 修饰（疑问句中常用 any），地点 in the fridge 放句尾：Is there any milk in the fridge?",
                key_point="Is there any 疑问语序", difficulty=2,
            ),
            q_choice(
                "选出对两句话意思理解正确的一项：“I have a new book.” 和 “There is a new book in my bag.”",
                [
                    "两句都是“我包里存在一本新书”",
                    "第一句是“我有一本新书”（强调拥有），第二句是“我包里有一本新书”（强调存在）",
                    "第一句是“有一本书属于包”，第二句是“我拥有包”",
                    "两句语法都错了，都应该改成 There have",
                ],
                1,
                "I have... 主语是人 I，have 表示“拥有”；There is... 主语结构是 there be，表示“某处存在”。只有理解了主语和结构，才能分清“拥有”和“存在”。",
                key_point="have 拥有与 there be 存在辨析", difficulty=2,
            ),
            q_free(
                "自由造句（自评）：请观察你此刻所在的房间，用英语写三句真实的描述：第一句用 There is 说一件单数物品或一种不可数的东西；第二句用 There are 说多于一的复数物品；第三句用 Is there...? 或 Are there...? 问房间里一样东西。",
                "There is a desk in my room. There are two chairs by the window. Is there a clock on the wall?",
                [
                    "第一句 There is 后面的名词确实是单数或不可数，地点状语位置合理。",
                    "第二句 There are 后面的名词确实是复数形式（有 -s 或不规则复数），没有用成 There have。",
                    "第三句把 Is/Are 提到了 there 前面并以问号结尾，be 的单复数和后面名词一致。",
                ],
                "这三句把 there be 的肯定单数、肯定复数、疑问句全练到了。自评时特别看一眼：三句里都只有 be 动词，没有出现 have/has 混进来。",
                key_point="房间观察 there be 造句", difficulty=3,
            ),
        ],
    ),
]
