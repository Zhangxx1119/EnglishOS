"""G11 sections 1-4 (单复数、可数性、所有格、主宾格)."""
from .schema import (
    make_section, q_choice, q_multi, q_text, q_order, q_free,
)

G11_SECTIONS_A = [
    make_section(
        "G11", "单复数", "plural",
        "名词单复数：规则四条与不规则常客", order=1,
        objective="学完能按 -s、-es、-y→-ies、f/fe→-ves 四条规则写出可数名词复数，记牢 man/men、child/children、person/people，并避开 datas 这个坑。",
        explanation=(
            "英语里超过一个的东西，名词通常要变成“复数形式”，不能像中文那样只写“两本书”而 book 不变样。可数名词复数分两大类记："
            "第一类：规则变化（4 条，占大多数）。① 一般直接加 -s：book→books，file→files，app→apps。"
            "② 以 s、x、ch、sh 结尾（发音有“嘶嘶”的摩擦音）加 -es：bus→buses（公交车），box→boxes（盒子），class→classes（班级），watch→watches（手表）。注意是加 -es 不是只加 s，写 boxs 就错了。"
            "③ 结尾是“辅音字母 + y”（比如 t+y, r+y, b+y）时，把 y 改成 i 再加 -es：city→cities（城市），story→stories（故事），baby→babies（婴儿）；如果是“元音字母（a, e, i, o, u）+ y”就直接加 -s：day→days（日子），key→keys（钥匙），boy→boys（男孩）。记不住的就把元音字母五个 a/e/i/o/u 写在手背上对照！"
            "④ 一些以 f 或 fe 结尾的常见名词，把 f/fe 变成 v 再加 -es：knife→knives（刀），wife→wives（妻子），leaf→leaves（树叶，leaf 叶子）。先记这几个高频词就行，不用贪多。"
            "第二类：不规则变化（没有规律，只能当成新词整体背）。最重要的三个：man（男人）→ men（男人们，元音 a 变 e）；child（孩子）→ children（孩子们，后面加 -ren，千万不要画蛇添足写成 childrens）；person（一个人）→ people（人们，people 本身就已经是复数了，写“三个人”是 three people，绝不写 peoples）。另外 woman（女人）→ women（女人们）。"
            "还有一个科技/工作场景天天见的坑：data（数据）！在日常生活和科技英语里，data 通常被当作一个整体的不可数概念用：绝不加 s 写成 datas（datas 是错误拼写），也不说 a data，前面用 the / this / some，搭配 be 动词常用 The data is...（这些数据/这份数据……）。如果想说“几条数据”，后面接别的可数单位词（如 items 条目，G11 后续也会学量化表达）。"
        ),
        why="写邮件说“我有三个孩子在等你回复”或列数据时写出 childs、datas，既显生硬又暴露基础漏洞；复数还是后面主谓一致（G13）的地基。",
        scenarios=[
            "报人数、写家庭成员（一个小孩 child、两个小孩 children）",
            "列举办公室物品、包裹盒子（一个箱子 box、几个箱子 boxes）",
            "处理数据报表时正确写 data 而避开 datas",
        ],
        rules=[
            "规则复数一般加 -s（book→books）；以 s/x/ch/sh 结尾加 -es（bus→buses, box→boxes, class→classes），不要漏掉 e。",
            "辅音字母+y 结尾变 y 为 i 加 -es（city→cities），元音字母(a/e/i/o/u)+y 结尾直接加 -s（day→days, key→keys）；常见 f/fe 结尾变 v 加 -es（knife→knives, wife→wives）。",
            "不规则复数单独记：man→men，woman→women，child→children（不加 s），person→people（本身已表复数，不写 peoples）。",
            "data（数据）按不可数整体记：不加 s、不用 a/an 直接修饰，常说 The data is... / some data；datas 是典型错误。",
        ],
        examples=[
            ("There are two boxes on the floor.", "地板上有两个盒子。", "box 以 x 结尾，复数加 -es 变成 boxes。"),
            ("Three children are playing in the park.", "三个孩子在公园里玩。", "child 的复数是不规则变化 children，后面绝不再加 s。"),
            ("Many people live in this city.", "许多人住在这座城市里。", "person 的复数常用 people（本身已含复数意思），city 是单数辅音+y 若变复数是 cities。"),
            ("The data is very important for us.", "这些数据对我们来说很重要。", "data 在这里当作一个不可数整体看，不加 s，be 动词用 is。"),
        ],
        contrasts=[
            ("He has two childs.", "He has two children.", "child 的复数是不规则形式 children，不能简单在词尾加 s。"),
            ("I need some datas.", "I need some data.", "data 在常见用法中不可数，后面不能加 s。"),
            ("The boxs are heavy.", "The boxes are heavy.", "box 以 x 结尾，复数要加 -es 变成 boxes，不能只加 s。"),
        ],
        mistakes=[
            ("Two citys", "把以辅音字母 t+y 结尾的 city 当成直接加 s 处理。", "先看 y 前面一个字母：t 是辅音，改 y 为 i 加 -es：cities。"),
            ("Three persons", "初学者见到 person 就直接加 s 表示“三个人”，日常英语里表人数很少这么说。", "表示“几个人/人们”用 people：three people；persons 只用于极正式公告，先不学。"),
            ("Childs and mans", "对不规则名词套用了普通加 s 规则，还误用 mans 代替男人的复数。", "把 man-men、child-children、person-people 当成三对单词卡连读音一起背。"),
        ],
        summary="口诀：复数先分规则与不规则——s/x/ch/sh 加 es，辅音 y 变 ies、元音 y 加 s，f/fe 变 ves；men/children/people 硬记牢，data 永远不加 s。",
        review_tip="第二天用纸遮住中文，把 rules 里的 8 个代表词（bus/box/city/day/knife/man/child/person/data）的复数默写一遍，错一个词抄三遍。",
        prerequisite="已学基础名词与数字 one, two, three（G04/G05），以及 G10 的 there be 句型。",
        practice=[
            q_choice(
                "选出名词 box（盒子）的正确复数形式：",
                ["boxs", "boxes", "boxies", "boxen"],
                1,
                "box 以 x 结尾，属于 s/x/ch/sh 家族，复数加 -es 变成 boxes。boxs 漏了 e，boxies 误套了辅音+y 规则（box 结尾是 x 不是 y），boxen 不存在。",
                key_point="x 结尾复数加 -es", difficulty=1,
            ),
            q_choice(
                "选出 day（日子）和 city（城市）的复数组合正确的一项：",
                ["daies; cities", "days; citys", "days; cities", "dayes; cities"],
                2,
                "day 是元音字母 a+y 结尾，直接加 -s 变 days；city 是辅音字母 t+y 结尾，变 y 为 i 加 -es 变 cities。判断 y 前面是不是元音字母最关键。",
                key_point="元音+y 与辅音+y 复数区分", difficulty=2,
            ),
            q_text(
                "spelling",
                "拼写：写出名词 knife（刀）的复数形式（提示：以 f/fe 结尾变 v 加 -es）。",
                "knives",
                "knife 以 fe 结尾，按本关规则把 fe 变成 v 再加 -es，得到 knives（中间的 v 不能漏写，拼成 knifes 是常见错误）。",
                key_point="knife 复数 knives", difficulty=2,
            ),
            q_text(
                "spelling",
                "拼写：写出名词 child（孩子）的复数形式（不规则变化，词尾是 -ren）。",
                "children",
                "child 的复数是在词尾加 -ren 变成 children，不能写成 childs，也不能在 children 后面再加 s 写成 childrens。",
                key_point="child 复数 children", difficulty=1,
            ),
            q_text(
                "fillBlank",
                "填空：Two ____ (man) are talking in the office.（用括号内名词的正确复数形式填空）",
                "men",
                "空前有 Two（两个），man 要用复数形式 men（元音 a 变 e）。mans 是错误写法，man 本身是单数。",
                template="Two ____ are talking in the office.",
                key_point="man 复数 men 填空", difficulty=1,
            ),
            q_text(
                "errorCorrection",
                "改错：There are three childs in the park. 写出改正后的完整句子。",
                ["There are three children in the park."],
                "child 是不规则变化的名词，复数是 children，不能加 s 写成 childs。把 childs 换成 children，其余照抄即可。",
                wrong={
                    "There are three childrens in the park.": "children 本身已经是复数，后面绝不能再加 s。",
                },
                key_point="childs 典型错句改正", difficulty=1,
            ),
            q_multi(
                "下面哪些名词的复数拼写是正确的？（多选。wife 意为妻子，woman 意为女人）",
                ["peoples", "women", "datas", "wives"],
                [1, 3],
                "women 是 woman 的正确复数（a 变 e），wives 是 wife 的正确复数（fe 变 ves）。peoples 错误（people 本身已表复数），datas 错误（data 不可数不加 s）。",
                key_point="不规则与 f→ves 复数多选", difficulty=2,
            ),
            q_text(
                "translation",
                "翻译：办公室里有四个人。（用 person 的复数形式 people，地点用 in the office，以 There 开头写出完整英文句子）",
                ["There are four people in the office."],
                "“四个人”用 four people（people 已经是复数含义），there be 句型中复数配 are，地点 in the office 放句尾：There are four people in the office. 不能写 four persons 或 peoples。",
                wrong={
                    "There are four peoples in the office.": "people 本身就是复数，词尾不加 s。",
                    "There is four people in the office.": "four people 是复数，be 动词要用 are 不能用 is。",
                },
                key_point="people 复数句翻译", difficulty=2,
            ),
        ],
        transfer=[
            q_choice(
                "选出表达“这份数据很重要”语法正确的一句（data 按不可数整体处理）：",
                ["The datas is important.", "The data is important.", "A data is important.", "Datas are important."],
                1,
                "data 不加 s（排除 A、D），也不能像可数单数那样直接加 a（排除 C）。说 The data is important 最自然。",
                key_point="data 不可数常见坑辨析", difficulty=2,
            ),
            q_text(
                "fillBlank",
                "填空：Three ____ (person) from our team are at the airport.（填 person 的复数形式）",
                "people",
                "空前是 Three，person 表示“人”的复数用 people：Three people... 不能写 persons 或 peoples。",
                template="Three ____ from our team are at the airport.",
                key_point="person 复数 people 迁移", difficulty=2,
            ),
            q_text(
                "errorCorrection",
                "改错：The shop sells many knifes.（这家店卖很多刀，sells 是 sell“卖”的三单形式）写出改正后的完整句子。",
                ["The shop sells many knives."],
                "knife 以 fe 结尾，复数要把 fe 变成 v 加 -es，即 knives；knifes 是错误拼写。many 后面接复数 knives 正好搭配。",
                wrong={
                    "The shop sells many knifes.": "原句的 knifes 拼写不对，要把 knife 词尾的 fe 改成 v 再加 es：knives。",
                },
                key_point="knife 复数改错迁移", difficulty=2,
            ),
            q_free(
                "自由造句（自评）：请用英语写三句话，分别用上 children（孩子们）、cities（城市，复数）和 data（数据，注意不可数）：比如公园里有几个孩子、你喜欢哪些大城市（city 复数 cities）、电脑里的数据很有用（useful 有用的）。",
                "The children are happy. Shanghai and Beijing are big cities. This data is useful.",
                [
                    "第一句正确使用 children 表示“孩子们”，且后面动词与复数主语搭配（如 are）。",
                    "第二句 city 的复数正确写成 cities（不是 citys），句子语法通顺。",
                    "第三句 data 没有加 s，也没有写成 datas，搭配 is 作谓语。",
                ],
                "这三句把你最容易写错的三种形式——不规则 -ren、辅音 y 变 ies、不可数 data——都练到了。逐个检查词尾拼写。",
                key_point="名词复数混合情境造句", difficulty=3,
            ),
        ],
    ),

    make_section(
        "G11", "可数性", "countability",
        "可数与不可数：不能给水和建议乱加 s", order=2,
        objective="学完能分清 water、advice、information、furniture 和表示工作的 work 是不可数名词，正确搭配量词（a piece of / a bottle of / some / a lot of），避开 an advice 等错误。",
        explanation=(
            "英语把名词分成两大家族：可数名词（countable）和不可数名词（uncountable）。可数名词是一个个分得清、数得出的个体，比如 book（一本书）、apple（苹果），所以能直接说 a book、two books，词尾能加 s。"
            "不可数名词在我们眼里是“一整团、一整片、一整类”的东西，不好一个一个掰开来数：比如 water（水，液体连成一片）、advice（建议，是意见内容而不是一张张纸）、information（信息，是内容本身）、furniture（家具，是把桌子椅子柜子合在一起的“总称”），还有 work 当“工作、活儿”讲的时候（工作是做事的内容总量，不是一个个苹果）！"
            "不可数名词有三条铁律：① 前面不能直接放 a/an 或数字——绝不说 an advice、a furniture、three informations；② 词尾一般不加 s——绝不说 advices、informations、furnitures；③ 作主语时后面的动词用单数——The information is useful.（这条信息/这些信息很有用。）"
            "那我想数“几条建议”“两件家具”怎么办？借一个“量词单位”来数，不可数名词自己躲后面不变！万能单位词是 piece（件、条、片）：a piece of advice（一条建议）、two pieces of information（两条信息——注意把 piece 变成复数 pieces，后面的 information 死都不加 s！）、a piece of furniture（一件家具）。水可以用 a bottle of water（一瓶水）、a cup of water（一杯水）来数。"
            "日常不想说具体几条几件，就用 some（一些）、a lot of（许多）直接放在不可数名词前：some water、some advice、a lot of work。"
            "最后提醒 work 的小陷阱：说“我今天有很多活儿要干”是 I have a lot of work today. 不能说 three works 表示三件工作（works 作名词复数时常指“著作、作品”，如 three famous works 三部名著）。想说三项具体任务，用 three tasks（task 任务是可数名词）。"
        ),
        why="写邮件给外国客户说 Please give me some advices 或 an information 会立刻显得不地道；分清可数不可数，后面学 many/much/some/any 才不会乱。",
        scenarios=[
            "向别人请教建议（请给我一些建议，而不是“一个建议”）",
            "在邮件或聊天中分享信息、资料（信息不能加 s）",
            "谈论办公室新家具或抱怨今天工作量大（work 不可数）",
        ],
        rules=[
            "不可数名词（water/advice/information/furniture/work 作工作讲）前面不直接放 a/an 或数词，词尾也不加 s，作主语时谓语用单数。",
            "想数不可数的条数/件数用单位词 + of：a piece of advice/information/furniture（复数变 pieces：two pieces of advice），水用 a bottle of water / a cup of water。",
            "表示“一些/许多”直接说 some 或 a lot of + 不可数名词：some advice、a lot of work；不要把 some 写成 a。",
            "work 表示日常工作任务时不可数（a lot of work），表示“一项任务”请用可数的 a task / two tasks，不要用 two works 指工作任务。",
        ],
        examples=[
            ("I need some advice from you.", "我需要你给我一些建议。", "advice 是不可数名词，用 some 修饰，不加 an 也不加 s。"),
            ("Here is a piece of information for you.", "这里有一条信息给你。", "information 不可数，用 a piece of（一条）来量化，is 用单数。"),
            ("The new furniture is very nice.", "这些新家具很漂亮。", "furniture 是总称不可数，前面用 The，后面 be 动词用单数 is。"),
            ("We have a lot of work to do today.", "我们今天有很多工作要做。", "work 表示“工作任务”不可数，用 a lot of 修饰，不加 s。"),
        ],
        contrasts=[
            ("He gave me an advice.", "He gave me some advice.", "advice 是不可数名词，不能用 an 修饰，也不加 s；用 some advice 或 a piece of advice。"),
            ("I have three informations.", "I have three pieces of information.", "information 本身不可数不加 s；要表达“三条”应把量词 piece 变成复数 three pieces of。"),
            ("She has many works today.", "She has a lot of work today.", "work 作“工作”讲不可数，不加 s 也不配 many，用 a lot of work。"),
        ],
        mistakes=[
            ("Many furnitures", "把家具总称 furniture 当成一把把椅子那样直接加 s 和 many。", "记 furniture 是不可数总称：some furniture 或 a lot of furniture。"),
            ("Two pieces of advices", "虽然用了量词 pieces，却顺手给后面的 advice 也加了 s。", "pieces 替不可数名词承担了复数变化，of 后面的 advice/information 永远保持原形不加 s。"),
            ("two bottle of water", "bottle 是可数名词量词，two 后面的 bottle 忘了加复数 s（water 倒是没有错加 s）。", "容器是可数的，变复数只变量词：two bottles of water，后面的 water 不变。"),
        ],
        summary="口诀：水、建议、信息、家具和活儿（work），不加 an 不加数也不加 s；想数数请 piece/bottle 来帮忙，pieces 变、后面名词不变。",
        review_tip="用五个词 water/advice/information/furniture/work 各造一个含 some 或 a piece of 的短语写在卡片上，第二天看中文脱口而出。",
        prerequisite="已学 G11 单复数小节，理解名词单数、复数与 be 动词搭配。",
        practice=[
            q_choice(
                "选出空格处正确的搭配：I have ____ to do today.（我今天有很多工作要做，work 作“工作”讲）",
                ["many works", "a lot of work", "a work", "two works"],
                1,
                "work 表示日常“工作、活儿”是不可数名词，用 a lot of work（许多工作）最自然。many works 和 two works 把 work 错当成了可加 s 的可数名词，a work 也不能直接用量词 a 修饰这种工作总量。",
                key_point="work 不可数搭配", difficulty=1,
            ),
            q_choice(
                "选出对 furniture（家具，不可数）用得正确的一句：",
                [
                    "We need three furnitures.",
                    "This room needs a furniture.",
                    "There is some new furniture in the office.",
                    "Many new furnitures are here.",
                ],
                2,
                "furniture 是家具总称不可数：some new furniture 搭配正确，be 动词用单数 is 也正确。A 配了数词 three 还加 s，B 用了 a，D 配了 many 加 s，全违反不可数规则。",
                key_point="furniture 不可数用法", difficulty=2,
            ),
            q_multi(
                "下面哪些词在常见含义下属于不可数名词？（多选。注：book 书是可数名词）",
                ["water", "advice", "information", "book"],
                [0, 1, 2],
                "water（水）、advice（建议）、information（信息）都是不可数名词，不能直接加 a 或加复数 s。book（书）是典型可数名词，可以说 a book / two books。",
                key_point="可数与不可数名词分类", difficulty=1,
            ),
            q_text(
                "fillBlank",
                "填空（填 piece 的正确形式）：I have two ____ of advice for you.（我想给你两条建议）",
                "pieces",
                "two 后面量词 piece 要用复数 pieces（two pieces of advice 两条建议），后面 of 的 advice 保持不可数原形不加 s。",
                template="I have two ____ of advice for you.",
                key_point="two pieces of advice 量词复数", difficulty=2,
            ),
            q_text(
                "errorCorrection",
                "改错：I need an information.（我需要一条信息，本题请用 a piece of 来改）写出改正后的完整句子。",
                ["I need a piece of information."],
                "information 是不可数名词，不能直接加 an；用 a piece of information（一条信息）最准确。题目指定用 a piece of，所以改 an 为 a piece of，information 本身不动。",
                wrong={
                    "I need a piece of informations.": "量词改对了，但 information 是不可数名词，词尾不能加 s。",
                },
                key_point="information 加量词改错", difficulty=2,
            ),
            q_order(
                "按中文意思排列英文词块：请给我一条建议。（用 Please give me 开头，一条建议用 a piece of advice）",
                "Please give me a piece of advice.",
                "Please give me 开头提出请求，宾语“一条建议”用 a piece of advice（a piece 单数，of 连接，advice 不加 s），组成 Please give me a piece of advice.。",
                key_point="a piece of advice 语序", difficulty=2,
            ),
            q_text(
                "translation",
                "翻译：我有一些水。（water 是不可数名词，用 some water 搭配，主语用 I，写出完整英文句子）",
                ["I have some water."],
                "some 既可以接可数复数也可以接不可数名词，water 用原形：I have some water.。不能写成 I have some waters。",
                wrong={
                    "I have some waters.": "water 在“喝水/有水”的语境里是不可数名词，不加 s。",
                },
                key_point="some water 不可数翻译", difficulty=1,
            ),
            q_choice(
                "在餐厅你想点“一瓶水”（bottle 瓶子是可数名词，bottle 前用 a），选出正确的说法：",
                ["a water", "a bottle of water", "an water", "a bottles of water"],
                1,
                "水本身不可数，但可以用容器 bottle 来数：a bottle of water（一瓶水）。D 的 bottle 前已经有 a 不该再用复数 bottles，A 和 C 直接把 water 当成了可数单数。",
                key_point="a bottle of water 容器量词", difficulty=1,
            ),
        ],
        transfer=[
            q_choice(
                "同事向你诉苦“我桌上堆了好多活儿”，选出正确的英文句子：",
                [
                    "I have much works on my desk.",
                    "I have a lot of work on my desk.",
                    "I have many works on my desk.",
                    "I have a work on my desk.",
                ],
                1,
                "表示“很多活儿/工作”用 a lot of work，work 不可数保持原形。A、C 的 works 误加了 s（A 的 much works 量词也错配），D 把总量工作写成了 a work。",
                key_point="a lot of work 情境迁移", difficulty=2,
            ),
            q_text(
                "errorCorrection",
                "改错：I have many furnitures in my new home.（我新家里有很多家具，本题请把量词 many 改成 a lot of）写出改正后的完整句子。",
                ["I have a lot of furniture in my new home."],
                "原句有两处错：furniture 不可数不能加 s，且不能用 many 修饰不可数名词。按题目提示用 a lot of 替换 many，同时去掉 furnitures 末尾的 s。",
                wrong={
                    "I have a lot of furnitures in my new home.": "a lot of 改对了，但 furnitures 仍多了 s，furniture 不可数永远不加 s。",
                },
                key_point="furniture 双错改正", difficulty=2,
            ),
            q_text(
                "fillBlank",
                "填空：Could you give me ____ advice on my report?（能就我的报告给我一些建议吗？用 some 填空）",
                "some",
                "advice 是不可数名词，请求句里表示“一些建议”可以用 some advice（期待对方给建议的请求常用 some），不能填 a 或 many。",
                template="Could you give me ____ advice on my report?",
                key_point="请求句 some advice 搭配", difficulty=2,
            ),
            q_free(
                "自由造句（自评）：假设你在给一位刚入职的新同事提建议，请写三句关于工作生活的英语：第一句用 some advice 表示“有一些建议给你”（主语用 I have）；第二句用 a piece of information 说“这是一条有用的信息”（useful 有用的）；第三句用 a lot of work 说“我们今天工作很多”。",
                "I have some advice for you. This is a piece of useful information. We have a lot of work today.",
                [
                    "第一句 advice 用原形不加 s，前面搭配 some 而不是 a 或 an。",
                    "第二句正确写出 a piece of information（piece 为单数，information 不加 s）。",
                    "第三句使用 a lot of work，没有把 work 写成复数 works。",
                ],
                "三句分别用 some、a piece of、a lot of 三种工具给不可数名词量化或限定。自评时看不可数名词的词尾是不是全都干干净净没有 s。",
                key_point="不可数名词工作场景造句", difficulty=3,
            ),
        ],
    ),

    make_section(
        "G11", "所有格", "possessive",
        "名词所有格：'s 跟人走，of 跟着事物走", order=3,
        objective="学完能正确使用 's、复数 s'（teachers'）和 of 结构表达“……的”，分清单复数所有格的撇号位置，不把 of 前后的顺序写反。",
        explanation=(
            "所有格就是表示“谁的”或“……的”的形式。英语最常用两套工具：撇号家族（'s / s'）和 of 家族（A of B）。"
            "第一套：撇号家族。① 单数名词或人名后面加 's：Tom's book（Tom 的书）、my teacher's office（我老师的办公室）。千万记得写撇号 '，写成 Toms book 意思就乱了。"
            "② 复数名词所有格要看复数长没长出 s 尾巴：如果复数已经以 s 结尾（teachers, students），只在末尾那个 s 后面加一个小撇号 ' 就行，变成 s'——teachers'！比如 the teachers' office（老师们的办公室，是一群老师共有的）。对比：the teacher's office（这一位老师的办公室）和 the teachers' office（老师们的办公室），撇号放在 s 前还是 s 后，直接决定是一位老师还是多位老师！"
            "如果复数是不规则变化、末尾不是 s（children, men, people），那就照样加 's：children's books（孩子们的书，不能写 childrens' 或 childrens）。"
            "第二套：of 结构，公式是 the A of B = B 的 A（中文“的”字后面的词 B，放到 of 后面！）。比如“房间的门”：B 是房间（the room），A 是门（door），套进公式就是 the door of the room。再练一个：“文件的名字”：B 是文件（the file），A 是名字（name），合起来是 the name of the file。"
            "那什么时候优先用哪套？经验法则：人、动物、还有时间词（yesterday's meeting 昨天的会议、today's news 今天的新闻）优先用 's；没有生命的东西（门、房间、价格、名字、文件结尾）优先用 the A of B（the price of the phone 手机的价格、the end of the report 报告的结尾）。初学者先按这个偏向练，基本不会错。"
        ),
        why="多一个 s 少一个撇号，把 the teacher's 写成 the teachers'，对方以为整个教师办公室都在那儿，实际你只想说某位老师的桌子；of 顺序反了更是直接把“门”说成“房间”。",
        scenarios=[
            "说明某个物品是谁的（我的经理的桌子、汤姆的书）",
            "指公共设施的归属（老师们的办公室、孩子们的图书角）",
            "描述无生命事物的名称、价格、部分（文件名、办公室地址、报告的结尾）",
        ],
        rules=[
            "单数名词和人名后加 's（Tom's book）；复数名词若以 s 结尾只在后面加撇号（teachers' office 老师们的办公室），不以 s 结尾的不规则复数仍加 's（children's books）。",
            "of 所有格公式：the A of B = B 的 A，核心词 A 放最前，所有者 B 放在 of 后（the door of the room 房间的门，the name of the file 文件名）。",
            "人或时间词优先用 's（my dad's car 爸爸的车、today's meeting 今天的会），无生命事物常用 of 结构。",
            "千万别写 teachers's 或 childrens'：teachers 以 s 结尾只加一个 '；children 不以 s 结尾用 children's，拼写前先看复数怎么写。",
        ],
        examples=[
            ("This is my manager's desk.", "这是我经理的桌子。", "my manager 是单数名词，表示“经理的”在词尾加 's。"),
            ("The teachers' office is on the left.", "老师们的办公室在左边。", "teachers 是复数且以 s 结尾，只加撇号变 teachers'，表示属于多位老师。"),
            ("Children's books are over there.", "孩子们的书在那边。", "children 是不规则复数，结尾不是 s，所以加 's 变 children's。"),
            ("The door of the room is open.", "房间的门开着。", "the door of the room = 门（A）of 房间（B），即 B 的 A：房间的门。"),
        ],
        contrasts=[
            ("This is the teachers's office.（多位老师共用）", "This is the teachers' office.", "teachers 是已经以 s 结尾的复数，只在词尾加撇号 '，不要再加 s。"),
            ("the room of the door（想表达“房间的门”）", "the door of the room", "of 结构是 the A of B = B 的 A；门才是本体，要放在 of 前面，写反意思就变成“门的房间”。"),
            ("the childrens' room", "the children's room", "children 复数本身结尾没有 s，所有格要加完整的 's，不能写成 childrens'。"),
        ],
        mistakes=[
            ("Toms book", "只加了 s 忘了写撇号 '，Toms 看起来像复数名字，不再是“汤姆的”。", "所有格永远带撇号：单数 's，复数以 s 结尾加 s'，写完回头检查那一点一撇。"),
            ("my father office", "漏掉了所有格的撇号和 s，把两个名词直接堆在一起。", "表示“爸爸的/爸爸的办公室”，要在所有者后加 's：my father's office。"),
            ("the phone of the price", "被中文语序绕晕，把核心词“价格”放到了 of 后面，变成了“价格里的手机”。", "口诀“的后面放 of 后”：手机的价格，“手机”在“的”后面放 of 后：the price of the phone。"),
        ],
        summary="口诀：单数人名加 's，复数有 s 只加撇（teachers'），没 s 照加 's（children's）；无生命用 of 记公式——the A of B 就是 B 的 A。",
        review_tip="把 teacher's / teachers' / teachers、children's、the name of the file 写在一张纸上，用不同颜色的笔圈出撇号的位置，隔一天默写对比。",
        prerequisite="已学 G11 名词单复数（teachers、children 等复数形式）。",
        practice=[
            q_choice(
                "选出正确的英文短语（表达“房间的门”）：",
                ["the room of the door", "the door of the room", "the doors of room", "room's the door"],
                1,
                "套公式 the A of B = B 的 A：“房间”是 B 放 of 后，“门”是 A 放前面，即 the door of the room。A 把顺序弄反了，C 的 doors 变复数且 room 前缺 the，D 混用了两套结构。",
                key_point="of 所有格语序公式", difficulty=1,
            ),
            q_choice(
                "表示“老师们（多位老师共用）的办公室”，选出完全正确的英文短语：",
                ["the teacher's office", "the teachers office", "the teachers' office", "the teachers's office"],
                2,
                "多位老师是复数 teachers，结尾已经有 s，所有格只加撇号 '：teachers' office。A 的 teacher's 只表示“一位老师的”，B 缺撇号，D 多加了 s。",
                key_point="teachers' 复数所有格", difficulty=2,
            ),
            q_text(
                "spelling",
                "拼写：写出 teacher 的复数所有格形式（表示“多位老师的”，词尾带 s 和撇号，后面接 office）。",
                "teachers'",
                "teacher 先变复数 teachers，因为复数已经以 s 结尾，所有格只在末尾加撇号 '，所以是 teachers'。注意不要写成 teachers's。",
                key_point="teachers' 拼写", difficulty=2,
            ),
            q_text(
                "fillBlank",
                "填空（写人名的 's 所有格形式）：This is ____ (Tom) new bike.（这是汤姆的新自行车，填 Tom 的所有格）",
                "Tom's",
                "人名 Tom 是单数，表示“汤姆的”直接在后面加 's：Tom's new bike。注意句中已有 is，不要再把 Tom's 当 Tom is 展开，这里 Tom's 后面紧接名词 new bike，是所有格。",
                template="This is ____ new bike.",
                key_point="'s 所有格填空", difficulty=1,
            ),
            q_text(
                "errorCorrection",
                "改错：This is the childrens room.（想表达“这是孩子们的房间”）写出改正后的完整句子。",
                ["This is the children's room."],
                "children 已经是 child 的不规则复数（结尾不带 s），它的所有格在词尾直接加 's：children's room。原句 childrens 缺少所有格形式，改成 children's 即可。",
                key_point="children's 所有格改错", difficulty=2,
            ),
            q_multi(
                "下面哪些所有格短语是正确的？（多选。注：toy 玩具）",
                [
                    "the manager's office",
                    "the childrens' toys",
                    "the name of the file",
                    "the teachers's room",
                ],
                [0, 2],
                "A 单数 manager 加 's 正确；C 用 the name of the file 表示“文件的名字”（文件名）也正确。B 错在 children 是复数不加 s，正确写法是 children's toys；D 错在复数 teachers 后面多加了 s，应是 teachers'。",
                key_point="所有格正误多选", difficulty=2,
            ),
            q_order(
                "按中文意思排列英文词块：这个应用的价格是多少？（词块已给出，注意 price 价格与 of 的位置）",
                "What is the price of the app?",
                "问“是多少”用 What is 开头，本体“价格”是 the price 紧接 What is，所有者“这个应用”放在 of 后面：of the app，组成 What is the price of the app?",
                key_point="of 所有格疑问句语序", difficulty=2,
            ),
            q_text(
                "translation",
                "翻译：这是我们老师的办公室。（一位老师，用单数 's 所有格；我们用 our；写出 This is 开头的完整句子）",
                ["This is our teacher's office."],
                "“我们”用形容词性物主代词 our，“老师的办公室”只有一位老师用单数 teacher's office：This is our teacher's office.。因为指定一位老师，不用 teachers'。",
                wrong={
                    "This is our teachers' office.": "题目指定是“一位老师”（单数），teachers' 表示多位老师，这里应用 teacher's。",
                    "This is the office of our teacher's.": "of 和 's 两套结构混着用了；本题要求用单数 's 所有格写 teacher's office。",
                },
                key_point="单数 teacher's 翻译", difficulty=2,
            ),
        ],
        transfer=[
            q_choice(
                "你想在邮件里写“你们办公室的地址”（address 地址，office 办公室），选出正确的英文表达：",
                ["the address of the office", "the office of the address", "the address's of the office", "the office's address of"],
                0,
                "“地址”是本体 A 放前面，“办公室”是 B 放在 of 后：the address of the office。B 把意思翻成了“地址的办公室”，C、D 两套结构杂糅错误。",
                key_point="of 所有格新名词迁移", difficulty=2,
            ),
            q_text(
                "fillBlank",
                "填空：This is a ____ book.（这是一本儿童读物 / 一本孩子们的书，填入 child 的复数所有格形式）",
                "children's",
                "child 的复数是 children（结尾不是 s），所有格加 's 得到 children's：a children's book（一本儿童读物）。注意撇号在 n 后面、s 前面。",
                template="This is a ____ book.",
                key_point="children's 迁移填空", difficulty=2,
            ),
            q_text(
                "errorCorrection",
                "改错：Yesterday meeting was at ten.（想表达“昨天的会议在十点”，给 yesterday 加上所有格）写出改正后的完整句子。",
                ["Yesterday's meeting was at ten."],
                "时间词 yesterday 表示“昨天的”可以加 's 所有格：yesterday's meeting（昨天的会议）。直接在 Yesterday 后加 's 即可，首字母保持大写。",
                wrong={
                    "Yesterday's meeting were at ten.": "会议 meeting 是单数，be 动词要用单数 was，同时 yesterday 要写成 Yesterday's。",
                },
                key_point="时间名词所有格迁移", difficulty=2,
            ),
            q_free(
                "自由造句（自评）：请写两句所有格句子：第一句用 's 所有格介绍你某位朋友的物品（如 my friend's phone 我朋友的手机）；第二句用 of 结构说出某样东西的一部分或名称（如 the end of the story 故事的结尾，story 故事）。",
                "This is my friend's phone. The end of the story is good.",
                [
                    "第一句 's 加在单数所有者后面并带撇号（如 friend's），后面紧跟名词。",
                    "第二句正确使用 the A of B 结构（如 the end of the story），A 和 B 位置没颠倒。",
                    "两句语法完整、大小写和标点正确，没有把两套结构混在一个短语里。",
                ],
                "第一句检验撇号是否写在所有者身上，第二句检验中文“的”前后的词有没有按 A of B 正确对位。",
                key_point="所有格两种结构造句", difficulty=3,
            ),
        ],
    ),

    make_section(
        "G11", "主宾格", "case",
        "人称代词主格与宾格：站前作主语，站后用宾格", order=4,
        objective="学完能根据人称代词在句中的位置（主语位置、及物动词后、介词后）准确选用主格 I/you/he/she/it/we/they 或宾格 me/you/him/her/it/us/them。",
        explanation=(
            "人称代词就是代替人名字的“替身”（我、你、他、我们……）。英语里同一个“我”有时候写 I 有时候写 me，不是乱写，而是因为它们站的岗位（位置）不同，岗位不同穿的衣服（格）就不同："
            "主格（I, you, he, she, it, we, they）站在“主语”岗位上——也就是句子里发起动作或拥有某种状态的主角，通常放在动词前面：I am happy.（我很开心）She works here.（她在这儿工作）They are friends.（他们是朋友）。"
            "宾格（me, you, him, her, it, us, them）站在“宾语”岗位上——也就是动作落到谁身上，或者跟在“介词”（小桥梁词：to 给/到、for 为了、with 和……一起、of ……的、at 朝/在、from 从、about 关于）后面！所以记住两条宾格出没地：① 及物动词后面（love me 爱我、help him 帮他、call them 给他们打电话）；② 介词后面（come with me 跟我来、gift for her 给她的礼物、listen to him 听他说、look at them 看他们）。"
            "对应表一对一对背，一共 7 对，其中两对不变身（偷懒的）：I→me，you→you（不变），he→him，she→her，it→it（不变），we→us，they→them。注意：he/she/we/they/I 这五组会变样，千万别写 I like she（要用 her）或 Come with I（要用 me）。"
            "怎么做题时一秒判断？拿到空格先看它左边和右边：如果空格后面紧跟着一个动词（比如 ____ is... / ____ works...），空格是主语 → 用主格；如果空格前面是一个动作动词（call ____, help ____）或者一个介词（with ____, for ____, to ____），空格是宾语 → 用宾格！"
            "最后补充一点：名词本身（如 Tom、Anna）没有主格宾格两种长相，把名词换成代词的时候才需要决定用主格还是宾格，比如 Anna likes Tom. → Anna likes him.（Tom 是男生作宾语，换成 him）。"
        ),
        why="中文“我帮他”和“他帮我”人称都是“我、他”字面上差不多，英语里 I help him 和 He helps me 一换主宾，意思完全相反，格错了别人就听反了！",
        scenarios=[
            "介绍自己和别人、描述谁喜欢谁或谁帮助谁",
            "请别人来家里、捎东西给别人（跟某人一起来 with me）",
            "送礼物或转达信息时交代接收对象（这是给她的 for her）",
        ],
        rules=[
            "作主语放在谓语动词前用主格：I/you/he/she/it/we/they（She is kind. They help us.），宾格绝不能放在句首作主语。",
            "作动词宾语（放在及物动词后）或放在介词后一律用宾格：me/you/him/her/it/us/them（call him、with me、for her、look at them）。",
            "七对主宾对应逐个记：I-me，you-you，he-him，she-her，it-it，we-us，they-them；you 和 it 主宾同形，其余五个必须变形。",
            "看到两个名字一起（如 Tom and I 或 Tom and me）也要守规矩：句首作主语用 Tom and I，介词/动词后作宾语用 Tom and me。",
        ],
        examples=[
            ("She often helps me with my work.", "她经常在工作上帮助我。", "She 在主语位置用主格；me 在动词 helps 后面作宾语用宾格。"),
            ("This present is for her.", "这份礼物是送给她的。", "for 是介词（送给/为了），后面的 her 用宾格（不用 she；present 礼物）。"),
            ("Please come with us.", "请跟我们一起来。", "with 是介词“和……一起”，后面用宾格 us（不用 we）。"),
            ("I don't know him very well.", "我不太了解他。", "I 是主语用主格；him 在动词 know 后作宾语用宾格（不用 he）。"),
        ],
        contrasts=[
            ("She calls I every night.", "She calls me every night.", "I 在动词 calls 后面作宾语，要换成宾格 me。"),
            ("This book is for he.", "This book is for him.", "for 是介词，介词后面的人称代词要用宾格 him，不能用主格 he。"),
            ("Her is my best friend.", "She is my best friend.", "空格在句首动词 is 前面作主语，要用主格 She，不能用宾格 Her。"),
        ],
        mistakes=[
            ("Tom likes she.", "知道句首要用主格 Tom 的位置逻辑，但动词后面的 she 忘了变宾格。", "检查动词后面的代词：动作打在谁身上，谁就用宾格（she→her）。"),
            ("Listen to we.", "把 listen to 当成一个词组记了，但忘了 to 在这里是介词，后面跟宾格。", "记介词清单（to/for/with/at/from/of），见到它们后面紧跟人称代词就用宾格 us。"),
            ("Me and Tom are friends.", "口语里常有这种不严谨说法，但规范书面和考试中作主语要用主格。", "作主语放句首规范写法是 Tom and I are friends.（礼貌起见把 I 放后面）。"),
        ],
        summary="口诀：动词前面站主格（I/he/she/we/they），动词后、介词后用宾格（me/him/her/us/them）；you 和 it 不变脸，其余五个要换装。",
        review_tip="默画一张七行两列的小表（左列主格、右列宾格），再盖住右列凭记忆把 me 到 them 默出来，随机抽五个造句。",
        prerequisite="已学 G06 句子成分（主语和宾语的位置）与 G04 基础人称词。",
        practice=[
            q_choice(
                "选出空格处正确的代词：My teacher is kind to ____.（我的老师对我很好，be kind to 表示“对……友好”，to 是介词）",
                ["I", "me", "my", "mine"],
                1,
                "to 在这里是介词，介词后面接人称代词一律用宾格，I 的宾格是 me（be kind to me）。my 是“我的”后面要接名词，mine 是“我的东西”不能跟在 to 后表“对我好”。",
                key_point="介词后宾格 me", difficulty=1,
            ),
            q_choice(
                "选出空格处正确的代词：____ often calls us after work.（她经常在下班后给我们打电话，空格指“她”）",
                ["Her", "Hers", "She", "Him"],
                2,
                "空格在句首谓语动词 calls 前面，是句子主语，指“她”要用主格 She（首字母大写）。Her 是宾格不能作主语，Hers 是名词性物主代词，Him 指男性。",
                key_point="主格 she 作主语", difficulty=1,
            ),
            q_text(
                "fillBlank",
                "填空（用 he 的宾格形式）：Can you help ____?",
                "him",
                "空格在及物动词 help 后面作宾语，指代男性 he 的宾格形式是 him：Can you help him? 不能用主格 he。",
                template="Can you help ____?",
                key_point="动词后宾格 him", difficulty=1,
            ),
            q_text(
                "errorCorrection",
                "改错：Please come with I. 写出改正后的完整句子。",
                ["Please come with me."],
                "with 是介词“和……一起”，后面的 I 要用宾格 me，改成 Please come with me.。",
                wrong={
                    "Please come with my.": "my 是物主代词（我的）后面要接名词，不能单独放在 with 后面，宾格是 me。",
                },
                key_point="with 后宾格改错", difficulty=1,
            ),
            q_multi(
                "下面哪些句子中的人称代词格用对了？（多选）",
                [
                    "He likes her.",
                    "Us are students.",
                    "The gift is for them.",
                    "I can help they.",
                ],
                [0, 2],
                "A 中 He 作主格主语、her 作 likes 的宾语都正确；C 中 them 在介词 for 后用宾格也正确。B 句首主语错用了宾格 Us（应为 We）；D 中 help 后面错用了主格 they（应为 them）。",
                key_point="主宾格正误多选", difficulty=2,
            ),
            q_text(
                "constituentAnalysis",
                "成分分析：在句子 My manager praised Anna yesterday.（我的经理昨天表扬了 Anna；praised 是动词“表扬”）中，作动词宾语的词是谁？只写出这个词。",
                ["Anna"],
                "My manager 是主语（谁表扬），praised 是谓语动词（表扬），动作落在 Anna 身上，所以 Anna 是宾语。分析对宾语位置后，把 Anna 换成代词就要用 her。",
                key_point="识别动词宾语", difficulty=2,
            ),
            q_text(
                "sentenceTransform",
                "句型转换：把句子 Anna helps my brother. 中的 my brother 换成代词“他”（用 he 的正确格形式），其余不变，写出完整英文句子。",
                ["Anna helps him."],
                "my brother 在原句中位于动词 helps 后面作宾语，换成代词时必须用宾格 him：Anna helps him.。不能直接写 Anna helps he。",
                wrong={
                    "Anna helps he.": "he 是主格，只能作主语；help 后面要用宾格 him。",
                },
                key_point="名词替换宾格代词", difficulty=2,
            ),
            q_text(
                "translation",
                "翻译：这本书是给他的。（“给……的”用介词 for，他用宾格 him，这本书用 This book，写出完整英文句子）",
                ["This book is for him."],
                "主语 This book 后接系动词 is，介词 for 表示归属对象，后面用宾格 him：This book is for him.。不能用 for he。",
                key_point="for him 宾格翻译", difficulty=1,
            ),
        ],
        transfer=[
            q_choice(
                "经理找了你和你同事 Tom 谈话：He talked to you and ____.（空格填 I 的正确形式）",
                ["I", "me", "my", "we"],
                1,
                "talked to 的 to 是介词，后面并列的宾语都要用宾格：you and me（you 主宾同形，I 的宾格是 me）。不能因为 I 放在后面就写 you and I。",
                key_point="介词后并列宾语用 me", difficulty=3,
            ),
            q_text(
                "fillBlank",
                "填空：My parents live in Beijing. ____ are very happy there.（第二句空格指代前句的 My parents“他们”，用 they 的正确形式）",
                "They",
                "空格在句首 are 前面作主语（指代复数的 parents），用主格 They，首字母大写：They are very happy there.。宾格 Them 不能作主语。",
                template="____ are very happy there.",
                key_point="复数主格 they 迁移", difficulty=2,
            ),
            q_order(
                "按中文意思排列英文词块：请今晚给她打个电话。（词块已给出，注意 call 后面接宾格）",
                "Please call her this evening.",
                "Please 开头表客气，call 是动词原形（打电话给……），后面直接跟宾格 her 作宾语，时间状语 this evening 放句尾：Please call her this evening.。",
                key_point="动词后宾语语序排列", difficulty=2,
            ),
            q_free(
                "自由造句（自评）：请用英语写三句跟你的朋友 Lily 有关的话（三句都要用上 Lily 对应的代词“她”，分别放在不同位置）：第一句让她当主语（她每天读书：reads books）；第二句让她当动词后的宾语（你喜欢她：like）；第三句让她当介词后的宾语（你和她一起去学校：go to school with...）。",
                "She reads books every day. I like her. I go to school with her.",
                [
                    "第一句用主格 She（首字母大写）作主语，且 reads 与 She 三单一致。",
                    "第二句用宾格 her 放在动词 like 后作宾语（写成 I like her，不是 I like she）。",
                    "第三句用宾格 her 放在介词 with 后面（with her）。",
                ],
                "这题专门练“同一个人（Lily/她）站在三个不同岗位穿不同衣服”：主语岗穿 She，动词宾语岗和介词宾语岗都穿 her。",
                key_point="主格与宾格岗位对比造句", difficulty=3,
            ),
        ],
    ),
]
