"""G10 sections 1-4 (陈述、否定、一般问句、特殊问句)."""
from .schema import (
    make_section, q_choice, q_multi, q_text, q_order, q_free,
)

G10_SECTIONS_A = [
    make_section(
        "G10", "陈述", "statement",
        "陈述句：把话说清楚的两条主干道", order=1,
        objective="学完能识别陈述句的两种基本骨架（主语+be+表语、主语+实义动词），写对一般现在时三单动词和基本语序，为肯否疑转换打好基础。",
        explanation=(
            "陈述句就是用来陈述事实、习惯和状态的句子，句末用句号。它有两条最常用的“主干道”："
            "第一条是“主语 + be（am/is/are）+ 表语”，表语就是跟在 be 后面说明主语“是什么、怎么样”的词，可以是名词（a teacher）、形容词（ready / busy）或介词短语（at home）。比如 The office is quiet.（办公室很安静。）"
            "第二条是“主语 + 实义动词（+ 宾语/其他）”，这里真的有一个动作。一般现在时里，主语是 I/you/we/they 时动词用原形（We check the logs every day.），"
            "主语是第三人称单数 he/she/it 或单个的人名、物件时，动词要加 -s 或 -es（She works here. / The server runs fast. / He watches TV.——watch 以 -ch 结尾加 -es）。"
            "语序上，陈述句通常是“谁/什么在前，动词紧跟着在后”（主语 → 动词 → 宾语或地点时间），不要像中文倒装那样把动词先甩出来。"
            "这一小节特别重要：拿到任何一句陈述句，先找主语、再看它的动词是 be、情态动词（如 can/will）还是普通实义动词，后面学否定句和疑问句时全靠这一步“分流”。"
        ),
        why="陈述句是所有句型转换的“原材料”。如果陈述句本身语序颠倒或三单忘加 s，接下来改否定、改疑问只会错上加错。",
        scenarios=[
            "在日报或周报里写清楚自己今天做了什么、项目进度怎么样",
            "向别人介绍自己的岗位、工作环境和团队成员的分工",
            "描述机器、软件或系统的日常运行状态",
        ],
        rules=[
            "写陈述句先写主语再写谓语动词：主语 + be + 名词/形容词/介词短语，或者主语 + 实义动词 + 宾语，句末用句号。",
            "一般现在时看到 he/she/it 或单数人名作主语，后面的普通实义动词要加 -s 或 -es（work→works，watch→watches），be 动词则用 is。",
            "拿到陈述句先给动词“分流”：看它是 be 动词、情态动词（can/will 等）还是普通实义动词，这决定后面怎么改否定和提问。",
        ],
        examples=[
            ("The team is ready for the meeting.", "团队已经为会议做好了准备。", "主语 The team + 系动词 is + 形容词短语 ready...，属于“主系表”主干道。"),
            ("She works in a small office.", "她在一家小办公室工作。", "主语 She 是第三人称单数，实义动词 work 加 s 变 works。"),
            ("They check the data every morning.", "他们每天早上检查数据。", "复数主语 They 配动词原形 check，宾语是 the data。"),
            ("My manager watches the market closely.", "我的经理密切关注市场。", "watch 以 -ch 结尾，第三人称单数加 -es 变成 watches。"),
        ],
        contrasts=[
            ("She work in Shanghai.", "She works in Shanghai.", "主语 She 是第三人称单数，一般现在时的实义动词 work 要加 s。"),
            ("Is the office quiet.", "The office is quiet.", "这是陈述句不是疑问句，主语 the office 应放在 is 前面，句末用句号。"),
            ("He is watches TV every night.", "He watches TV every night.", "watches 本身是实义动词 watch 的三单形式，前面不能再加 is。"),
        ],
        mistakes=[
            ("She work at home.", "主语是第三人称单数 she，动词却用了原形 work。", "看到 he/she/it 或单个人名，先检查实义动词词尾有没有 s。"),
            ("He is works late.", "works 已经是实义动词的三单形式，前面又叠了一个 is，两个谓语抢位置。", "一个简单句只留一个谓语核心：要么 is + 表语，要么直接用 works。"),
            ("Work she here.", "把动词放在主语前面，写成了没有问号也不合规则的语序。", "陈述句坚持“主语在前、动词在后”的顺序。"),
        ],
        summary="口诀：陈述句先找主语，be 后接表语说明“是怎样”，实义动词直接表动作（三单加 s/-es）；动词走中间，不跟 be 抢位置。",
        review_tip="复习时把本节 4 个例句抄一遍，圈出每句的主语，并在动词旁标注它是 be 动词还是普通实义动词。",
        prerequisite="已学 G08 be 动词与 G09 实义动词的基本区别。",
        practice=[
            q_choice(
                "选出空格处正确的动词形式：He ____ to work by bus every day.",
                ["go", "goes", "going", "is go"], 1,
                "主语 He 是第三人称单数，时间词 every day 表示日常习惯用一般现在时；go 以 -o 结尾，三单加 -es 变成 goes。go 是原形不配 He，going 不能单独作谓语，is go 结构错误。",
                key_point="三单动词 -es 变化", difficulty=1,
            ),
            q_choice(
                "句子 The new app runs very fast. 里，动词 runs 属于哪一条陈述句结构？",
                [
                    "主语 + be + 名词",
                    "主语 + be + 形容词",
                    "主语 + 实义动词（run 在这里表示“运行”）",
                    "主语 + 情态动词",
                ],
                2,
                "run 在这里的意思是“运行、运转”，是实义动词，runs 是它的三单形式（因为主语 The new app 是单数）。句中并没有 am/is/are，所以不属于 be 句结构。",
                key_point="陈述句动词分流", difficulty=1,
            ),
            q_text(
                "fillBlank",
                "填空：My mother ____ (teach) English in a school.（用括号内动词的正确形式）",
                "teaches",
                "My mother 是第三人称单数，teach 以 -ch 结尾，一般现在时三单要加 -es，所以填 teaches，不能写 teachs 或 teach。",
                template="My mother ____ English in a school.",
                key_point="teach 三单 teaches", difficulty=2,
            ),
            q_text(
                "errorCorrection",
                "改错：She is work in a bank. 如果想说“她在一家银行工作”（每天上班，用一般现在时），请写出正确的完整句子。",
                ["She works in a bank."],
                "work 在这里是普通实义动词“工作”，一般现在时表习惯前面不需要 is；主语 She 是三单，所以写 She works in a bank.。如果想说“她正在银行工作”才用 She is working...，本题已说明用一般现在时。",
                wrong={
                    "She is works in a bank.": "is 和 works 两个谓语叠在一起了，用一般现在时只保留 works。",
                },
                key_point="be 与实义动词不叠用", difficulty=2,
            ),
            q_order(
                "按中文意思排列英文词块：我们每天早上检查邮件。（用 check）",
                "We check emails every morning.",
                "主语 We 放最前，实义动词 check 用原形紧跟主语，宾语 emails 接在动词后，时间状语 every morning 放在句尾最自然。",
                extra=["Every morning we check emails."],
                key_point="陈述句基本语序", difficulty=1,
            ),
            q_choice(
                "下面哪一句是语序正确的陈述句？",
                [
                    "Starts the meeting at nine.",
                    "The meeting starts at nine.",
                    "The meeting at nine starts.",
                    "Starts at nine the meeting.",
                ],
                1,
                "陈述句的正常语序是“主语（The meeting）+ 谓语动词（starts）+ 时间地点（at nine）”。A 把谓语提到了主语前，像疑问句却缺助动词，C 和 D 的主谓关系被拆散。",
                key_point="陈述句主谓顺序", difficulty=1,
            ),
            q_text(
                "sentenceTransform",
                "句型转换：把一般过去时的句子 They finished the work last night. 按现在的习惯改写成一般现在时（把 last night 换成 every night，写出完整句子）。",
                ["They finish the work every night."],
                "时间词换成 every night 后用一般现在时；主语 They 是复数，动词用原形 finish，所以是 They finish the work every night.。注意不能把 finished 直接留下。",
                wrong={
                    "They finishes the work every night.": "主语 They 是复数，动词用原形 finish，不加 s。",
                },
                key_point="时间词与动词形式一致", difficulty=2,
            ),
            q_text(
                "translation",
                "翻译：我们的办公室在市中心。（提示：用 in the city center，写出完整英文句子）",
                ["Our office is in the city center.", "Our office's in the city center."],
                "表示“在某地”用 be + 介词短语，主语 Our office 是单数所以用 is：Our office is in the city center. 不要漏掉 be 动词。",
                wrong={
                    "Our office in the city center.": "中文可以只说“办公室在市中心”，但英文这里必须保留系动词 is。",
                },
                key_point="主系表陈述句翻译", difficulty=2,
            ),
        ],
        transfer=[
            q_choice(
                "情境：你在向新同事介绍团队日常。选出正确的一句：",
                [
                    "Our team meet every Monday.",
                    "Our team meets every Monday.",
                    "Our team is meet every Monday.",
                    "Every Monday our team meet.",
                ],
                1,
                "主语 Our team 在这里作为一个整体是单数概念（= it），every Monday 表示习惯，meet 要加 s 变 meets：Our team meets every Monday.。A 漏了 s，C 多了一个 is。",
                key_point="单数团队主语三单迁移", difficulty=2,
            ),
            q_text(
                "fillBlank",
                "填空：The train ____ (arrive) at nine every morning.（用括号内动词的正确形式）",
                "arrives",
                "The train 是单数第三人称，every morning 表示规律，arrive 以元音字母 e 结尾直接加 -s 变 arrives。这里 arrive 作谓语，后面接 at nine 介词短语。",
                template="The train ____ at nine every morning.",
                key_point="arrive 三单与陈述句", difficulty=2,
            ),
            q_text(
                "translation",
                "翻译：他每天在家吃午饭。（用 have lunch，主语用 He，写出完整句子）",
                ["He has lunch at home every day.", "Every day he has lunch at home."],
                "He 是第三人称单数，have 的三单形式是 has；have lunch 表示吃午饭，at home 放中间或 every day 位置可互换，时间词放句尾最顺。",
                wrong={
                    "He have lunch at home every day.": "主语 He 是第三人称单数，have 要变成 has。",
                    "He is have lunch at home every day.": "have lunch 里的 have 是实义动词，表示日常习惯时前面不加 is。",
                },
                key_point="三单 has 综合翻译", difficulty=2,
            ),
            q_free(
                "自由造句（自评）：请用英语写三句关于你真实一天的陈述句：第一句用 be + 形容词说说你现在感觉怎么样（如 busy/relaxed），第二句用实义动词说你每天早上做什么，第三句用三单主语（He/She 或你的电脑 The computer）写一句日常事实。",
                "I am busy today. I read emails every morning. My computer runs fast.",
                [
                    "第一句正确使用 am/is/are 加形容词（如 I am busy），be 后没有误加动词原形。",
                    "第二句是一般现在时的实义动词句，主谓顺序正确，时间状语位置合理。",
                    "第三句主语是第三人称单数，实义动词正确加了 -s 或 -es（如 runs/works）。",
                ],
                "这三句覆盖了陈述句最核心的三种写法：I am + 形容词、I + 动词原形、He/She/It + 动词三单。写完后逐个核对动词形式。",
                key_point="陈述句三种骨架造句", difficulty=2,
            ),
        ],
    ),

    make_section(
        "G10", "否定", "negation",
        "否定句：有 be 用 be，有情态用情态，否则请 do", order=2,
        objective="学完能按“有 be 用 be、有情态动词用情态动词、普通实义动词请 do/does/did”三步分流写出正确否定句，并让后面动词保持正确形式。",
        explanation=(
            "要把一句肯定陈述句改成否定句，不要上来就乱塞 not 或 don't，先走“三步分流法”："
            "第一步，看句子里有没有 be 动词（am/is/are/was/were）？有 be 用 be：直接在 be 后面加 not 就行！She is busy. → She is not busy.（缩写 She isn't busy.）；They are ready. → They aren't ready.。千万不要写 She doesn't is...。"
            "第二步，句子里没有 be，但有像 can（能）、will（会）这样的情态动词（它们后面本来就跟动词原形，G21 会系统学，这里先记住它们的否定长相）？有情态用情态：直接在情态动词后加 not——cannot（常连写或缩写 can't）、will not（缩写 won't），后面的动词照样用原形：He can swim. → He can't swim.（不是 can't swims）。"
            "第三步，既没有 be 也没有情态动词，只有普通实义动词（work、like、have“拥有”等）？那就请 do/does/did 来帮忙：现在时非三单用 don't（do not），三单 he/she/it 用 doesn't（does not），过去时所有人称用 didn't（did not）。"
            "加上 don't/doesn't/didn't 之后，原来动词身上的 s 或过去式统统卸下来还原成原形！比如 She likes tea. → She doesn't like tea.（不是 doesn't likes）；He went home. → He didn't go home.（went 是 go 的过去式，否定里回到 go）。"
            "另外注意区分 not 和 no：否定动词用 not（常贴在助动词后变成 n't）；no 常直接放在句首回答问题（No, she isn't.），或直接修饰名词（no time）。"
        ),
        why="工作沟通里一句否定的错写意思就差很远：把“他没发邮件”写成 He didn't sent 或 He doesn't sent，母语者看着别扭，你也容易自我怀疑。",
        scenarios=[
            "回复同事说某个功能还不能用、服务器还没恢复（有 be 或情态）",
            "说明自己平时不喝咖啡、周末不上班，或者今天没带电脑",
            "告诉朋友昨天没下雨、昨天没收到那封邮件",
        ],
        rules=[
            "有 be 用 be：am/is/are/was/were 后直接加 not（isn't / aren't），不用 do/does/did；有 can/will 等情态动词就在它后面加 not（can't / won't），后面接动词原形。",
            "普通实义动词请 do 家族：非三单现在时用 don't、三单用 doesn't、过去时用 didn't，加上之后后面的实义动词一律还原成原形。",
            "have 作“拥有”讲时，本阶段否定统一用 don't have / doesn't have（如 We don't have time.），不写成 doesn't has。",
            "句末缩写和完整形式等价：isn't = is not，don't = do not，didn't = did not；句首回答 No, ... 时后面要跟否定形式保持一致。",
        ],
        examples=[
            ("She isn't free this afternoon.", "她今天下午没空。", "isn't = is not，有 be 直接加 not，主语 She 保持不变。"),
            ("We don't have time.", "我们没有时间。", "have 在这里是实义动词“拥有”，否定请 don't 帮忙，have 用原形。"),
            ("He doesn't like coffee.", "他不喜欢咖啡。", "三单 He 用 doesn't，原来的 likes 去掉 s 还原成 like。"),
            ("I can't finish it today.", "我今天完成不了它。", "情态动词 can 后直接加 not 缩写为 can't，finish 保持原形。"),
        ],
        contrasts=[
            ("She doesn't is ready.", "She isn't ready.", "ready 前面是 be 动词 is，否定直接在 is 后加 not（isn't），不能请 doesn't。"),
            ("He doesn't works here.", "He doesn't work here.", "doesn't 已经把 work 的三单 s 背在自己身上（does）了，works 要还原成 work。"),
            ("They didn't went yesterday.", "They didn't go yesterday.", "didn't 已经表示过去，动词 went 要还原成原形 go。"),
        ],
        mistakes=[
            ("She don't like apples.", "主语 She 是第三人称单数，现在时否定助动词要用 doesn't 而不是 don't。", "看到 he/she/it 做主语且是一般现在时，先想到 does/doesn't。"),
            ("He can not to swim. / He can't swimming.", "can 后多加了 to 或把动词变成了 -ing 形式。", "情态动词 can 无论肯定否定（can't）后面都只跟动词原形。"),
            ("Not I like this movie.", "受中文“不我喜欢”影响，把 not 直接摆在句首修饰全句。", "普通动词否定必须借助 don't/doesn't/didn't，放在主语后面。"),
        ],
        summary="口诀：否定先看三种词——有 be 把 not 贴 be 后，有情态把 not 贴情态后，纯实义请 don't/doesn't/didn't，动词统统回原形。",
        review_tip="隔天把本节的 We have time.、She likes coffee.、He is ready. 各改写成否定句默写一遍，写完逐项检查有没有“残留 s”或“多加 do”。",
        prerequisite="已学 G09 do/does/did 助动词和 G08 be 动词。",
        practice=[
            q_text(
                "sentenceTransform",
                "句型转换：把肯定句 She is free on Sunday. 改成否定句（写出完整英文句子，可用缩写）。",
                ["She isn't free on Sunday.", "She is not free on Sunday."],
                "句子里有 be 动词 is，按“有 be 用 be”直接在 is 后加 not（缩写 isn't）：She isn't free on Sunday.。千万不要加 doesn't。",
                wrong={
                    "She doesn't free on Sunday.": "free（空闲的）是形容词，前面要用 be 动词 is，否定用 isn't。",
                    "She don't free on Sunday.": "同样不能用 don't 配形容词 free，应用 isn't。",
                },
                key_point="be 动词否定有 be 用 be", difficulty=1,
            ),
            q_text(
                "sentenceTransform",
                "句型转换：把 We have time. 改成否定句（用 don't，写出完整英文句子）。",
                ["We don't have time."],
                "have 在这里是实义动词“拥有”，没有 be 也没有情态动词，请 do 家族帮忙。主语 We 配 don't，have 保持原形：We don't have time.。",
                wrong={
                    "We have not time.": "现代英语里“拥有”的实义动词 have 通常借助 don't have 构成否定，不直接写 have not time。",
                    "We don't has time.": "don't 后面要用动词原形 have，不能用 has。",
                },
                key_point="We have time 否定转换", difficulty=2,
            ),
            q_text(
                "sentenceTransform",
                "句型转换：把 He plays football on Saturdays. 改成否定句（写出完整英文句子）。",
                ["He doesn't play football on Saturdays."],
                "plays 是普通实义动词的三单形式，主语 He 配 doesn't，后面 plays 要去掉 s 还原成 play：He doesn't play football on Saturdays.。",
                rules=[
                    (r"doesn'?t plays", "doesn't 后面的 plays 要去掉 s 还原成 play。"),
                ],
                key_point="三单否定还原动词", difficulty=1,
            ),
            q_text(
                "fillBlank",
                "填空：They ____ like spicy food.（他们不喜欢辣的食物，用 don't 或 doesn't 填空）",
                "don't",
                "主语 They 是复数，一般现在时的否定助动词用 don't（do not），后面的 like 已经是原形。doesn't 只配 he/she/it 等单数第三人称。",
                template="They ____ like spicy food.",
                key_point="don't 与 doesn't 分工", difficulty=1,
            ),
            q_text(
                "fillBlank",
                "填空：She ____ go to the party last night.（她昨晚没去聚会，用过去时否定）",
                "didn't",
                "last night 说明是过去发生的事，普通动词 go 的否定用 didn't（did not），后面 go 保持原形（go 本身也是原形，不受干扰）。",
                template="She ____ go to the party last night.",
                key_point="didn't 过去时否定填空", difficulty=1,
            ),
            q_text(
                "errorCorrection",
                "改错：He don't likes this movie. 写出改正后的完整句子。",
                ["He doesn't like this movie."],
                "这句有两处错：第一，主语 He 是三单，don't 要改成 doesn't；第二，doesn't 后面的 likes 要还原成 like。正确写法是 He doesn't like this movie.。",
                wrong={
                    "He doesn't likes this movie.": "只改了 doesn't，忘了把 likes 还原成 like。",
                },
                key_point="三单否定双重改错", difficulty=2,
            ),
            q_choice(
                "选出正确的否定句（情态动词 can）：",
                [
                    "She doesn't can swim.",
                    "She can't swims.",
                    "She can't to swim.",
                    "She can't swim.",
                ],
                3,
                "can 是情态动词，否定直接在它后面加 not（can't），后面接动词原形 swim。A 多加了 doesn't，B 后面误加了 s，C 多加了 to。",
                key_point="情态动词否定用情态", difficulty=1,
            ),
            q_text(
                "translation",
                "翻译：我们昨天没有开会。（用 have a meeting 表示开会，主语 We，用一般过去时否定，写出完整句子）",
                ["We didn't have a meeting yesterday.", "Yesterday we didn't have a meeting."],
                "yesterday 提示过去时间，have a meeting 里的 have 是实义动词，否定用 didn't have a meeting，have 保持原形。",
                wrong={
                    "We didn't had a meeting yesterday.": "didn't 后面要用原形 have，不能用过去式 had。",
                    "We aren't have a meeting yesterday.": "have a meeting 是实义动词短语，否定不能靠 be 动词 are。",
                },
                key_point="过去时否定翻译", difficulty=2,
            ),
        ],
        transfer=[
            q_text(
                "sentenceTransform",
                "句型转换：把否定句 He doesn't like tea. 改成肯定句（写出完整的肯定陈述句）。",
                ["He likes tea."],
                "否定句改肯定句就是把 doesn't 去掉，同时把它背着的第三人称单数变化还给动词：like 要变回 likes，主语 He 不变，句末用句号。",
                wrong={
                    "He like tea.": "去掉 doesn't 后动词要恢复三单形式 likes，不能留原形 like。",
                },
                key_point="否定句还原为肯定句", difficulty=2,
            ),
            q_text(
                "sentenceTransform",
                "句型转换：把 They don't live in Beijing. 改成肯定句（写出完整英文句子）。",
                ["They live in Beijing."],
                "主语 They 是复数，去掉 don't 后动词直接用原形 live 即可：They live in Beijing.。",
                wrong={
                    "They lives in Beijing.": "主语 They 是复数不是三单，动词用原形 live 不加 s。",
                },
                key_point="复数否定句改肯定", difficulty=1,
            ),
            q_text(
                "fillBlank",
                "填空（填 won't be 或完整形式）：I won't be late, and you ____ late too.（我也不会迟到）",
                "won't be",
                "will 是情态动词，否定缩写为 won't；空格后面只有形容词 late，所以必须带上 be 动词写成 won't be（= will not be），组成 You won't be late too. 才完整正确。",
                template="You ____ late too.",
                key_point="won't be 完整结构", difficulty=3,
            ),
            q_free(
                "自由造句（自评）：假设朋友约你今晚出去玩但你各有安排，请写三句拒绝或解释的理由：第一句用 be 动词否定说“今晚不行/没空”（如 not free），第二句用 don't/doesn't 加一个普通动词（如 watch TV），第三句用 can't 说“不能去太远的地方”或“不能喝酒”（drink 可用 drink coffee 代替）。",
                "I am not free tonight. I don't watch TV on weekdays. I can't go far tonight.",
                [
                    "第一句用 am/is/are + not 表达“没空/不方便”（如 I am not free tonight），主谓搭配正确，没有用 don't 否定 be。",
                    "第二句使用 don't/doesn't + 动词原形，主谓人称一致，没有多余 s。",
                    "第三句使用 can't + 动词原形，表达“不能……”，意思清楚且拼写无误。",
                ],
                "这三句正好对应否定的三条分流路线（be、实义动词、情态动词）。自评时逐句说出它走的是哪条路，说不出来就再对照本小节规则看一遍。",
                key_point="三类否定综合造句", difficulty=3,
            ),
        ],
    ),

    make_section(
        "G10", "一般问句", "yes-no-question",
        "一般疑问句：把助手提到句首，动词回原形", order=3,
        objective="学完能把陈述句按“有 be 提 be、有情态提情态、普通动词加 do/does/did”改成一般疑问句，并用 Yes/No 配正确助动词作答。",
        explanation=(
            "一般疑问句就是可以用 Yes（是）或 No（不是）来回答的问题。改写的核心动作只有一个：把句子里负责“语法规矩”的那个助手提到主语前面，剩下的部分基本照抄。"
            "第一步分流（和否定句一模一样的思路）：有 be 用 be——句中有 am/is/are/was/were，直接把 be 提到主语前：She is free. → Is she free?（她有空吗？）注意千万不能再加 do（不写 Do you are free?）。"
            "第二步：没有 be 但有 can/will 等情态动词 → 有情态用情态，把情态动词提到主语前：You can come. → Can you come?（你能来吗？）后面动词仍用原形。"
            "第三步：句子里只有普通实义动词 → 请 do/does/did 到句首站岗：一般现在时非三单用 Do（Do you live here?），三单用 Does（Does she work here?——注意 work 要去掉 s 用原形！），过去时用 Did（Did they finish?——finish 用原形）。"
            "如果句子里有时间、地点词（如 yesterday, at home），通常放在主谓后面或句尾：Did you check the logs yesterday?（你昨天检查日志了吗？）"
            "回答也要“谁问跟谁答”：用 Is she...? 问，就答 Yes, she is. / No, she isn't.；用 Do you...? 或 Does he...? 问，就答 Yes, I do. / No, he doesn't.；用 Did they...? 问，答 Yes, they did. / No, they didn't.。答句里的主语按人称自然对应（问你 you 时，回答常用 I）。"
        ),
        why="日常沟通中确认时间、确认对方意图都离不开一般疑问句。语序写错（如 She is free? 在正式书面里不合适）或乱加 do，会让对方误解你的意思。",
        scenarios=[
            "在开会前确认会议室是否空闲、投影仪是否能用（be / can）",
            "打电话或发消息问同事今天来不来办公室、昨天有没有发文件",
            "向朋友确认他周末是否休息、是否喜欢某个地方",
        ],
        rules=[
            "改一般疑问句先找助手：有 be 直接把 be 提句首（Is she...?），有情态动词提情态动词（Can you...?），普通实义动词在句首加 Do/Does/Did。",
            "句首用了 Does 或 Did，后面实义动词必须还原成原形（Does she work...? 不是 works；Did he go...? 不是 went）。",
            "一般疑问句末尾用问号，主语紧跟在提前的 be/情态/do 后面；简短回答用 Yes/No + 逗号 + 对应主谓（be 问 be 答，do 问 do 答）。",
            "表示“拥有”的 have 按普通实义动词处理：Does she have...? / Do you have...?，不要在有 be 的句子里加 Do。",
        ],
        examples=[
            ("Is she a teacher?", "她是一名老师吗？", "She is a teacher. 直接把 is 提到主语 she 前面。"),
            ("Does he work in Shanghai?", "他在上海工作吗？", "一般现在时三单加 Does，works 还原成原形 work。"),
            ("Can you help me?", "你能帮我一下吗？", "情态动词 can 直接提到主语 you 前面，help 用原形。"),
            ("Yes, he does. / No, they didn't.", "是的，他是。/ 不，他们没有。", "Does he...? 的肯定回答用 does；Did they...? 的否定回答用 didn't。"),
        ],
        contrasts=[
            ("Do you are free?", "Are you free?", "free 前面是 be 动词 are，直接把 are 提前即可，不要再加 Do。"),
            ("Does she works on weekends?", "Does she work on weekends?", "句首已有 Does 表示三单，后面的 works 必须还原为原形 work。"),
            ("Did they finished the report?", "Did they finish the report?", "Did 已经承担了过去时间，finished 要还原成原形 finish。"),
        ],
        mistakes=[
            ("She is happy?", "中文升调表疑问的习惯直接带到英语里，只是把句号换成了问号。", "书面英语一般疑问句要把 be 提到主语前：Is she happy?"),
            ("Do he like tea?", "主语 he 是三单，句首助动词错用了 Do。", "先核对主语人称：he/she/it 配 Does，I/you/we/they 配 Do。"),
            ("Did you saw him?", "句首用了 Did 后面又写了过去式 saw（看见），两个过去标记重复。", "Did 一出现，马上找后面的动词把它改回原形 see。"),
        ],
        summary="口诀：一般疑问句先找头牌助手——有 be 提 be、有情态提情态、纯动词句首加 Do/Does/Did；助手一到句首，后面动词定原形，回答跟它同一个姓。",
        review_tip="把本节四个转换各练一遍：写完 Is.../Does.../Did... 开头的句子后，顺手写出 Yes 和 No 两种简短回答。",
        prerequisite="已完成 G10 否定小节，掌握 do/does/did 后接动词原形。",
        practice=[
            q_text(
                "sentenceTransform",
                "句型转换：把陈述句 She is free this afternoon. 改成一般疑问句（写出完整英文问句）。",
                ["Is she free this afternoon?"],
                "句中有 be 动词 is，直接把 Is 提到句首、首字母大写，主语 she 变小写跟在后面，其余不变加问号：Is she free this afternoon? 不用加 Does。",
                wrong={
                    "Does she is free this afternoon?": "有 be 动词 is 就直接提 is，不需要再请 Does 帮忙。",
                },
                key_point="be 句变一般疑问句", difficulty=1,
            ),
            q_text(
                "sentenceTransform",
                "句型转换：把 He checks the logs every day. 改成一般疑问句（写出完整英文问句）。",
                ["Does he check the logs every day?"],
                "checks 是普通实义动词的三单形式，主语 He 配句首助动词 Does，后面的 checks 还原成原形 check：Does he check the logs every day? 时间状语 every day 照抄放在句尾。",
                rules=[
                    (r"does he checks", "Does 后面的动词要去掉 s，用原形 check。"),
                ],
                key_point="三单实义动词一般疑问句", difficulty=2,
            ),
            q_text(
                "fillBlank",
                "填空：____ you have a car?（问对方“你有车吗”，填助动词）",
                "Do",
                "have 在这里表示“拥有”是实义动词，主语 you 配句首助动词 Do，have 用原形：Do you have a car? 注意不是 Are you have... 也不是 Does。",
                template="____ you have a car?",
                key_point="have 拥有的 do 疑问句", difficulty=1,
            ),
            q_text(
                "fillBlank",
                "填空：____ they come to the meeting yesterday?（他们昨天来开会了吗？）",
                "Did",
                "yesterday 是过去时间，普通实义动词 come 没有 be 或情态帮忙，句首用 Did，come 保持原形：Did they come to the meeting yesterday?（come 的过去式 came 在这里用不上）。",
                template="____ they come to the meeting yesterday?",
                key_point="过去时 Did 疑问句", difficulty=1,
            ),
            q_order(
                "按中文意思排列英文词块：她昨晚给你发邮件了吗？（用 send 的过去式语境，写 Did 引导的问句）",
                "Did she send you an email last night?",
                "句首 Did 引导一般疑问句，后面跟主语 she，send 用原形直接带间接宾语 you 和直接宾语 an email，时间 last night 放句尾。",
                key_point="一般疑问句词序排列", difficulty=2,
            ),
            q_choice(
                "选出对问句 Does your brother like music? 的正确简短回答：",
                [
                    "Yes, he likes.",
                    "Yes, he does.",
                    "Yes, he is.",
                    "Yes, he did.",
                ],
                1,
                "Does 开头的一般疑问句要用 does 回答，主语 your brother 用 he 代替：Yes, he does.。A 错在回答里不能说 he likes（缺宾语且助动词不匹配），C 用错了 is，D 用错了过去时 did。",
                key_point="do 问 do 答", difficulty=2,
            ),
            q_text(
                "errorCorrection",
                "改错：Do she is a student? 写出正确的英文疑问句。",
                ["Is she a student?"],
                "句中有 be 动词 is（student 是名词），按“有 be 用 be”直接把 is 提到主语 she 前面：Is she a student? 原句既多了 Do，语序也乱。",
                key_point="be 疑问句去 do 改错", difficulty=1,
            ),
            q_text(
                "translation",
                "翻译：你周末工作吗？（用 work on weekends，主语用 you，写出完整英文问句）",
                ["Do you work on weekends?"],
                "“周末”是 on weekends，work 是普通实义动词，主语 you 用 Do 引导一般疑问句：Do you work on weekends? work 用原形。",
                wrong={
                    "Are you work on weekends?": "work 这里是动词原形不是 -ing，前面不能加 are，要用 Do。",
                },
                key_point="一般疑问句翻译", difficulty=2,
            ),
        ],
        transfer=[
            q_text(
                "sentenceTransform",
                "句型转换：把 They went to Beijing last week.（went 是 go 的过去式）改成一般疑问句，写出完整英文句子。",
                ["Did they go to Beijing last week?"],
                "last week 是过去时间，谓语是不及物/实义动词 went（go 的过去式），句首加 Did，went 还原成原形 go：Did they go to Beijing last week? 时间状语照抄放句尾。",
                wrong={
                    "Did they went to Beijing last week?": "Did 后面的 went 必须还原成原形 go。",
                },
                key_point="不规则过去式动词还原", difficulty=2,
            ),
            q_choice(
                "对方问 Can you send me the file?（你能把文件发给我吗？），选出语法正确的否定简短回答：",
                [
                    "No, I don't can.",
                    "No, I can't.",
                    "No, I am not.",
                    "No, I doesn't.",
                ],
                1,
                "Can you...? 的否定简短回答是 No, I can't.（can't = cannot）。A 错误地把 don't 和 can 叠用，C 是回答 Are you...? 的，D 的主谓搭配和助动词全错。",
                key_point="情态动词一般疑问句回答", difficulty=2,
            ),
            q_text(
                "sentenceTransform",
                "句型转换：把否定句 She doesn't play tennis. 改成一般疑问句（写出完整英文句子）。",
                ["Does she play tennis?"],
                "否定句改一般疑问句：把助动词 doesn't 的否定意思去掉（not 去掉，变成 Does），提到主语 she 前面；play 本来就是原形不用动：Does she play tennis?（她打网球吗？）",
                key_point="否定句转一般疑问句", difficulty=3,
            ),
            q_free(
                "自由造句（自评）：你在朋友家做客或参观新公司，想用英语问三个一般疑问句：1）问对方养不养宠物（keep pets，pet 加复数）；2）问他昨天看没看足球赛（watch the football match，match 给出词组 football match）；3）问他现在忙不忙（用 be 动词）。",
                "Do you keep pets? Did you watch the football match yesterday? Are you busy now?",
                [
                    "第 1 句用 Do 开头，后面 keep 用动词原形。",
                    "第 2 句含过去时语境，用 Did 开头，后面 watch 用动词原形且句末有问号。",
                    "第 3 句用 Are you...? 开头（因为 busy 是形容词需要 be 动词），没有用 Do you are...",
                ],
                "三句分别对应普通现在动词（Do）、普通过去动词（Did）和 be 动词（Are）三条提问路线。如果三句首词分别是 Do、Did、Are，基本就成功了。",
                key_point="一般疑问句分流自主提问", difficulty=3,
            ),
        ],
    ),

    make_section(
        "G10", "特殊问句", "wh-question",
        "特殊疑问句：疑问词选对，语序别乱", order=4,
        objective="学完能按想问的信息选对 what/who/where/when/why/how/which/whose/how many/how long，写出“疑问词+一般疑问句语序”及疑问词作主语的问句。",
        explanation=(
            "一般疑问句回答 Yes/No，特殊疑问句则要问出具体信息（什么东西、谁、在哪、什么时候……），所以句首要先放一个“疑问词”，后面再接“一般疑问句的语序”（也就是把 be/情态/do-does-did 放在主语前）。"
            "先把 10 个高频疑问词认全：what（什么，问事物）、who（谁，问人）、where（在哪里，问地点）、when（什么时候，问时间）、why（为什么，问原因，回答常用 because）、how（怎么样/如何，问方式或状态）、which（哪一个，在有限范围里挑）、whose（谁的，问归属，后面常接名词）、how many（多少个，后面必须接可数名词复数）、how long（多久/多长，问时间长度或物体长度）。"
            "接着看两个必懂的经典句子对比：Where do you work?（你在哪里工作？）——where 只是问“在哪儿”，真正的主语是 you，所以后面按一般疑问句语序放 do you work。"
            "再看 What is this?（这是什么？）——可以先回想一般疑问句 Is this a book?，把句首换成疑问词 what 就是 What is this?（is 在主语 this 前，还是一般疑问句语序）。"
            "还有一个最容易多写 do 的坑：当疑问词自己在句子里就是“主语”（谁干的、什么东西发生了）时，后面直接跟动词，不加 do/does/did，动词也不还原！比如 Who called you?（谁给你打电话了？）——who 就是打电话的人（主语），called 保持过去式；绝对不要说 Who did call you?（除非特意强调，初级不这么问）。"
            "对比 Who did you call?（你给谁打电话了？）——这句里 you 才是主语，who 是“被打的电话/被叫的人”（宾语），所以走正常语序 did you call。教你一秒判断：疑问词后面如果直接跟着一个带时态的动词（中间没有别的主语），那疑问词多半就是主语，直接“疑问词 + 动词 + 其他”！"
        ),
        why="想问“你叫什么”说 What do you call 没说清对象，想问“谁来的”说 Who did come 会显得生硬；选错 which/what 或 how many/how long，对方会答非所问。",
        scenarios=[
            "约见面时追问对方在哪里（where）、几点集合（when）",
            "东西找不到时问是谁拿了（who）、这是谁的包（whose）",
            "确认要填几张表（how many）、等电梯还要多久（how long）以及为什么迟到（why）",
        ],
        rules=[
            "基本公式是“疑问词 + 一般疑问句语序”：where/when/why/how 等作状语时，后面照常放 do/does/did 或 be（Where do you work? / Why are you late?）。",
            "疑问词自己作主语时不加 do/does/did，动词该用什么时态就用什么形式：Who called you?（who 是主语）对比 Who did you call?（you 是主语，who 是宾语）。",
            "看词义选词：问东西用 what，问人用 who，问地点 where，问时间 when，问原因 why，问方式 how，范围内挑选 which，问归属 whose。",
            "how many 后面接可数名词复数（How many books），问数量多少；how long 问“多久/多长”，不要混成 How many time。",
        ],
        examples=[
            ("Where do you work?", "你在哪里工作？", "where 问地点不作主语，主语是 you，所以用 do you work 的一般疑问句语序。"),
            ("What is this?", "这是什么？", "先记 Is this...?（这是……吗？），把 what 放到句首就是 What is this?。"),
            ("Who called you?", "谁给你打了电话？", "who 自己就是主语（打电话的人），动词直接用过式 called，不加 did。"),
            ("How many people are there?", "那里有多少人？", "how many 接可数复数 people，后面接一般疑问句语序 are there。"),
            ("Whose bag is this?", "这是谁的包？", "whose 问归属，后面紧接名词 bag，再用 is this 语序。"),
        ],
        contrasts=[
            ("Where you do work?", "Where do you work?", "疑问词 where 后面也要走一般疑问句语序（do 放在主语 you 前），不能把 do 放在 you 后面。"),
            ("Who did call you?（普通询问谁给你打电话）", "Who called you?", "who 在这里就是主语（打电话的人），疑问词作主语不加 did，called 保持过去式。"),
            ("How many money do you have?", "How much money do you have?", "money（钱）是不可数名词，不能接 how many；how many 后面必须接可数名词复数。"),
        ],
        mistakes=[
            ("What do you want? 写成 What you want?", "把疑问词当成了装饰，忘了疑问词后面还要跟一般疑问句语序。", "写完疑问词后先想：如果它是 Yes/No 问句，句首会是什么助动词？"),
            ("Who did come here yesterday?", "who 自己就是主语（来的人），多加了助动词 did 还把 come 塞在后面。", "句子里没有别的主语、who 后面直接跟动作时，不加 do/does/did。"),
            ("How long books do you have?", "把 how long（多久）当成 how many（多少本）来修饰可数复数名词。", "问数量个数用 how many，问时间多长或物体多长才用 how long。"),
        ],
        summary="口诀：疑问词先表意，后接一般疑问句语序；疑问词自己当主语，do/does/did 全退去；how many 跟复数，whose 后面跟名词。",
        review_tip="用 what、where、who 各写一对对比句（主语与非主语情形），并默背 10 个疑问词的中文意思，做到看中文三秒内说出英文。",
        prerequisite="已掌握 G10 一般疑问句语序（Is she...? / Do you work...?）。",
        practice=[
            q_choice(
                "你想问同事“你住在哪里？”，选出正确的英文问句：",
                [
                    "Where you live?",
                    "Where do you live?",
                    "Where live you?",
                    "Where did you live now?",
                ],
                1,
                "where 问地点，主语是 you，谓语 live 是普通实义动词，用一般现在时语序 do you live：Where do you live? A 缺 do，C 语序错误，D 里 now 与过去时 did 冲突。",
                key_point="where + do you live 语序", difficulty=1,
            ),
            q_choice(
                "根据中文意思选出最合适的疑问词：“____ book is this?（在一堆书里挑，问：这是哪一本书？）”",
                ["Whose", "Which", "How long", "What"], 1,
                "句意是“在一堆书里选哪一本”，有明确范围供挑选用 Which（哪一个）。Whose 是问“谁的”，How long 问多久，What（什么书）不问具体范围挑选，与括号提示最贴的是 Which。",
                key_point="which 在范围内选择", difficulty=1,
            ),
            q_text(
                "fillBlank",
                "填空（填一个疑问词）：____ bag is this?（这是谁的包？）",
                "Whose",
                "后面紧接名词 bag，问“这是谁的包”用疑问词 Whose（句首大写），组成 Whose bag is this?。What 问什么，Which 问哪一个，都不能表达“谁的”这一归属含义。",
                template="____ bag is this?",
                key_point="whose 后接名词", difficulty=2,
            ),
            q_text(
                "fillBlank",
                "填空（用 how many 或 how long 填空）：____ students are in your class?（你们班有多少个学生？）",
                "How many",
                "students 是可数名词复数，问“多少名学生”用 How many（注意句首大写）。how long 是问时间多长或物体长度，不能接复数名词表示个数。",
                template="____ students are in your class?",
                key_point="how many 接可数复数", difficulty=1,
            ),
            q_text(
                "sentenceTransform",
                "句型转换：He works in Shanghai. 现在要对地点 in Shanghai 提问（问他在哪里工作），写出完整英文问句。",
                ["Where does he work?"],
                "对地点提问句首放 Where，原句主语 He 是三单、work 是普通动词，后面按一般疑问句语序写 does he work，works 还原成 work，地点短语删掉：Where does he work?",
                rules=[
                    (r"where does he works", "does 后面的 works 要还原成 work。"),
                    (r"where he works", "where 不是主语，主语是 he，要用疑问句语序 Where does he work。"),
                ],
                key_point="陈述句对地点提问", difficulty=2,
            ),
            q_text(
                "sentenceTransform",
                "句型转换：My mother called you this morning.（我妈妈今天早上给你打了电话。）要对主语 My mother（谁打的电话）提问，写出完整英文问句。",
                ["Who called you this morning?"],
                "对主语“人”提问用 Who，此时 Who 自己就是主语，后面直接接动词过去式 called，不加 did、不还原成 call：Who called you this morning?（末尾 this morning 可保留）。",
                wrong={
                    "Who did call you this morning?": "who 在这里自己就是主语，不加 did。",
                    "Who call you this morning?": "疑问词作主语时动词要用原句时态 called，不能用原形 call。",
                },
                key_point="疑问词作主语不加 do", difficulty=3,
            ),
            q_order(
                "按中文意思排列英文词块：你昨天为什么迟到？（用 why、late）",
                "Why were you late yesterday?",
                "why 问原因放句首，late 是形容词所以原句用 be 动词 were（主语 you 对应过去时 were），疑问句语序把 were 放在主语 you 前面：Why were you late yesterday?",
                key_point="why + be 一般疑问语序", difficulty=2,
            ),
            q_text(
                "translation",
                "翻译：你要等多久？（用 How long 开头和动词 wait，用一般现在时写出完整英文问句）",
                ["How long do you wait?", "How long do you have to wait?"],
                "how long 问“多久”，后面接一般疑问句语序。主语是 you、一般现在时，可用 How long do you wait? 或 How long do you have to wait?，实义动词 wait 保持原形。",
                wrong={
                    "How many do you wait?": "how many 问可数个数不能问时长，问多久要用 How long。",
                },
                key_point="how long 提问时长", difficulty=2,
            ),
        ],
        transfer=[
            q_choice(
                "选出 10 个疑问词中适合各句空格的完美一组：① ____ do you come here? — Because I have a meeting. ② ____ do you usually go to work, by bus or by subway? ③ ____ is your birthday? — In May.",
                ["What; How many; Where", "Why; How; When", "When; Why; How", "How long; Whose; What"],
                1,
                "① 答语有 Because（因为），问原因用 Why；② by bus 还是 by subway 问出行方式用 How；③ 答语 In May 是时间，问生日时间用 When。这组分别对应 why / how / when。",
                key_point="why/how/when 语境选词", difficulty=2,
            ),
            q_text(
                "errorCorrection",
                "改错：What do you call this in English? 是对的，请改这句错的：What is this mean?（这是什么意思？mean 是动词“意思是”）",
                ["What does this mean?", "What do you mean?"],
                "mean 是普通实义动词“意思是”，主语 this 是第三人称单数，必须用 What does this mean?（does 提前，mean 用原形）。What is this mean 把 is 和 mean 两个动词叠在了一起。",
                wrong={
                    "What is this meaning?": "问词义常用 What does this mean?，meaning 在这里作名词不能直接用 is meaning 表此意。",
                },
                key_point="实义动词 mean 特殊疑问句", difficulty=3,
            ),
            q_text(
                "translation",
                "翻译：谁会来参加明天的会议？（用 Who 作主语，谓语用 will come，写出完整英文问句）",
                ["Who will come to the meeting tomorrow?"],
                "who 在句中自己就是主语（谁会来），后面直接跟谓语 will come，不用再加 do，也不用把 will 换到别处：Who will come to the meeting tomorrow?",
                wrong={
                    "Who will comes to the meeting tomorrow?": "will 是情态动词，后面的动词 come 要用原形，不能加 s。",
                    "Who does will come to the meeting tomorrow?": "will 本身就能帮助构成疑问，who 作主语时前面不需要再加 does。",
                },
                key_point="who 作主语将来时提问", difficulty=2,
            ),
            q_free(
                "自由造句（自评）：用英语写出你在一个新城市旅游时会问的 4 个特殊疑问句，必须分别用上 where、what、how much（多少钱，提示词）和 when（什么时候）。例如问车站在哪里、这是什么、这个多少钱、博物馆几点关门（close）。",
                "Where is the station? What is this? How much is this bag? When does the museum close?",
                [
                    "四个问句分别正确使用了 where、what、how much、when，句首大写、句末问号。",
                    "where 和 when 引导的问句用了“疑问词 + 一般疑问句语序”（如 Where is... / When does... close）。",
                    "实义动词前的 do/does 后都用了动词原形（如 close 没有加 s），没有遗漏 be 或 do。",
                ],
                "自由问句最检验真功夫：每写完一句，先问自己“这里的疑问词是不是主语”，不是的话后面有没有老老实实跟上一般疑问句语序。",
                key_point="多疑问词旅游情境造句", difficulty=3,
            ),
        ],
    ),
]
