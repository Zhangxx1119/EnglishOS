"""G08 be 动词（一）：am、is、are。"""
from .schema import make_section, q_choice, q_multi, q_tf, q_text, q_order, q_free

G08_SEC_1_3 = [
    make_section(
        "G08", "am", "am", "am：只认 I 这一位主角", order=1,
        objective="学完能在主语为 I 的现在时句子中正确使用 am 及其缩写 I'm，并完成否定句和一般疑问句转换。",
        explanation="am 是 be 动词在现在时里非常专一的一员：它只跟第一人称单数 I（我）搭配，构成 I am，意思是“我是……”或“我处于……状态”。I am a student（我是一名学生）、I am tired（我累了）里，am 后面可以接名词或形容词作表语。am 后面不能直接接 he/she/it，也不能接复数 they/we。写缩写时把 am 的 a 省掉，用撇号代替，写作 I'm（注意撇号在 I 和 m 之间，I 永远大写）。把 I am 句改成否定句时，标准写法是 I am not（如 I am not late），也可以把 I am 缩写成 I'm 再加 not：I'm not late。特别提醒：英语标准通用写法里没有“am 的否定缩写 amn't”，千万不要写出 I amn't。把 I am 改成一般疑问句时，把 Am 提到句首、句末改问号即可：Am I right?（中文语境需要确认别人时也可换主语 Are you right?，本题按语法规则讲 Am I 结构）。",
        why="“我……”是日常自我表达使用频率最高的句型之一，一旦把 I am 错写成 I is 或 I amn't，别人第一眼就能看出基础语法漏洞。",
        scenarios=["自我介绍身份或职业：I am an engineer.（我是一名工程师）", "表达自己的状态或位置：I am ready. / I am in the office.（我准备好了/我在办公室）"],
        rules=[
            "am 的唯一固定搭档是主格 I：现在时里表达“我是/我在/我感觉”时写 I am，其他主语都不用 am。",
            "肯定缩写只有 I'm（= I am），撇号代替字母 a；否定句标准写 I am not 或 I'm not，不写 amn't。",
            "I am 变一般疑问句时把 Am 大写移到句首、首字母位置的主语 I 小写跟随其后，如 Am I...?。",
        ],
        examples=[
            ("I am a new member here.", "我是这里的新成员。", "主语 I 配 am，名词短语 a new member 说明身份。"),
            ("I'm ready for the interview.", "我为面试准备好了。", "I'm 是 I am 的标准缩写，ready 是形容词表语。"),
            ("I am not busy right now.", "我现在不忙。", "否定式写 am not 或缩写成 I'm not，不能说 amn't。"),
        ],
        contrasts=[
            ("I amn't late for class.", "I am not late for class.", "标准英语中 am 没有 amn't 这个否定缩写，否定应写 am not 或缩写 I'm not。"),
            ("Am I am a student?", "Am I a student?", "一般疑问句只需把原来的 am 提到句首，后面不能再重复写一个 am。"),
        ],
        mistakes=[
            ("写出 I amn't 或 amn't", "amn't 不是现代标准英语通用的否定缩写形式，正式和日常通用文本都不用。", "把 I am not 或 I'm not 设为固定写法"),
            ("把 am 借给 he 或 they 用", "am 专属于 I，主语换成 He 要用 is，换成 They 要用 are。", "选 be 动词前先盯住主语是不是 I"),
        ],
        summary="口诀：I 的搭档只有 am，肯定缩成 I'm；否定 not 放 am 后，amn't 永远不出现。",
        review_tip="复习时分别写出 I am 的肯定句、否定句（两种写法）和一般疑问句各一个，自己对照检查撇号和 not 的位置。",
        avoid_default="看到主语是 I 就想到 am；写否定句优先检查有没有误用 amn't。",
        practice=[
            q_choice("句子 ____ a graphic designer.（主语是 I，选择正确的 be 动词形式）", ["am", "is", "are", "be"], 0, "主语是第一人称单数 I，一般现在时里只搭配 am；is 配 he/she/it，are 配 you/we/they。", key_point="I 搭配 am"),
            q_text("fillBlank", "填空：My name is Chen. I ____ from Hangzhou.（用 am 的正确形式填空）", "am", "第二句主语是 I，表达“我来自杭州”的状态用 am；I am from... 是常见表达。", template="My name is Chen. I ____ from Hangzhou.", key_point="I am from 结构"),
            q_text("sentenceTransform", "把句子 I am busy today. 改成否定句，要求用 I'm 的缩写形式（请写出完整英文句子）。", ["I am not busy today.", "I'm not busy today."], "I am 的否定标准写法是 I am not busy today，把 I am 缩成 I'm 就得到 I'm not busy today；不能写 I amn't busy。", key_point="I am 否定句"),
            q_text("sentenceTransform", "把句子 I am in the right room. 改成一般疑问句（主语保持 I，不改成 you，写出完整英文问句）。", "Am I in the right room?", "be 动词 am 提到主语 I 前面，首字母 A 大写、句末改问号：Am I in the right room?", key_point="am 的一般疑问句"),
            q_tf("在英语里，I am not 可以缩写成 I'm not，但不能写成 amn't。", True, "I'm not 是 I am + not 的标准缩写形式；amn't 不是通用标准否定缩写。", key_point="am 的否定缩写规则"),
            q_choice("下面哪个句子的缩写形式写对了？", ["Im ready for work.", "I'am ready for work.", "I'm ready for work.", "I'amn't ready for work."], 2, "I am 的缩写是 I'm，撇号代替 am 中的 a，I 保持大写；A 漏了撇号，B 撇号位置错，D 用了不存在的 amn't 缩写。", key_point="I'm 的正确拼写"),
            q_text("errorCorrection", "改错：句子 I is very tired today. 中 be 动词用错了，请写出改正后的完整英文句子。", "I am very tired today.", "主语 I 的现在时 be 动词必须用 am，不能用第三人称单数的 is；tired 作形容词表语不变。", key_point="I 后不能用 is"),
            q_order("按中文意思排列英文词块：我现在准备好了。（用 I am 的缩写形式）", "I'm ready now.", "I'm 是 I am 的缩写，放在句首作主语和系动词组合，形容词 ready 作表语跟在 I'm 后，now 作时间状语放句尾。", key_point="缩写形式语序"),
        ],
        transfer=[
            q_text("fillBlank", "情境填空：初次见面做自我介绍，说“你好，我是 Alex”，补全句子：Hi, ____ Alex.（用 I am 的缩写形式填空）", "I'm", "Hi, I'm Alex 是自我介绍常用语，Hi 后面的主语 I 配 am，缩写为 I'm；写全写 I am 也正确。", template="Hi, ____ Alex.", key_point="打招呼中 I'm 的应用"),
            q_choice("下面哪句询问“我坐的位置对吗？”的英文最符合一般疑问句语法规则？", ["Am I in the right seat?", "Is I in the right seat?", "Are I in the right seat?", "I am in the right seat?"], 0, "主语 I 的一般疑问句把 am 提到句首写成 Am I...?；is 和 are 都不能直接跟 I 搭配，D 保持了陈述句语序。", key_point="Am I 一般疑问句迁移"),
            q_text("translation", "把“我不饿，但我很渴”（饿 hungry，渴 thirsty，用 but 连接，句中用缩写 I'm 也可以，写完整两句并列）译成英文。", ["I am not hungry, but I am thirsty.", "I'm not hungry, but I'm thirsty.", "I am not hungry but I am thirsty.", "I'm not hungry but I'm thirsty."], "两个分句主语都是 I，be 动词用 am；否定写 am not 或 I'm not，用 but 连接转折。", key_point="am 肯定与否定连用"),
            q_free("用 I am 或 I'm 写两句话介绍你自己：一句写你的职业或学生身份（名词表语），一句写你今天的心情或状态（形容词表语）。", "I am a designer. I'm quite relaxed today.", ["两句的主语都是 I，be 动词都用 am 或缩写 I'm", "一句接名词短语作表语（如 a designer），一句接形容词作表语（如 relaxed）", "句首大写、标点正确，没有出现 amn't"], "名词前别忘了加 a/an（如 a teacher），形容词表语前直接写即可，不需要再加冠词。", key_point="综合使用 I am"),
        ],
    ),

    make_section(
        "G08", "is", "is", "is：第三人称单数、单数名词和不可数名词的搭档", order=2,
        objective="学完能为主语是 he/she/it、单数名词或不可数名词的句子选对 is，并初步区分 is 表状态与 is+doing 的进行结构。",
        explanation="is 是 be 动词里的“单数第三人称专员”：跟 he（他）、she（她）、it（它）搭，也跟单个的人、物、机构（单数名词，如 my sister、this phone、the server）以及不可数名词（如 water、money、information、work）搭。最常见的结构是 is 后面接名词或形容词，说明主语的身份、位置或状态，比如 He is a developer.（他是一名开发者，is 在这里是系动词，像等号）或 The water is cold.（水是凉的）。这里要特别对比一个长得像的句子：He is working. 在这个句子里，is 后面接的是动词的 -ing 形式 working，它俩合起来表示“正在工作”，这里的 is 是构成进行时的助动词，working 才是动作核心（现在进行时规则 G16 会细讲，本关只要会看“is 后接名词/形容词表状态”和“is 后接 doing 表动作正在发生”这两种长相，不展开做题）。把含 is 的肯定句改否定，在 is 后加 not（isn't 是缩写）；改一般疑问句，把 Is 提到句首。",
        why="he/she/it、单数物品和不可数名词几乎占满日常生活描述，is 用错就会让句子听起来到处都是“第三人称错误”。",
        scenarios=["介绍他人或评价设备：She is a designer. / This laptop is fast.", "描述不可数事物的状态：The information is accurate. / Water is important."],
        rules=[
            "主语是 he、she、it，或单个可数名词、不可数名词时，一般现在时的 be 动词用 is。",
            "is 后接名词或形容词时是系动词（如 is a developer / is cold）；is 后接 doing 时是助动词与 doing 一起表动作进行，本关点到为止。",
            "is 的否定写 is not 或缩写 isn't；一般疑问句把 Is 提到句首（如 Is she ready?）。",
        ],
        examples=[
            ("He is a developer.", "他是一名开发者。", "is 后接名词短语 a developer，说明主语 He 的身份，是系动词。"),
            ("The news is exciting.", "这个消息很令人兴奋。", "news 是不可数名词，作主语按单数对待，配 is。"),
            ("She is working in the lab.", "她正在实验室里工作。", "is 后接 doing（working），is working 整体表示正在发生的动作（本关只认识结构，不展开时态规则）。"),
        ],
        contrasts=[
            ("She are my manager.", "She is my manager.", "she 是第三人称单数代词，现在时 be 动词必须用 is，不能用复数 are。"),
            ("The informations is true.", "The information is true.", "information（信息）是不可数名词，不能加 -s 变复数，作主语时 be 动词用单数 is。"),
        ],
        mistakes=[
            ("不可数名词后误用 are", "information、news、water 等不可数名词不能按复数处理，它们作主语时配单数 is。", "把 news/information/water 记进“不可数配 is”清单"),
            ("把 this/these 看反", "this 指“这个”单数用 is，these 指“这些”复数用 are，发音相近但拼写和单复数不同。", "看到 this 就联想 is，看到 these 就联想 are"),
        ],
        summary="口诀：he/she/it 跟 is，单数名、不可数也是它；名词形容表状态，doing 前面是助动。",
        review_tip="列出 5 个不可数名词（water/news/information/money/work）各配一句 is 句，再写 2 句 is doing 辨认句。",
        avoid_default="先判断主语是不是 he/she/it、单数或不可数名词，再检查 is 后面跟的是名词形容词还是 doing。",
        practice=[
            q_choice("句子 He ____ a software developer. 空格处应填什么？", ["am", "is", "are", "be"], 1, "主语 He 是第三人称单数，be 动词用 is；am 只跟 I，are 跟复数或 you。", key_point="he 搭配 is"),
            q_text("fillBlank", "填空：The water in this bottle ____ very cold.（water 是不可数名词，用 is/are 填空）", "is", "water 是不可数名词，作主语视为单数，be 动词用 is；不能因为有液体或复数联想写 are。", template="The water in this bottle ____ very cold.", key_point="不可数名词用 is"),
            q_text("fillBlank", "填空：This ____ my favorite notebook.（this 为单数指示词，用 is 或 are 填空）", "is", "This 表示“这个”（单数），后面配单数 be 动词 is；若换成 These 则用 are。", template="This ____ my favorite notebook.", key_point="this 单数搭配 is"),
            q_choice("对比 He is a developer. 和 He is working. 两句中 is 的作用，正确的是哪一项？", ["两句中 is 都是系动词，后面都是名词", "前句 is 是系动词接名词表身份；后句 is 与 working 一起构成谓语动作（助动词+doing）", "两句中 working/developer 都是动词", "后句 is 多余可以删掉"], 1, "a developer 是名词短语作表语，说明“他是什么人”；working 是动词 -ing 形式，is working 表示正在工作，本关只要求分清这两个位置，不深入时态变化。", key_point="is 后接名词与 doing 的区别"),
            q_text("sentenceTransform", "把句子 The office is clean. 改成否定句（写出完整英文句子，缩写或全写均可）。", ["The office is not clean.", "The office isn't clean."], "含 is 的陈述句变否定句，在 is 后直接加 not 即可，is not 可缩写成 isn't。", key_point="is 否定句"),
            q_text("sentenceTransform", "把句子 She is from Canada. 改成一般疑问句（主语保持 She，写出完整英文问句）。", "Is she from Canada?", "把系动词 is 移到主语 she 前面，Is 首字母大写，句末加问号。", key_point="is 一般疑问句"),
            q_text("errorCorrection", "改错：句子 These book is interesting. 除了单复数还有一个错（若把主语看作单数，只需把 These 改为 This），请把主语改为 This 并写出完整正确的英文句子（interesting 保留）。", "This book is interesting.", "These（这些）应配复数 books are，若指定保留单数 is 和单数 book，则把句首 These 改为单数指示词 This。", key_point="This 与 is 配套"),
            q_multi("（多选）下列哪些主语后面应该填 is（现在时）？", ["my brother", "information", "it", "they"], [0, 1, 2], "my brother 是单数名词，information 是不可数名词，it 是第三人称单数代词，都配 is；they 是复数代词要配 are。", key_point="is 的主语类型"),
        ],
        transfer=[
            q_text("fillBlank", "情境填空：向别人介绍你的导师 Dr. Lin，写 Dr. Lin ____ an experienced engineer.（用 is/are/am 填空）", "is", "Dr. Lin 是单个人名（第三人称单数），be 动词用 is；句中 an experienced engineer 作表语。", template="Dr. Lin ____ an experienced engineer.", key_point="人名主语用 is"),
            q_text("translation", "把“这个问题很重要”译成英文（问题 the question，重要 important），用“主语 + is + 形容词”主系表结构写完整句。", ["The question is important.", "The question is very important."], "The question 是单数名词，用 is 作系动词；important 是形容词表语，加不加 very 都可以表达该意思。", key_point="is 后接形容词表语翻译"),
            q_text("errorCorrection", "改错：句子 My keys is on the desk. 主语是复数但动词用错了，请写出改正后的完整英文句子。", "My keys are on the desk.", "keys 带 -s 是复数名词（钥匙不止一把），不能用 is，要换成 are。", key_point="复数名词不能用 is"),
            q_free("用 is 写两个句子介绍教室里或家里的一件物品：一句用“is + 名词短语”（它是什么），一句用“is + 形容词”（它怎么样）。", "This is a small lamp. It is very bright.", ["每句主语都为单数（this 或 it 或单数名词），be 动词都用 is", "第一句 is 后接名词短语（含 a/an），第二句 is 后接形容词", "两句句首大写、句末有句号"], "用 This is a... 介绍“这是什么”，再用 It is + 形容词 描述它的特点，两句里的 is 都是系动词。", key_point="用 is 描述物品"),
        ],
    ),

    make_section(
        "G08", "are", "are", "are：you、we、they 和复数名词都用它", order=3,
        objective="学完能为 you、we、they 及复数名词正确选用 are，完成否定句、一般疑问句改写并避免复数漏 -s。",
        explanation="are 是现在时 be 动词里的“多人/多物队长”：主语是 you（你/你们——注意 you 无论单数还是复数都配 are）、we（我们）、they（他们/它们），或者是复数名词（如 the students、my keys、two apples）时，现在时一律用 are。例如 We are classmates（我们是同学）、The files are ready（这些文件准备好了）。这里最容易掉坑的地方有两个：一是看到句首单复数混淆的名词，如 The list of items（物品清单）中心词是单数 list，配 is；而 The items on the list（清单上的物品）中心词是复数 items，配 are——先找主语中心词。二是中文说“这些文件准备好了”不一定带“是”字，但英文状态句必须有 are，写成 The files ready 就漏了系动词。are 的否定写 are not 或缩写 aren't，一般疑问句把 Are 提到句首。",
        why="复数主语和 you/we/they 在日常对话里极其常见，用 are 能避免把复数句子写成单数谓语的明显错误。",
        scenarios=["描述多人或团队状态：We are ready to start.（我们准备好开始了）", "说明多个物品位置：Where are my keys? They are on the table.（钥匙在哪？在桌上）"],
        rules=[
            "主语是 you（单复数均可）、we、they 或复数名词时，一般现在时 be 动词用 are。",
            "动词后/句中判断单复数要看主语中心名词，不看离 be 最近的介词短语名词（如 The box of apples 配 is）。",
            "are 的否定写 are not 或 aren't；一般疑问句把 Are 大写提到句首，如 Are they...?。",
        ],
        examples=[
            ("You are very helpful.", "你帮了大忙了。", "you 不论单数还是复数都配 are，形容词 helpful 作表语。"),
            ("The files are ready.", "这些文件已经就绪。", "files 是复数名词，系动词用 are，形容词 ready 作表语。"),
            ("We aren't from the same city.", "我们不是来自同一个城市。", "are not 缩写成 aren't，主语 We 后紧跟 aren't。"),
        ],
        contrasts=[
            ("They is excited about the trip.", "They are excited about the trip.", "主语 They 是复数代词，be 动词必须用 are，不能用单数的 is。"),
            ("Are you a student? Yes, I are.", "Are you a student? Yes, I am.", "回答自己要用主语 I 配 am，不能写 I are。"),
        ],
        mistakes=[
            ("复数名词后写 is", "名词后带复数 -s（如 students、books）时，通常对应复数 be 动词 are。", "先圈出主语中心名词并判断它是不是复数"),
            ("用 Are you... 提问后回答 Yes, you are", "别人问“你是吗”，主语要切换成“我”（I am）或“我们”（We are）。", "记住问答转换：Are you → I am / We are"),
        ],
        summary="口诀：you、we、they 加上复数名词，统统去配 are；否定 aren't 或 are not，问句 Are 提前。",
        review_tip="用 you、we、they、the books 四个主语各写一句肯定句，再改成否定句和一般疑问句。",
        avoid_default="先找主语中心词并判断单复数；you 永远是 are，回答 Are you 时别忘把主语换成 I 或 We。",
        practice=[
            q_choice("句子 My parents ____ in Shanghai. 空格处应填什么？", ["is", "am", "are", "be"], 2, "my parents（我的父母）是两个人，属于复数名词短语，be 动词用 are。", key_point="复数名词用 are"),
            q_text("fillBlank", "填空：Hello, everyone! How ____ you today?（用 am/is/are 填空）", "are", "you 不论指“你”还是“你们”，be 动词固定用 are；How are you 是最常用的问候句。", template="Hello, everyone! How ____ you today?", key_point="you 固定搭配 are"),
            q_text("sentenceTransform", "把句子 They are in the library. 改成否定句（写出完整英文句子，缩写或全写均可）。", ["They are not in the library.", "They aren't in the library."], "are 后加 not 构成否定，are not 可缩写为 aren't；主语 They 不变。", key_point="are 否定句"),
            q_text("sentenceTransform", "把句子 We are ready for the test. 改成一般疑问句（主语保持 We 不改成 You，写出完整英文问句）。", "Are we ready for the test?", "按要求保持主语 We 不变，把 are 提到句首写成 Are we ready for the test?；若日常对问别人可换 You，但本题考规则变形。", key_point="Are we 一般疑问句"),
            q_text("fillBlank", "填空：The box of chocolates ____ on the kitchen table.（主语中心词是 box，用 is/are 填空）", "is", "主语是 The box（盒子，单数），of chocolates 是介词短语修饰 box；be 动词跟主语中心词 box 走，所以填 is 而不是 are。", template="The box of chocolates ____ on the kitchen table.", key_point="主语中心词判断单复数"),
            q_choice("有人问你 Are you free now?，下面哪句回答在语法上最自然？", ["Yes, you are.", "Yes, I am.", "Yes, I are.", "Yes, I'm."], 1, "别人问“你有空吗”，回答要用“我”作主语：I 配 am，所以 Yes, I am. 正确；注意肯定简略回答里 I am 不能缩写成 I'm。", key_point="Are you 问答呼应"),
            q_text("errorCorrection", "改错：句子 We are students. 想改成否定句但写成了 We are'nt students.（撇号位置错了），请写出正确的完整英文句子。", ["We aren't students.", "We are not students."], "aren't 的正确拼写是 a-r-e-n-'-t，撇号在 n 后面（代替字母 o），不能写成 are'nt。", key_point="aren't 的撇号位置"),
            q_multi("（多选）下列哪些主语搭配 are（一般现在时）？", ["they", "you", "this", "my friends"], [0, 1, 3], "they、you、my friends 都直接搭配 are；this 表示“这个”（单数），要搭配 is。", key_point="are 的主语搭配"),
        ],
        transfer=[
            q_choice("句子 Those shoes ____ very expensive.（shoes 为复数）空格处应填什么？", ["are", "is", "am", "was 因为 shoes 是复数"], 0, "Those shoes 是复数名词短语，描述现在价格昂贵要用一般现在时 are；B 配单数，C 只配 I。", key_point="指示复数 those 用 are"),
            q_text("sentenceTransform", "把句子 The windows are open. 改成一般疑问句（写出完整英文问句）。", "Are the windows open?", "复数主语 The windows 配 are，疑问句把 Are 提到句首大写，windows 保持复数。", key_point="复数主语疑问句"),
            q_text("translation", "把“我们不在同一个班”（同一个班 the same class）译成英文否定句（用 aren't 或 are not 均可）。", ["We aren't in the same class.", "We are not in the same class.", "We aren't in the same class at all."], "We 配 are，否定用 aren't 或 are not；“在……班里”用介词 in，in the same class。", key_point="are 否定句翻译"),
            q_free("用复数主语 We 或 They 写一句话描述你身边的人正在处的状态（用 be 动词 are + 形容词，如 busy、happy、friendly）。", "My neighbors are very friendly.", ["主语为复数或 we/they，且 be 动词用 are", "are 后面接形容词作表语（不是裸名词或动词）", "句子拼写、大小写与标点正确"], "如果想写名词作表语，复数主语后的名词也要复数，如 They are doctors；用形容词则没有这个烦恼。", key_point="复数主语 are 造句"),
        ],
    ),
]
