"""G06 句子成分：定语、状语、补语。"""
from .schema import make_section, q_choice, q_multi, q_tf, q_text, q_order, q_free

G06_SEC_5_7 = [
    make_section(
        "G06", "定语", "attributive", "定语：贴着名词问“哪个、什么样的”", order=5,
        objective="学完能找出修饰名词的定语（前置形容词、名词修饰语及后置介词短语），并划清定语修饰范围。",
        explanation="定语是专门给名词“画像”的成分，回答“哪个、什么样的、谁的”。如果名词是一杯白开水平白的基础款，定语就是给它加的标签。最常见的是前置定语：形容词放在名词前面，如 a useful tool（一个有用的工具）、the red bag（红色的包），标签紧贴名词。还有后置定语：介词短语常放在名词后面继续说明是哪个，比如 the book on the desk（书桌上的那本书），the book 是中心名词，on the desk 整段都是定语。物主词（my、her）和冠词限定范围，而形容词短语、介词短语在修饰名词时都属于定语。判定时别脱离它服务的名词单看位置。",
        why="定语漏看会把“修好了哪台服务器”理解错；写句子时定语乱放还会让母语者看不懂你修饰的是谁。",
        scenarios=["工单里准确指明是哪台设备，如 the server in Room 302（302 房间的那台服务器）。", "购物或点餐时描述具体物品特征，如 a small cup of coffee with milk。"],
        rules=[
            "定语永远为名词服务：先圈名词，再问“哪一个/什么样的/谁的”，修饰它的部分就是定语。",
            "形容词、名词修饰语多放名词前；介词短语（如 on the desk、in a blue coat）作定语多放名词后。",
            "后置介词短语要连同介词一起打包判断，不要只把名词后的一个词算定语。",
        ],
        examples=[
            ("She bought a useful dictionary.", "她买了一本有用的词典。", "形容词 useful 前置修饰名词 dictionary，作定语。"),
            ("The book on the desk is mine.", "书桌上的那本书是我的。", "介词短语 on the desk 后置修饰 The book，说明是哪本书。"),
            ("I like this coffee shop near my home.", "我喜欢我家附近的这家咖啡店。", "near my home 是介词短语作后置定语，修饰 this coffee shop。"),
        ],
        contrasts=[
            ("I need a cup on the table coffee.", "I need the coffee in the cup on the table.", "介词短语不能散着塞在名词中间，要用 in/on 短语整体放到被修饰名词后。"),
            ("She has a car red.", "She has a red car.", "单个普通形容词作定语通常放在名词前面，而不是像部分其他语言那样放在后面。"),
        ],
        mistakes=[
            ("后置定语只取介词后的名词", "on the desk 里 desk 是介词宾语，整个 on the desk 一起修饰 book，拆开就改变了成分含义。", "看到名词后紧跟介词 in/on/near，把介词短语整体圈出"),
            ("把定语和表语混淆", "名词前的 red 直接修饰名词是定语；The apple is red 里的 red 跟在 is 后说明状态才是表语。", "看位置：名词前多为定语，系动词后多为表语"),
        ],
        summary="口诀：定语就像小标签，哪个怎样贴名词；形前介后最常见，整体打包别漏词。",
        review_tip="找 5 个身边物品用英文写出“形容词+名词”和“名词+介词短语”各 5 组，复习前置与后置位置。",
        avoid_default="先锁定被修饰的名词，判断修饰语是在名词前还是介词短语后置修饰。",
        practice=[
            q_text("constituentAnalysis", "句子「The useful app saves me time.」中，【useful】是什么句子成分？（填中文：主语/谓语/宾语/表语/定语/状语/补语）", ["定语"], "useful 放在名词 app 前面，回答“什么样的应用”，修饰名词 app，所以是定语。", key_point="前置形容词定语"),
            q_text("constituentAnalysis", "句子「The book on the desk is mine.」中，【on the desk】是什么句子成分？（填中文：主语/谓语/宾语/表语/定语/状语/补语）", ["定语"], "on the desk 紧跟在名词 The book 后，说明“哪本书”（桌上的那本），是介词短语作后置定语；这里整体框出避免与状语混淆。", key_point="介词短语作后置定语"),
            q_choice("在短语 a small wooden box 中，修饰名词 box 的形容词有哪些？", ["a", "small 和 wooden", "box", "small wooden box 整组"], 1, "small（小的）和 wooden（木制的）都是形容词，修饰名词 box；a 是冠词，box 是被修饰的中心名词。", key_point="多个形容词修饰名词"),
            q_multi("（多选）在句子 The tall girl with glasses is my sister. 中，哪些部分在修饰名词 girl（起定语作用）？", ["tall", "with glasses", "girl", "is"], [0, 1], "tall 是名词前的形容词定语，with glasses 是名词后的介词短语后置定语；girl 是被修饰的中心名词，is 是系动词。", key_point="前置与后置定语识别"),
            q_text("posTagging", "指出句子 She wore a blue dress 中单词 blue 的词性（填中文：名词/动词/形容词/副词/介词）", ["形容词"], "blue 表示“蓝色的”，用来修饰名词 dress 作定语，词性是形容词；注意它在此处的成分叫定语，词性叫形容词。", key_point="形容词词性与定语成分区分"),
            q_order("按中文意思排列英文词块：我买了那本关于旅行的书。", "I bought the book about travel.", "the book 是宾语中心名词，about travel 是介词短语后置定语紧跟其后，不能把 about travel 放到 bought 和 the 中间。", key_point="后置定语紧跟名词"),
            q_text("errorCorrection", "改错：句子 He lives in a house big near the river. 中单个形容词位置不当，请写出把 big 放回正确位置后的完整英文句子。", "He lives in a big house near the river.", "单个形容词 big 应放在名词 house 前面；near the river 是介词短语作后置定语保留在 house 后。", key_point="形容词前置与介词短语后置"),
            q_tf("在 the window of my bedroom 中，of my bedroom 修饰前面的名词 window，属于后置定语。", True, "of my bedroom 是介词短语，说明“卧室的窗户”，整体放在名词 window 后作定语。", key_point="of 短语作后置定语"),
        ],
        transfer=[
            q_text("constituentAnalysis", "句子「We visited an ancient temple in the mountains.」中，【ancient】是什么句子成分？（填中文：主语/谓语/宾语/表语/定语/状语/补语）", ["定语"], "ancient（古老的）是形容词，位于名词 temple 前修饰它，回答“什么样的寺庙”，是定语。", key_point="形容词修饰名词"),
            q_choice("在句子 The woman in the red coat is our manager. 中，哪部分说明“穿红外套的那位女士”（定语）？", ["The woman", "in the red coat", "is our manager", "woman in"], 1, "in the red coat 是介词短语后置定语，修饰 The woman；若问状语，本句核心句是 The woman is our manager，已经完整。", key_point="名词后介词短语作定语"),
            q_text("fillBlank", "用英文形容词“安静的”填空，修饰名词 room：We need a ____ room.（填一个单词）", "quiet", "quiet 是形容词“安静的”，填在冠词 a 和名词 room 之间作前置定语，符合英文语序。", template="We need a ____ room.", key_point="形容词填在名词前"),
            q_free("用“形容词 + 名词 + 介词短语”写一个英文名词短语，描述“我朋友送的一本有趣的书”（可写 a/an 开头，不必写完整句）。", "an interesting book from my friend", ["包含形容词（如 interesting）且放在名词 book 前面", "包含介词短语（如 from my friend）且放在名词 book 后面", "整体围绕名词 book，定语修饰关系清楚"], "把有趣的书写成 interesting book，把来源“来自朋友”写成 from my friend 放在 book 后，就是漂亮的双层定语。", key_point="组合前置和后置定语"),
        ],
    ),

    make_section(
        "G06", "状语", "adverbial", "状语：说明动作或全句“何时、何地、怎样、为何”", order=6,
        objective="学完能识别时间、地点、方式、原因状语，用多选找全句中多个状语，并掌握常见位置。",
        explanation="如果说主谓宾搭起了骨架，状语就是给动作或整句话补充背景的“滤镜和参数”。它回答四类问题：何时（时间：yesterday、at eight）、何地（地点：in the park、at home）、怎样（方式/程度：carefully、very quietly）、为什么（原因：because of the rain）。状语可修饰一个动词（He speaks slowly 说明说得慢），也可以修饰全句（Luckily, we caught the train 幸运地是整件事的评价）。位置比定语灵活：频度副词（always、often）常放实义动词前，如 She always arrives early；方式副词常放动词或宾语后，如 He speaks English well；时间和地点短语常放句尾，顺序通常是先地点后时间（in Beijing yesterday），也可以把时间提前到句首加逗号。",
        why="说话办事时“在哪里、什么时候、做得怎么样”往往正是关键信息；漏判状语还可能误把它当成宾语。",
        scenarios=["约会议时把时间地点状语写清楚：We meet at 9 a.m. in Room 502.", "描述故障发生时的情况：The app crashed suddenly after the update."],
        rules=[
            "对修饰语问四个问题：何时、何地、怎样、为什么？答得上来的词或短语通常就是状语。",
            "频度副词（always/often/never）一般放在实义动词前、be 动词后；时间地点短语多放句尾（先地点后时间）。",
            "找出所有状语时按“词或短语”逐个圈，不要把宾语名词错划进来。",
        ],
        examples=[
            ("We worked quietly in the lab yesterday.", "昨天我们在实验室里安静地工作。", "quietly 是方式状语，in the lab 是地点状语，yesterday 是时间状语。"),
            ("She never eats breakfast at home.", "她从不在家吃早饭。", "never 是频度状语，放在实义动词 eats 前；at home 是地点状语。"),
            ("Because of the heavy rain, the match was cancelled.", "因为大雨，比赛被取消了。", "Because of the heavy rain 说明原因，是原因状语。"),
        ],
        contrasts=[
            ("She goes always to work by bus.", "She always goes to work by bus.", "频度副词 always 放在实义动词 goes 前面最自然，不能插在 goes 与 to work 中间割裂结构。"),
            ("He speaks English very good.", "He speaks English very well.", "修饰动词 speak 要用副词 well，不能用形容词 good 来修饰“说得怎样”。"),
        ],
        mistakes=[
            ("把句尾状语当宾语", "in the garden 或 every day 回答地点或时间，不是动作对象，不能当宾语。", "句尾短语先问“在何地/何时/怎样”，答得上就是状语"),
            ("方式表达误用形容词修饰动词", "中文说“跑得很快”，英文 run 是动词，需要用副词 quickly/fast 修饰。", "修饰动词时优先用 -ly 副词或 well/fast 等副词"),
        ],
        summary="口诀：状语回答四件事，何时何地怎样因；频动之前实后尾，时间地点常殿后。",
        review_tip="拿本关任意 3 个句子，用彩笔分别标出时间、地点、方式状语，再练习把时间词移到句首。",
        avoid_default="用“何时/何地/怎样/为什么”检验修饰语，并核对副词与形容词的位置。",
        practice=[
            q_text("constituentAnalysis", "句子「We worked in the lab yesterday.」中，【in the lab】是什么句子成分？（填中文：主语/谓语/宾语/表语/定语/状语/补语）", ["状语"], "in the lab 说明“在哪里工作”，回答地点问题，是地点状语；它修饰动作 worked 而不是名词。", key_point="地点状语"),
            q_text("constituentAnalysis", "句子「The children played happily in the yard.」中，【happily】是什么句子成分？（填中文：主语/谓语/宾语/表语/定语/状语/补语）", ["状语"], "happily（开心地）说明动作 played 的方式，回答“怎样玩”，是方式状语，修饰动词而非名词。", key_point="方式状语修饰动词"),
            q_multi("（多选）句子 Yesterday we finished the report quietly at home. 中，哪些部分属于状语？", ["Yesterday（时间）", "quietly（方式）", "at home（地点）", "the report（宾语）"], [0, 1, 2], "Yesterday 表时间，quietly 表方式，at home 表地点，三者都是状语；the report 是 finished 的宾语，必须排除。", key_point="多选找出句中所有状语"),
            q_choice("下面哪句中的副词位置符合英文习惯？", ["She drinks coffee always in the morning.", "She always drinks coffee in the morning.", "Always she drinks in coffee the morning.", "She drinks always coffee every morning."], 1, "频度副词 always 放在实义动词 drinks 前最符合习惯；A、D 把 always 插在动词与宾语 coffee 之间，C 把 coffee 与介词 in 拆散，都不符合常规语序。", key_point="频度副词位置"),
            q_order("按中文意思排列英文词块：他们上周在北京举行了会议。", "They held the meeting in Beijing last week.", "地点状语 in Beijing 在前、时间状语 last week 在后放句尾是常见英文顺序，符合“先地点后时间”。", extra=["Last week they held the meeting in Beijing", "They held the meeting last week in Beijing"], key_point="地点与时间状语顺序"),
            q_text("posTagging", "指出句子 Please drive carefully 中单词 carefully 的词性（填中文：形容词/副词/名词/动词/介词）", ["副词"], "carefully 以 -ly 结尾，表示“小心地”，修饰动词 drive，词性是副词；它在句中作方式状语。", key_point="方式副词词性"),
            q_tf("在句子 In 2026, many people work from home. 中，In 2026 是时间状语，放在句首修饰全句的时间背景。", True, "In 2026 回答何时，提前到句首作时间状语并用逗号隔开完全正确，主语仍是 many people。", key_point="句首时间状语"),
            q_text("errorCorrection", "改错：句子 He runs very quick. 中修饰动词 runs 的词用错了词性，请写出改正后的完整英文句子。", "He runs very fast. / He runs very quickly.", "runs 是实义动词“跑”，修饰动作方式要用副词 fast 或 quickly，不能用形容词 quick 直接修饰动词。".split(" / "), key_point="动词后接方式副词"),
        ],
        transfer=[
            q_text("constituentAnalysis", "句子「Because of the storm, the flight was delayed.」中，【Because of the storm】是什么句子成分？（填中文：主语/谓语/宾语/表语/定语/状语/补语）", ["状语"], "Because of the storm 回答“为什么延误”，说明整个句子的原因，是原因状语。", key_point="原因状语"),
            q_multi("（多选）在句子 After lunch my uncle reads newspapers slowly on the balcony every day. 中，哪些是状语？", ["After lunch", "slowly", "on the balcony", "every day"], [0, 1, 2, 3], "After lunch 表时间，slowly 表方式，on the balcony 表地点，every day 表频率/时间，四个都是状语；本句宾语是 newspapers（不在选项内）。", key_point="一句多状语全部识别"),
            q_text("sentenceTransform", "把句子 They play basketball on Sundays. 在句首加上 Often 并调整语序（保持意思“他们经常在周日打篮球”），写出完整英文句子。", ["Often they play basketball on Sundays.", "Often they play basketball on Sunday."], "Often 放句首强调频率，后接主语 They 和动词 play，时间状语 on Sundays 留句尾即可。", key_point="状语前置改写"),
            q_free("写一句英文，包含动作 run/walk、方式副词 quickly/carefully 以及地点短语 in the park 中至少两项，并表达“她每天早上在公园慢跑”。", "She jogs slowly in the park every morning.", ["句中包含主语 She 和谓语 jogs（第三人称单数正确）", "句中包含至少一个明确的方式或时间状语，位置自然", "表达完整且无宾语与状语混用"], "jog 是不及物动词，不需要宾语；in the park（地点）和 every morning（时间）作状语放句尾很稳妥。", key_point="造带多个状语的句子"),
        ],
    ),

    make_section(
        "G06", "补语", "complement", "补语（宾语补足语）：补充说明宾语“成了什么/怎么样了”", order=7,
        objective="学完能理解并找出宾语补足语（名词、形容词或动词原形），用“宾语+be+补语”法区分宾语与补语。",
        explanation="补语是“补全意思、缺了它句子就不完整”的成分。本关把重点放在最常见的宾语补足语（简称宾补）上：它紧跟在宾语后面，补充说明这个宾语变成了什么、叫什么名字或处于什么状态。例如 We call him Tom（我们叫他汤姆）：him 是被称呼的人（宾语），Tom 补充说明 him 的名字，所以 Tom 是补语。又如 The news made us happy：us 是宾语，happy 补充说明 us 变得开心，是补语。这里讲一个金标准检验法：在“宾语”和“补语”之间心里加个 is/are（变成“宾语是……”）——We call him Tom 变成 He is Tom，通顺且意思一致，就是宾补。对比 She gave me a book：me 和 a book 是两个人（“我”和“一本书”），不能说 I am a book，所以那是两个宾语（双宾语，G07 细讲）。另外像 Let me try 里，me 后接动词原形 try 也叫宾语补足语（说明宾语做的动作）。补充说明口径：有些教材把表语称为主语补足语，本课程把“表语”和“补语（宾补）”分开标注，考试填空按本课口径作答。",
        why="宾补让 make/call/let/see 这类句子的意思完整落地；漏掉补语，只说 The news made us 或 We call him 就会让人一头雾水。",
        scenarios=["表达感受变化：The good result made everyone excited.（结果让大家兴奋）。", "称呼、命名或安排事项：We named our dog Lucky.（我们把狗取名为 Lucky）。"],
        rules=[
            "宾补紧跟在宾语后，回答“宾语变成了什么/叫什么/怎么样/做什么”，常由名词、形容词或动词原形充当。",
            "名词或形容词宾补可用“在宾语和补语之间加 be（变成 A 是 B）”检验；意思成立即为宾补而非第二个宾语。",
            "本课成分填空口径：表语归“表语”，宾语后的补充说明成分归“补语”，两者不混填。",
        ],
        examples=[
            ("We call him Tom.", "我们叫他汤姆。", "him 是宾语，Tom 是名词作宾语补足语（He is Tom 成立）。"),
            ("The news made us happy.", "这个消息让我们很开心。", "us 是宾语，形容词 happy 作宾补说明 us 的状态（We are happy）。"),
            ("Let me go first.", "让我先走。", "me 是 let 的宾语，动词原形短语 go first 补充说明 me 做的动作。"),
        ],
        contrasts=[
            ("The news made us.", "The news made us happy.", "make 表示“使某人怎样”时，后面只有宾语 us 意思不完整，必须补出 happy 这样的宾补。"),
            ("The news made happily us.", "The news made us happy.", "宾补 happy 要放在宾语 us 后面，不能插在动词和宾语中间，也不能用副词 happily 描述状态。"),
        ],
        mistakes=[
            ("把补语当成第二个宾语", "补语与宾语指同一个人或物（或描述其状态），不是另一个独立接收对象。", "试着在两者间加“是/变得”，能通顺就是补语"),
            ("make/let 后误加 to 不定式", "make 和 let 表示使役时，宾补用不带 to 的动词原形（make me laugh，let him go）。", "背口诀：make/let 宾语后接光杆动词原形"),
        ],
        summary="口诀：宾语后面再补刀，说明名字和状态；中间加个“是”试试，通顺就是宾补在。",
        review_tip="复习时把 We call him Tom 和 The news made us happy 各口头改写成“宾语+be+补语”，体会补语含义。",
        avoid_default="先确认【】里的成分在宾语后面，再用“宾语是……”检验它是不是补充说明宾语。",
        practice=[
            q_text("constituentAnalysis", "句子「We call him Tom.」中，【Tom】是什么句子成分？（填中文：主语/谓语/宾语/表语/定语/状语/补语）", ["补语"], "him 是宾语，Tom 紧跟宾语后补充说明“他叫什么名字/他是谁”（He is Tom），所以是宾语补足语（补语）。", key_point="名词作宾补"),
            q_text("constituentAnalysis", "句子「The news made us happy.」中，【happy】是什么句子成分？（填中文：主语/谓语/宾语/表语/定语/状语/补语）", ["补语"], "us 是宾语，happy 补充说明宾语的状态（We are happy），是形容词作宾补；不在系动词后直接说明主语，所以不叫表语。", key_point="形容词作宾补"),
            q_choice("在句子 The joke made everyone laugh. 中，laugh 是什么成分？", ["宾语", "补语（补充说明宾语 everyone 做的动作）", "主语", "定语"], 1, "make + 宾语 everyone + 动词原形 laugh，laugh 说明宾语做了“笑”这个动作，是动词原形作宾补。", key_point="动词原形作宾补"),
            q_multi("（多选）下列哪些句子含有宾语补足语？", ["We elected her captain.", "The music kept us awake.", "She gave me a pen.", "They call the cat Mimi."], [0, 1, 3], "captain（她成为队长）和 Mimi（猫的名字）、awake（让我们保持清醒）都在补充说明宾语；She gave me a pen 里 me 和 a pen 是双宾语。", key_point="识别宾补句型"),
            q_text("posTagging", "指出句子 The news made us happy 中单词 happy 的词性（填中文：形容词/副词/名词/动词/介词）", ["形容词"], "happy 意为“开心的”，词性是形容词，在这里跟在宾语 us 后作宾语补足语（成分与词性要分清）。", key_point="宾补的词性与成分"),
            q_order("按中文意思排列英文词块：我们都叫他老王。（用 We call him Lao Wang.）", "We call him Lao Wang.", "him 是宾语，名字 Lao Wang 紧跟在宾语后作宾补，顺序为主语 + call + 宾语 + 宾补。", key_point="宾补紧跟宾语"),
            q_text("errorCorrection", "改错：句子 Let me to open the window. 多写了介词，请写出删去多余 to 后的完整英文句子。", "Let me open the window.", "let 后接宾语 me，再接不带 to 的动词原形 open 作宾语补足语；让某人做某事是 let sb. do，不加 to。", key_point="let 后接动词原形宾补"),
            q_tf("在 We found the room empty. 中，empty 补充说明宾语 the room 的状态（The room is empty），所以 empty 是补语。", True, "在“宾语 the room”和“empty”之间加 is 得到 The room is empty，通顺且描述宾语状态，故 empty 是宾补。", key_point="用加 be 法检验宾补"),
        ],
        transfer=[
            q_text("constituentAnalysis", "句子「They painted the wall white.」中，【white】是什么句子成分？（填中文：主语/谓语/宾语/表语/定语/状语/补语）", ["补语"], "the wall 是宾语，white 说明墙被刷后的样子（The wall is white），作宾语补足语。", key_point="颜色/状态形容词作宾补"),
            q_choice("在 We named our new puppy Lucky. 中，哪个是宾语，哪个是宾补？", ["We 是宾语，Lucky 是宾补", "our new puppy 是宾语，Lucky 是宾补", "named 是宾语，Lucky 是补语", "our new puppy 和 Lucky 都是主语"], 1, "被命名的是 our new puppy（宾语），它的新名字 Lucky 补充说明这个宾语（The puppy is Lucky），作宾补。", key_point="命名句中的宾补"),
            q_text("sentenceTransform", "用宾语补足语结构把中文写成英文：“这个消息让我们很兴奋”（消息用 The news，兴奋用 excited，宾语用 us）。", "The news made us excited.", "主语 The news + 谓语 made + 宾语 us + 形容词宾补 excited，说明“我们变得兴奋”。", key_point="写形容词宾补句"),
            q_free("用 make/keep/find + 宾语 + 形容词补语 写一句英文，表达“这份工作让我们很忙”或“我发现这个房间很干净”。", "The job keeps us busy.", ["含宾语（如 us）和跟在宾语后的形容词补语（如 busy/clean）", "谓语用 make/keep/find 这类可接宾补的动词，形式正确", "整句意思通顺，没有把两个不同对象当成宾补"], "busy、clean 是形容词，放在宾语后描述宾语的状态，中间不加 is（加了 is 就变成另一个从句结构了）。", key_point="自由写出宾补句"),
        ],
    ),
]
