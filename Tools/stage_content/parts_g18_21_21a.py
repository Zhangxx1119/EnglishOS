'第 21 关情态动词（第 1–4 节）：can、could、may、might。'
from .schema import make_section, q_choice, q_multi, q_tf, q_text, q_order, q_free

G21_SECTIONS_A = [
    make_section(
        "G21", "can", "can", "can：能力、许可与日常请求",
        order=1,
        objective="学完能用 can 表达能力、许可和请求，并严守情态动词后接动词原形的统一规则完成否定与疑问转换。",
        explanation=(
            "先记住贯穿全关的总口诀：“情态动词后一律接动词原形（无人称三单 -s、不加 to、否定直接加 not、疑问直接提前）”。"
            "can 是最接地气的情态动词，主要管三件事：第一，“能力”（会做、能做成）：I can swim.（我会游泳）；第二，口语里的“许可”（可以）：You can sit here.（你可以坐这儿）；"
            "第三，“请求”（请别人帮忙，Can you...?）：Can you pass me the salt?（你能把盐递给我吗）。"
            "can 的否定是 cannot，日常缩写 can’t（注意拼写是 c-a-n-'-t，只有一个 n 加撇号），后面照样接动词原形：I can't swim.。疑问句把 can 直接提到主语前：Can you swim?，回答 Yes, I can. 或 No, I can't.，不需要 do/does 帮忙。"
            "再看反面教材：can goes 错（goes 加了三单），can to go 错（多了 to），didn't can 错（否定 can 用 can't，不用 didn't）。"
        ),
        why="介绍自己会什么技能、允许别人用东西、开口请人帮忙都离不开 can；一旦写成 can to do 或 he cans，会显得很不地道。",
        scenarios=[
            "在自我介绍里写会游泳、会说中文、会用某个软件。",
            "告诉客人或同学可以借用哪样东西、坐在哪里。",
            "用 Can you...? 请家人或同事顺手帮个小忙。",
            "说明自己身体不舒服、今天不能做某事（can't）。",
        ],
        rules=[
            "情态动词后一律接动词原形：无人称三单 -s、不加 to（can go，不是 can goes 或 can to go）。",
            "否定直接在 can 后加 not，缩写为 can't（= cannot），绝不用 didn't can。",
            "疑问直接把 can 提到主语前（Can + 主语 + 动词原形...?），不用 do 或 does。",
            "can 表能力、口语许可和请求；请求回答也用 can（Yes, I can. / Sorry, I can't.）。",
        ],
        examples=[
            ("I can speak a little English.", "我会说一点英语。", "能力：can + speak 原形，speak 不加 -s。"),
            ("You can use my charger.", "你可以用我的充电器。", "许可：can + use 原形。"),
            ("Can you open the window, please?", "你能把窗户打开吗？", "请求：Can 提到句首，open 保持原形。"),
            ("He can't come to the party tonight.", "他今晚不能来派对。", "否定：can't = cannot，come 用原形。"),
        ],
        contrasts=[
            ("She can goes to work by bike.", "She can go to work by bike.", "can 后接动词原形 go，主语是 she 也不加 -s。"),
            ("I can to play the guitar.", "I can play the guitar.", "情态动词 can 后不加 to，直接接 play。"),
            ("He didn't can swim.", "He couldn't swim.", "can 的否定直接用 can't，过去能力否定用 couldn't（= could not），前面不加 didn't。"),
        ],
        mistakes=[
            ("can goes / can swims", "受三单主语影响给情态动词后的动词加了 -s", "默念“情态动词后动词不变形”"),
            ("can to go / can to eat", "把 want to 的不定式 to 带到了 can 后面", "写完 can 检查下一个词首是不是 to"),
            ("didn't can / does he can...? 混用", "把实义动词 do 的否定疑问规则套到 can 上", "否定找 can't，疑问把 can 提前"),
        ],
        summary="can 管能力、许可、请求；总口诀“情态动词后一律接动词原形（无人称三单 -s、不加 to、否定直接加 not、疑问直接提前）”，否定 can't、疑问 Can...?。",
        review_tip="复习时列出自己会做的三件事，分别写肯定句、can't 否定句和 Can you...? 提问句各一遍。",
        prerequisite='前置知识：第 14 关动词原形、第 9、10 关 助动词与基本否定疑问概念。',
        avoid_default="检查 can 后的动词：不加 -s、不加 to、不加 -ing。",
        practice=[
            q_choice(
                "表示能力“她会开车”：She ___ drive a car.",
                ["cans", "can to", "can", "can driving"],
                2,
                "can 没有人称三单 -s，后面接动词原形 drive。A 多了 s，B 多了 to，D 误用了 -ing 形式。",
                key_point="can 后接动词原形",
            ),
            q_choice(
                "请求别人帮忙开门，用 Can 开头的礼貌问句正确的是？",
                ["Do can you open the door?", "Can you open the door?", "Can you to open the door?", "Can you opens the door?"],
                1,
                "疑问直接把 can 提到主语 you 前面，open 保持原形。A 多加 Do，C 多 to，D 给 open 加了三单 s。",
                key_point="Can you...? 请求句型",
            ),
            q_choice(
                "许可别人坐这里（You can sit here）中，can 表达的意思是？",
                ["过去能力", "推测一定会", "许可（可以）", "命令禁止"],
                2,
                "You can sit here. 意思是“你可以坐这儿”，can 在这里表示给予许可。能力或请求要结合语境区分。",
                key_point="can 表许可",
            ),
            q_choice(
                "“他不能来参加明天的会议”用 can 的否定缩写，正确句子是？",
                ["He don't can come to the meeting tomorrow.", "He can't to come to the meeting tomorrow.", "He can't come to the meeting tomorrow.", "He not can come to the meeting tomorrow."],
                2,
                "否定直接加 not，缩写 can't，后面接动词原形 come。A 错用 don't，B 在 can't 后加了 to，D 的 not 位置不对。",
                key_point="can't 否定句",
            ),
            q_text(
                "fillBlank",
                "填空（用 go 的正确形式）：我明天能早点去公司。I can ____ to the office early tomorrow.",
                "go",
                "情态动词 can 后面一律接动词原形 go，不能填 goes 或 to go。",
                template="I can ____ to the office early tomorrow.",
            ),
            q_text(
                "sentenceTransform",
                "把句子改成否定句（写出完整句子，用缩写或完整否定均可）：We can finish the task today.",
                "We cannot finish the task today.",
                "在 can 后直接加 not（cannot / can't），finish 保持原形。不能写 don't can 或 can't to finish。",
            ),
            q_text(
                "sentenceTransform",
                "把陈述句改成一般疑问句（写出完整句子）：You can swim in this pool.",
                "Can you swim in this pool?",
                "把 can 直接移到句首，主语 you 跟在后面，swim 保持原形，句末加问号。不要写成 Do you can...?。",
            ),
            q_text(
                "errorCorrection",
                "改错（写出改正后的完整句子）：I didn't can hear you clearly.（提示：改 can't 或过去式 couldn't 均可接受）",
                ["I couldn't hear you clearly.", "I can't hear you clearly."],
                "情态动词 can 不用 didn't 否定；can 的否定直接写 can't（表现在）或过去形式 couldn't（表现过去），后面 hear 用原形。",
                key=True,
                key_point="纠正 didn't can",
                wrong={"I didn't can hear you clearly": "不能用 didn't can，把 didn't can 整体换成 couldn't 或 can't。"},
            ),
        ],
        transfer=[
            q_text(
                "translation",
                "用 can 把这句话翻译成英文：我姐姐会说三种语言。（提示：speak, three languages）",
                ["My sister can speak three languages", "My elder sister can speak three languages"],
                "情态动词 can 后接动词原形 speak，不受主语 My sister 三单的影响。不能写 can speaks 或 cans。",
                key=True,
                key_point="can 能力句翻译",
            ),
            q_text(
                "errorCorrection",
                "改错（写出改正后的完整句子）：He can goes to work by bus.",
                "He can go to work by bus.",
                "can 后面接动词原形 go，不能加三单 -s。主语 He 是三单也不影响情态动词后的动词形态。",
                key_point="can goes 改错",
            ),
            q_text(
                "fillBlank",
                "填空（用 play 的正确形式）：我弟弟弹钢琴弹得很好。My little brother can ____ the piano very well.",
                "play",
                "can 后接 play 原形，play the piano（弹钢琴）是固定搭配，中间不加 to。",
                template="My little brother can ____ the piano very well.",
            ),
            q_free(
                "写三句英文自我介绍：一句用 can 写你的一个能力，一句用 can 写一条允许别人做的规则，一句用 can't 写你今天做不了的一件事。",
                "I can cook simple meals. You can use my notebook. I can't go out for lunch today.",
                [
                    "三句的 can / can't 后都接了动词原形（无 to、无 -s）",
                    "三句分别对应能力、许可、不能做这三层意思",
                    "句中主语清楚，大小写和标点正确",
                ],
                "对照自评：重点核对每个 can 后面动词是不是原形。",
            ),
        ],
    ),
    make_section(
        "G21", "could", "could", "could：过去能力、委婉请求与可能性",
        order=2,
        objective="学完能区分 could 的三种用法（过去能力、比 can 更委婉的请求、可能性），并正确使用其否定与疑问形式。",
        explanation=(
            "再念一遍总口诀：“情态动词后一律接动词原形（无人称三单 -s、不加 to、否定直接加 not、疑问直接提前）”。could 后面同样永远接原形，如 could go（不是 could to go，也不是 could went）。"
            "could 有三个最常用的岗位：第一，can 的过去式——“过去的能力”，比如 I could run fast when I was ten.（我十岁时跑得快）；否定过去不会就是 couldn't。"
            "第二，比 Can you...? 更委婉、更有礼貌的请求：Could you confirm the date?（能请你确认一下日期吗？）这里 could 不是在问过去能力，而是客气地请对方帮忙。"
            "注意回答这种礼貌请求时，自然口语常说 Sure, I can. 或 Of course.（当然行），而不是一本正经地回 Yes, I could.（单用 Yes, I could 在非正式答句里少见，直接答应更自然）。"
            "第三，“可能性”（有可能、说不定）：It could rain later.（晚点有可能会下雨）。否定 couldn't 也可以表示“不可能”或“不能”，具体看语境。"
        ),
        why="请人帮忙时直接用 Can you...? 有时显得生硬，换成 Could you...? 立刻柔和很多；同时看过去故事时也要能认出 could 表过去的本领。",
        scenarios=[
            "回忆童年或过去会做的事（小时候能跑很快、以前会用旧机器）。",
            "向陌生人或客户礼貌地提出请求（Could you please...?）。",
            "表达对某种不确定情况的估计（这事有可能会发生）。",
            "说自己过去做不到的事（I couldn't... when...）。",
        ],
        rules=[
            "could 后一律接动词原形：不加 to、不加 -s，也不能写成过去式（could go，不是 could went）。",
            "could 表过去能力时是 can 的过去式；表委婉请求时不指过去，回答常用 Sure, I can. / Of course.。",
            "否定直接在 could 后加 not（couldn't = could not）；疑问把 could 提到主语前。",
            "could 表“有可能”语气比 may 在部分语境中更偏向潜在可能，入门记住“有可能”即可。",
        ],
        examples=[
            ("I could swim when I was six years old.", "我六岁的时候就游泳了（过去能力）。", "when I was six 是过去时间，could + swim 原形。"),
            ("Could you please open the door?", "能麻烦你开一下门吗？（委婉请求）", "Could 提到句首，please 加在中间，open 用原形。"),
            ("It could be true.", "这有可能是真的。", "可能性：could + be 原形，后接形容词 true。"),
            ("She couldn't find her keys this morning.", "她今天早上找不到钥匙（过去没能做到）。", "否定 couldn't 后接 find 原形。"),
        ],
        contrasts=[
            ("Could you to repeat that?", "Could you repeat that?", "could 后不加 to，repeat 直接用原形。"),
            ("I could ran five kilometers last year.", "I could run five kilometers last year.", "could 本身已表过去，后面的 run 必须用原形而不是过去式 ran。"),
            ("He don't could come yesterday.", "He couldn't come yesterday.", "could 的否定直接在 could 后加 not（couldn't），不能借助 didn't/don't。"),
        ],
        mistakes=[
            ("could went / could bought", "以为 could 是过去式就再配一个过去式动词", "记住 could 已经“包干”了过去时态，动词回到原形"),
            ("Could you...? 礼貌请求后用 Yes, I could. 机械作答", "把语法对应死套到口语交际", "别人客气请求你时，用 Sure, I can. / 没问题 回应"),
            ("把过去能力误写成 could to do", "混淆 could do 和 be able to do 的 to", "could 后直接跟动词原形，to 属于 be able to"),
        ],
        summary="could 三用：过去能力、更委婉请求（Could you...?）、可能性；不变形接动词原形（could 后动词不回到过去式），否定 couldn't，疑问提前。",
        review_tip="把 Can you help me? 改写成两种更客气的 Could you...? 句子，并各想一个自然的回答。",
        prerequisite='前置知识：本关第 1 节 can 的用法与总口诀、第 17 关一般过去时间词。',
        avoid_default="检查 could 后面是不是“裸”动词原形（没有 to、没有 -ed、没有 -s）。",
        practice=[
            q_choice(
                "表示过去的能力“她小时候钢琴弹得很好”：She ___ play the piano very well when she was young.",
                ["can", "could", "could to", "could played"],
                1,
                "when she was young 表明是过去的能力，用 can 的过去式 could，后接原形 play。A 的 can 是现在时，C 多 to，D 把 play 变成过去式。",
                key_point="could 表过去能力",
            ),
            q_choice(
                "你想礼貌地请老师把刚才那句话再重复一遍，下列哪句最委婉得体？",
                ["You repeat it now.", "Repeat that again.", "Could you repeat that, please?", "Must you repeat that?"],
                2,
                "Could you...please? 是礼貌请求的常用句型，语气比直接命令 Repeat... 委婉得多。",
                key_point="could 委婉请求",
            ),
            q_choice(
                "对于礼貌请求 Could you help me carry this box?，最自然的肯定回答是哪一句？",
                ["Sure, I can.", "Yes, I could.", "No, you couldn't.", "Yes, I do."],
                0,
                "请求中的 could 不表过去，答应帮忙自然说 Sure, I can.（当然可以）。C 的 No, you couldn't 把 you 搞错且生硬，D 的 do 不对应。",
                key_point="委婉请求的自然回答",
            ),
            q_choice(
                "“这件事情有可能会是真的”（could 表可能性），正确的英文是？",
                ["This thing could to be true.", "This thing could be true.", "This thing could is true.", "This thing could been true."],
                1,
                "could 表可能性后接动词原形，这里是 be 动词原形 be（could be true）。A 多 to，C 用 is，D 用 been 均错误。",
                key_point="could be 表可能性",
            ),
            q_text(
                "fillBlank",
                "填空（用 speak 的正确形式）：三年前他还不会说中文，现在已经会了。Three years ago, he couldn't ____ Chinese, but now he can.",
                "speak",
                "couldn't（= could not）后面接动词原形 speak。不能因为前面是过去时 couldn't 就填 spoke。",
                template="Three years ago, he couldn't ____ Chinese, but now he can.",
            ),
            q_text(
                "sentenceTransform",
                "把句子改成否定句（写出完整句子）：He could lift the heavy box alone.",
                "He could not lift the heavy box alone.",
                "在 could 后直接加 not（could not / couldn't），lift 保持动词原形，不用 lifted 或 to lift。",
            ),
            q_text(
                "sentenceTransform",
                "把陈述句改成一般疑问句（写出完整句子）：You could hear the birds singing outside.",
                "Could you hear the birds singing outside?",
                "把 could 提到主语 you 前面，hear 保持原形，heard 之类过去式都不用。",
            ),
            q_text(
                "errorCorrection",
                "改错（写出改正后的完整句子）：Could you to send me the address?（礼貌请求）",
                "Could you send me the address?",
                "Could 后接动词原形 send，不能加 to。虽然是很客气的请求句，原形规则完全不变。",
                key=True,
                key_point="could 后不加 to",
            ),
        ],
        transfer=[
            q_text(
                "translation",
                "用 Could you...please? 把这句话翻译成礼貌请求：能请你帮我把这份文件打印两份吗？（提示：print two copies of this document）",
                ["Could you please print two copies of this document", "Could you please print two copies of this document for me", "Could you print two copies of this document please"],
                "Could you (please) 后接动词原形 print，please 放 could you 后或句末都可以，两份是 two copies。",
                key=True,
                key_point="could 委婉请求翻译",
            ),
            q_text(
                "fillBlank",
                "填空（用过去完成以外的过去能力形式）：十年前我跑不了这么快。Ten years ago, I ____ run so fast.（填 couldn't）",
                "couldn't",
                "Ten years ago 是过去时间，情态动词否定用 couldn't（= could not），空格后已有动词原形 run。",
                template="Ten years ago, I ____ run so fast.",
            ),
            q_text(
                "errorCorrection",
                "改错（写出改正后的完整句子）：She didn't could swim at the age of five.",
                "She couldn't swim at the age of five.",
                "could 是情态动词，否定直接加 not（couldn't），绝不借用 didn't。swim 保持原形。",
            ),
            q_free(
                "写两句话：一句用 could 说你五年前会做、现在也擅长的一件事；一句用 Could you...? 写一句你对同事提出的礼貌请求。",
                "I could type fast five years ago. Could you please send me the notes from today's meeting?",
                [
                    "第一句 could 后接动词原形且搭配了过去时间（如 five years ago）",
                    "第二句以 Could you 开头，动词用原形且不带 to",
                    "两句语气符合各自场景（陈述能力 vs 礼貌请求）",
                ],
                "对照自评：检查两个句子里动词是不是都没带 -s、to 或过去式尾巴。",
            ),
        ],
    ),
    make_section(
        "G21", "may", "may", "may：正式许可与可能性",
        order=3,
        objective="学完能用 may 提出正式许可请求（May I...?）和表示可能性，并掌握 may not 的否定含义。",
        explanation=(
            "总口诀不变：“情态动词后一律接动词原形（无人称三单 -s、不加 to、否定直接加 not、疑问直接提前）”。may 也走这条路：may come、may be，不是 may to come 或 may comes。"
            "may 有两个经典意思：第一，“正式的许可”。在比较正式的场合（比如问老师、面试官、长辈或服务人员能否做某事）说 May I come in?（我可以进来吗？）、May I use your phone?（我可以借用一下你的电话吗？），比 Can I...? 更郑重、客气。"
            "注意：用 May I...? 问许可，回答可以说 Yes, you may.，也可以简单说 Sure. / Of course. / No, you may not.（正式拒绝）。"
            "第二，“可能性”（可能、也许），比如 It may rain tomorrow.（明天可能下雨）。may 表可能时，否定 may not 意思是“可能不”（He may not come. 他可能不会来），这跟“必须不/禁止”的 mustn't 完全不同，初学先把这两个区分开。"
        ),
        why="在正式邮件、课堂或办事窗口用 May I...? 征求许可显得有礼貌有分寸；听天气预报或新闻时，may 表示的“可能”也到处可见。",
        scenarios=[
            "敲门后或进办公室前正式询问“我可以进来吗？”（May I come in?）。",
            "在正式邮件里礼貌询问能否附上材料或约个电话。",
            "根据经验猜测明天的天气、交通或事情结果（可能……）。",
            "说明某事也许不会发生（may not）。",
        ],
        rules=[
            "may 后接动词原形：may + do / be，不加 to、不加 -s。",
            "May I...? 用于较正式的许可请求；否定直接 may not，否定缩写为 mayn't 极少见，直接写 may not。",
            "may 表可能性时放在句中（may rain），否定 may not 意为“可能不”，语气留有余地。",
            "区分 may not（可能不）与 mustn't（禁止）：He may not come. 是他也许不来；He mustn't come. 是不许他来。",
        ],
        examples=[
            ("May I come in, sir?", "先生，我可以进来吗？（正式许可）", "May 提到主语 I 前，come 用原形。"),
            ("You may leave your bags here.", "你可以把包放在这里。（许可）", "主语 you 后 may 不变形，leave 用原形。"),
            ("It may rain this evening, so take an umbrella.", "今晚可能会下雨，所以带把伞吧。", "可能性：may + rain 原形。"),
            ("He may not be at home right now.", "他现在可能不在家。", "may not + be 原形，表示不确定的否定推测。"),
        ],
        contrasts=[
            ("May I to borrow your pen?", "May I borrow your pen?", "may 后接动词原形 borrow，不加 to。"),
            ("She may comes late tomorrow.", "She may come late tomorrow.", "情态动词 may 后动词不带三单 -s。"),
            ("He mayn't come tomorrow.", "He may not come tomorrow.", "may 的否定直接写 may not，不要缩写成极不标准的 mayn't。"),
        ],
        mistakes=[
            ("may 后加 to（may to go）", "把情态动词和不定式混用", "牢记 may 后直接跟动词原形"),
            ("回答 May I...? 时乱用 Can 缩写", "许可请求的问答对应模糊", "肯定用 Yes, you may.，否定用 No, you may not.，日常也可说 Sure"),
            ("把 may not 一律理解成“禁止”", "没区分“可能不”与“不许”", "看后面是不是推测语气：may not 留有余地，mustn't 是硬禁令"),
        ],
        summary="may 两职：正式许可（May I...?）与可能性（may do / may not do）；后接动词原形，否定写 may not（不用 mayn't）。",
        review_tip="比较三组问答：Can I...?、Could I...?、May I...? 的客气程度，并各写一个答案。",
        prerequisite="前置知识：本关第 1–2 节 can、could 的许可与请求概念。",
        avoid_default="检查 may 后是不是动词原形，以及否定句写的是 may not 还是误写成 mustn't。",
        practice=[
            q_choice(
                "正式场合敲门后询问“我可以进来吗？”，最符合 May I...? 句型的是？",
                ["Can I to come in?", "May I come in?", "May I comes in?", "Do I may come in?"],
                1,
                "May I + 动词原形 come 是正式的许可请求句。A 多了 to 且用了 Can，C 给 come 加了 -s，D 错用 do 提问。",
                key_point="May I...? 正式许可",
            ),
            q_choice(
                "It may rain later. 中 may 的意思是？",
                ["过去能够", "禁止", "可能、也许", "必须"],
                2,
                "It may rain later. 意思是“晚点可能会下雨”，may 在这里表示不确定性——可能性。",
                key_point="may 表可能性",
            ),
            q_choice(
                "“他可能不会来参加晚宴”（表示可能性上的“可能不”，不是禁止），正确英文是？",
                ["He may not come to the dinner.", "He mustn't come to the dinner.", "He mayn't to come to the dinner.", "He doesn't may come to the dinner."],
                0,
                "表示“可能不”用 may not + 动词原形 come。B 的 mustn't 是禁止“不许来”，意思完全变重；C 的 mayn't 极不常用且多了 to；D 错用 doesn't may。",
                key_point="may not 表可能不",
            ),
            q_choice(
                "对正式请求 May I sit here? 作出礼貌否定回答，正确的是？",
                ["No, you can't to.", "No, you may not.", "No, I may not.", "No, you don't."],
                1,
                "May I...? 的正式回答与 may 对应，否定是 No, you may not.（主语换成“你”you）。C 的主语错成了 I。",
                key_point="May I...? 的回答",
            ),
            q_text(
                "fillBlank",
                "填空（用 be 动词的正确形式）：你的答案也许是错的。Your answer may ____ wrong.（用 be）",
                "be",
                "may 后接 be 动词原形 be，may be 连在一起表示“可能是/也许是”。不能填 is 或 being。",
                template="Your answer may ____ wrong.",
            ),
            q_text(
                "sentenceTransform",
                "把句子改成否定句（写出完整句子）：It may snow tomorrow morning.",
                "It may not snow tomorrow morning.",
                "may 的否定直接在 may 后加 not（may not），snow 保持原形。意思变成“明天早上可能不下雪”。",
            ),
            q_text(
                "sentenceTransform",
                "把陈述句 I may use your restroom.（我可以使用你们的洗手间）改成以 May 开头的正式许可疑问句，主语改为 I。",
                "May I use your restroom?",
                "把 may 提到主语 I 前，use 保持原形，句末改问号。",
            ),
            q_text(
                "errorCorrection",
                "改错（写出改正后的完整句子）：May she to borrow my laptop for an hour?",
                "May she borrow my laptop for an hour?",
                "May 提前构成疑问句，后面动词 borrow 用原形且不加 to。",
            ),
        ],
        transfer=[
            q_text(
                "translation",
                "用 may 翻译成英文：明天可能会很冷，请穿暖和点。（提示：cold, wear warm clothes）",
                ["It may be very cold tomorrow. Please wear warm clothes.", "It may be cold tomorrow. Please wear warm clothes.", "Tomorrow may be very cold. Please wear warm clothes."],
                "“明天会很冷”是将来状态，may 后接 be 原形构成 may be very cold；不能把 may be 写成 may is。",
                key=True,
                key_point="may 表可能 + be 原形翻译",
            ),
            q_text(
                "fillBlank",
                "填空（用 visit 的正确形式）：我们下周可能去参观博物馆。We may ____ the museum next week.",
                "visit",
                "may 后接动词原形 visit，不受主语 We 或时间 next week 影响。",
                template="We may ____ the museum next week.",
            ),
            q_multi(
                "（多选）May I...? 主要用在什么场景？（多选）",
                ["向面试官正式询问“我可以坐下吗？”", "向学校接待员礼貌询问“我可以使用这部电话吗？”", "直接粗暴命令别人滚出去", "表达明天一定会发生某事（100%确定）"],
                [0, 1],
                "May I...? 用来礼貌、正式地征求许可，A 和 B 都符合。C 是粗鲁命令，D 是绝对确定（用 will），都不属于 May I...? 的用途。",
            ),
            q_free(
                "写两句英文：一句用 May I...? 写一句你在图书馆或办公室里的正式许可请求；一句用 may 表可能性写一句对明天天气或行程的猜测。",
                "May I put my coat here? It may be sunny tomorrow afternoon.",
                [
                    "第一句 May I 后接动词原形，语气正式礼貌",
                    "第二句用 may + 动词原形（如 be、rain）表可能性",
                    "两句都没有在情态动词后加 to 或 -s",
                ],
                "对照自评：检查 may 后的动词形式，并确认两句意思不混淆。",
            ),
        ],
    ),
    make_section(
        "G21", "might", "might", "might：更不确定的可能性",
        order=4,
        objective="学完能用 might + 动词原形表达比 may 更弱、更不确定的可能性，并区分 may 与 might 的语气轻重。",
        explanation=(
            "总口诀再复习：“情态动词后一律接动词原形（无人称三单 -s、不加 to、否定直接加 not、疑问直接提前）”。might 后同样接原形：might go、might not rain。"
            "might 最核心、最好用的意思就是“可能、也许”，但语气比 may 更弱、更不确定。打个比方：may 像是说“有五成把握，可能会发生”；might 像是说“只有两三分把握，说不定有可能，但我也拿不准”。"
            "比如 It might rain tomorrow.（明天说不定会下雨）——比 It may rain tomorrow. 听起来把握更小。"
            "特别提醒一个初学者容易掉的坑：might 虽然拼写长得像 may 的过去式，但在日常表达现在的猜测或未来的可能时，经常直接当“更不确定的可能”用，并不是说事情发生在过去！"
            "否定形式直接加 not：might not（常缩写 mightn't，但书面写 might not 更稳妥），意思也是“可能不”，同样后接动词原形。"
        ),
        why="如果你对某件事只是随口猜一猜、并没有多少把握，用 might 比 may 或 will 更准确，不会让别人误以为你很有把握。",
        scenarios=[
            "随口猜测周末可能下雨但自己也没准（It might rain.）。",
            "说明某个办法也许能解决问题（This might help.）。",
            "表达自己可能晚点到、让对方别专门等（I might be late.）。",
            "在 may 和 might 之间按把握大小做选择。",
        ],
        rules=[
            "might 后接动词原形（might go、might be），不加 to、不加 -s。",
            "表可能性时 might 比 may 的不确定性更强（把握更小）。",
            "might 表现在或将来可能时，不把它硬理解成过去时；时间看句中 tomorrow、tonight 等词。",
            "否定用 might not（might not come），疑问 Might I...? 较正式少用，请求疑问更常用 Could I...?。",
        ],
        examples=[
            ("Take an umbrella. It might rain later.", "带把伞吧，晚点说不定会下雨。", "might rain 表示较低把握的可能性。"),
            ("I might be late for the meeting.", "我开会可能会迟到。", "might be 接形容词 late，be 用原形。"),
            ("She might not know the news yet.", "她可能还不知道这个消息。", "might not + know 原形，yet 表“还（没）”。"),
            ("This might sound strange, but I agree with you.", "这听起来可能有点怪，但我同意你。", "might sound 中 sound（听起来）用原形。"),
        ],
        contrasts=[
            ("It might to rain tonight.", "It might rain tonight.", "might 后不加 to，直接接 rain 原形。"),
            ("He might goes out alone.", "He might go out alone.", "might 后不能接三单 goes，用 go。"),
            ("There might was a mistake in the report.", "There might be a mistake in the report.", "might 后接 be 原形，不能写过去式 was。"),
        ],
        mistakes=[
            ("might 后加 to 或过去式（might to do / might went）", "把 might 当成普通实义动词或过去式再变位", "牢记情态动词后永远只有原形"),
            ("以为句中有 might 就一定在讲过去", "把词形上的历史过去式等同于句意上的过去时间", "看句尾时间词 tomorrow/tonight 判断指的是将来"),
            ("否定写 didn't might", "受实义动词否定规则干扰", "直接写 might not，不借 do"),
        ],
        summary="might 核心就是“更没把握的可能”：might + 动词原形（不加 to、不变形），否定 might not；别因长得像过去式就把它只限于过去。",
        review_tip="比较读 It may rain. 与 It might rain. 三遍，想象两朵把握程度不同的乌云，体会语气差别。",
        prerequisite="前置知识：本关第 3 节 may 的用法。",
        avoid_default="检查 might 后面的动词：只要原形，不加 to、不变过去式。",
        practice=[
            q_choice(
                "天气预报说云层很厚，你不太确定地对朋友说“今晚说不定会下雨”：It ___ rain tonight.",
                ["will to", "might", "mights", "might to"],
                1,
                "might 表达不太确定的猜测（“说不定会”），后接动词原形 rain（空格后已给 rain，所以只填 might）。C 的 mights 不能加 -s，D 多了 to。",
                key_point="might 表不太确定的可能",
            ),
            q_choice(
                "在表达“可能性把握更小”时，下面哪种排序从把握较大到把握较小更符合语气直觉？",
                ["might → may", "may → might", "两者完全一样，毫无差别", "must → may 都属于可能"],
                1,
                "may 表示一般的可能性，might 表示更弱、更没把握的可能性，所以从一般可能到更不确定是 may → might。",
                key_point="may 与 might 把握程度",
            ),
            q_choice(
                "句子 She might not come to the dinner. 中，might not 最准确的中文意思是？",
                ["绝对不能", "可能不来", "必须不来", "过去不来"],
                1,
                "might not = 可能不（不确定的否定推测）。而 mustn't 才是“禁止、绝对不能”的意思。",
                key_point="might not 表可能不",
            ),
            q_choice(
                "“这个建议说不定有用”用 might 表达，正确的英文是？",
                ["This suggestion might be useful.", "This suggestion might is useful.", "This suggestion might to be useful.", "This suggestion might being useful."],
                0,
                "might 后接 be 动词原形 be，再接形容词 useful（有用的）。B 用 is、C 加 to、D 用 being 都不符合 might + 原形的规则。",
                key_point="might be + 形容词",
            ),
            q_text(
                "fillBlank",
                "填空（用 help 的正确形式）：多喝水也许能帮到你。Drinking more water might ____ you.",
                "help",
                "might 是情态动词，后面接动词原形 help，不能加 -s、-ing 或 to。",
                template="Drinking more water might ____ you.",
            ),
            q_text(
                "sentenceTransform",
                "把句子改成否定句（写出完整句子）：I might buy a new bike next month.",
                "I might not buy a new bike next month.",
                "否定直接在 might 后加 not（might not），buy 保持动词原形。意思是“下个月我可能不会买新车”。",
            ),
            q_text(
                "errorCorrection",
                "改错（写出改正后的完整句子）：We might went to the beach if we have time.",
                "We might go to the beach if we have time.",
                "might 后面必须接动词原形 go，不能用过去式 went。might 表“可能去”并不限定在过去时间。",
                key=True,
                key_point="might 后不接过去式",
            ),
            q_tf(
                "判断：might 和 must 都后接动词原形，但 might 表示不确定的可能，must 表强烈的必须或推测。",
                True,
                "正确。两者都属于情态动词、后接原形，但语气含义相差很远：might 弱可能，must 强必须/强推测。",
            ),
        ],
        transfer=[
            q_text(
                "translation",
                "用 might 把这句话翻译成英文：我今晚可能会晚点回家，不用等我吃饭。（提示：get home late）",
                ["I might get home late tonight. Don't wait for me for dinner.", "I might get home late tonight. You don't need to wait for me for dinner."],
                "might 后接原形 get home late；第二句用 don't 否定实义动词 wait 即可。注意 might 后不写 gets。",
                key=True,
                key_point="might 表可能迁移翻译",
            ),
            q_text(
                "fillBlank",
                "填空（用 have 的正确形式）：出门时带把伞吧，外面说不定会下雨——换个句型：包里也许还有一把钥匙。There might ____ another key in the bag.",
                "be",
                "There might be... 是 There be 句型加上情态动词 might，might 后接 be 动词原形 be。不能填 is 或 are。",
                template="There might ____ another key in the bag.",
            ),
            q_choice(
                "老板只是随口提了一个想法，你还不确定自己明天有没有空参加。想表达“我可能没空，还不确定”，哪句最贴切？",
                ["I will not come tomorrow.", "I might not be free tomorrow. I'm not sure yet.", "I mustn't come tomorrow.", "I didn't can come tomorrow."],
                1,
                "might not be free（可能没空）配上 I'm not sure yet（还不确定）最符合语气。A 是确定不来，C 是必须不来/禁止，D 的 didn't can 语法错误。",
                key_point="情境选择 might not",
            ),
            q_free(
                "写两句英文猜测：一句用 might 写一件你明天可能做但还没定的事，一句用 might not 写一件可能做不到的事。",
                "I might go to the library tomorrow. I might not finish all the work before noon.",
                [
                    "两句都用了 might / might not + 动词原形",
                    "两句都体现了“不确定”的语气而非确定计划",
                    "句中时间词或上下文与猜测语气自然搭配",
                ],
                "对照自评：检查 might 后面有没有多加 to 或 -s。",
            ),
        ],
    ),
]
