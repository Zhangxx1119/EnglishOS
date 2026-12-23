"""G20 拓展小节（required=False，order 2–4）：过去完成、完成进行、将来进行/完成与过去将来。

所有拓展小节都是选学内容，不计必修分母、不阻塞进入下一关。
"""
from .schema import make_section, q_choice, q_multi, q_tf, q_text, q_order, q_free

G20_EXTENSIONS = [
    make_section(
        "G20", "先学过去进行，再学过去完成", "past-perfect-ext", "拓展：过去完成时（had + 过去分词）",
        order=2,
        required=False,
        objective="拓展选学：学完能看懂并用 had + 过去分词表示“过去的过去”，并与一般过去时、过去进行时区分时间先后。",
        explanation=(
            "【拓展选学，不影响进入下一关】本节内容不计入必修完成分母，你可以先学概念、以后再来补练，直接进入下一关也完全可以。"
            "过去完成时的公式是 had + 过去分词（done），所有人称都用 had，不用变三单。它的核心意思只有一个：“过去的过去”。"
            "想象时间线上有两个过去事件：一个发生在较早的过去，另一个发生在较晚的过去（参照点）。较晚的那个用一般过去时（如 When I arrived 我到达时），"
            "比它更早完成的那个就要用过去完成时 had started：When I arrived, the meeting had started.（我到的时候，会议已经开始了——“开始”在“到达”之前）。"
            "和过去进行时对比：过去进行时 was/were doing 画的是背景长动作（正在发生什么），过去完成时 had done 标的是“参照点之前已经做完的事”（已完成的结果）。"
        ),
        why="叙述过去经历时，如果两件事都只用一般过去时，听众要靠上下文猜谁先谁后；用 had done 一句话就把“哪个更早做完”讲清楚了。",
        scenarios=[
            "拓展阅读中理解 When I arrived, the train had left. 这类先后关系。",
            "描述电影开场、会议开始、客人离开等先于另一过去动作完成的事。",
            "写故事时交代主角到达某处之前已经发生过的背景结果。",
            "复盘昨天故障时说明“在重启之前，某个服务早已停止响应”。",
        ],
        rules=[
            "结构：主语 + had + 过去分词（所有人称统一用 had，否定 hadn't，疑问把 had 提前）。",
            "时间逻辑：句子里必须先有一个过去的参照动作（常用一般过去时），更早发生的动作用 had done。",
            "如果两件过去的事严格按先后顺序接连发生，也可以都用一般过去时（先发生的可能用 had done 更清楚）。",
            "与过去进行时区分：was doing 是正在进行的长背景，had done 是参照点之前已完成的动作。",
        ],
        examples=[
            ("When I arrived, the meeting had started.", "我到达时，会议已经开始了。", "arrived 是参照点；had started 发生在 arrived 之前。"),
            ("The train had left by the time we got to the station.", "我们到车站时，火车已经开走了。", "by the time... 常引出一个过去参照时间点。"),
            ("She had finished her homework before dinner started.", "晚饭开始前，她已经做完了作业。", "before + 过去式从句，主句 had done 表更早完成。"),
            ("Had you seen the email before the call?", "打电话之前你看过那封邮件吗？", "疑问句把 had 提到主语前，seen 为过去分词。"),
        ],
        contrasts=[
            ("When I arrived, the meeting had start.", "When I arrived, the meeting had started.", "had 后接过去分词 started，不能用原形 start。"),
            ("He had went home before I called him.", "He had gone home before I called him.", "had 后用过去分词 gone，不用过去式 went。"),
            ("I had been to the park at 5 yesterday.", "I was at the park at 5 yesterday.", "单纯交代昨天五点在公园的状态用一般过去时即可，没有更早参照点就不必用过去完成时。"),
        ],
        mistakes=[
            ("had 后写过去式或原形（had went / had do）", "把过去完成时和一般过去时结构混淆", "牢记 had 后永远跟过去分词 done"),
            ("句中没有过去参照点也硬用过去完成时", "脱离参照点单用过去完成时，读者不知道“过去的过去”相对谁", "找一找句中或上下文里的过去时间参照"),
            ("把 had done 翻译成“正在做”", "把过去完成时与过去进行时 had been 混起来", "had done 重在“已经做完”，was/were doing 才是“正在做”"),
        ],
        summary="【拓展口诀】had + 过去分词（done）表“过去的过去”：句中先找一个过去的参照点，比它更早完成的动作用 had done。本节选学，不影响进入下一关。",
        review_tip="拓展复习时只需画两条时间轴：一条标参照动作（过去时），一条在它左侧画一个更早的动作（had done）。",
        prerequisite="建议先掌握本关必修的过去进行时和 G19 的过去分词概念，再来自愿学习本拓展。",
        avoid_default="拓展题提示：检查 had 后是不是过去分词，以及有没有更早的参照点。",
        practice=[
            q_choice(
                "（拓展）When we got to the cinema, the film ___.（我们到电影院时，电影已经开始了）",
                ["begins", "had begun", "is beginning", "was begin"],
                1,
                "【拓展】got to 是过去的参照点，“电影开始”发生在到达之前，用过去完成时 had begun（begin→began→begun）。拓展选学，不影响进入下一关。",
                key_point="拓展：had + 过去分词 begun",
            ),
            q_choice(
                "（拓展）在 had done 结构中，had 是否随主语变化（如 I had / She has）？",
                ["只有 she 用 has done", "所有人称一律用 had，后面接过去分词", "第三人称用 having", "只有复数用 had"],
                1,
                "【拓展】过去完成时最大的优点是助动词不变：I/you/he/she/we/they 统统用 had + 过去分词。这与现在完成时 have/has 不同。拓展选学，不影响进入下一关。",
                key_point="拓展：had 无人称变化",
            ),
            q_choice(
                "（拓展）时间线对比：He had eaten breakfast before he left home. 哪件事先发生？",
                ["leave home（离开家）先发生", "eat breakfast（吃早饭）先发生", "两件事同时发生", "无法判断"],
                1,
                "【拓展】before he left home 给出过去参照点“离开家”，主句 had eaten 表示吃早饭在离开家之前已经完成。拓展选学，不影响进入下一关。",
                key_point="拓展：判断过去的过去先后",
            ),
            q_choice(
                "（拓展）要表达“昨晚八点我正在洗澡”和“洗澡前我已经关了灯”（灯关在先，八点洗澡在后），正确组合是？",
                ["At 8 last night I was taking a shower, and before that I had turned off the light.", "At 8 last night I had taken a shower, and before that I have turned off the light.", "At 8 last night I am taking a shower.", "Before that I was turn off the light."],
                0,
                "【拓展】was taking a shower 表八点正在进行的背景，had turned off 表更早完成的关灯动作。B、C、D 的时态结构本身就有错误。拓展选学，不影响进入下一关。",
                key_point="拓展：过去完成与过去进行时间线对比",
            ),
            q_text(
                "fillBlank",
                "填空（拓展，用 finish 的过去完成时结构）：老师进来之前，我已经完成了试卷。I ____ the exam paper before the teacher came in.",
                "had finished",
                "【拓展】came in 是过去的参照点，finish 发生在 came in 之前，用 had + 过去分词 finished。拓展选学，不影响进入下一关。",
                template="I ____ the exam paper before the teacher came in.",
                key_point="拓展：过去完成时填空",
            ),
            q_text(
                "verbForm",
                "写出过去分词（拓展填空用）：leave 的过去分词是什么？（用于 The train had ____）",
                "left",
                "【拓展】leave → left（过去式）→ left（过去分词），两种形式长得一样。拓展选学，不影响进入下一关。",
                template="The train had ____ before we arrived.",
                key_point="拓展：leave 的过去分词 left",
            ),
            q_text(
                "sentenceTransform",
                "（拓展）把句子改成否定句（写出完整句子）：They had packed their bags before noon.",
                "They had not packed their bags before noon.",
                "【拓展】had 的否定直接在 had 后加 not（had not / hadn't），packed 保持过去分词不变。拓展选学，不影响进入下一关。",
                key_point="拓展：过去完成时否定句",
            ),
            q_text(
                "errorCorrection",
                "改错（拓展，写出改正后的完整句子）：When she reached the office, her boss has left.",
                "When she reached the office, her boss had left.",
                "【拓展】reached 是一般过去时的参照点，老板离开发生在她到达之前，要用 had left，而不是现在完成时 has left。拓展选学，不影响进入下一关。",
                key_point="拓展：has left 改 had left",
            ),
        ],
        transfer=[
            q_text(
                "translation",
                "（拓展）用过去完成时翻译：当我到达公交站时，公交车已经离开了。（提示：bus stop, bus, leave）",
                ["When I arrived at the bus stop, the bus had left", "When I got to the bus stop, the bus had left"],
                "【拓展】arrived at / got to 作过去参照，公交车离开用 had left。拓展选学，不影响进入下一关。",
                key=True,
                key_point="拓展：过去完成时翻译",
            ),
            q_tf(
                "判断（拓展）：过去完成时 had done 只能表示一个动作正在进行，不能表示已经完成。",
                False,
                "【拓展】这句话说反了：表示“过去的某个时刻正在进行”用 was/were doing；had done 恰恰表示在参照点之前已经完成。拓展选学，不影响进入下一关。",
                key_point="拓展：had done 含义辨析",
            ),
            q_text(
                "fillBlank",
                "填空（拓展，把过去分词写进空格）：会议开始前，我们都已经读完了材料。We had ____ the materials before the meeting started.",
                "read",
                "【拓展】read 的过去式与过去分词拼写相同，都写作 read（过去分词读音为 /red/，拼写不变）。had 后填 read。拓展选学，不影响进入下一关。",
                template="We had ____ the materials before the meeting started.",
                key_point="拓展：read 过去分词同形",
            ),
            q_free(
                "拓展自由造句：回忆你上次去车站或机场的经历，写一句话用一般过去时写你到达的时刻，再用过去完成时写一件在你到达前已经发生的事。",
                "When I arrived at the airport, my flight had already been delayed.",
                [
                    "包含一个一般过去时的参照动作（如 arrived / got）",
                    "另一个更早的动作用了 had + 过去分词结构",
                    "时间先后逻辑合理（had done 早于一般过去时）",
                ],
                "【拓展】对照自评：重点检查 had 后是否为过去分词。拓展自评不计分，不影响进入下一关。",
                key_point="拓展：自由写先后事件",
            ),
        ],
    ),
    make_section(
        "G20", "完成进行", "perfect-continuous-ext", "拓展：现在完成进行时与过去完成进行时",
        order=3,
        required=False,
        objective="拓展选学：学完能理解 have/has been doing 与 had been doing 的结构，并体会它们强调“持续过程与时长”的特点。",
        explanation=(
            "【拓展选学，不影响进入下一关】本节属于进阶时态全景拓展，不计必修分母、不阻塞前进，理解大意、能做基础识别即可。"
            "把两个公式放在一起看，规律非常整齐：现在完成进行时是 have / has + been + doing（been 永远不变，只有 have/has 分三单）；"
            "过去完成进行时是 had + been + doing（连 have 也固定成了 had）。"
            "它们比普通完成时更强调“动作一直在持续的过程和坚持了多久”。比如 I have been working on this report for three hours.（这三个小时我一直在写这份报告）——眼睛盯的是这连续三小时的忙碌过程；"
            "而 I have written the report. 更盯“写完了”这个结果。过去完成进行时只是把参照点挪到过去：He had been waiting for an hour before the bus came.（公交来之前，他已经等了一个小时）。"
            "两个提醒：since/for 常与它连用表示时长；know、believe、like 这类状态动词通常不用进行时态（不说 I have been knowing...），直接用 have known 就好。"
        ),
        why="听懂别人抱怨“我等你等了一整晚了”或描述一项还在连续推进的工作时，have/has been doing 能准确传达“过程一直没停”的语气。",
        scenarios=[
            "拓展阅读中理解“最近一直在加班/学习某技能”的表达。",
            "说明某个动作从过去开始一直持续到现在、强调过程辛苦或时间久。",
            "叙述过去某事发生前，另一个动作已经持续了多久。",
            "区分“做完了（have done）”与“一直在做（have been doing）”的侧重点。",
        ],
        rules=[
            "现在完成进行时：have/has been + 动词 -ing（has 用于三单，been 后接 -ing）。",
            "过去完成进行时：had been + 动词 -ing（had 所有人称通用）。",
            "强调“持续过程与时长”时常搭 for + 时间段或 since + 起点。",
            "know、believe、like、own 等静态动词一般不用进行时，持续至今用 have/has known 即可。",
        ],
        examples=[
            ("I have been learning English for two years.", "两年来我一直在学英语（强调持续学习的过程）。", "have been + learning，配 for two years。"),
            ("She has been working on this design all morning.", "她一上午都在做这份设计。", "She 用 has，work 加 -ing。"),
            ("They had been discussing the plan for hours before they agreed.", "在他们达成一致之前，已经讨论了好几个小时。", "had been discussing 强调过去的参照点 before they agreed 之前的长过程。"),
            ("We have been waiting for the bus since 8 a.m.", "我们从早上八点起就一直在等公交。", "have been waiting 配 since 8 a.m. 起点。"),
        ],
        contrasts=[
            ("He has been work here for three years.", "He has been working here for three years.", "been 后面必须接动词的 -ing 形式，不能接原形 work。"),
            ("They had been wait for an hour.", "They had been waiting for an hour.", "had been 后接 waiting（-ing），不是原形 wait。"),
            ("I have been knowing her for ten years.", "I have known her for ten years.", "know 是状态动词，习惯用现在完成时 have known，不用进行时。"),
        ],
        mistakes=[
            ("写成 have/has doing 或 had doing（漏掉 been）", "把完成时和进行时叠合时漏掉了中间的 been", "把 been 当成固定连接桥：have/has/had + been + doing"),
            ("been 后面写过去式，如 has been wrote", "以为完成时全部用过去分词，忽略了 -ing", "been 属于进行时部件，后面只跟 -ing"),
            ("把过去参照的 had been doing 误写成 has been doing", "没看清参照点在过去还是现在", "参照是现在用 have/has been，参照是过去用 had been"),
        ],
        summary="【拓展口诀】完成进行一串糖葫芦：have/has/had + been + doing；现在连到今用 have/has been doing，过去某点前用 had been doing，重点在“持续过程与时长”。",
        review_tip="把 have done 与 have been doing 各配同一句中文对比读三遍，感受“看结果”与“看过程”的差别即可，不必死抠。",
        prerequisite="建议先掌握 G19 的 have/has + 过去分词和本关的过去进行时 was/were doing。",
        avoid_default="拓展题提示：先数词数，完整结构应有 have/has/had + been + doing 三段。",
        practice=[
            q_choice(
                "（拓展）我一直在这家公司工作五年了（强调连续工作过程）。I ___ here for five years.",
                ["have been working", "have working", "has been working", "had been work"],
                0,
                "【拓展】主语 I 用 have，完成进行时是 have been + working（working 带 -ing）。B 漏了 been，C 的 has 不与 I 配，D 缺 -ing。拓展选学，不影响进入下一关。",
                key_point="拓展：have/has been doing 结构",
            ),
            q_choice(
                "（拓展）“在我们到达之前，雨已经下了一整夜。”（雨下到昨晚某参照点之前一直在下）用过去完成进行时，正确的是？",
                ["It has been raining all night before we arrived.", "It had been raining all night before we arrived.", "It was been raining all night before we arrived.", "It had been rain all night."],
                1,
                "【拓展】参照点 before we arrived 是过去，其之前一直持续的过程用 had been raining。A 的 has 是现在完成，C 多了 was，D 的 rain 缺 -ing。拓展选学，不影响进入下一关。",
                key_point="拓展：had been doing 用法",
            ),
            q_choice(
                "（拓展）I have been reading this book all afternoon. 这句话侧重表达什么？",
                ["这本书我已经全部读完了（结果）", "整个下午我都在不停地读这本书（持续过程与时长）", "我打算明天下午读书", "我每年读一本书的习惯"],
                1,
                "【拓展】have been reading 是现在完成进行时，all afternoon 强调一下午持续进行的过程，不代表整本读完（读完结果用 I have read this book）。拓展选学，不影响进入下一关。",
                key_point="拓展：过程与结果侧重点",
            ),
            q_multi(
                "（拓展，多选）下面哪些句子正确使用了完成进行时结构？",
                ["She has been studying since 7 a.m.", "We had been talking for an hour before he joined.", "They have been play outside for an hour.", "He has being working all day."],
                [0, 1],
                "【拓展】A 的 has been studying 和 B 的 had been talking 都是标准的 been + -ing。C 的 play 应改 playing，D 的 being 应改 been。拓展选学，不影响进入下一关。",
                key_point="拓展：been 后接 -ing 形式",
            ),
            q_tf(
                "判断（拓展）：know（知道）和 believe（相信）这类状态动词，在表示“一直”时通常用 have known / have believed，而不太用 have been knowing。",
                True,
                "【拓展】正确。状态动词一般避免进行时态，用普通完成时 have known 就能表达持续到现在。拓展选学，不影响进入下一关。",
                key_point="拓展：状态动词不用进行",
            ),
            q_text(
                "fillBlank",
                "填空（拓展，写两个词完成 have been doing）：天从早上起就一直在下雨。It ____ raining since this morning.（补全 has been）",
                "has been",
                "【拓展】主语 It 是三单用 has，空格后已有 raining（-ing 形式），所以只需补上 has been。拓展选学，不影响进入下一关。",
                template="It ____ raining since this morning.",
                key_point="拓展：has been + doing",
            ),
            q_text(
                "fillBlank",
                "填空（拓展，写动词的正确形式）：会议开始前，他已经说了半小时的话。He had been ____ for half an hour before the meeting started.（用 speak）",
                "speaking",
                "【拓展】had been 后面要接动词的 -ing 形式，speak 去 e 加 -ing 变成 speaking。拓展选学，不影响进入下一关。",
                template="He had been ____ for half an hour before the meeting started.",
                key_point="拓展：had been 后接 -ing",
            ),
            q_text(
                "errorCorrection",
                "改错（拓展，写出改正后的完整句子）：We have been live in Shanghai for eight years.",
                "We have been living in Shanghai for eight years.",
                "【拓展】have been 后接 living（live 去 e 加 -ing），不能写动词原形 live。for eight years 时长搭配正确。拓展选学，不影响进入下一关。",
                key_point="拓展：been 后 live 改 living",
            ),
        ],
        transfer=[
            q_text(
                "translation",
                "（拓展）用现在完成进行时翻译：这两个小时她一直在打电话。（提示：talk on the phone）",
                ["She has been talking on the phone for two hours.", "She's been talking on the phone for two hours."],
                "【拓展】She 配 has been talking（talk 加 -ing），for two hours 表持续时长；has 后可缩写为 's（此处 She's = She has）。拓展选学，不影响进入下一关。",
                key=True,
                key_point="拓展：have been doing 翻译",
            ),
            q_text(
                "sentenceTransform",
                "（拓展）把句子改成否定句（写出完整句子）：I have been feeling tired lately.",
                "I have not been feeling tired lately.",
                "【拓展】现在完成进行时否定把 not 加在 have/has 后面（have not been...），been feeling 不变。拓展选学，不影响进入下一关。",
                key_point="拓展：完成进行时否定",
            ),
            q_choice(
                "（拓展）句子 He had been working at the factory before he moved to Beijing. 中，工作发生在他搬到北京之前还是之后？",
                ["搬到北京之后", "搬到北京之前（搬来之前一直在那里工作）", "两件事没有先后", "将在未来发生"],
                1,
                "【拓展】had been working 是过去完成进行时，参照点 moved to Beijing 用一般过去时，工作在搬之前持续进行。拓展选学，不影响进入下一关。",
                key_point="拓展：过去完成进行时间线",
            ),
            q_free(
                "拓展自由造句：用 have been + doing 写一句你最近一直在坚持做但还没彻底结束的事情（如学开车、健身、准备一个项目）。",
                "I have been practicing driving for a month.",
                [
                    "使用了 have/has been + 动词 -ing 完整三段结构",
                    "动词是可持续的动作（如 practicing、learning），没有用状态动词 know",
                    "搭配了合理的时长或时间词（for... 或 since...）",
                ],
                "【拓展】对照自评：检查有没有漏掉 been，以及 -ing 拼写是否正确。拓展自评不影响进入下一关。",
                key_point="拓展：写持续过程句",
            ),
        ],
    ),
    make_section(
        "G20", "将来进行与完成等扩展", "future-ext", "拓展：将来进行、将来完成与过去将来",
        order=4,
        required=False,
        objective="拓展选学：学完能初步识别 will be doing（将来进行）、will have done（将来完成）和 would do（过去将来）三种结构的基本意思。",
        explanation=(
            "【拓展选学，不影响进入下一关】本节是将来表达的拓展地图，练到眼熟能选即可，不作为进入下一关的门槛，也不计入必修分母。"
            "用 G18 学过的 will 把地图铺开：1）将来进行时 will be doing——will be + 动词 -ing，预测或计划“将来某个时刻正在做什么”，比如 At this time tomorrow, we will be flying over the ocean.（明天这个时候我们正在海上飞）。"
            "2）将来完成时 will have done——will have + 过去分词，表示“到将来某个时间点之前会已经完成”，常配 by Friday / by the end of this month，比如 I will have finished the book by Sunday.（到周日我会读完这本书）。"
            "3）过去将来时 would do——把 will 往后退一格变成 would，常用于转述或主句为过去时的从句里，比如 He said he would call me later.（他说他晚点会打给我——“说”在过去，打电话在说的当时看是未来）。"
            "全景地图再补一句（了解即可）：过去完成进行 had been doing 和将来完成进行 will have been doing（如 By June, I will have been working here for 20 years. 到六月我在这儿就满 20 年了）只是把“完成”和“进行”再叠在一起，看见能认出结构就行，不用急着背难题。"
        ),
        why="看项目计划、邮件截止节点或英文影视转述句时，会遇到“周五前必将完成”“当时说会推迟”这类说法，先认识骨架就不会被长句子吓住。",
        scenarios=[
            "拓展阅读中认出 by + 未来时间搭配的 will have done。",
            "理解 At this time tomorrow 这类未来具体时刻正在做某事的 will be doing。",
            "看懂 He said... / I thought... 后面接 would do 的转述表达。",
            "浏览时态全景图，能把新名词对应到基础时态骨架上。",
        ],
        rules=[
            "will be doing：will be + 动词 -ing，指将来某一时刻正在进行（will be 后不能漏 be）。",
            "will have done：will have + 过去分词，指到将来某时前已完成（常配 by + 截止时间）。",
            "would do：would + 动词原形，常接在 said / thought / told 等过去动词后表“当时看来的将来”。",
            "全景一句话：had been doing 与 will have been doing 属于完成进行的延伸组合，认识即可，练习不作难题要求。",
        ],
        examples=[
            ("We will be having lunch at noon tomorrow.", "明天中午我们正在吃午饭。", "will be + having，at noon tomorrow 是将来时刻。"),
            ("I will have finished the report by Friday.", "到周五我会把报告写完。", "by Friday 是将来的截止点，will have + finished。"),
            ("She said she would help us.", "她说她当时会帮我们。", "said 是过去，would help = 当时视角的将来帮忙。"),
            ("By 2030, I will have lived here for ten years.", "到 2030 年，我在这里住满十年。（对照将来完成）", "will have lived 是 will have done 的同构例子。"),
        ],
        contrasts=[
            ("We will flying tomorrow morning.", "We will be flying tomorrow morning.", "will be doing 中间不能漏掉 be，只写 will flying 是错的。"),
            ("He said he will call me the next day.", "He said he would call me the next day.", "规范书面转述中，主句 said 是过去时，从句把 will 推后成 would 更一致。"),
            ("I will have finish by noon.", "I will have finished by noon.", "will have 后接过去分词 finished，不能写原形 finish。"),
        ],
        mistakes=[
            ("will be 后直接接原形，如 will be go", "把 will + 原形和 be doing 混成一串", "will be doing 结尾必须是 -ing"),
            ("will have 后接 -ing 或三单，如 will have finishes", "没记住 will have 属于完成时家族，后接过去分词", "把 will have + done 整块记牢"),
            ("把 would 理解成只能是 will 的过去式、后加 to（would to go）", "受 want to 干扰多加了 to", "would 也是情态助动词，后面直接跟动词原形"),
        ],
        summary="【拓展全景】将来某刻正在做：will be doing；将来某时前做完：will have done；站在过去看将来：would do；完成进行两兄弟 had been doing 和 will have been doing 只作了解。",
        review_tip="拓展复习只看三张卡片：will be + doing、will have + done、said + would do，每张配一个例句即可。",
        prerequisite="建议先学完 G18（will、be going to）与本关必修的过去进行时，再浏览本拓展。",
        avoid_default="拓展题提示：看空格前后的 be 和 have，分别对应 -ing 和过去分词。",
        practice=[
            q_choice(
                "（拓展）明天这个时候我们已经在飞机上了（将来某时刻正在进行）。At this time tomorrow, we ___ over the sea.",
                ["will be flying", "will flying", "will have fly", "would to fly"],
                0,
                "【拓展】At this time tomorrow 指将来某一刻，正在进行用 will be doing：will be flying。B 漏了 be，C、D 结构不对。拓展选学，不影响进入下一关。",
                key_point="拓展：will be doing 识别",
            ),
            q_choice(
                "（拓展）到周五下午五点之前，我一定会把方案发给团队（将来某截止点前已完成）。I ___ the proposal to the team by 5 p.m. on Friday.",
                ["will be send", "will have sent", "will have send", "had send"],
                1,
                "【拓展】by 5 p.m. on Friday 是将来的截止时间，用将来完成时 will have + 过去分词 sent。will have send 用了原形，拓展选学，不影响进入下一关。",
                key_point="拓展：will have done 结构",
            ),
            q_choice(
                "（拓展）他昨天告诉我，他周末会来看我们（转述过去的将来）。He told me yesterday that he ___ visit us on the weekend.",
                ["will to", "would", "is will", "had"],
                1,
                "【拓展】told 是过去的动词，站在昨天看后来的周末，用过去将来时 would + 动词原形 visit。would 后不加 to。拓展选学，不影响进入下一关。",
                key_point="拓展：would do 过去将来初识",
            ),
            q_multi(
                "（拓展，多选）下面哪两句话用了 will be doing（将来进行时）？",
                ["At 9 tomorrow, I will be driving to work.", "She will be attending a lecture at 3 p.m.", "We will have left by noon.", "He said he would come."],
                [0, 1],
                "【拓展】will be driving 和 will be attending 都是 will be + -ing。C 的 will have left 是将来完成时，D 的 would come 是过去将来。拓展选学，不影响进入下一关。",
                key_point="拓展：区分三种未来扩展骨架",
            ),
            q_tf(
                "判断（拓展）：将来完成进行时 will have been doing（如 By June, I will have been working here for ten years）属于高级全景时态，初识阶段知道意思即可，不必现在硬背难题。",
                True,
                "【拓展】正确。全景地图只要求先眼熟“完成+进行叠加”的长相，不要求本轮精通。拓展选学，不影响进入下一关。",
                key_point="拓展：全景地图定位",
            ),
            q_text(
                "fillBlank",
                "填空（拓展，用 will be doing）：明天上午十点我将在和校长面谈。I ____ with the principal at 10 tomorrow morning.（用 meet 的正确形式，填三个词）",
                "will be meeting",
                "【拓展】will be meeting = will + be + meeting（meet 直接加 -ing），指明天十点那一刻正在面谈。拓展选学，不影响进入下一关。",
                template="I ____ with the principal at 10 tomorrow morning.",
                key_point="拓展：will be meeting 填空",
            ),
            q_text(
                "fillBlank",
                "填空（拓展，用 will have done）：到明年六月，这里就会建成一座新桥。By next June, they ____ a new bridge here.（用 build，过去分词是 built，写三个词）",
                "will have built",
                "【拓展】By next June 指到将来某时间点为止，will have + 过去分词 built（build 的过去分词不是 builded）。拓展选学，不影响进入下一关。",
                template="By next June, they ____ a new bridge here.",
                key_point="拓展：will have built 填空",
            ),
            q_text(
                "errorCorrection",
                "改错（拓展，写出改正后的完整句子）：Last night he promised that he will help me with my bags.（主句 Last night 用过去时 promised，宾语从句保持一致用过去将来时）",
                "Last night he promised that he would help me with my bags.",
                "【拓展】主句 promised 是过去的承诺，承诺当时指向的将来用 would help（will 推后成 would，help 保持原形）。拓展选学，不影响进入下一关。",
                key_point="拓展：转述中 will 推后为 would",
            ),
        ],
        transfer=[
            q_text(
                "translation",
                "（拓展）用 will be doing 翻译：明天晚上七点我们将正在飞往伦敦的航班上（在飞）。用 fly，写一句英文。",
                ["We will be flying to London at 7 tomorrow evening.", "We will be flying to London at 7 p.m. tomorrow."],
                "【拓展】will be flying to London 表示将来某时正在飞往伦敦，时间 at 7 (p.m.) tomorrow 放在句尾。拓展选学，不影响进入下一关。",
                key=True,
                key_point="拓展：将来进行时翻译",
            ),
            q_text(
                "sentenceTransform",
                "（拓展）把句子改成否定句（写出完整句子）：They will be working at this time tomorrow.",
                "They will not be working at this time tomorrow.",
                "【拓展】will be doing 的否定直接在 will 后加 not（will not / won't），后面的 be working 保持不动。拓展选学，不影响进入下一关。",
                key_point="拓展：will be doing 否定",
            ),
            q_choice(
                "（拓展）I thought the exam would be easy. 中 would be easy 表达的时间视角是？",
                ["我现在觉得考试会很容易", "站在过去“我以为”的时点，觉得接下来的考试会容易", "考试已经考完了两年", "对过去事实的确定推测已完成"],
                1,
                "【拓展】thought 是 think 的过去式，“我以为会简单”站在过去看接下来的考试，用 would be（would + be 原形）。拓展选学，不影响进入下一关。",
                key_point="拓展：I thought...would 视角",
            ),
            q_free(
                "拓展自由造句：挑 will be doing 或 will have done 其中一个结构，写一句关于你明年这个时候或这个月底的真实设想。",
                "I will have finished this course by the end of next month.",
                [
                    "正确使用了 will be + doing 或 will have + 过去分词完整结构",
                    "句中有明确的将来时间或截止时间（by... / at... tomorrow 等）",
                    "句子主谓一致，首字母大写且句末标点规范",
                ],
                "【拓展】对照自评：检查 will be 后是不是 -ing，或 will have 后是不是过去分词。拓展自评不影响进入下一关。",
                key_point="拓展：写未来扩展句",
            ),
        ],
    ),
]
