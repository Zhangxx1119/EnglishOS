"""G14 sections 4-5: past participle and present participle."""
from .schema import make_section, q_choice, q_multi, q_text, q_free


G14_PAST_PARTICIPLE = make_section(
    "G14",
    "过去分词",
    "past-participle",
    "过去分词：和 have、be 搭伙的形式",
    order=4,
    objective="学完能认出过去分词是五种形式的第 4 个，写出规则与常见不规则过去分词，分清 have/has + 过去分词与一般过去式（I have seen vs I saw），避免 have went 这类错误。",
    explanation=(
        "五种形式里的第 4 个是“过去分词”（动词词典或五形表里排在第四）。请记住一句话：**过去分词不能单独当谓语表示过去，它必须和别的动词搭伙**。"
        "最常见的两种搭伙方式：\n"
        "① have / has / had + 过去分词（完成时），表示“到某个时间为止已经做过”。例如 I have seen the movie.（我已经看过这部电影了）、"
        "She has written three emails.（她已经写了三封邮件）、They had left before I arrived.（我到达之前他们已经离开了）。"
        "否定和疑问也靠 have 来变：He hasn't come. Have you finished?\n"
        "② be（am/is/are/was/were）+ 过去分词（被动语态），表示“被……”。例如 The email was sent yesterday.（邮件昨天被发出去了）、"
        "The window is broken.（窗户破了）。\n"
        "过去分词怎么来？规则动词和过去式长得一模一样：work→worked→worked、study→studied→studied、stop→stopped→stopped。"
        "不规则动词则要专门记，很多和过去式不一样：go/went/gone、write/wrote/written、see/saw/seen、do/did/done、eat/ate/eaten、take/took/taken；"
        "也有不少三个里后两个相同（ABB 型）：send/sent/sent、find/found/found、have/had/had、make/made/made。\n"
        "对比这两句，一辈子都受用：I saw the movie last night.（我昨晚看了这部电影——saw 独立作谓语，用一般过去时）；"
        "I have seen the movie.（我已经看过这部电影了——have + seen 用完成时）。所以 I have saw 是错的（have 后要接 seen 不是过去式 saw），"
        "I have went 也是错的（have 后要接 gone 不是 went）。"
    ),
    why="写邮件说“我已经发过了”“文件已经改好了”时，用错 have wrote、have sent 之类的变形会让人看不懂你的时态；过去分词位置对了，句子就立刻地道一半。",
    scenarios=[
        "汇报工作进度，告诉对方“我已经做完了”，如 I have finished the slides.",
        "说明某物现在的状态（被动或完成结果），如 The door is closed.（门已经关好了）",
        "谈论经历，如 Have you ever been to Shanghai?（你去过上海吗）",
        "改错和语法选择题里，在 have/has 后面识别该填过去分词还是过去式",
    ],
    rules=[
        "过去分词是五种形式的第 4 个；它不能单独表示过去动作，前面通常要配 have/has/had 或 be 动词。",
        "have、has、had 后面接过去分词：I have seen（√），I have saw / I have went / I have wrote（×）。",
        "被动语态用 be + 过去分词：The report was written by Tom.（报告是 Tom 写的）。",
        "规则动词的过去式和过去分词都是 -ed（worked/studied/stopped），可互相借用拼写；不规则的要按组背。",
    ],
    examples=[
        ("I have seen this film twice.", "这部电影我已经看过两遍了。", "have + seen（see 的过去分词），不能说 have saw"),
        ("She has sent the email to you.", "她已经把邮件发给你了。", "send 的过去分词是 sent，和过去式相同"),
        ("They have worked here since 2022.", "他们从 2022 年起就在这里工作。", "work 是规则动词，过去分词就是 worked"),
        ("The report was written by Anna.", "这份报告是安娜写的。", "was + written 构成被动，write 的过去分词是 written"),
        ("He hasn't done his homework yet.", "他还没做作业。", "hasn't 后面接 do 的过去分词 done，不是 did"),
        ("I saw him yesterday. I have seen him twice this week.", "我昨天见过他。这周我已经见过他两次了。", "左边 saw 独立作过去式，右边 have seen 用过去分词"),
    ],
    contrasts=[
        ("I have saw the movie.", "I have seen the movie.", "have 后面必须接过去分词 seen，saw 是独立作谓语的过去式"),
        ("I have went home.", "I have gone home.", "have 后面接过去分词 gone，不能接过去式 went"),
        ("The email has sent yesterday.", "The email was sent yesterday.", "yesterday 表过去时间点用 was + 过去分词，has sent 表示“已经寄出（主动）”时主语应是人"),
        ("Did you eaten lunch?", "Did you eat lunch?", "Did 后面接原形 eat，过去分词 eaten 不能跟在 Did 后"),
    ],
    mistakes=[
        ("have went", "把 have 后面的过去分词误写成了过去式 went", "背 go—went—gone 三联，have 后只认 gone"),
        ("have wrote", "把 write 的过去式 wrote 当成过去分词", "write 是 wrote—written，have 后用 written"),
        ("be 动词后加原形（is write）", "被动结构里漏了把动词变成过去分词", "看到 is/are/was/were 表被动时，检查后面是不是过去分词"),
        ("把过去分词单独当过去式（Yesterday I gone）", "gone 不能脱离 have 单独作谓语", "句中没 have/has 表完成时，一般过去就用 went"),
    ],
    summary="过去分词口诀：五形排第四，自己不作主（谓）；have/has/had 后接 done（过去分词），be 后接 done 表被动；规则加 -ed，不规则按组背，have 后绝不用 went/saw/wrote。",
    review_tip="每天挑 5 个不规则动词写“过去式→过去分词”对照，并用 have 和 yesterday 各造一句对比句（I wrote... / I have written...）。",
    prerequisite="先掌握过去式（past-tense）和原形的位置概念。",
    avoid_default="看到空格前有 have/has/had，立刻想过去分词；没有它们时才考虑过去式独立作谓语。",
    practice=[
        q_text(
            "verbForm",
            "词形转换：写出 take 的过去分词（只写一个英文单词）",
            ["taken"],
            "take 是 ABC 型不规则动词：take（原形）—took（过去式）—taken（过去分词）。过去分词是 taken，注意不要和过去式 took 混淆。",
            hint="take 的过去分词是 t 开头、以 -en 结尾的形式",
            avoid="把 take—took—taken 三个一起念熟，have 后面永远用第三个。",
            key_point="take 的过去分词 taken", sec="past-participle",
            wrong={"took": "took 是 take 的过去式，过去分词是 taken。"},
        ),
        q_text(
            "fillBlank",
            "填空：用括号内动词的过去分词填空（只填一个词）— I have ____ this movie twice. (see)",
            "seen",
            "空格前有 have，构成完成时 have + 过去分词。see 的过去式是 saw，过去分词是 seen，所以填 seen。twice 表示“两次”，强调到现在为止的经历。",
            hint="have 后面要用 see 的过去分词，不是 saw",
            avoid="把 see—saw—seen 写在一起对比记，have 后永远填 seen。",
            key_point="have + seen", template="I have ____ this movie twice.", sec="past-participle",
        ),
        q_text(
            "fillBlank",
            "填空：用括号内动词的过去分词填空（只填一个词）— She has ____ the report to her boss. (send)",
            "sent",
            "has 后面接过去分词。send 属于 ABB 型不规则动词，过去式和过去分词都是 sent，所以填 sent。句意是“她已把报告发给老板了”。",
            hint="send—sent—sent，过去分词和过去式一样",
            avoid="send 不是规则动词，不能写 send 后面直接加 -ed 的 sended。",
            key_point="has + sent（send 过去分词）", template="She has ____ the report to her boss.", sec="past-participle",
        ),
        q_choice(
            "哪一句是正确的英语（表示“我已经看过这部电影了”）？",
            [
                "I have seen the movie.",
                "I have saw the movie.",
                "I have see the movie.",
                "I have seeing the movie.",
            ],
            0,
            "表示“已经做过”用 have/has + 过去分词，see 的过去分词是 seen，所以选 I have seen the movie。B 把过去式 saw 放在 have 后，C 用了原形 see，D 用了现在分词 seeing，都不对。",
            hint="have 后面接的是五形表里的第几个形式？",
            avoid="记住固定公式：have/has + 过去分词（第 4 个形式）。",
            key_point="I have seen（正确句型辨析）", sec="past-participle",
        ),
        q_text(
            "errorCorrection",
            "改错：下面句子有一处错误，请写出改正后的完整句子 — He has went to Beijing on business.",
            ["He has gone to Beijing on business.", "He has gone to Beijing on business", "gone"],
            "句中有助动词 has，后面要接过去分词；go 的过去分词是 gone（went 是过去式），所以把 went 改成 gone。",
            hint="has 后面不能放过去式 went，要换成 go 的第三个形式",
            avoid="默念 go—went—gone：单独过去用 went，跟 have 连用用 gone。",
            key_point="have went → have gone 纠错", sec="past-participle", difficulty=2,
        ),
        q_choice(
            "选择正确的助动词或 be 动词填空 — The email ____ sent by my manager five minutes ago.",
            ["is", "was", "has", "did"],
            1,
            "句子意思是“这封邮件是五分钟前被我的经理发出去的”，需要用被动语态 be + 过去分词（sent 已经是 send 的过去分词）。five minutes ago 是过去时间，主语 The email 是单数，所以 be 动词用过去式 was。选 has 会构成“邮件已经寄出了某物”的错误主动意思，且句末已有 sent 冲突。",
            hint="后面 sent 已是过去分词，主语是“邮件”不是人，考虑被动语态",
            avoid="看到 by + 人（被谁做的），优先想到 be + 过去分词的被动结构。",
            key_point="被动语态 was + sent", sec="past-participle", difficulty=2,
        ),
        q_text(
            "fillBlank",
            "填空：用括号内动词的过去分词填空（只填一个词）— We have ____ in this office for three years. (work)",
            "worked",
            "have 后面接过去分词。work 是规则动词，过去式和过去分词都是 worked，所以填 worked。for three years 说明从过去持续到现在。",
            hint="规则动词的过去分词就是 -ed 形式",
            avoid="不要认为 have 后面一定要塞不规则变化，worked 本身就是正确的过去分词。",
            key_point="规则过去分词 worked", template="We have ____ in this office for three years.", sec="past-participle",
        ),
        q_multi(
            "下列四个句子中，哪几句的空格位置适合填括号内动词的过去分词？（多选）",
            [
                "She has ____ her homework. (do)",
                "They ____ football yesterday. (play)",
                "The window was ____ by Tom. (break)",
                "Did you ____ her yesterday? (call)",
            ],
            [0, 2],
            "第一句 has 后填过去分词 done（构成完成时）；第三句 was 后填过去分词 broken（构成被动，by Tom 提示被动）。第二句 yesterday 要用独立过去式 played，前面没有 have；第四句 Did 后要用原形 call。所以只有第 1 和第 3 句适合填过去分词。",
            hint="看每句空格前面是 have/has、was，还是 Did，或什么都没有",
            avoid="不要看到所有空格都机械地填 -ed 形式，先看前面有没有 have 或 be，或句首的 Did。",
            key_point="过去分词位置判别", sec="past-participle", difficulty=2,
        ),
    ],
    transfer=[
        q_text(
            "verbForm",
            "词形转换：请写出 go 的过去分词（只写一个英文单词）",
            ["gone"],
            "go 是不规则动词 ABC 型：go—went—gone。过去式是 went，过去分词是 gone。",
            hint="go 的过去分词以 g 开头，以 -ne 结尾",
            avoid="went 和 gone 分工明确：went 独立用，gone 跟 have/has/had 用。",
            key_point="go→gone 过去分词", sec="past-participle",
        ),
        q_text(
            "errorCorrection",
            "改错：下面句子有一处错误，请写出改正后的完整句子 — We have wrote three emails this morning.",
            ["We have written three emails this morning.", "We have written three emails this morning", "written"],
            "have 后面必须接过去分词，而 wrote 是 write 的过去式；write 的过去分词是 written，所以把 wrote 改成 written。this morning 在这里表示今天早晨（动作已完成的相关时间段），主句结构不变。",
            hint="write 的三联变化是 write—wrote—written，have 后该用哪一个？",
            avoid="把“过去式”和“过去分词”两列分清楚，have 后只查第三列。",
            key_point="have wrote → have written", sec="past-participle", difficulty=2,
        ),
        q_text(
            "fillBlank",
            "填空：用括号内动词的过去分词填空（只填一个词）— My homework is ____ now, so I can go out. (finish)",
            "finished",
            "is 后面接过去分词 finished 表示“被完成”的状态（be + 过去分词表被动或完成结果）。finish 是规则动词，过去分词直接加 -ed 成 finished。句意是“我的作业做完了，所以可以出去了”。",
            hint="finish 是规则动词，过去分词和过去式一样加 -ed",
            avoid="be 动词后不能接动词原形 finish，要加 -ed 成 finished。",
            key_point="is + finished 被动/状态", template="My homework is ____ now, so I can go out.", sec="past-participle",
        ),
        q_free(
            "用 finish（或 clean）这个动词写两句英文（写完后对照自评）：第一句用 have finished 表示“我已经做完了”；第二句用一般过去时（finished + 过去时间词）表示“我昨天/一小时前做完了”。",
            "I have finished my homework. I finished my homework an hour ago.",
            [
                "第一句用了 have/has + 过去分词（finished），且没有多余的 went/saw 式错误",
                "第二句用过去式 finished 独立作谓语，前面没有加 have，也没有加 did",
                "第二句带有明确的过去时间状语（如 yesterday、an hour ago）",
            ],
            "这两句放在一起正好练到过去式和过去分词的本质区别：I have finished 强调“现在已经做完”这个结果，I finished an hour ago 强调过去某个具体时间点发生的动作。",
            hint="对比公式：I have + done vs I + did + 过去时间",
            avoid="第二句别写成 I have finished an hour ago（具体过去时间不和 have done 直接搭配）。",
            key_point="have done 与一般过去时对比自评", sec="past-participle",
        ),
    ],
)

G14_PRESENT_PARTICIPLE = make_section(
    "G14",
    "现在分词",
    "present-participle",
    "现在分词：动词加 -ing 的形式",
    order=5,
    objective="学完能正确写出规则的 -ing 形式（working、making、studying、running、opening），并能在 am/is/are 后组成“正在做某事”的句子。",
    explanation=(
        "五种形式里的第 5 个是“现在分词”，拼写上就是“动词 + -ing”。它最常见的用法是和 be 动词（am、is、are、was、were）搭伙，"
        "构成进行时，表示“（此时此刻或那段时间）正在做某事”：Look! It is raining.（看，正在下雨）；She is writing an email.（她正在写邮件）。"
        "注意：现在分词也不能单独当谓语表示正在发生，前面必须有 am/is/are（或过去进行时的 was/were），否则写成 She writing 就错了。\n"
        "加 -ing 的拼写规则分四条，逐条对照最清楚：\n"
        "① 一般情况直接加 -ing：work→working、go→going、send→sending、play→playing；"
        "特别注意 study 结尾是辅音 + y，加 -ing 时 **y 不变**（study→studying），它和变过去式 studied 不一样！"
        "② 以不发音的 e 结尾，先去掉 e 再加 -ing：make→making、write→writing、live→living、come→coming、ride→riding。"
        "两个常见例外要记住：be→being、see→seeing，这两个词的 e 本身要发音，所以 e 保留（写 bing 就成了另一个词）；"
        "③ 重读闭音节（词尾是“一个短元音字母 + 一个辅音字母”且这个音节重读），双写末尾辅音字母再加 -ing：run→running、stop→stopping、sit→sitting、swim→swimming、begin→beginning（begin 重音在后面的 -gin）；"
        "④ 重音不在最后一个音节的长词不双写，直接加 -ing：open→opening、listen→listening、visit→visiting、study→studying。"
        "简单记：open（重音在 o）→opening，而 run（整个词就这一个音节，必重读）→running。"
    ),
    why="描述正在进行的会议、正在运行的程序、正在下载的文件时天天要用现在分词。写成 makeing、studing 或 is write，都是阅卷和沟通里最显眼的拼写硬伤。",
    scenarios=[
        "接电话或回消息时说明自己正在忙什么，如 Sorry, I am driving now.（抱歉，我正在开车）",
        "描述办公室此刻的场景，如 They are having a meeting.（他们正在开会）",
        "说明软件或任务正在进行的状态，如 The app is updating.（应用正在更新）",
        "看图写话或描述图片里的人物动作",
    ],
    rules=[
        "现在分词 = 动词 + -ing；表示“正在做”时用 am/is/are + 现在分词（He is running.），不能丢掉 be 动词。",
        "不发音 e 结尾去 e 加 -ing（make→making，write→writing），但 be→being、see→seeing 保留 e。",
        "辅音 + y 结尾加 -ing 不变 y（study→studying，carry→carrying）；一般词直接加 -ing（work→working）。",
        "重读闭音节双写末尾辅音（run→running，stop→stopping），重音不在最后音节不双写（open→opening）。",
    ],
    examples=[
        ("She is working at her desk right now.", "她此刻正在办公桌前工作。", "work 直接加 -ing，前面配 is 构成现在进行时"),
        ("They are making dinner in the kitchen.", "他们正在厨房做晚饭。", "make 去 e 加 -ing 成 making"),
        ("I am studying for an important exam.", "我正在为一门重要的考试复习。", "study 加 -ing 保留 y，变成 studying"),
        ("Look! The dog is running after the ball.", "看！那只狗正在追球。", "run 重读闭音节双写 n，成 running"),
        ("He is opening the window.", "他正在开窗。", "open 重音在第一个音节，不双写 n，直接 opening"),
        ("The children are swimming in the pool.", "孩子们正在泳池里游泳。", "swim 双写 m 成 swimming"),
    ],
    contrasts=[
        ("She is makeing a cake.", "She is making a cake.", "make 以不发音 e 结尾，要去 e 加 -ing 成 making"),
        ("She studing English now.", "She is studying English now.", "现在进行时不能漏掉 is，且 studying 保留 y"),
        ("He is runing fast.", "He is running fast.", "run 是重读闭音节，要双写 n 再加 -ing"),
        ("They are openning the door.", "They are opening the door.", "open 重音在第一个音节，不双写 n"),
    ],
    mistakes=[
        ("makeing / writeing", "没去掉词尾不发音的 e 就直接加了 -ing", "见到词尾 e 先默念“去 e 加 ing”，但 be/see 例外"),
        ("runing / stoping", "短元音 + 单辅音的重读闭音节忘了双写", "想到跑步 run 要“跑快点（双写 n）”帮助记忆"),
        ("studing", "漏掉了 y 后面的字母，把 study 当成了辅音要变 y", "加 -ing 永远不动 y，study 完整保留再后缀 ing"),
        ("He working now.", "漏掉 be 动词 is，把现在分词单独当谓语", "现在进行时口诀“be 加 doing 不能分家”"),
    ],
    summary="现在分词口诀：动词加 ing，前面配 am/is/are；e 结尾多数去 e（being、seeing 要保留），y 结尾不动 y；重读闭音节双写尾字母（running），重音在前不双写（opening）。",
    review_tip="把 make、write、study、run、open、be 六个词排成一行默写 -ing 形式，再用 is 各造一句“正在……”的话。",
    prerequisite="先掌握原形（base-form）和 be 动词 am/is/are 的用法。",
    avoid_default="写完 -ing 形式先检查三件事：去没去掉不发音的 e、y 有没有误改、末尾辅音该不该双写。",
    practice=[
        q_text(
            "spelling",
            "拼写练习：写出动词 write 的现在分词形式（一个英文单词）",
            ["writing"],
            "write 以不发音的 e 结尾，加 -ing 时先去掉 e 再拼 -ing，所以是 writing。writeing 多留了一个 e，writting 则误把 t 双写了（write 末尾是元音字母 e，不是单辅音，不双写）。",
            hint="write 末尾是不发音的 e，先去掉它",
            avoid="记住 write→writing 同时复习 make→making，都是去 e 加 ing。",
            key_point="write→writing 去 e 加 ing", sec="present-participle",
        ),
        q_text(
            "verbForm",
            "动词形式转换：写出 run 的现在分词（只写一个英文单词）",
            ["running"],
            "run 是重读闭音节词，短元音 u 后只有一个辅音字母 n，加 -ing 要双写末尾字母 n，写成 running。runing 漏了双写。",
            hint="run 中间只有一个元音字母 u，末尾只有一个辅音 n",
            avoid="run、swim、stop、sit 都属于双写型，成组记忆。",
            key_point="run→running 双写", sec="present-participle",
        ),
        q_text(
            "spelling",
            "拼写练习：写出动词 study 的现在分词形式（一个英文单词）",
            ["studying"],
            "study 加 -ing 时直接加在后面，字母 y 保持不变（不像变过去式 studied 那样把 y 变 i），所以是 studying。studing 漏了字母 y。",
            hint="加 -ing 时，study 里的 y 不用变",
            avoid="区分 studied（y 变 i）和 studying（保留 y）这两个最常混的词形。",
            key_point="study→studying 保留 y", sec="present-participle",
        ),
        q_text(
            "fillBlank",
            "填空：用括号内动词的现在分词填空（只填一个词）— Please be quiet. The baby is ____. (sleep)",
            "sleeping",
            "句前有 is，构成现在进行时 be + doing，sleep 直接加 -ing 成 sleeping（sleep 词尾是辅音字母 p，前面是双元音字母组合 ee，不属于“单短元音+单辅音”，不双写）。句意是“请安静，宝宝正在睡觉”。",
            hint="is 后面填 sleep 加 -ing 的形式",
            avoid="sleep 里有两个 e，不是短元音闭音节，不用双写 p。",
            key_point="is + sleeping 现在进行时", template="Please be quiet. The baby is ____.", sec="present-participle",
        ),
        q_choice(
            "选出 make 的现在分词正确拼写",
            ["makeing", "makking", "maken", "making"],
            3,
            "make 末尾是不发音的 e，加 -ing 要去掉 e 再加 -ing，得到 making。makeing 没去 e；makking 错误地双写了 k（make 以 e 结尾，且 k 前是 a+e 结构）；maken 是名词“制作”或形容词误用，不是现在分词。",
            hint="make 末尾的 e 发不发音？不发就要先去掉",
            avoid="把 make→making 和 write→writing 放在一起记去 e 规则。",
            key_point="make→making 拼写选择", sec="present-participle",
        ),
        q_text(
            "errorCorrection",
            "改错：下面句子有一处错误，请写出改正后的完整句子 — She is studing for her exam right now.",
            ["She is studying for her exam right now.", "She is studying for her exam right now", "studying"],
            "study 加 -ing 直接拼在后面，字母 y 要保留，正确拼写是 studying，所以把 studing 改成 studying。is 已经有了，句子结构本身是对的。",
            hint="studing 中间少了哪个字母？",
            avoid="别把 studied 的“变 y 为 i”规则错误搬到 -ing 上，studing 里丢的其实是 y 的位置。",
            key_point="studing → studying 纠错", sec="present-participle",
        ),
        q_choice(
            "下列四个动词直接加 -ing、不需要双写末尾字母的是哪一个？",
            ["run", "open", "swim", "sit"],
            1,
            "open 读作 /ˈoʊpən/，重音在第一个音节 o 上，第二个音节 -pen 不重读，所以加 -ing 直接写 opening，不双写 n。run、swim、sit 都是单音节重读闭音节词（短元音 + 单个辅音结尾），分别要双写成 running、swimming、sitting。",
            hint="想想哪个词的重音不在最后一个音节上",
            avoid="双写规则不只看词尾字母，还要看这个音节重不重读。",
            key_point="重音位置决定是否双写（open）", sec="present-participle", difficulty=2,
        ),
        q_multi(
            "下列选项中，哪些动词的现在分词拼写完全正确？（多选）",
            ["writing", "playying", "running", "stoping"],
            [0, 2],
            "writing 是 write 去 e 加 -ing，running 是 run 双写 n 加 -ing，两者正确。play 是元音字母 a 加 y 结尾，加 -ing 直接写 playing，不存在 playying 这种双写 y 的写法；stop 是重读闭音节，要双写 p 成 stopping，stoping 漏了双写。",
            hint="回想 play 加后缀时 y 变不变，以及 stop 要不要双写",
            avoid="现在分词里永远没有 y 双写的变化，play 直接加 ing。",
            key_point="-ing 拼写综合辨析", sec="present-participle", difficulty=2,
        ),
    ],
    transfer=[
        q_text(
            "fillBlank",
            "填空：用括号内动词的现在分词填空（只填一个词）— Look! The children are ____ in the lake. (swim)",
            "swimming",
            "Look! 提示动作正在发生，句中已有 are，空格填 swim 的现在分词。swim 是重读闭音节（短元音 i + 单辅音 m），双写 m 加 -ing 成 swimming。",
            hint="swim 和 run 一样要双写末尾字母",
            avoid="swiming 是常见错拼，记住游泳的 m 要双写。",
            key_point="swim→swimming 句中运用", template="Look! The children are ____ in the lake.", sec="present-participle",
        ),
        q_text(
            "verbForm",
            "动词形式转换：写出 open 的现在分词（注意重音位置，只写一个英文单词）",
            ["opening"],
            "open 重音在第一个音节（/ˈoʊpən/），最后一个音节 -pen 不重读，所以不双写 n，直接加 -ing 得 opening。这也和 opened（过去式不双写）保持一致。",
            hint="重音在 o 上，-pen 不重读，不用双写 n",
            avoid="不要看到词尾“辅音 n”就双写，先看重音在哪里。",
            key_point="open→opening 不双写", sec="present-participle",
        ),
        q_text(
            "errorCorrection",
            "改错：下面句子有一处错误，请写出改正后的完整句子 — They are makeing dinner in the kitchen now.",
            ["They are making dinner in the kitchen now.", "They are making dinner in the kitchen now", "making"],
            "make 以不发音的 e 结尾，构成现在分词要去 e 加 -ing，正确形式是 making，所以把 makeing 改成 making。",
            hint="make 的末尾 e 在加 -ing 时去哪了？",
            avoid="写完 be + doing 后，逐个检查 -ing 前有没有多留一个不发音的 e。",
            key_point="makeing → making 纠错", sec="present-participle",
        ),
        q_free(
            "用 be + 现在分词写两句英文（写完后对照自评），描述你或你身边的人此刻正在做的事：第一句用 I am...，第二句用 He/She/They are...，两个句子的主要动词不同。",
            "I am reading a book now. They are working in the office.",
            [
                "两句都用了 am 或 are，且后面紧跟动词的 -ing 形式，没有漏掉 be 动词",
                "两个句子的主要动词不同，且 -ing 拼写正确（如 reading、working）",
                "如果动词以不发音 e 结尾或属于双写型，拼写符合对应规则",
            ],
            "现在进行时造句的公式是“主语 + am/is/are + doing”。写完对照检查：be 动词在不在？动词结尾是不是 -ing？e 和双写处理对不对？",
            hint="可用 read、work、write、run、study、make 等常见动词改写",
            avoid="不要在 am/are 后面直接写动词原形或 -s 三单形式。",
            key_point="现在进行时造句自评", sec="present-participle",
        ),
    ],
)

G14_SEC_4_5 = [G14_PAST_PARTICIPLE, G14_PRESENT_PARTICIPLE]
