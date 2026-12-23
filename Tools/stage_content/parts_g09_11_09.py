"""G09 sections (实义动词与助动词)."""
from .schema import (
    make_section, q_choice, q_multi, q_text, q_order, q_free,
)

G09_SECTIONS = [
    make_section(
        "G09", "及物和不及物", "transitive-intransitive",
        "及物动词要宾语，不及物动词不直跟", order=1,
        objective="学完能判断常见动词后面能不能直接跟宾语，正确使用 send the file 与 arrive at the office，并改正 He arrived the office. 这类错误。",
        explanation=(
            "先说清楚什么是“宾语”：宾语就是动作落在谁身上、对着什么东西做。比如“发文件”，file（文件）就是 send（发）的宾语。"
            "及物动词就像一只伸出去拿东西的手，后面必须直接带上宾语意思才完整：send the file（发文件）、write an email（写邮件）、check the report（检查报告）。"
            "不及物动词则像自己就能站稳的动作，说到动词这里意思已经完整，后面不能直接跟宾语：arrive（到达）、happen（发生），以及表示“事情失败”时的 fail（The plan failed. 计划失败了）。"
            "如果想给不及物动词补充地点或对象，中间必须垫一座“介词小桥”，比如 arrive at the office（在办公室到达，at 是桥）、listen to the teacher（听老师讲，to 是桥）。"
            "注意 fail 还有“考试不及格”的意思，那时可以接宾语（fail the exam），这里我们先把它“事情失败”的常见用法记牢。判断时只问一句：这个动词后面能不能直接放承受动作的名词？"
        ),
        why="中文说“他到办公室”中间不用加词，直接翻成 He arrived the office. 就错了；把及物动词孤零零放着不带对象，同事也不知道你发了什么、检查了什么。",
        scenarios=[
            "在出差路上给同事发消息说自己几点到达客户办公室或车站",
            "发邮件交代已经把哪份文件、哪份报告发给了谁",
            "汇报系统里突然发生了故障，或者某个测试失败了",
        ],
        rules=[
            "先问动词后面能不能直接放承受动作的对象：能的是及物动词（send the file），不能直接放、要加介词的是不及物动词（arrive at the office）。",
            "arrive 接小地点（办公室、车站、机场）用 arrive at，接大城市或国家用 arrive in，不能不用介词，也不用 arrive to。",
            "happen 表示“发生”时不带宾语，问“发生了什么”直接说 What happened?，不加 did；表示“事情失败”的 fail 后面也直接停住。",
        ],
        examples=[
            ("Please send the file to me.", "请把文件发给我。", "send 是及物动词，直接跟宾语 the file，to me 补充说明发给谁。"),
            ("He arrived at the office at nine.", "他九点到办公室。", "arrive 是不及物动词，地点前加 at，at the office 是介词短语。"),
            ("What happened this morning?", "今天早上发生了什么？", "happen 是不及物动词；这里 what 自己当主语，直接用 happened。"),
            ("The test failed again.", "这个测试又失败了。", "fail 表示“事情失败”是不及物动词，后面不带宾语。"),
        ],
        contrasts=[
            ("He arrived the office.", "He arrived at the office.", "arrive 是不及物动词，后面不能直接跟地点名词，要加介词 at。"),
            ("She sent yesterday.", "She sent the file yesterday.", "send 是及物动词，必须交代发的是什么（宾语），不能空着。"),
            ("Please listen the teacher.", "Please listen to the teacher.", "listen 是不及物动词，后面接听话对象要用 listen to。"),
        ],
        mistakes=[
            ("He arrived the office.", "把中文“到办公室”的顺序直接搬进英语，漏掉了介词 at。", "把 arrive at 当成一个整体块来背，接地点先想到介词。"),
            ("She sent yesterday.", "及物动词 send 后面缺了宾语，听的人不知道发了什么。", "见到 send、write、check 就检查后面有没有具体的名词。"),
            ("We arrived to the office.", "误以为 arrive 和 go 一样都能用 to，搭配错了介词。", "记固定搭配 arrive at（小地点）和 arrive in（大地方），不用 to。"),
        ],
        summary="口诀：及物伸手拿宾语（send the file），不及物说完就停住（arrive / happen）；要接地点或对象，中间垫介词桥（at / to / for）。",
        review_tip="第二天复习时盖住讲解，自己默写 arrive at、listen to、wait for，再把 He arrived the office 写在纸上改对三遍。",
        prerequisite="已学 G08 be 动词与 G06 句子成分，知道主语和动作大概是什么。",
        practice=[
            q_choice(
                "选出空格处正确的词：The train arrived ____ the station at eight.",
                ["to", "at", "in", "不填介词"], 1,
                "station（车站）是小地点，arrive 是不及物动词，接小地点用 arrive at。arrive to 是错误搭配；in 接大城市；不填介词就会出现 He arrived the office 同类错误。",
                key_point="arrive at 接小地点", difficulty=1,
            ),
            q_choice(
                "下面四个句子中，及物动词 send 用得正确的是哪一句？",
                [
                    "He sent yesterday afternoon.",
                    "He sent the file yesterday.",
                    "He sent at the file yesterday.",
                    "He sent to yesterday.",
                ],
                1,
                "send 是及物动词，后面必须直接带宾语（the file），A 只有时间状语没交代发什么，C 多加了 at，D 后面只有 to 后面的人没有宾语，所以 B 正确。",
                key_point="及物动词后必须带宾语", difficulty=1,
            ),
            q_text(
                "fillBlank",
                "填空（填一个介词）：Please listen ____ the teacher.",
                "to",
                "listen 是不及物动词，后面要接“听谁/听什么”时必须加介词 to（listen to）。不能直接写 listen the teacher，也不用 at 或 for。",
                template="Please listen ____ the teacher.",
                key_point="listen to 固定搭配", difficulty=1,
                hint="“听某人说话”用 listen 加一个朝向前面的介词。",
            ),
            q_text(
                "errorCorrection",
                "改错：He arrived the office at nine. 请写出改正后的完整句子。",
                ["He arrived at the office at nine."],
                "arrive 是不及物动词，不能直接跟宾语 the office，要在 arrived 和 the office 之间加上介词 at，改成 He arrived at the office at nine.。",
                wrong={
                    "He arrived to the office at nine.": "arrive 不用 to 接地点，办公室是小地点，应该用 at。",
                    "He arrive at the office at nine.": "除了补介词 at，原句的过去式 arrived 也要保留，不能改成原形 arrive。",
                },
                key_point="不及物动词及物性改错", difficulty=2,
                hint="只缺一座介词小桥，动词 arrived 本身不用变。",
            ),
            q_choice(
                "选出语法正确的一句（考查 happen 的用法）：",
                [
                    "An error happened the system this morning.",
                    "An error happened this morning.",
                    "An error was happened this morning.",
                    "It happened an error this morning.",
                ],
                1,
                "happen 是不及物动词，“错误发生了”说 An error happened 即可。A 后面多跟了宾语；C 错用被动（happen 不用被动，没有 was happened）；D 把宾语 an error 硬塞在 happen 后面。",
                key_point="happen 不带宾语也不用被动", difficulty=2,
            ),
            q_order(
                "按中文意思排列英文词块：请把这份报告发给经理。（用 Please 开头）",
                "Please send the report to the manager.",
                "Please 开头表示客气请求，接着是动词原形 send，send 是及物动词直接带宾语 the report，最后 to the manager 说明发给谁。",
                extra=["Send the report to the manager please."],
                key_point="及物动词带宾语句序", difficulty=2,
            ),
            q_multi(
                "下面哪些句子语法正确？（多选）",
                [
                    "We checked the logs yesterday.",
                    "The train arrived the airport.",
                    "They waited for the bus.",
                    "Listen me, please.",
                ],
                [0, 2],
                "A 中 check 是及物动词，正确带宾语 the logs；C 中 wait 是不及物动词，正确用了 wait for。B 错在 arrived 后直接跟 the airport（缺 at）；D 错在 listen 后缺介词 to。",
                key_point="及物与不及物搭配判断", difficulty=2,
            ),
            q_text(
                "translation",
                "翻译：他昨天到达了北京。（用一般过去时，写出完整英文句子）",
                ["He arrived in Beijing yesterday.", "Yesterday he arrived in Beijing."],
                "北京是大城市，用 arrive in；“昨天”说明用过去式 arrived，时间 yesterday 放句首或句尾都可以。不要写成 arrive Beijing 漏掉 in。",
                wrong={
                    "He arrived Beijing yesterday.": "arrive 是不及物动词，到达城市要用 arrive in Beijing。",
                    "He arrived to Beijing yesterday.": "arrive 不接 to，大城市固定搭配是 arrive in。",
                },
                key_point="arrive in 大地点翻译", difficulty=2,
            ),
        ],
        transfer=[
            q_choice(
                "情境：你坐飞机去上海出差。选出正确的词补全句子：We arrived ____ Shanghai at six in the evening.",
                ["at", "to", "in", "for"], 2,
                "Shanghai 是大城市，arrive 接大城市用 arrive in Shanghai。at 接小地点，to 不与 arrive 搭配，for 常和 leave 搭配（leave for Shanghai 动身去上海）而非 arrive。",
                key_point="arrive in 接大城市迁移", difficulty=2,
            ),
            q_text(
                "errorCorrection",
                "改错（考查 wait 的用法）：They waited the taxi outside the office. 写出改正后的完整句子。",
                [
                    "They waited for the taxi outside the office.",
                    "They waited outside the office for the taxi.",
                ],
                "wait 作“等待”讲是不及物动词，等待的对象前要加介词 for（wait for the taxi）。outside the office 放句中或句尾位置合适即可。",
                wrong={
                    "They waited to the taxi outside the office.": "等待的对象不用 to，wait 接宾语对象是固定搭配 wait for。",
                },
                key_point="wait for 不及物动词搭配", difficulty=2,
            ),
            q_text(
                "translation",
                "翻译：请检查这份文件。（用 Please 开头，check 后面直接跟宾语）",
                ["Please check the file.", "Please check this file.", "Check the file please.", "Check this file please."],
                "check 是及物动词，直接说 Please check the file 或 Please check this file 都正确，句末加 please 也很礼貌。注意 check 后面不要画蛇添足加介词。",
                wrong={
                    "Please check to the file.": "check 作“检查”是及物动词，后面直接跟宾语 the file，不需要 to。",
                },
                key_point="及物动词祈使句迁移", difficulty=1,
            ),
            q_free(
                "自由造句（自评）：用英语写两句昨天早上的真实或想象经历——第一句用 arrived 说明自己到了哪个地点（带介词），第二句用 sent 说明你发了什么东西（带宾语）。",
                "I arrived at the office at eight thirty. Then I sent the report to my manager.",
                [
                    "第一句用了 arrived，并且地点前正确加了 at 或 in（没有直接 arrive 地点）。",
                    "第二句用了 sent（send 的过去式），后面直接跟了明确的宾语（如 the report / the email）。",
                    "两句首字母大写、句末有标点，时间或地点词位置合理，读起来意思完整。",
                ],
                "对照示例检查：不及物动词 arrived 后面接地点有没有介词桥，及物动词 sent 后面有没有接住动作的名词宾语。两句都满足就过关。",
                key_point="及物与不及物自主造句", difficulty=3,
            ),
        ],
    ),

    make_section(
        "G09", "do/does/did", "do-does-did",
        "do/does/did：疑问、否定与强调的帮手", order=2,
        objective="学完能说清 do/does/did 作助动词时本身没有“做”的词义，能选用 do/does/did 构成疑问、否定和强调，并保证后面的实义动词还原成原形。",
        explanation=(
            "do 有两份工作：一份是实义动词“做”（如 do my homework 做作业，它有实际意思）；另一份是当“助手”，也就是助动词。"
            "助动词 do/does/did 本身不翻译成“做”，只是出来帮忙干活：一是帮忙把普通动词句变成疑问句（Do you like it? / Does he work here?）；"
            "二是帮忙构成否定句（don't like / doesn't work / didn't go）；三是放在肯定句的实义动词前表示“确实、真的、千万要”来加强语气（I do like this app! 我真的很喜欢这个应用！He did finish it. 他确实做完了。）。"
            "用哪个人称或时间呢？一般现在时里 I/you/we/they 用 do，he/she/it（第三人称单数）用 does；过去时用 did（所有人称通用）。"
            "最关键的一条铁律：do/does/did 一旦当助手出场，人称和过去时间的变化都由它背着，后面的实义动词必须还原成原形！"
            "所以是 Does she work（不是 works）、He didn't go（不是 went）、I do like（不是 likes）。"
        ),
        why="很多初学者写出了 Does she likes 或 Did you sent，就是因为忘了 do/does/did 已经替动词承担了变化；再加上否定疑问，句子一下就乱了。",
        scenarios=[
            "询问同事平时是否检查代码、现在是否有空或昨天是否发了邮件",
            "礼貌地说明自己没收到邮件、昨天没能参加会议等否定情况",
            "想强调“我是真的看了这份报告”或“昨天确实发过邮件了”让对方放心",
        ],
        rules=[
            "do/does/did 作助动词时后面必须跟动词原形：现在时 I/you/we/they 用 do、三单 he/she/it 用 does，过去时统一用 did。",
            "疑问句把 do/does/did 放到主语前（Does he work?），否定句在 do/does/did 后加 not（didn't work，常缩写），后面动词都要还原。",
            "强调用法是把 do/does/did 放在肯定句实义动词前表示“确实”，动词同样用原形：I do agree.（我确实同意。）",
            "如果句子里出现两个 do/does，要看清位置：Does he do... 里第一个 does 是助手，第二个 do 才是实义动词“做”。",
        ],
        examples=[
            ("Does he work on weekends?", "他周末上班吗？", "does 是助动词表示现在时三单，后面 work 用原形。"),
            ("She didn't send the email.", "她没有发那封邮件。", "didn't（did not）是过去时否定助手，send 还原原形，不能写 didn't sent。"),
            ("I do like your idea.", "我真的很喜欢你的主意。", "do 放在肯定句实义动词 like 前表强调“确实、真的”，本身不译作“做”。"),
            ("Does he do his homework every day?", "他每天都做作业吗？", "第一个 does 是助动词（提问用），第二个 do 是实义动词“做”（do homework）。"),
        ],
        contrasts=[
            ("Does she likes this app?", "Does she like this app?", "does 已经承担了三单变化，后面的实义动词 likes 要还原成原形 like。"),
            ("He didn't went to the office.", "He didn't go to the office.", "didn't 是过去时助手，后面动词必须还原，went 要变回原形 go。"),
            ("Did you checked the logs yesterday?", "Did you check the logs yesterday?", "句首已有 Did 表示过去时间，checked 要去掉 -ed 还原成 check。"),
        ],
        mistakes=[
            ("Does she works here?", "看到三单主语 she 就习惯性地给动词加 s，忽略了句首的 does。", "圈出句中的 does/did，立刻把后面的动词改成原形。"),
            ("I didn't saw the bug.", "把过去式 saw 塞进了 didn't 后面，造成“双重过去”错误。", "记住过去只过去一次：didn't 在过去，后面用原形 see。"),
            ("Does he does the cleaning?", "把助动词 does 和实义动词“做”do 混成一个，后面多加了 s。", "问句结构是 Does + 主语 + do（原形），两个词各司其职。"),
        ],
        summary="口诀：do/does/did 是助手不是“做”，疑问句首站、否定加 not、强调放动前；人称时间它来扛，后面动词必还原。",
        review_tip="隔天用 do、does、did 各造一句疑问和一句否定，再写一句带 do 或 did 的强调句，检查每个助动词后面的动词是不是原形。",
        prerequisite="已学 G08 be 动词，知道一般现在时的第三人称单数概念。",
        practice=[
            q_text(
                "fillBlank",
                "填空（用 do / does / did 填空）：____ she like this new app?（她平时喜欢吗，用一般现在时）",
                "Does",
                "一般现在时、主语是第三人称单数 she，助动词用 Does（句首大写）。do 不配三单，did 用于过去时，与“平时喜欢”的一般现在时语境不符。",
                template="____ she like this new app?",
                key_point="does 引导现在时三单疑问", difficulty=1,
            ),
            q_text(
                "fillBlank",
                "填空（用 do / does / did 填空）：He ____ not come to the meeting yesterday.（他没来）",
                "did",
                "句中有明确的过去时间词 yesterday，否定句要请 did 帮忙，did not 缩写为 didn't，后面 come 保持原形。do/does 只能用于现在时。",
                template="He ____ not come to the meeting yesterday.",
                key_point="did not 过去时否定", difficulty=1,
            ),
            q_choice(
                "句子 She doesn't know the answer. 中，doesn't 的作用是什么？",
                [
                    "表示实义动词“做”，意思是她不做事",
                    "只是助动词，帮忙构成否定句，本身不翻译成“做”",
                    "表示强调，意思是她确实知道答案",
                    "是一个名词，作主语的补充说明",
                ],
                1,
                "doesn't（does not）在这里是助动词，负责带上第三人称单数和否定意义，真正的动作意思在 know 上。因为句子是否定句，C 说反了；它也不表示“做”或当名词。",
                key_point="助动词辨析（无词义表否定）", difficulty=1,
            ),
            q_choice(
                "句子 I do understand your point. 中，do 表达了什么意思？",
                [
                    "做了某件事（实义动词）",
                    "构成一般疑问句",
                    "构成否定句",
                    "加强语气，表示“确实、真的”",
                ],
                3,
                "这句话本身是肯定句，动词是 understand，do 放在它前面只是加强语气，意思是“我确实理解你的意思”。疑问句 do 要在主语前，否定句要有 not，这里都没有。",
                key_point="do 的强调用法", difficulty=2,
            ),
            q_choice(
                "选出空格处正确的动词形式：Did they ____ the server last night?",
                ["restarted", "restarting", "restart", "restarts"],
                2,
                "句首已经有 Did 承担过去时间，后面的实义动词 restart（重启）必须用原形。restarted 是过去式/过去分词，restarting 是现在分词，restarts 是三单形式，都不能跟在 did 后面。",
                key_point="did 后接动词原形", difficulty=1,
            ),
            q_text(
                "errorCorrection",
                "改错：Does he needs more time? 写出改正后的完整句子。",
                ["Does he need more time?", "Does he need more time"],
                "Does 是第三人称单数的助动词，后面的实义动词 needs 要还原成原形 need。need 在这里表示“需要”，后面接宾语 more time。",
                wrong={
                    "Does he needs more time.": "只把问号改了没改动词，Does 后面仍要用原形 need。",
                },
                key_point="does 后动词还原改错", difficulty=1,
            ),
            q_text(
                "sentenceTransform",
                "句型转换：把陈述句 She works from home on Fridays. 改成一般疑问句（写出完整英文问句）。",
                ["Does she work from home on Fridays?"],
                "普通实义动词 works 的句子变一般疑问句要请 does 到句首（首字母大写），主语 she 跟在后面，works 还原成原形 work，其余照抄并把句号改问号。",
                rules=[
                    (r"does she works", "does 后面的 works 要去掉 s，用原形 work。"),
                    (r"is she work", "work 是普通实义动词不是 be，不能用 is 提问，要用 Does。"),
                ],
                key_point="陈述句转 does 疑问句", difficulty=2,
            ),
            q_text(
                "sentenceTransform",
                "句型转换：把句子 They checked the code. 改成否定句（用缩写 didn't，写出完整英文句子）。",
                ["They didn't check the code."],
                "过去时普通动词的否定用 didn't（did not），后面的过去式 checked 必须还原成原形 check：They didn't check the code.。",
                wrong={
                    "They didn't checked the code.": "didn't 后面的动词要还原，checked 要去掉 -ed 改成 check。",
                    "They don't checked the code.": "过去动作的否定用 didn't 而不是 don't，且后面要用动词原形。",
                },
                key_point="过去时否定句转换", difficulty=2,
            ),
        ],
        transfer=[
            q_choice(
                "同事昨天说“我忘了回复客户”，你想强调“我昨天明明回复了邮件”，选出语气最恰当的一句：",
                [
                    "I do reply to the email yesterday.",
                    "I did reply to the email yesterday.",
                    "I did replied to the email yesterday.",
                    "I do replied to the email yesterday.",
                ],
                1,
                "yesterday 表明是过去的事，强调句用 did + 动词原形 reply，表示“昨天确实回复了”。A 的 do 与 yesterday 时间冲突，C 和 D 都在 did/do 后错误地用了过去式 replied。",
                key_point="did 强调过去动作", difficulty=3,
            ),
            q_text(
                "fillBlank",
                "填空：Do you cook at home? 作否定回答：No, I ____ cook at home.",
                "don't",
                "问句用 Do 提问，否定回答沿用 do 家族：I don't cook at home（= I do not cook）。不用 doesn't（主语不是三单）也不用 didn't（问的是平时习惯，不是过去）。",
                template="No, I ____ cook at home.",
                key_point="do 否定回答一致", difficulty=2,
                hint="问句开头是 Do，主语是 I，否定形式也用 do 的缩写。",
            ),
            q_choice(
                "在句子 Does this machine do the job well? 中，第一个 does 和后面的 do 分别是什么身份？",
                [
                    "两个都是实义动词“做”",
                    "两个都是助动词，没有实际意思",
                    "does 是助动词（帮助提问），do 是实义动词（表示“完成、做这份工作”）",
                    "does 是实义动词，do 是系动词",
                ],
                2,
                "句首 Does 只是帮忙把一般现在时三单的句子变成问句，本身没“做”的意思；主语后面的 do the job 是“做这份工作”，do 在这里是实义动词原形（跟在 does 后不用加 s 也正好吻合）。",
                key_point="助动词与实义动词同句辨析", difficulty=3,
            ),
            q_free(
                "自由造句（自评）：想象你在跟一个误会你的同事解释，写三句短句：1）用 Do 或 Does 问他平时是否检查邮件；2）用 didn't 否认自己昨天关闭了某个文件（用 close）；3）用 do 或 did 强调你今天确实检查了代码。",
                "Do you check your emails every day? I didn't close the file yesterday. I do check the code today.",
                [
                    "第 1 句以 Do/Does 开头，主语和助动词人称匹配，后面动词用原形并以问号结尾。",
                    "第 2 句用 didn't + 动词原形表达昨天的否定，后面没有接过去式或三单形式。",
                    "第 3 句在肯定句实义动词前用了 do/did 表强调，动词保持原形，句意通顺。",
                ],
                "这三句分别考查助动词的三大职责：提问、否定、强调。自评时重点盯住一个点：三句里实义动词的词尾有没有都被还原成原形。",
                key_point="助动词三用法综合迁移", difficulty=3,
            ),
        ],
    ),

    make_section(
        "G09", "have", "have",
        "have：是“拥有/吃”，还是完成时帮手？", order=3,
        objective="学完能区分 have/has 作实义动词（表示拥有、吃）和作完成时助动词（如 has finished）的不同作用，并写出 Does she have...? 等正确形式。",
        explanation=(
            "have 是英语里最忙的词之一，先学会看它的两张脸。第一张脸是实义动词，意思很具体：表示“拥有”（I have a car. 我有一辆车。She has two brothers. 她有两个哥哥。），"
            "或者表示“吃、喝”（have breakfast 吃早饭、have lunch 吃午饭、have coffee 喝咖啡）。have 的第三人称单数是 has（不是 haves），过去式是 had。"
            "第二张脸是助动词，用来帮忙搭“完成时”这座桥：have/has 后面跟一个过去分词（常带 -ed，如 finished、worked、checked，也有 sent 这样不规则的形式），"
            "比如 He has finished the report.（他已经把报告写完了。）这里的 has 千万不要翻译成“他拥有完成”，它只是在帮 finished 表达“已经完成了”，具体完成时的规则我们 G19 会细学，现在先会认。"
            "还有一个特别实用的点：当 have 作实义动词表示“拥有”时，变一般疑问句和否定句通常请 do/does 帮忙——Do you have a pen?（你有笔吗？）、Does she have a car? / She doesn't have a car.，"
            "注意用了 does 之后，后面的 have 要用原形，不能写 Does she has！"
        ),
        why="分不清 has a car 和 has finished，就会把“他有一台电脑”和“他已经做完测试”搅在一起；把 Does he have 写成 Does he has 也是高频扣分点。",
        scenarios=[
            "谈论自己或家人拥有什么东西，或者询问同事有没有某个工具、账号",
            "点餐或聊日常三餐时，说吃早饭、午饭、喝咖啡",
            "汇报进度时说某人已经完成某项工作（见到 has finished 能看懂是在说完成）",
        ],
        rules=[
            "have 后面直接跟“拥有的东西”或三餐名词时是实义动词；I/you/we/they 用 have，he/she/it 用 has（不用 haves）。",
            "have/has 后面紧跟动词的过去分词（如 finished、worked、checked）时，have/has 是完成时助动词，意思是“已经……”，后面不接宾语式动词原形。",
            "have 表示“拥有”变疑问或否定时请 do/does 帮忙（Do you have...? / She doesn't have...），用了 does 后 must 用原形 have，绝不写 does...has。",
            "区分口诀：has 后面是名词（车、午饭）多半是“拥有/吃”，has 后面是过去分词（finished）就是完成时帮手。",
        ],
        examples=[
            ("She has a new laptop.", "她有一台新笔记本电脑。", "has 后面跟名词短语 a new laptop，是实义动词“拥有”，have 的三单用 has。"),
            ("We have lunch at twelve.", "我们十二点吃午饭。", "have lunch 是固定搭配“吃午饭”，have 在这里是实义动词“吃”。"),
            ("He has finished the report.", "他已经写完报告了。", "has 后面跟过去分词 finished，has 是完成时助动词，翻译成“已经”。"),
            ("Does she have any questions?", "她有什么问题吗？", "have 表示“拥有”，一般疑问句请 Does 开头，后面的 has 还原成原形 have。"),
        ],
        contrasts=[
            ("She have two dogs.", "She has two dogs.", "一般现在时主语是第三人称单数 she，实义动词 have 要用三单形式 has。"),
            ("Does he has a car?", "Does he have a car?", "句首用了助动词 Does，后面的实义动词要还原成原形 have，不能用 has。"),
            ("He has finish the work.", "He has finished the work.", "has 作完成时助动词时，后面要跟过去分词 finished，不能用动词原形 finish。"),
        ],
        mistakes=[
            ("Does she has a bike?", "知道疑问句要用 does，却忘了把后面的 has 还原成 have。", "看到 Does 开头，就在后面动词上画横线提醒自己写 have 原形。"),
            ("We has lunch at twelve.", "主语 We 是复数不是第三人称单数，不能用 has。", "记住只有 he/she/it 等单数主语用 has，I/we/they/you 都用 have。"),
            ("把 He has finished. 翻译成“他拥有完成”。", "把完成时助动词 has 当成了“拥有”来直译，不理解 has 后面是过去分词。", "看到 has/have 后面紧跟 -ed 或过去分词，先翻译成“已经……了”。"),
        ],
        summary="口诀：has 后跟名词是“有/吃”（三单用 has），has 后接分词（finished）是完成时帮手；表示“有”问与否，请 do/does 来、has 还原成 have。",
        review_tip="复习时找五句含 have 或 has 的英文短句，逐一标注它是实义动词（写出中文意思）还是助动词（圈出后面的过去分词）。",
        prerequisite="已学 G08 be 动词，了解动词原形和三单的基本概念。",
        practice=[
            q_choice(
                "选出空格处正确的词：My sister ____ a small cat.",
                ["have", "has", "haves", "having"], 1,
                "My sister 是第三人称单数，表示“拥有一只猫”用 have 的三单形式 has。have 用于 I/you/we/they 或复数主语；haves 不是正确拼写。",
                key_point="have 三单形式 has", difficulty=1,
            ),
            q_choice(
                "句子 They have finished the test. 中，have 是什么身份？",
                [
                    "实义动词，表示“拥有”",
                    "实义动词，表示“吃”",
                    "助动词，与 finished 一起表示“已经完成了”",
                    "系动词，相当于 is",
                ],
                2,
                "have 后面紧跟的是过去分词 finished（完成），不是名词或三餐，所以 have 在这里是完成时助动词，帮助表达“已经完成测试了”。",
                key_point="have 助动词身份辨析", difficulty=1,
            ),
            q_text(
                "fillBlank",
                "填空：We ____ lunch at school every day.（吃午饭）",
                "have",
                "主语 We 是复数（非三单），have lunch 是固定搭配“吃午饭”，这里 have 是实义动词原形。不能填 has（不配 We）也不能填 finish。",
                template="We ____ lunch at school every day.",
                key_point="have lunch 实义用法", difficulty=1,
            ),
            q_text(
                "fillBlank",
                "填空（只填句首一个词）：____ your brother have a bike?（你哥哥有一辆自行车吗）",
                "Does",
                "一般疑问句开头用第三人称单数助动词 Does，后面 have 已经给好了原形：Does your brother have a bike? 不能写 Has（那是把 have 当完成时助手用，后面却接了名词 a bike）。",
                template="____ your brother have a bike?",
                key_point="Does...have 疑问结构", difficulty=1,
                hint="主语 your brother 是第三人称单数，have 表示拥有时句首用 Does。",
            ),
            q_text(
                "fillBlank",
                "填空：She doesn't ____ any brothers.（填 have 的正确形式）",
                "have",
                "助动词 doesn't（does not）后面必须接动词原形，所以填 have，不能写 has 或 haves。整句意思是“她没有兄弟”。",
                template="She doesn't ____ any brothers.",
                key_point="doesn't 后接 have 原形", difficulty=1,
            ),
            q_text(
                "errorCorrection",
                "改错：Does she has finished her homework?（她完成家庭作业了吗？）写出正确的完成时疑问句。",
                ["Has she finished her homework?"],
                "has finished 是完成时结构（has 是助动词，finished 是过去分词），变疑问句直接把助动词 Has 提到主语前：Has she finished her homework? 不能再在前面加 Does，否则变成两个助动词抢位置。",
                wrong={
                    "Does she have finished her homework?": "完成时已经有助动词 has，疑问句把 has 提前即可，不用 Does 重复帮忙。",
                },
                key_point="完成时 have/has 提前提问", difficulty=3,
            ),
            q_text(
                "sentenceTransform",
                "句型转换：把 He has a new phone.（他有一部新手机）改成否定句（用 doesn't 的完整写法 do not / doesn't 均可，写出完整句子）。",
                ["He doesn't have a new phone."],
                "have 在这里是实义动词“拥有”，否定句请 doesn't 帮忙，has 还原成原形 have：He doesn't have a new phone.。系统同时接受 He does not have... 写法。",
                wrong={
                    "He doesn't has a new phone.": "doesn't 后面要用动词原形，has 要还原成 have。",
                    "He hasn't a new phone.": "英式英语里也可见 hasn't (got) a new phone 的说法；本题指定练 doesn't / do not 结构，请写 He doesn't have a new phone.。",
                },
                key_point="have 实义动词否定句", difficulty=2,
            ),
            q_text(
                "translation",
                "翻译：她已经检查完代码了。（用现在完成时 has + 过去分词 checked，写出完整英文句子）",
                ["She has checked the code."],
                "主语 She 是第三人称单数，完成时助动词用 has，后面接 check 的过去分词 checked（规则变化加 -ed）：She has checked the code.。注意 has 不是“拥有”。",
                wrong={
                    "She has check the code.": "has 作完成时助动词时后面要接过去分词，checked 不能写成原形 check。",
                    "She have checked the code.": "主语 She 是第三人称单数，助动词要用 has 不能用 have。",
                },
                key_point="has finished 类完成时初步", difficulty=2,
            ),
        ],
        transfer=[
            q_choice(
                "选出 have 用法完全正确的一组句子（注意两句分别是“吃”和“完成”）：",
                [
                    "He has breakfast at seven. / They have finished their work.",
                    "He have breakfast at seven. / They has finished their work.",
                    "He has breakfast at seven. / They has finished their work.",
                    "He is have breakfast at seven. / They finished have work.",
                ],
                0,
                "第一句主语 He 用 has breakfast（吃早饭），第二句主语 They 是复数用 have finished（完成工作），两句的 have 身份和形式都配对了。B、C 都有主谓搭配错误（He have / They has），D 结构混乱。",
                key_point="have 两种身份混合辨析", difficulty=2,
            ),
            q_text(
                "fillBlank",
                "填空：Look! The children ____ already eaten their lunch.（用 have 的正确形式填空，eaten 是 eat 的过去分词）",
                "have",
                "The children 是复数主语（= they），现在完成时助动词用 have，already eaten 是“已经吃过了”。has 只能配单数第三人称，这里不能填 has。",
                template="The children ____ already eaten their lunch.",
                key_point="复数主语完成时 have", difficulty=2,
            ),
            q_text(
                "sentenceTransform",
                "句型转换：把 I have some questions about the project. 改成一般疑问句（主语 I 改为 you，some 改为 any，写出完整句子）。",
                ["Do you have any questions about the project?"],
                "have 在这里是实义动词“拥有/有”，主语改成 you 后句首加 Do，have 用原形；some 在一般疑问句里换成 any，其余照写并把句号改问号。",
                wrong={
                    "Do you has any questions about the project?": "句首用了 Do，后面的动词要用原形 have，不能写 has。",
                    "Does you have any questions about the project?": "主语已经改成 you，助动词要用 Do 而不是只配三单的 Does。",
                },
                key_point="have 实义疑问句迁移", difficulty=2,
            ),
            q_free(
                "自由造句（自评）：请写两句话介绍你自己或朋友：第一句用 have/has 表示“拥有”一样东西（如书、车、电脑）；第二句用 have/has finished 或 checked 说一件已经做完的事。",
                "I have a new bike. My friend has finished her homework.",
                [
                    "第一句 have/has 后接的是具体名词（东西），与主语单复数搭配正确（I have / He has）。",
                    "第二句用了 have/has + 过去分词（如 finished/checked），动词用对了过去分词形式。",
                    "两句首字母大写、标点正确，没有把 has 都误用成 have 或反过来。",
                ],
                "自评时看有没有把两个 have 分清：第一句里的 have/has 能换成中文“有”，第二句里的 have/has 要换成中文“已经”才通顺。",
                key_point="have 双语境造句", difficulty=3,
            ),
        ],
    ),

    make_section(
        "G09", "be 的辅助作用", "be-auxiliary",
        "be 的两张面孔：系动词与助动词", order=4,
        objective="学完能根据 be 后面跟的是什么（名词/形容词/介词短语，还是 -ing 或过去分词）判断 be 是系动词还是助动词，并正确理解和改写简单句子。",
        explanation=(
            "be 动词（am/is/are/was/were）在句子里经常坐两个位置，判断它的身份不用猜，口诀就一句：看 be 后面跟谁！"
            "第一种是系动词（像一座桥，把主语和它的身份、状态连起来）：be 后面跟的是名词（a teacher 一名老师）、形容词（ready 准备好了 / happy 开心）或介词短语（at home 在家）。"
            "比如 She is a teacher. 里 is 后面是名词 a teacher，这里的 is 带“是”的意思，它是系动词；She is ready.（她准备好了）is 后面是形容词 ready，也是系动词。"
            "第二种是助动词（给后面的动作动词当帮手，be 本身不翻译“是”）：be 后面跟动词 -ing 形式（working / cleaning），是在帮忙表达“正在做”（She is working now. 她现在正在工作，这叫进行时，G16 细学）；"
            "be 后面跟动词的过去分词（made / cleaned，很多以 -ed 结尾），是在帮忙表达“被……”，比如 These bags are made in China.（这些包是中国制造的）或 The window is cleaned.（窗户被打扫了），这叫被动语态，G22 细学。"
            "初学的你只要先做到：看到 is working 知道 is 是帮手（不是“是”），看到 is made 知道是“被制造”，看到 is a teacher 知道是系动词“是一名老师”。"
            "而且只要句子里有 be（不管是系动词还是助动词），变一般疑问句都是把 be 直接提到主语前面（Is she a teacher? / Is she working?），不用请 do 来！"
        ),
        why="如果把 She is a teacher 和 She is working 里的 is 都当成“是”，就会把正在工作的句子翻成“她是一名工作”；疑问句里写成 Does she is... 也是典型错误。",
        scenarios=[
            "介绍一个人的职业、身份或当前状态（老师、学生、忙、空闲）",
            "描述此刻别人正在做的事情（正在工作、正在开会）",
            "看产品标签或说明时读懂“由哪里制造/被谁制作”这类表达",
        ],
        rules=[
            "判断 be 身份只看后面：be 后接名词、形容词或介词短语（表示主语是谁/怎么样）时是系动词；be 后接动词 -ing 或过去分词时是助动词。",
            "be 后接动词 -ing（如 is working）表示“正在……”（进行时初步）；be 后接过去分词（如 is made）表示“被……”（被动初步），这里 be 都不翻译成“是”。",
            "只要句中有 be 动词（am/is/are/was/were），变一般疑问句直接把 be 提到主语前（Is she...? / Are they...?），不用再加 do 或 does。",
        ],
        examples=[
            ("She is a teacher.", "她是一名老师。", "is 后面是名词短语 a teacher（表身份），is 是系动词，可译为“是”。"),
            ("They are working in the office now.", "他们现在正在办公室工作。", "are 后面跟 working（动词 -ing），are 是助动词，一起表达“正在工作”。"),
            ("These bikes are made in China.", "这些自行车是中国制造的。", "are 后面跟过去分词 made，are 是助动词，be made 表示“被制造”。"),
            ("The soup is hot.", "这汤很烫。", "is 后面是形容词 hot（表状态），is 是系动词，把主语和“烫”连起来。"),
        ],
        contrasts=[
            ("Is she work in the bank?", "Does she work in the bank?", "work 是普通实义动词且句中没有 -ing，不能用 is 提问；要用 does 并把 work 用原形。"),
            ("Does she is a teacher?", "Is she a teacher?", "句中有系动词 is，直接提 is 到句首即可，不要加 does（一个句子这里不需要两套助手）。"),
            ("He is works now.", "He is working now. 或 He works now.", "is 作助动词时要和动词 -ing（is working）搭配；如果想用一般现在时 works 表习惯，就不能在前面加 is。"),
        ],
        mistakes=[
            ("把 She is working. 翻译成“她是一个工作”。", "没看到 working 是动词 -ing 形式，把 is 当成系动词“是”来翻译。", "is 后面是 -ing 动词就先想到“正在做某事”，is 本身不翻成“是”。"),
            ("Does he is a doctor?", "以为所有疑问句都要加 does，在已经有 is 的句子里又加了 does。", "记口诀“有 be 用 be”：有 is 就直接 Is he... 开头。"),
            ("He is make the bed.", "be 后接过去分词要用过去分词形式，而 make 是原形；若想表达“正在铺床”则要用 making。", "检查 be 后面的动词形式：-ing 表正在，过去分词（made）表被动，别用原形夹在中间。"),
        ],
        summary="口诀：be 后名词形容介词短语，be 就是系动词“是”；be 后 -ing 是“正在”、过去分词是“被”，be 变身助动词；问句提 be 不加 do。",
        review_tip="隔一天各抄一句 is a teacher、is working、is made 结构的句子，在旁边标上“系”或“助”，并各改成一般疑问句检验一遍。",
        prerequisite="已学 G08 be 动词 am/is/are 的基本搭配与缩写。",
        practice=[
            q_choice(
                "句子 She is a teacher. 中，is 是什么身份？",
                ["完成时助动词", "系动词（连接主语和身份）", "实义动词“做”", "情态动词"],
                1,
                "is 后面跟的是名词短语 a teacher，说明主语“是谁”，所以 is 是系动词（也叫连系动词），起连接作用，译为“是”。",
                key_point="be 系动词身份判断", difficulty=1,
            ),
            q_choice(
                "句子 They are working now. 中，are 后面跟的是动词 -ing，are 是什么身份？",
                ["系动词，译为“是”", "实义动词，表示拥有", "助动词，帮助构成进行时态（正在）", "名词性物主代词"],
                2,
                "are 后面紧跟 working（动词 -ing），说明 are 在帮动词表达“正在发生”，此时 are 是助动词，整句译为“现在正在工作”，不能把 are 单独翻成“是”。",
                key_point="be 助动词与 -ing 搭配", difficulty=1,
            ),
            q_choice(
                "句子 These cars are made in Japan. 中，be made（are made）表达什么含义，be 起什么作用？",
                [
                    "表示“正在制造”，are 是系动词",
                    "表示“被制造”，are 是帮助表达被动的助动词",
                    "表示“拥有”，are 是实义动词",
                    "表示“是一辆汽车”，are 是助动词",
                ],
                1,
                "are 后面是过去分词 made，be + 过去分词表示被动“被制造”，are 是助动词。主语 cars 是被制造的对象，所以选 B；进行时应该是 are making（正在制造）。",
                key_point="be + 过去分词初步辨析", difficulty=2,
            ),
            q_text(
                "fillBlank",
                "填空：Listen! The baby ____ crying.（用 is 或 are 填空）",
                "is",
                "主语 The baby（婴儿）是单数，be 动词用 is；is crying 里 is 是助动词，帮助表达“正在哭”。are 用于复数主语或 you。",
                template="Listen! The baby ____ crying.",
                key_point="be 与主语搭配填空", difficulty=1,
            ),
            q_text(
                "sentenceTransform",
                "句型转换：把 She is working in the garden. 改成一般疑问句（写出完整英文问句）。",
                ["Is she working in the garden?"],
                "句中有 be 动词 is（这里是帮助 working 的助动词），变一般疑问句直接把它提到主语 she 前面、首字母大写，working 保持原样，句末改问号。",
                wrong={
                    "Does she working in the garden?": "句中已经有 be 动词，不需要 does；且 working 不能和 does 搭配。",
                    "Is she work in the garden?": "只提前了 is 却把 working 改成了 work，破坏了 is working 的结构。",
                },
                key_point="be 句直接提前转换", difficulty=2,
            ),
            q_text(
                "sentenceTransform",
                "句型转换：把 He is a doctor. 改成一般疑问句（写出完整英文问句）。",
                ["Is he a doctor?"],
                "is 后面是名词 a doctor，这里的 is 是系动词。有 be 用 be，直接把 Is 放到句首，he 用小写放在后面：Is he a doctor? 不用加 does。",
                rules=[
                    (r"does he is", "句中已有 is，直接写 Is he...，不要加 Does。"),
                ],
                key_point="系动词 be 提前提问", difficulty=1,
            ),
            q_text(
                "errorCorrection",
                "改错：Do they are students? 写出改正后的正确疑问句。",
                ["Are they students?"],
                "students 前用了 are，are 是系动词。一般疑问句直接把 are 提到主语 they 前面：Are they students? 不要用 Do they are...。",
                key_point="be 疑问句不加 do", difficulty=1,
            ),
            q_text(
                "translation",
                "翻译：她正在读书。（用 is reading，read 在这里给出现在分词 reading，写出完整句子）",
                ["She is reading a book.", "She is reading."],
                "“正在读书”用进行时结构 is + reading，主语 She 是第三人称单数配 is，is 在这里是助动词不翻成“是”。",
                wrong={
                    "She is read a book.": "表示“正在读”要用 be + 动词 -ing，is 后面要用 reading 而不是原形 read。",
                },
                key_point="is working 同类进行时初步", difficulty=2,
            ),
        ],
        transfer=[
            q_multi(
                "下面哪些句子里的 be 动词是“助动词”（帮后面的动作表达正在或被）？（多选）",
                [
                    "He is happy today.",
                    "They are playing football.",
                    "My father is a cook.",
                    "This house is cleaned every week.",
                ],
                [1, 3],
                "They are playing football 和 This house is cleaned every week 中，be 后分别接 -ing 形式和过去分词，be 都是帮动作干活的助动词。而 He is happy today（接形容词）和 My father is a cook（接名词）中，be 是系动词。",
                key_point="看后面判 be 身份综合", difficulty=2,
            ),
            q_text(
                "errorCorrection",
                "改错：这句话想表达“这座桥是用石头建成的”：The bridge is make of stone.（提示：make 的过去分词是 made）请写出改正后的完整句子。",
                ["The bridge is made of stone.", "The bridge is made of stone"],
                "be 后表示“由……制成/被做成”要用过去分词 made（不是原形 make），所以正确句子是 The bridge is made of stone.，其中 is 是助动词。",
                wrong={
                    "The bridge is make of stone.": "is 后面接的是原形 make，必须改成过去分词 made。",
                },
                key_point="is made 结构改错迁移", difficulty=3,
            ),
            q_choice(
                "想和对方确认“你弟弟是一名工程师吗？”，选出正确的问句：",
                [
                    "Does your brother is an engineer?",
                    "Is your brother an engineer?",
                    "Is your brother being engineer?",
                    "Do your brother an engineer?",
                ],
                1,
                "“是一名工程师”用系动词结构 is an engineer，变疑问句直接把 Is 提前：Is your brother an engineer? A 多加了 Does，C 语序和结构错误，D 漏掉了 be 动词。",
                key_point="系动词问句新情境应用", difficulty=2,
            ),
            q_free(
                "自由造句（自评）：用同一个主语（比如 My mother 或 My best friend）写两句英语：第一句用 be 作系动词说明他/她的职业或特征（后面跟名词或形容词），第二句用 be + 动词 -ing 说他/她此刻正在做什么。",
                "My mother is a teacher. She is cooking now.",
                [
                    "第一句 be 后面是名词短语（a teacher 等）或形容词，并正确区分了 is 与主语搭配。",
                    "第二句用了 be + 动词 -ing 结构（如 is cooking / is reading），没有误写成 is + 动词原形。",
                    "两句主谓搭配一致、大小写和标点正确，翻译时第一句有“是”、第二句有“正在”的区别。",
                ],
                "对照自己的句子检查：第一句 be 后是不是名词或形容词（系动词），第二句 be 后是不是动词 -ing（助动词表正在）。两题不同结构才算真正分清。",
                key_point="系动词与助动词对比造句", difficulty=3,
            ),
        ],
    ),
]
