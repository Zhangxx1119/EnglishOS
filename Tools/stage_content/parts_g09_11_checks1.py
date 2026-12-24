'Check items for 第 9 关 (实义动词与助动词) and 第 10 关 (肯定、否定与疑问).'
from .schema import (
    q_choice, q_multi, q_text, q_order,
)

G09_CHECK = [
    # 1. 及物和不及物 (transitive-intransitive): 4 items
    q_choice(
        "选出语法正确的一句（考查 fall 掉落与 arrive 到达；cup 杯子，fell 是 fall 的过去式）：",
        [
            "He arrived the airport late.",
            "She happened a good idea.",
            "The cup fell to the floor.",
            "The baby arrived school early.",
        ],
        2,
        "C 正确：fall（掉落）是不及物动词，fell 后面用介词短语 to the floor（到地板上）说明落在哪里，没有直接跟宾语。A、D 的 arrive 是不及物动词，后面直跟地点名词 airport/school 缺少介词 at；B 的 happen（发生）不及物，不能直接接宾语 a good idea。",
        sec="transitive-intransitive",
        key_point="不及物动词后不能直接接宾语",
        difficulty=2,
    ),
    q_text(
        "errorCorrection",
        "改错（考查 listen 的用法）：We listened the music in the car.（我们刚才在车里听音乐）写出改正后的完整句子。",
        ["We listened to the music in the car.", "We listened to music in the car."],
        "listen 是不及物动词，“听……”后面接宾语必须用固定搭配 listen to，所以补上介词 to：We listened to the music in the car.（泛指听音乐不写 the 也正确）。",
        sec="transitive-intransitive",
        key=True,
        key_point="listen to 固定搭配改错",
        wrong={
            "We listened at the music in the car.": "听音乐的搭配介词用 to（listen to），不用 at（listen at 是贴在门口偷听的意思）。",
        },
        difficulty=2,
    ),
    q_multi(
        "下列句子中动词的及物性用得正确的有哪些？（多选。注：window 窗户，hotel 旅馆，bought 是 buy“买”的过去式，funny 有趣的）",
        [
            "She opened the window.",
            "They arrived the hotel at noon.",
            "He bought yesterday.",
            "A funny thing happened at school.",
        ],
        [0, 3],
        "A 的 open 是及物动词，后面直接接了宾语 the window；D 的 happen（发生）是不及物动词，后面没有直跟宾语，at school 只是地点状语。B 错在 arrive 后直跟 the hotel 缺介词 at；C 错在 buy 是及物动词，bought 后面孤零零没有宾语（没说买了什么）。",
        sec="transitive-intransitive",
        key_point="及物与不及物正误多选",
        difficulty=3,
    ),
    q_text(
        "translation",
        "翻译：昨晚什么也没发生。（nothing 表示“什么也没有”放在句首作主语，happen 用一般过去时 happened，写出完整英文句子）",
        ["Nothing happened last night."],
        "happen（发生）是不及物动词，主语 Nothing（什么也没发生）放在句首，后面接 happened，时间 last night 放在句末：Nothing happened last night.。注意 Nothing 后面绝不能再加宾语。",
        sec="transitive-intransitive",
        key_point="happen 主语位置与过去式",
        difficulty=2,
    ),

    # 2. do/does/did: 5 items
    q_choice(
        "选出空格处正确的助动词：____ your sister call you last night?（你姐姐/妹妹昨晚给你打电话了吗？call 打电话，last night 昨晚）",
        ["Do", "Does", "Did", "Is"],
        2,
        "时间标志 last night（昨晚）说明是一般过去时，句中已有实义动词原形 call，构成一般疑问句要用过去时助动词 Did 放在句首。Do/Does 用于一般现在时，Is 后面不能接动词原形 call。",
        sec="do-does-did",
        key_point="did 引导过去时疑问句",
        difficulty=1,
    ),
    q_text(
        "sentenceTransform",
        "句型转换：把陈述句 My brother plays basketball after school.（我哥哥放学后打篮球）改成否定句（用 doesn't，写出完整英文句子）。",
        ["My brother doesn't play basketball after school."],
        "plays 是一般现在时实义动词三单形式，否定要请 doesn't 帮忙，同时 plays 还原成原形 play：My brother doesn't play basketball after school.。",
        sec="do-does-did",
        key=True,
        key_point="doesn't 后动词还原原形",
        wrong={
            "My brother doesn't plays basketball after school.": "doesn't 已经出现，后面的 plays 必须去掉 s 还原为 play。",
            "My brother isn't play basketball after school.": "play 在这里是实义动词（打篮球），否定不能加 isn't，要用 doesn't play。",
        },
        difficulty=2,
    ),
    q_choice(
        "句子 What does this button do?（这个按钮是用来做什么的？button 按钮）中，第一个 does 和句末的 do 分别是什么身份？",
        [
            "两个都是实义动词，都表示“做”",
            "does 是助动词（无实际词义，帮疑问词构成问句），do 是实义动词（表示“做、起什么作用”）",
            "does 是实义动词“做”，do 是助动词",
            "两个都是系动词，相当于 is",
        ],
        1,
        "What does... do? 是英语经典句型：第一个 does 是助动词（因为主语 button 是第三人称单数，do 变为 does），本身不翻译“做”；句末的 do 是实义动词，表示“做、干什么用”。",
        sec="do-does-did",
        key_point="助动词 do 与实义动词 do 同句辨析",
        difficulty=2,
    ),
    q_text(
        "fillBlank",
        "填空（用 do / does / did 填空，表示强调）：别人以为你忘了回复，你想强调“我昨天确实回复她了”：I ____ answer her yesterday.（answer 回复，yesterday 昨天）",
        "did",
        "要强调过去发生的动作“昨天确实回复了”，在动词原形 answer 前加过去时助动词 did 构成强调：I did answer her yesterday.。这里 did 是助动词，answer 保持原形，绝不能写成 did answered。",
        template="I ____ answer her yesterday.",
        sec="do-does-did",
        key_point="did 表强调的用法",
        difficulty=3,
    ),
    q_order(
        "按中文意思排列英文词块：我们昨天没有找到钥匙。（find 找到，key 钥匙——本题用复数 keys，否定用 didn't）",
        "We didn't find the keys yesterday.",
        "主语 We 开头，一般过去时否定用 didn't，didn't 后面的动词用原形 find，宾语 the keys，时间 yesterday 放句末：We didn't find the keys yesterday.。",
        sec="do-does-did",
        key_point="didn't find 词序重组",
        difficulty=2,
    ),

    # 3. have: 3 items
    q_choice(
        "句子 My uncle has a small farm.（我叔叔有一个小农场，uncle 叔叔，farm 农场）中的 has 是什么身份？",
        [
            "助动词（帮助构成完成时）",
            "系动词（相当于 is 的意思）",
            "实义动词（表示“拥有”）",
            "情态动词（表示能力）",
        ],
        2,
        "has 后面直接跟的是名词短语 a small farm（一个农场），表示“拥有一个小农场”，所以 has 在这里是实义动词（have 的三单形式）。如果 has 后面跟的是过去分词（如 has grown 已经种植/长成）才是完成时助动词。",
        sec="have",
        key_point="have/has 表拥有的实义身份",
        difficulty=1,
    ),
    q_text(
        "fillBlank",
        "填空（用 have 或 has 填空）：We ____ already finished our lunch.（我们已经吃完了午饭，already 已经，finished 是 finish 的过去分词）",
        "have",
        "空格后面跟的是过去分词 finished，说明 have 在这里是完成时助动词；主语 We 是复数第一人称，助动词用 have 不用 has：We have already finished our lunch.。",
        template="We ____ already finished our lunch.",
        sec="have",
        key_point="have 作完成时助动词的人称搭配",
        difficulty=2,
    ),
    q_text(
        "sentenceTransform",
        "句型转换：把 They have a meeting on Friday.（他们星期五有个会）改成一般疑问句（主语不变，写出完整英文问句）。",
        ["Do they have a meeting on Friday?"],
        "这里的 have 表示“有（会议）”是实义动词，主语 They 是复数，改一般疑问句要在句首加助动词 Do，have 保持原形：Do they have a meeting on Friday?（英式口语另有 Have they got... 结构，本关统一练助动词 do 结构）。",
        sec="have",
        key=True,
        key_point="实义动词 have 用 Do 提问",
        wrong={
            "Does they have a meeting on Friday?": "主语 They 是复数，助动词用 Do，不能用只配第三人称单数的 Does。",
            "Do they has a meeting on Friday?": "句首已经用了 Do，后面的 has 必须还原成原形 have。",
        },
        difficulty=2,
    ),

    # 4. be 的辅助作用 (be-auxiliary): 3 items
    q_choice(
        "句子 This cake is made by my grandma.（这个蛋糕是我奶奶做的，cake 蛋糕，grandma 奶奶，by 由……）中的 is 是什么身份？",
        [
            "系动词（后面是名词或形容词身份）",
            "情态动词",
            "实义动词（表示吃）",
            "助动词（和 made 一起构成被动“被制作”）",
        ],
        3,
        "关键规则“后面跟什么决定 be 的身份”：is 后面跟的是 make 的过去分词 made，并带有 by my grandma（由我奶奶）表示动作执行者，这是被动语态“被制作”，所以 is 是助动词。",
        sec="be-auxiliary",
        key_point="be + 过去分词被动助动词",
        difficulty=2,
    ),
    q_text(
        "errorCorrection",
        "改错：Does your sister is a nurse?（你妹妹是一名护士吗？nurse 护士；句末是名词短语 a nurse 表示身份）写出正确的疑问句。",
        ["Is your sister a nurse?"],
        "句末是名词短语 a nurse（身份），这里的 is 是系动词，改一般疑问句直接把系动词 is 提到句首，绝不加助动词 Does：Is your sister a nurse?。",
        sec="be-auxiliary",
        key=True,
        key_point="系动词 be 直接提前不用 do",
        wrong={
            "Does your sister is nurse?": "仍然错误使用了 Does，且丢了冠词 a；系动词疑问句直接写 Is your sister a nurse?",
        },
        difficulty=2,
    ),
    q_multi(
        "下面哪些句子里的 is 是“系动词”（后面接名词、形容词等身份或状态，而不是 -ing 动作或过去分词）？（多选。注：rain 下雨，raining 是它的 -ing 形式；wood 木头，be made of 由……制成）",
        [
            "Tom is my good friend.",
            "It is raining outside.",
            "She is very happy today.",
            "This table is made of wood.",
        ],
        [0, 2],
        "A 中 is 后面接名词短语 my good friend，C 中 is 后面接形容词 happy（开心的），都是连接主语与特征的系动词。B 中 is 后接 -ing 动词 raining（正在下雨），D 中 is 后接过去分词 made（由木头制成），这两处的 is 都是帮助表达时态或语态的助动词。",
        sec="be-auxiliary",
        key_point="后面跟什么决定 be 的身份",
        difficulty=2,
    ),
]


G10_CHECK = [
    # 1. 陈述 (statement): 2 items
    q_text(
        "fillBlank",
        "填空（用括号内动词的正确形式）：She ____ (watch) TV news at seven every evening.（她每天晚上七点看新闻，watch 观看，news 新闻）",
        "watches",
        "every evening（每天晚上）表示日常习惯，用一般现在时；主语 She 是第三人称单数，watch 以 ch 结尾，三单要加 -es：watches。",
        template="She ____ TV news at seven every evening.",
        sec="statement",
        key_point="ch 结尾动词三单加 es",
        difficulty=2,
    ),
    q_order(
        "按中文意思排列英文词块：她每天早上在公园里跑步。（run 跑步——注意主语 She 要用三单 runs，park 公园）",
        "She runs in the park every morning.",
        "陈述句语序为主语 She + 谓语 runs（主语三单所以加 s）+ 地点状语 in the park + 时间状语 every morning。",
        sec="statement",
        key_point="陈述句主谓状语语序",
        extra=["Every morning she runs in the park."],
        difficulty=2,
    ),

    # 2. 否定 (negation): 3 items
    q_text(
        "sentenceTransform",
        "句型转换：把否定句 My parents don't live in Shanghai.（我父母不住在上海）改成肯定句（写出完整的肯定陈述句）。",
        ["My parents live in Shanghai."],
        "去掉否定助手 don't，谓语动词 live 用原形（主语 My parents 是复数，不是三单，不能写成 lives）：My parents live in Shanghai.。",
        sec="negation",
        key_point="否定转肯定去 don't 保原形",
        wrong={
            "My parents lives in Shanghai.": "parents 是复数，去掉 don't 后动词用原形 live，不能加 s。",
        },
        difficulty=1,
    ),
    q_text(
        "errorCorrection",
        "改错：They didn't went to school yesterday.（他们昨天没上学）写出改正后的完整句子。",
        ["They didn't go to school yesterday."],
        "助动词 didn't 已经承担了过去时的变化，后面的实义动词必须还原成原形 go，不能用过去式 went：They didn't go to school yesterday.。",
        sec="negation",
        key=True,
        key_point="didn't 后接动词原形 go",
        wrong={
            "They don't go to school yesterday.": "句末是 yesterday（昨天），过去时间的否定必须用 didn't，不能用现在时 don't。",
        },
        difficulty=2,
    ),
    q_multi(
        "下面哪些否定句的写法是正确的？（多选）",
        [
            "She can't come to the party.",
            "He isn't likes coffee.",
            "We don't watch TV at night.",
            "They didn't went home early.",
        ],
        [0, 2],
        "A 用情态动词 can 的否定形式 can't，后面接动词原形 come，正确；C 对实义动词 watch 用 don't 否定，正确。B 错在 isn't 后面不能接动词三单 likes（若用 be 应接形容词或 -ing，若用实义动词 like 则应用 doesn't like）；D 错在 didn't 后面用了过去式 went 而没有还原成 go。",
        sec="negation",
        key_point="be/情态/实义动词否定分流",
        difficulty=2,
    ),

    # 3. 一般问句 (yes-no-question): 2 items
    q_text(
        "sentenceTransform",
        "句型转换：把 We have time.（我们有时间）改成一般疑问句，主语 We 改为 you（写出完整英文问句）。",
        ["Do you have time?"],
        "have 在这里表示“拥有时间”是实义动词，主语改为 you 后变一般疑问句要用助动词 Do 开头，have 保持原形：Do you have time?。",
        sec="yes-no-question",
        key=True,
        key_point="have 实义用法用 Do 构成疑问",
        wrong={
            "Are you have time?": "have 在这里是实义动词不是 be，前面不能加 are。",
            "Do you has time?": "助动词 Do 后面要用原形 have，不能用三单 has。",
        },
        difficulty=2,
    ),
    q_order(
        "按中文意思排列英文词块：你能帮我学英语吗？（help 帮助，English 英语，with my English 在我的英语方面；用 Can 开头）",
        "Can you help me with my English?",
        "句中有情态动词 can，构成一般疑问句直接把 Can 提到主语 you 前面，后面的动词 help 用原形，宾语 me，最后接 with my English。",
        sec="yes-no-question",
        key_point="情态动词 can 提前语序",
        difficulty=2,
    ),

    # 4. 特殊问句 (wh-question): 3 items
    q_text(
        "sentenceTransform",
        "句型转换：Someone broke the window.（有人打破了窗户，broke 是 break 的过去式“打破”）要对主语 Someone（谁）提问，用 Who 开头写出完整英文问句。",
        ["Who broke the window?"],
        "疑问词 Who 本身作句子的主语（不知道是谁打破了窗户），这时不需要助动词 do 或 did，谓语动词直接保留原句的过去式 broke：Who broke the window?。",
        sec="wh-question",
        key=True,
        key_point="疑问词作主语时不加 do/did",
        wrong={
            "Who did break the window?": "Who 在这里就是主语，主语疑问句不加 did，直接写 Who broke the window?",
        },
        difficulty=3,
    ),
    q_choice(
        "选出两个空都填对的一组：① ____ is the bus stop? — Over there, next to the bank.（汽车站，bank 银行）② ____ do you go to the bus stop every morning? — By bike.（骑自行车）",
        ["How; Where", "Where; How", "What; How", "Where; What"],
        1,
        "① 答语 Over there, next to the bank（在那边，银行旁边）回答的是地点，所以用 Where；② 答语 By bike（骑自行车）回答的是交通方式，所以用 How（怎样）。",
        sec="wh-question",
        key_point="where 问地点与 how 问方式",
        difficulty=2,
    ),
    q_text(
        "errorCorrection",
        "改错：Where you are from?（你来自哪里？be from 表示“来自”）写出正确的英文问句。",
        ["Where are you from?"],
        "特殊疑问句语序是“疑问词 + 一般疑问句语序”。句中动词是 be 动词 are，构成一般疑问句要把 are 提到主语 you 前面：Where are you from? 不能按中文语序写 you are。",
        sec="wh-question",
        key_point="特殊疑问词后倒装语序",
        difficulty=2,
    ),

    # 5. 祈使 (imperative): 2 items
    q_text(
        "sentenceTransform",
        "句型转换：把祈使句 Turn on the light.（把灯打开，turn on 打开[灯/电器]，light 灯）改成否定祈使句（写出完整英文句子）。",
        ["Don't turn on the light."],
        "祈使句的否定直接在句首加 Don't，后面的动词短语保持原形 Turn on 的小写形式 turn on：Don't turn on the light.。",
        sec="imperative",
        key=True,
        key_point="祈使句否定 Don't + 动词原形",
        difficulty=2,
    ),
    q_choice(
        "晚上十一点了，你想提醒室友小声一点（别大声说话），选出语法正确的一句（speak 说话，loudly 大声地）：",
        [
            "Don't to speak loudly.",
            "Don't speak loudly.",
            "Doesn't speak loudly.",
            "Not speaking loudly.",
        ],
        1,
        "祈使句否定结构是 Don't + 动词原形，所以写 Don't speak loudly.。A 在 Don't 后多加了 to；C 错用第三人称 doesn't 开头；D 用 Not 加 -ing 形式都不是祈使句否定结构。",
        sec="imperative",
        key_point="Don't 后接动词原形不加 to",
        difficulty=1,
    ),

    # 6. 感叹 (exclamation): 2 items
    q_text(
        "sentenceTransform",
        "句型转换：把 The soup is delicious.（这汤真美味，soup 汤、delicious 美味的）改写成 How 开头的感叹句（保留主语和 is，句末用感叹号）。",
        ["How delicious the soup is!"],
        "How 感叹句结构为 How + 形容词/副词 + 主语 + 谓语。把形容词 delicious 提到 How 后面，然后保留正常主谓顺序 the soup is（不要倒装成 is the soup）：How delicious the soup is!",
        sec="exclamation",
        key_point="How + 形容词 + 主谓感叹结构",
        difficulty=2,
    ),
    q_text(
        "errorCorrection",
        "改错：How a nice day it is!（多么美好的一天啊！day 是可数名词单数）写出用 What 开头的正确感叹句（带不带后面的 it is 都可以）。",
        ["What a nice day it is!", "What a nice day!"],
        "感叹的中心词是名词短语 nice day（day 是可数名词单数，前面有辅音开头的 nice，冠词用 a），要用 What 引导：What a nice day (it is)!。How 后面不能直接接 a + 名词，所以把 How a 改成 What a。",
        sec="exclamation",
        key_point="What a + 可数单数感叹句",
        wrong={
            "How nice a day it is!": "这句虽属特殊书面语序，但题目指定用 What 开头改写；按本关规则写 What a nice day (it is)!。",
        },
        difficulty=2,
    ),

    # 7. there be (there-be): 3 items
    q_text(
        "errorCorrection",
        "改错（注意 there be 的就近原则）：There is two chairs and a desk in the room.（房间里有两把椅子和一张书桌）写出正确的完整句子。",
        ["There are two chairs and a desk in the room."],
        "there be 遵循就近原则：be 动词看紧跟在它后面的第一个名词短语 two chairs（两把椅子，复数），所以要用 are 不用 is：There are two chairs and a desk in the room.。",
        sec="there-be",
        key_point="there be 就近原则用 are",
        wrong={
            "There is a chair and two desks in the room.": "这句语法本身通顺，但你改变了原句“两把椅子、一张桌子”的数量信息；保持原意只需把 is 改成 are。",
        },
        difficulty=2,
    ),
    q_text(
        "sentenceTransform",
        "句型转换：把句子 There are some flowers in the garden.（花园里有一些花，flower 花）改成一般疑问句，并把 some 改成 any（写出完整英文问句）。",
        ["Are there any flowers in the garden?"],
        "there be 句型变一般疑问句把 be 动词 are 提到 there 前面（Are there...），同时疑问句里的“一些”把 some 换成 any，后面的复数名词 flowers 保持不变。",
        sec="there-be",
        key=True,
        key_point="Are there any... 疑问转换",
        difficulty=2,
    ),
    q_choice(
        "选出正确表达“桌上有一杯茶”的英文句子（tea 茶不可数，a cup of tea 一杯茶）：",
        [
            "There have a cup of tea on the table.",
            "There is a cup of tea on the table.",
            "There are a cup of tea on the table.",
            "It has a cup of tea on the table.",
        ],
        1,
        "表示“某处有某物”要用 there be 句型，绝不能用 There have（A 错误）。紧跟 be 后面的主语是 a cup of tea（一杯茶，按量词单数 cup 视为单数），be 用 is，所以选 B。C 的 are 复数不对，D 把 there be 错换成了 It has。",
        sec="there-be",
        key_point="禁止 There have，a cup of 单数用 is",
        difficulty=2,
    ),
]
