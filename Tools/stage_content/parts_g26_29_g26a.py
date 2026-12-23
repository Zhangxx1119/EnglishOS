"""G26 高频短语：动词短语、介词搭配（每文件不超过 5 个小节）。"""
from .schema import make_section, q_choice, q_multi, q_tf, q_text, q_order


G26_A = [
    make_section(
        "G26", "动词短语", "verb-phrases", "动词短语：可拆与不可分，代词放中间", order=1,
        objective="学完能把 turn on、look up、look after、look for 当成整体动作记意思，分清可拆与不可分，并把 it 等代词放在可拆短语的中间。",
        explanation="英语里很多动词后面跟一个小词（up、on、after、for 等），合在一起变成一个新意思，这叫短语动词（动词短语），最好整块记，不要逐字翻译。比如 turn on 不是“转在上面”，而是“打开”；look up 是“查阅”；look after 是“照顾”；look for 是“寻找”。这一节只解决一个难点：宾语放哪儿。可拆短语（如 turn on、look up）接名词时放后面或中间都行：turn on the light 或 turn the light on；但宾语是 it、them 这类代词时，代词必须放中间，只能说 turn it on、look it up，不能说 turn on it。不可分短语（如 look after、look for）任何时候都不能把宾语插进动词和小品词中间，只能说 look after the kids、look for my keys。刚开始不用背整张分类表，先把这五个高频短语整块练熟。",
        why="把代词放错位置（如 turn on it）会让母语者立刻觉得句子别扭；把 look after（照顾）和 look for（寻找）混用则会直接改变消息的意思。",
        scenarios=["同事请你顺手关灯或开机时，用 Could you turn it off? 指代刚才说过的设备。", "忘记密码或生词含义时写 I'll look it up，表示“我去查一下”。", "出差前请同事照看工位植物：Could you look after my plants?"],
        rules=[
            "短语动词先整块记意思：turn on 打开、look up 查阅、look after 照顾、look for 寻找，不要逐字硬译。",
            "可拆短语（turn on、look up）的名词宾语可放后面或中间，但代词宾语（it、them）必须放中间。",
            "不可分短语（look after、look for）的宾语一律跟在整块后面，不能插进中间。",
        ],
        examples=[
            ("Turn on the light, please. / Turn the light on, please.", "请把灯打开。（名词宾语两种位置都对）", "可拆短语接名词时，on the light 和 the light on 都可以。"),
            ("This word is new to me. I will look it up.", "这个词我很陌生，我去查一下。", "it 指代这个词，代词宾语必须放在 look 和 up 中间。"),
            ("She looks after her little brother on weekends.", "她周末照顾她弟弟。", "look after 不可分，after 后面直接接宾语。"),
            ("We are looking for my keys near the door.", "我们在门附近找我的钥匙。", "look for 是寻找，不能把 my keys 放到 looking 和 for 中间。"),
        ],
        contrasts=[
            ("Please turn on it.", "Please turn it on.", "宾语 it 是代词，放在可拆短语中间才对，turn on it 是典型错误。"),
            ("She is looking my keys for.", "She is looking for my keys.", "look for 不可分，宾语 my keys 不能拆到 look 和 for 中间。"),
            ("I will look after this new word in the dictionary.", "I will look up this new word in the dictionary.", "look after 是照顾，查单词要用 look up，不能因为后面跟了名词就混用意思。"),
        ],
        mistakes=[
            ("代词放后面：turn on it、look up it", "英语可拆短语动词遇到代词宾语时必须把代词夹在动词和小品词之间。", "看到宾语是 it/them，立刻默念“代词放中间”"),
            ("拆开不可分短语：look kids after", "look after 是固定不可分组合，after 必须紧跟在 look 后面再接宾语。", "把 look after、look for 当作一个完整动词整体搬运"),
        ],
        summary="口诀：短语整块记意思；代词宾语塞中间，名词宾语两边行；after、for 不可拆，宾语跟在整块后。",
        review_tip="把 turn on the light / turn it on 和 look for my keys 各写一遍并盖住半边自测代词位置，重点回看错了哪一次。",
        prerequisite="建议先掌握 G06 句子成分中的宾语概念和 G09 常见动词的基本用法。",
        avoid_default="先判断短语是否可拆，再看宾语是不是 it/them 这类代词，代词永远放中间。",
        practice=[
            q_choice("短语动词 turn off the monitor 最可能是什么意思？", ["打开显示器", "关闭显示器", "搬动显示器", "修理显示器"], 1, "turn on 是打开，turn off 是关闭；monitor 是显示器，所以 turn off the monitor 是关掉显示器，不是打开或搬动。", key_point="短语动词整体词义", hint="先回忆 turn on（打开），反方向的动作就是关闭。"),
            q_text("spelling", "请写出完整的英文小品词拼写：表示“照顾、照看”的短语是 look ____（小提示：四个字母后面是 er，共五个字母）。", ["after"], "表示照顾的小品词是 after，look after 合起来是照看、照顾；不要和表示“寻找”的 for（三个字母）混淆。", key_point="小品词拼写 after", template="look ____", hint="这个单词也是“在……之后”的意思。"),
            q_choice("把句子 Turn off the computer, please. 中的 the computer 换成代词 it，正确写法是哪一个？", ["Please turn off it.", "Please turn it off.", "Please it turn off.", "Please off turn it."], 1, "turn off 是可拆短语，代词宾语 it 必须放在 turn 和 off 中间，即 turn it off；turn off it 把代词放到了后面。", key_point="代词宾语放在短语动词中间", hint="代词 it 不能跟在 off 后面，要插到动词和小品词之间。"),
            q_multi("（多选）下面哪些句子能正确表达“把灯打开”（lamp 指灯）？", ["Turn on the lamp, please.", "Turn the lamp on, please.", "Turn on it, please.", "Turn it on, please."], [0, 1, 3], "可拆短语 turn on 的名词宾语 the lamp 放后面或中间都正确；宾语是代词 it 时必须放中间，所以 Turn on it 错，Turn it on 对。", key_point="可拆短语的名词与代词位置", hint="两个含名词 lamp 的位置可以检查，再用“代词放中间”筛 it 的两句。"),
            q_multi("（多选）下列哪些短语属于不可分短语（宾语不能插进动词和后面的小词中间）？", ["look after（照顾）", "look for（寻找）", "turn on（打开）", "look up（查阅）"], [0, 1], "look after 和 look for 是不可分短语，宾语直接跟在整块后面；turn on 和 look up 是可拆短语，允许 turn the light on。", key_point="可拆与不可分初识", hint="回忆“照顾”和“寻找”这两个短语能不能把宾语拆开。"),
            q_text("fillBlank", "填空：这个缩写词我不认识，我去查一下。补全 look up 的小品词位置。 英文句子：I don't know this abbreviation. I will look it ____.", "up", "look up 表示查阅，宾语是代词 it 时放在中间，即 look it up，所以横线在 it 后面填 up；不要写成 look up it。", template="I don't know this abbreviation. I will look it ____.", key_point="look up 查阅与代词位置", wrong={"on": "look on 不是查阅，查单词固定用 look up，即 look it up。"}),
            q_order("按中文意思排列英文词块：请把投影仪打开。（用 turn on，名词宾语 the projector）", "Turn on the projector, please.", "turn on 是打开电器，名词宾语 the projector 可以直接跟在 on 后面；用逗号隔开 please 或把 please 放句尾都很自然。", extra=["Turn the projector on, please."], key_point="可拆短语名词宾语位置", hint="先排 Turn on，再放 the projector，最后放礼貌词 please。"),
            q_text("errorCorrection", "改错：下面句子代词位置错了，请写出改正后的完整英文句子。Can you look up it in the dictionary?", ["Can you look it up in the dictionary?"], "look up 是可拆短语，代词 it 必须放在 look 和 up 中间，变成 look it up；look up it 是典型中式语序。", key_point="代词宾语放中间改错", wrong={"Can you look up it in the dictionary": "原句保留了 look up it 的错误语序，应改为 look it up。"}, rules=[(r"\bup\s+it\b", "look up 接代词时要把 it 移到 up 前面：look it up。")]),
        ],
        transfer=[
            q_choice("同事出门前对你说：Could you look after my desk plants this week? 他想请你做什么？", ["帮他给植物拍照", "这周帮他照看桌上的绿植", "帮他把绿植搬走扔掉", "帮他查找绿植的价格"], 1, "look after 表示照顾、照看，desk plants 是桌上的植物，所以是请对方这周帮忙照看绿植；不是寻找（look for）或查阅（look up）。", key_point="look after 在新情境中的含义", hint="把 look after 当成一个整体动词理解，别逐字翻成“在后面看”。"),
            q_text("fillBlank", '填空：我去前台拿快递，你能帮我看一下包吗？用小品词填空。 英文句子：I am going to the front desk. Could you look ____ my bag for five minutes?', "after", "表示临时帮忙照看物品用 look after，横线填 after；look for 是寻找（你还没去包所在处找），look up 是查阅，都不合句意。", template="I am going to the front desk. Could you look ____ my bag for five minutes?", key_point="look after 照看物品", wrong={"for": "look for 是寻找，句意是包在身边请对方帮忙照看，应该用 look after。"}),
            q_text("errorCorrection", "改错：下面句子把不可分短语拆开了，请写出改正后的完整英文句子。We are looking my passport for everywhere.", ["We are looking for my passport everywhere."], "look for 不可分，宾语 my passport 要放在 for 后面；everywhere 是地点副词放句尾，正确的语序是 looking for my passport everywhere。", key_point="不可分短语不可拆开", wrong={"We are looking my passport for everywhere": "my passport 仍被拆在 looking 和 for 之间，应紧跟 for 后面。"}, rules=[(r"\blooking\s+my\s+\w+\s+for\b", "look for 不能拆开，正确顺序是 looking for + 宾语。")]),
            q_text("translation", "翻译：请把电视关掉。（用 Please 开头，用 turn off，宾语用代词 it 指代电视）", ["Please turn it off.", "Please turn it off now."], "turn off 是可拆短语，代词宾语 it 要放在 turn 和 off 中间，写成 Please turn it off；不能写 Please turn off it。", key_point="用 turn off + 代词造句", wrong={"Please turn off it": "代词 it 必须放在 turn 和 off 中间，改成 turn it off。"}, rules=[(r"\bturn\s+off\s+it\b", "turn off 遇到代词 it 要变成 turn it off。")]),
        ],
    ),

    make_section(
        "G26", "介词搭配", "prepositions", "介词搭配：动词和形容词后面跟哪个小词", order=2,
        objective="学完能正确使用 depend on、listen to、wait for、talk about、belong to、rely on 以及 be good at 等 11 个常见介词搭配。",
        explanation="中文里“听谁、等谁、依赖谁”都不带介词，但英语动词常常要和固定的小介词绑在一起用，换错一个小词意思就变了。最常用的办法是把“动词+介词”当成一个整体块来背：depend on / rely on（依靠）、listen to（听）、wait for（等待）、look for（寻找）、talk about（谈论）、belong to（属于）；形容词后面也有固定介词：be good at（擅长）、be interested in（对……感兴趣）、be responsible for（负责）、be familiar with（熟悉）。注意两个细节：一是介词后面接动词时要用 -ing 形式（be good at coding），二是 listen to 里的 to 和 belong to 里的 to 都是介词，后面接人或事物。记忆时不要抄中文翻译，而是直接背“英文小块+一个例句”。",
        why="介词用错不会完全听不懂，但会让句子听起来很生硬甚至误解，比如把 rely on 写成 rely to，或把 wait for 写成 wait to 都会出错。",
        scenarios=["在周报里写“这次成功依赖于团队配合”：It depends on the team，或“我负责数据部分”：I am responsible for the data.", "会议讨论中插话总结：We are talking about the launch date, 表示正在谈论发布日期。", "在兴趣介绍中写 I am interested in data analysis，说明对什么方向感兴趣。"],
        rules=[
            "把动词和它的介词绑成一块记：depend/rely 后接 on，listen 后接 to，wait 后接 for，talk 后接 about，belong 后接 to。",
            "be 动词短语记固定介词：good 后接 at，interested 后接 in，responsible 后接 for，familiar 后接 with。",
            "介词后面如果接动作，用动词 -ing 形式，例如 good at writing，不写 good at write。",
        ],
        examples=[
            ("This plan depends on your schedule.", "这个计划取决于你的日程安排。", "depend 与 on 固定搭配，宾语 your schedule 紧跟在 on 后面。"),
            ("Could you listen to this recording again?", "你能再听一遍这段录音吗？", "listen 是不及物动词，后面接听的对象必须加介词 to。"),
            ("She is responsible for checking the data.", "她负责检查数据。", "be responsible for 后接名词或动名词 checking。"),
            ("This bag belongs to our manager.", "这个包是我们经理的。", "belong to 表示属于，中间不加冠词以外的多余词，也不拆开。"),
        ],
        contrasts=[
            ("We are waiting the bus at the gate.", "We are waiting for the bus at the gate.", "wait 表示等待某对象时不能直接加宾语，要用 wait for + 对象。"),
            ("He is good in playing chess.", "He is good at playing chess.", "be good at 固定用介词 at，且 at 是介词所以后面用 playing 而不是 play。"),
            ("Are you familiar to this tool?", "Are you familiar with this tool?", "be familiar with 是固定搭配，familiar 不和介词 to 搭配。"),
        ],
        mistakes=[
            ("中文直译漏掉介词：listen me、wait you", "中文动词可直接带宾语，英语 listen 和 wait 后接对象时必须加 to 或 for。", "默念 listen to、wait for，把介词和动词抄在一起记"),
            ("形容词后介词串用：interested on、responsible to", "interest 与 in 搭配，responsible 与 for 搭配，换介词就不符合习惯。", "用形容词+介词整块卡片复习：good at / interested in / responsible for / familiar with"),
        ],
        summary="口诀：depend/rely 跟 on，listen/belong 跟 to；wait 等 for，talk 谈 about；good at、interested in、responsible for、familiar with 整块背。",
        review_tip="隔天用 11 个搭配各造半句英文遮住介词，只看中文把 on、to、for、in、with 填回去。",
        prerequisite="建议先认识常见名词短语，并知道介词后面接名词或动词 -ing 形式。",
        avoid_default="不要把动词和介词分开背，默写时把动词+介词连写成一个整体。",
        practice=[
            q_choice("Our success depends ____ good teamwork. 横线上该填哪个介词？", ["on", "in", "at", "to"], 0, "depend on 是固定搭配，表示取决于、依靠；depend 不和 in、at、to 搭配。注意介词后 teamwork 是名词作宾语。", key_point="depend on 介词搭配", hint="想一想 rely 的同义搭配 rely on。"),
            q_text("fillBlank", '填空：请再听一遍这条语音消息，用正确的介词填空。 英文句子：Please listen ____ this voice message again.', "to", "listen to 表示听……，listen 后不能直接加宾语，必须加介词 to；不要误填 for（wait for 才是等待）。", template="Please listen ____ this voice message again.", key_point="listen to 固定搭配"),
            q_text("spelling", "拼写练习：写出介词，补全短语“负责”——be responsible f____（首字母已给出，请写出完整单词，共四个字母）。", ["for"], "responsible 固定搭配介词 for，拼写为 f-o-r；be responsible for 表示对……负责，不能换成 of 或 to。", key_point="responsible for 拼写与搭配", hint="这个介词也表示“为了”。"),
            q_multi("（多选）下面哪些句子中的介词搭配是正确的？", ["I rely on my teammates.", "She is interested on photography.", "This key belongs to Room 302.", "We talked about the budget."], [0, 2, 3], "rely on（依靠）、belong to（属于）、talk about（谈论）搭配正确；be interested 要和 in 搭配成 be interested in，不能用 on。", key_point="多个高频介词搭配辨析", hint="逐个把动词或形容词连同后面的介词读一遍，哪组读着不顺就是错了。"),
            q_choice("请选择正确的一句来表达“他擅长写代码”：", ["He is good at writing code.", "He is good in write code.", "He is good on writing code.", "He is good to writing code."], 0, "be good at 固定用 at，且 at 是介词后接动词 -ing 形式 writing；其余选项介词错或 at 后用了动词原形 write。", key_point="be good at + doing", hint="先定介词 at，再看 at 后面的动词要变成 -ing。"),
            q_text("fillBlank", "填空：别担心，这个问题我们会负责到底。用介词填空。 英文句子：Don't worry. We are responsible ____ solving this problem.", "for", "be responsible for 是固定搭配表示对……负责，所以横线填 for；responsible 不与 on 或 with 搭配。", template="Don't worry. We are responsible ____ solving this problem.", key_point="be responsible for 搭配", wrong={"to": "responsible 后表示“负责的对象”用 for，不用 to。"}),
            q_text("errorCorrection", "改错：下面句子介词用错了，请写出改正后的完整英文句子。Are you familiar to the new office system?", ["Are you familiar with the new office system?"], "be familiar with 是固定搭配表示熟悉某物；familiar to 通常指某事物为人所熟知（主语是事物），这里主语是人问是否熟悉，要用 with。", key_point="be familiar with 改错", wrong={"Are you familiar to the new office system": "只改了一部分时仍保留 familiar to，需要把 to 换成 with。"}),
            q_order("按中文意思排列英文词块：我们在讨论新产品的发布时间。", "We are talking about the release date of the new product.", "talk about 表示谈论某话题，宾语是 the release date of the new product；of the new product 放在 release date 后面作修饰。", key_point="talk about 词序"),
        ],
        transfer=[
            q_choice("项目经理问进度，你回复：It relies ____ clear requirements.（横线处应选哪项？）", ["to", "on", "for", "in"], 1, "rely on 和 depend on 意思相近都表示依靠、取决于，rely 固定和介词 on 搭配，不能接 to 或 for。", key_point="rely on 迁移运用", hint="rely 和 depend 是近义词，它们后面的介词也一样。"),
            q_text("fillBlank", '填空：请稍等，我在找我的工牌。用介词填空（寻找）。 英文句子：Sorry to keep you waiting. I am looking ____ my badge.', "for", "look for 表示寻找，wait for 也表示等……；句意是正在找工牌，所以 look 后面用 for，不能填 on 或 at。", template="Sorry to keep you waiting. I am looking ____ my badge.", key_point="look for 寻找搭配"),
            q_text("translation", "翻译：我属于设计团队。（用 belong to，团队名写 the design team）", ["I belong to the design team."], "belong to 是固定搭配表示属于，后面直接加所属的组织 the design team；不要漏掉 to，也不要写成 belong in。", key_point="belong to 书面翻译", wrong={"I belong the design team": "belong 是不及物动词，后面漏了介词 to。"}),
            q_text("errorCorrection", "改错：把下面句子里的两处错误改好，写出完整正确的英文句子。We are waiting you and talking about the plan.（提示：只有 wait 后面的介词错了）", ["We are waiting for you and talking about the plan."], "talk about 本来就是对的不用动；错在 wait 后缺介词，等某人要说 wait for you，所以补上 for 即可。", key_point="wait for 综合改错", wrong={"We are waiting to you and talking about the plan": "wait 后表示等待某人的介词是 for，不是 to。"}),
        ],
    ),
]
