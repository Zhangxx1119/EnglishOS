"""G08 be 动词（二）：was、were、缩写。"""
from .schema import make_section, q_choice, q_multi, q_tf, q_text, q_order, q_free

G08_SEC_4_6 = [
    make_section(
        "G08", "was", "was", "was：过去时的“单数状态”担当", order=4,
        objective="学完能在过去时间语境中为 I、he、she、it、单数及不可数名词选用 was，并完成否定和一般疑问句转换。",
        explanation="was 是 am 和 is 的一般过去式，用来讲“过去那个时候是……/处于……状态”。它跟单数的主语搭配：I、he、she、it 以及单数名词（如 yesterday's meeting、the old phone）、不可数名词（如 the weather、my homework）都可以用 was。什么时候该用 was 而不是 is？先看句子里的时间信号：yesterday（昨天）、last night（昨晚）、last year（去年）、two days ago（两天前）、in 2018 等明确指向过去的时间词一出现，描述过去状态的 am/is 就要变成 was。例如 I am busy now（我现在忙）到了过去就是 I was busy yesterday（我昨天忙）。was 的否定是 was not，标准缩写为 wasn't（注意 was 保留 a，只省掉 o）；一般疑问句把 Was 提到句首，如 Was she at home?，肯定回答是 Yes, she was.，否定回答是 No, she wasn't.。",
        why="讲经历、写日报总结昨天的工作、聊过去发生的事都离不开 was；把过去的事说成 is 会让对方误以为现在仍是那个状态。",
        scenarios=["总结昨天的工作或活动：The meeting was short but useful.（昨天的会议很短但有用）", "描述某人过去的状态：He was sick yesterday, so he stayed home.（他昨天生病了，所以待在家里）"],
        rules=[
            "was = am/is 的过去式，主语为 I、he、she、it、单数名词或不可数名词，且句子说的是过去时间时用 was。",
            "时间词（yesterday、last night、ago 等）是判断用现在时还是过去时的信号灯，先圈时间词再选 be 动词。",
            "was 否定写 was not 或缩写 wasn't；一般疑问句把 Was 移到主语前，简短回答用 Yes, ... was. / No, ... wasn't.。",
        ],
        examples=[
            ("I was tired last night.", "我昨晚很累。", "last night 是过去时间，I 的过去时 be 用 was。"),
            ("The weather was fine yesterday.", "昨天天气很好。", "weather 是不可数名词，且时间为 yesterday，用 was。"),
            ("She wasn't at the office yesterday.", "她昨天不在办公室。", "was not 缩写为 wasn't，后接介词短语作表语。"),
        ],
        contrasts=[
            ("She were at home yesterday.", "She was at home yesterday.", "yesterday 表过去，主语 she 是第三人称单数，过去式用 was 不用 were。"),
            ("I were at the gym last night.", "I was at the gym last night.", "主语 I 在过去时中固定搭配 was，不能用 were。"),
        ],
        mistakes=[
            ("看到 I 就选 am 不顾过去时间", "am 只用于现在时；句中有 yesterday 等过去时间词时，I 的 be 动词要变成 was。", "做题第一步先找句中的时间词"),
            ("把 wasn't 写成 was'nt", "wasn't 是把 was not 中的 o 换成撇号，正确拼写是 w-a-s-n-'-t，撇号在 n 后面、t 前面。", "按 w-a-s-n-'-t 顺序拼写 wasn't，避免撇号错位"),
        ],
        summary="口诀：过去时间先登场，单数 I/he/she/it 配 was；否定 wasn't 记撇号，疑问 Was 提前跑。",
        review_tip="用 now 和 yesterday 对照各写 3 组现在/过去句（如 He is... / He was...），强化时间词与 was 的联动。",
        avoid_default="先圈出 yesterday/last night 等过去时间词，再确认主语属于单数或不可数。",
        practice=[
            q_choice("句子 The meeting ____ very short yesterday. 空格处应填什么？", ["is", "are", "was", "were"], 2, "yesterday 是过去时间信号，主语 The meeting 是单数名词，所以选 was 而不是 is 或 were。", key_point="过去时间单数用 was"),
            q_text("fillBlank", "填空：I ____ at home last night.（用 am 的过去式填空）", "was", "last night（昨晚）表过去，主语 I 的 be 过去式用 was；若写 am 忽略过去时间不对。", template="I ____ at home last night.", key_point="I 的过去式 was"),
            q_text("fillBlank", "填空：She ____ very happy with her exam result three days ago.（填 was 或 were）", "was", "three days ago（三天前）指向过去，she 是第三人称单数，用 was。", template="She ____ very happy with her exam result three days ago.", key_point="ago 时间信号"),
            q_text("sentenceTransform", "把句子 It was cloudy yesterday. 改成否定句（写出完整英文句子，全写或缩写均可）。", ["It was not cloudy yesterday.", "It wasn't cloudy yesterday."], "was 的否定是 was not 或 wasn't，时间状语 yesterday 和主语 It 保持不变。", key_point="was 否定句"),
            q_text("sentenceTransform", "把句子 He was late for work this morning. 改成一般疑问句（主语保持 He，写出完整英文问句）。", "Was he late for work this morning?", "把 be 过去式 was 提到主语 he 前面，Was 首字母大写，句末加问号即可。", key_point="was 一般疑问句"),
            q_text("errorCorrection", "改错：句子 They was tired after the long trip yesterday. 中 be 动词单复数用错了，请写出改正后的完整英文句子。", "They were tired after the long trip yesterday.", "They 是复数主语，即使在过去时也不能用单数的 was，要用复数过去式 were。", key_point="was 不能配复数主语"),
            q_multi("（多选）下列哪些主语在过去时间的句子中可以用 was？", ["I", "my sister", "they", "the milk"], [0, 1, 3], "I、my sister（单数名词）、the milk（不可数名词）都可配 was；they 是复数代词，要配 were。", key_point="was 的主语范围"),
            q_order("按中文意思排列英文词块：昨晚办公室很安静。（昨晚 last night，办公室 the office，安静 very quiet）", "The office was very quiet last night.", "主语 The office 后接系动词过去式 was，形容词短语 very quiet 作表语，时间词 last night 放句尾。", key_point="含 was 句子的基本语序"),
        ],
        transfer=[
            q_choice("句子 ____ your first day at school nervous or exciting?（询问你上学第一天，句中主语 your first day 为单数）应填什么？", ["Is", "Was", "Were", "Are"], 1, "上学第一天已是过去的经历（first day at school），主语 your first day 是单数，一般疑问句用 Was；Is 用于现在。", key_point="was 疑问句情境判断"),
            q_text("translation", "把“我两年前住在北京”（两年前 two years ago，用 live 的过去式 lived，住在北京 lived in Beijing，主语 I）译成英文（本句不含 be 动词，用 lived 写）。", "I lived in Beijing two years ago.", "two years ago 是过去时间，主语 I 后接动词过去式 lived，地点 in Beijing 接在 lived 后，时间词放句末。", key_point="过去时间词综合句"),
            q_text("errorCorrection", "改错：句子 My first computer were very slow. 时间虽属过去但主语是单数，请写出改正后的完整英文句子。", "My first computer was very slow.", "computer（电脑）这里指第一台电脑是单数，过去时 be 要用 was，不能用复数的 were。", key_point="单数名词过去用 was"),
            q_free("用 was 或 wasn't 写一句英文，说说你昨天晚上在哪里或感觉怎么样（时间词用 last night 或 yesterday）。", "I was very relaxed at home last night.", ["句中使用了 was 或 wasn't，主语与之搭配正确", "句中包含过去时间信号词（如 last night、yesterday）", "句意通顺、大小写与句号正确"], "先用主语加 was 搭骨架，后面补形容词（如 tired、happy）或地点短语（如 at home），最后加时间词 last night。", key_point="自主写出过去状态句"),
        ],
    ),

    make_section(
        "G08", "were", "were", "were：过去时的复数搭档，以及永远的 you were", order=5,
        objective="学完能为过去时间里的 you、we、they 和复数名词选用 were，并牢记 you 单数也用 were、否定缩写 weren't 的写法。",
        explanation="were 是 are 的一般过去式，负责过去的“复数搭档”：主语是 we（我们）、they（他们）、复数名词（如 the children、my shoes）时用 were；还有一个最重要的特例——you！英文里的 you 不管是“你”（单数）还是“你们”（复数），过去式都用 were，从来没有 you was 这种说法（标准英语里）。例如 You were late this morning.（你今天早上迟到了。）——说话的对象只有你一个人，也用 were。判断思路和 was 一样：先看有没有 yesterday、last weekend、in 2020 等过去时间词，再看主语是“单数集团（配 was）”还是“you/we/they/复数集团（配 were）”。were 的否定是 were not，缩写为 weren't（撇号代替 o），一般疑问句把 Were 提到句首，如 Were they busy?，回答 Yes, they were. / No, they weren't.。",
        why="回忆多人活动、问别人“你昨天在吗”（Were you...?）时都会用到 were；把 Were you 写成 Was you 是非常高频的听力与书写错误。",
        scenarios=["询问对方过去的行踪：Were you at the party last night?（昨晚你在派对上吗？）", "描述过去的环境或人群状态：We were all tired after the hike.（徒步之后我们都很累）"],
        rules=[
            "were = are 的过去式，主语为 we、they、复数名词，以及任何情况下的 you 时，过去时间一律用 were。",
            "牢记固定口诀“you 永远跟 are 家族”：现在 you are，过去 you were，不写 you was。",
            "were 否定写 were not 或缩写 weren't；一般疑问句把 Were 移到主语前，回答 Yes/No 时也要用 were/weren't。",
        ],
        examples=[
            ("You were very kind to us.", "你对我们非常好。", "you 表示“你”一个人也用 were，这是 are 家族的固定规则。"),
            ("The shops were closed last Sunday.", "上周日那些商店都关门了。", "shops 是复数名词，last Sunday 表过去，用 were。"),
            ("We weren't ready at eight o'clock.", "八点的时候我们还没准备好。", "were not 缩写为 weren't，表示过去状态的否定。"),
        ],
        contrasts=[
            ("Was you at school yesterday?", "Were you at school yesterday?", "you 无论单复数过去时都用 were，疑问句提前应为 Were you，不能写 Was you。"),
            ("They wasn't happy with the result.", "They weren't happy with the result.", "复数主语 They 的过去否定要用 weren't（were not），不能用 wasn't。"),
        ],
        mistakes=[
            ("主语是 you 却写 you was", "中文“你”是单数容易让人想配 was，但英文 you 的过去 be 固定是 were。", "把 you are / you were 绑在一起记"),
            ("把 weren't 写成 were'nt", "were not 去掉字母 o 后用撇号代替，正确拼写是 w-e-r-e-n-'-t，撇号在 n 后面而不是 e 后面。", "按 w-e-r-e-n-'-t 顺序记 weren't 的拼写"),
        ],
        summary="口诀：we/they 复数配 were，you 单复数都归队；否定缩写 weren't，撇号放在 n 后面。",
        review_tip="把 Was he...? 和 Were you...? 并排写 5 组问答，专门对比 was/were 在句首和句中的位置。",
        avoid_default="过去时间先判断主语是不是 you/we/they 或复数名词；you 坚决用 were。",
        practice=[
            q_choice("句子 ____ you at the library last night? 空格处应填什么？", ["Was", "Were", "Are", "Is"], 1, "last night 是过去时间，主语是 you，you 的过去式 be 动词用 were，句首大写 Were。", key_point="you 过去用 were"),
            q_text("fillBlank", "填空：We ____ very busy last weekend.（填 was 或 were）", "were", "last weekend 是过去时间，主语 We 是复数第一人称，用 were 不用 was。", template="We ____ very busy last weekend.", key_point="we 的过去式 were"),
            q_text("fillBlank", "填空：用 were not 的缩写形式填空。They ____ at home yesterday evening.（填一个缩写词）", "weren't", "were not 的标准缩写是 weren't（撇号代替 o），整句读作 They weren't at home yesterday evening.", template="They ____ at home yesterday evening.", key_point="weren't 的拼写"),
            q_text("sentenceTransform", "把句子 You were right about the plan. 改成否定句（写出完整英文句子，缩写或全写均可）。", ["You were not right about the plan.", "You weren't right about the plan."], "were 后加 not 构成否定，缩写为 weren't；主语 You 不变。", key_point="you were 否定"),
            q_text("sentenceTransform", "把句子 They were in the museum yesterday. 改成一般疑问句（主语保持 They，写出完整英文问句）。", "Were they in the museum yesterday?", "把 were 提到主语 they 前面，句首写 Were，句末改问号。", key_point="were 一般疑问句"),
            q_text("errorCorrection", "改错：句子 My parents was very strict with me. 时态背景是讲小时候管教，请把主语改为过去且单复数正确，写出完整英文句子（保留 very strict with me）。", "My parents were very strict with me.", "my parents（父母）是复数主语，讲过去管教要用复数过去式 were，不能用单数 was。", key_point="复数主语过去用 were"),
            q_multi("（多选）在一般过去时的句子中，下列哪些主语应该用 were 而不是 was？", ["you", "we", "it", "two cats"], [0, 1, 3], "you、we 和复数名词 two cats 都配 were；it 是第三人称单数代词，要配 was。", key_point="was 与 were 的主语分界"),
            q_tf("即使 you 在句子里只指一个人，过去时的 be 动词也写 were，比如 You were my best friend then.。", True, "英文 you 单复数同形，be 动词现在统一用 are，过去统一用 were，不随单复数改变。", key_point="you 与 were 固定搭配"),
        ],
        transfer=[
            q_choice("面对一个主语 The roads were wet this morning.，要改成一般疑问句询问“今天早上路面湿吗”，正确句子是？", ["Was the roads wet this morning?", "Were the roads wet this morning?", "Are the roads wet this morning?", "Did the roads were wet this morning?"], 1, "roads 是复数且 this morning 已发生（配过去 wet），were 提到句首成 Were the roads...；含 be 的过去句变疑问不用 did，用 were。", key_point="复数过去句变疑问"),
            q_text("fillBlank", "情境填空：问别人“音乐会开始前演员们紧张吗”，补全一般疑问句：____ the actors nervous before the concert?（填一个单词，首字母大写）", "Were", "the actors 是复数名词，before the concert 指过去音乐会前的时间，句首疑问词用 Were；也可写完整句作答。", template="____ the actors nervous before the concert?", key_point="Were 句首情境填空"),
            q_text("translation", "把“我们昨天不在教室”（不在教室 weren't in the classroom，昨天 yesterday）用缩写否定形式译成完整英文句子。", ["We weren't in the classroom yesterday.", "We were not in the classroom yesterday."], "主语 We 配过去复数 were，否定用 weren't 或 were not，地点 in the classroom 后接 yesterday。", key_point="we weren't 翻译"),
            q_free("写一组问答：用 Were you...? 问对方上周末在哪里，再用 Yes, I was. 或 No, I wasn't. 加一句简短补充作答（两句都写进答案框）。", "Were you at home last weekend? Yes, I was. I read books at home.", ["问句以 Were you 开头且末尾有问号，含过去时间词", "答句主语用 I 配 was/wasn't，不能写 Yes, I were", "句子通顺完整、拼写正确"], "注意问答呼应：问 Were you...，答的时候主语换成 I，所以 Yes, I was. 是对的，Yes, I were. 是错的。", key_point="Were you 问答实践"),
        ],
    ),

    make_section(
        "G08", "缩写", "contractions", "缩写：撇号省字母，否定别碰 amn't", order=6,
        objective="学完能正确使用 I'm/you're/he's/she's/it's/we're/they're 与 isn't/aren't/wasn't/weren't，掌握 am 无通用否定缩写的规则。",
        explanation="缩写（contractions）就是把常用的 be 动词组合省掉一两个字母、用撇号（'）代替，让口语和日常书写更自然。肯定的 be 缩写背这一排：I'm（I am）、you're（you are）、he's（he is）、she's（she is）、it's（it is）、we're（we are）、they're（they are）。否定缩写同样有规律：is not → isn't，are not → aren't，was not → wasn't，were not → weren't——它们的共同点是保留 be 词干，去掉字母 o 并在 n 后面加撇号（isn't = is + n't，撇号位于 n 与 t 之间）。唯一例外就是 am：am 没有通用的否定缩写，标准英语不说也不写 amn't！表达“我不是/我不忙”时，标准写法是 I am not 或 I'm not（把 I am 缩成 I'm，再加 not，完全正确）。还有三个细节提醒：1）撇号位置不能乱，you're 撇号在 r 后（you + are 去 a），it's 撇号在 i 后（it is 去 i）；2）you're 和 your、they're 和 their/there 发音相近但意思不同，you're 是“你是”，your 是“你的”；3）简短肯定回答里一般不缩写 be，比如 Yes, she is. 是对的，Yes, she's. 不用于这种简短答句结尾（但后面再接名词或形容词时 She's a teacher 就完全可以）。",
        why="写邮件、聊天和阅读日常文本时满屏都是 I'm、isn't、you're；把 your 和 you're 或 amn't 混用会显得很不地道。",
        scenarios=["日常即时沟通：I'm at home, but she's not here. / They're ready for dinner.", "礼貌简洁地纠正信息：It isn't my bag. It isn't expensive.（这不是我的包，不贵）"],
        rules=[
            "肯定缩写把 am/is/are 中的 a 或 i 换成撇号（am→'m，is→'s，are→'re）；否定缩写把 not 换成 n't（isn't/aren't/wasn't/weren't）。",
            "铁律：am 没有通用否定缩写，绝不写 amn't；I am not 可以写全或写成 I'm not（I am 的缩写 + not）。",
            "区分同音拼写：you're = you are（你是），your = 你的；it's = it is（它是），its = 它的；简短答句末尾保留完整形式（Yes, he is.）。",
        ],
        examples=[
            ("We're friends, so you're welcome to visit.", "我们是朋友，你随时欢迎来玩。", "We're = We are，you're = you are。"),
            ("It isn't far from here. / They weren't late.", "离这儿不远。/ 他们没有迟到。", "isn't = is not，weren't = were not，都是去掉 o 后用 n't 缩写。"),
            ("I'm not a fan of spicy food.", "我不爱吃辣。", "I am not 标准否定写成 I am not 或 I'm not，不写 amn't。"),
        ],
        contrasts=[
            ("I amn't angry with you.", "I'm not angry with you.", "英语没有通用的 amn't 否定缩写；要写成 I'm not 或 I am not。"),
            ("Your late for the meeting.", "You're late for the meeting.", "Your 是物主代词“你的”，后面不能直接接形容词表语 late；这里要表达“你迟到了”，用 You're（You are）。"),
        ],
        mistakes=[
            ("把 its 和 it's 混淆", "it's 是 it is 的缩写（它是/它在），its 是“它的”（如 its color 它的颜色）。", "把 it's 心里还原成 it is 读一遍，读不通就可能是 its"),
            ("在 Yes, he is. 这类简短回答结尾加缩写", "英文肯定简略回答末尾习惯用完整形式，Yes, he's. 听起来不完整；但在 He's tall 这类句中完全自然。", "记短答规则：Yes, he is. 缩写留在后面还有词的时候"),
        ],
        summary="口诀：am→'m、is→'s、are→'re，not 变 n't 省掉 o；am 无否定缩写，I'm not 最稳妥。",
        review_tip="把本关 12 个核心缩写和它们的全写各默写一遍，再专门默写 am 的否定两句（I am not / I'm not）强化不碰 amn't。",
        avoid_default="写缩写先还原成全写检查意思，再核对撇号位置，并确认没写 amn't。",
        practice=[
            q_choice("She ____ a talented designer.（选出 she is 的正确缩写形式）", ["She's", "Shes", "She're", "She'm"], 0, "she is 的缩写是 She's，撇号代替 is 中的 i；A 缺撇号，She're 和 She'm 不是合法缩写。", key_point="he's/she's/it's 的构成"),
            q_multi("（多选）下列哪些是 be 动词的正确否定缩写？", ["isn't", "aren't", "amn't", "weren't"], [0, 1, 3], "isn't（is not）、aren't（are not）、weren't（were not）都是标准否定缩写；amn't 不是通用标准写法，不选。", key_point="否定缩写清单与 amn't 禁令"),
            q_text("fillBlank", "填空：The books are on my desk, but they ____ in the box.（用 are not 的缩写填空）", "aren't", "句意转折“书在桌上但不在盒子里”，are not 缩写为 aren't；撇号在 n 前面。", template="The books are on my desk, but they ____ in the box.", key_point="aren't 应用"),
            q_text("fillBlank", "填空：____ coming with us?（用 you are 的缩写形式填空，表达“你要和我们一起来吗”，句首注意大写）", "You're", "句中已有 coming（doing），前面需要 be 动词 you are，缩写为 You're（= You are coming...），放在句首首字母 Y 大写；写全写 You are coming with us 也对。", template="____ coming with us?", key_point="you're 与 you are"),
            q_text("sentenceTransform", "把句子 She is not worried about it. 改成缩写否定句（用 isn't 写出完整英文句子）。", ["She isn't worried about it.", "She's not worried about it."], "把 is not 整体缩成 isn't 得到 She isn't worried about it；把 She is 缩成 She's 再加 not 得到 She's not worried about it，两种都地道。", key_point="否定缩写的两种位置"),
            q_text("errorCorrection", "改错：句子 I'm not afraid of dogs 想要保留缩写 I'm，而下面错误句写成了 Im amn't afraid of dogs. 请写出干净正确的完整英文句子（保留 I'm not 或 I am not）。", ["I'm not afraid of dogs.", "I am not afraid of dogs."], "去掉多余又错误的 amn't，直接用 I'm not afraid of dogs 或全写 I am not afraid of dogs。", key_point="避免 amn't 错误"),
            q_choice("句子 It's cold outside 与 The cat is licking its paws 中两个 it/its 的关系，哪项解释正确？", ["两句的 its 和 It's 完全一样，都能互换", "It's 是 It is 的缩写（它是/天气是）；its 表示“它的”（猫舔它的爪子），不能互换", "its 是 it is 的缩写", "It's 只能用于动物，不能用于天气"], 1, "It's = It is（It's cold outside 天气冷）；its 是形容词性物主代词“它的”（its paws 它的爪子），意思和结构都不同。", key_point="it's 与 its 辨析"),
            q_order("按中文意思排列英文词块：他们不是我们的老师。（用缩写 They're 或 They 开头，本句用 They aren't）", "They aren't our teachers.", "They 主语后接否定缩写 aren't（are not），后接名词短语 our teachers 作表语，顺序自然。", key_point="否定缩写语序"),
        ],
        transfer=[
            q_choice("句子 The lights ____ still on.（意思是“灯还亮着”）空格处选哪个缩写形式最正确？", ["they're", "their", "there", "it"], 0, "主语 lights 是复数，指代它们并用“是/还亮着”应用 they are 的缩写 they're；their 是“他们的”，there 表示“那里”，都不能直接作这里的谓语。", key_point="they're 与同音词辨析"),
            q_text("sentenceTransform", "把句子 We are ready, and they are ready too. 把两个分句的 be 动词都改成缩写形式（We are 和 they are 分别缩写），写出完整句子（用 and 连接，第二分句保留 too）。", ["We're ready, and they're ready too.", "We are ready, and they're ready too.", "We're ready and they're ready too.", "We are ready and they're ready too."], "We are 缩成 We're，they are 缩成 they're；逗号可有可无，主谓一致保持不变。", key_point="连续缩写书写"),
            q_text("translation", "把“我不是医生，但我姐姐是”（医生 a doctor，姐姐 my sister，前半句用 I'm not 或 I am not，后半句用 Yes 之外的简短肯定句 she is 全写，用 but 连接）译成完整英文句。", ["I'm not a doctor, but my sister is.", "I am not a doctor, but my sister is.", "I'm not a doctor but my sister is.", "I am not a doctor but my sister is."], "前半句 I am not 写 I'm not 或 I am not；后半句省略重复的 a doctor，用简短结构 my sister is（is 后省略表语时保留完整 is，不缩写为 she's）。", key_point="省略表语时 be 保留全写"),
            q_free("用至少三个不同的 be 缩写（如 I'm、we're、isn't、they're、you're 中的三个）写一段 2–3 句的小短句，介绍你自己和你的朋友或房间，检查不要出现 amn't。", "I'm from Beijing. My roommate is kind, and we're good friends. His books aren't messy.", ["正确使用至少三种不同的 be 肯定或否定缩写", "缩写撇号位置准确，主语与 be 搭配一致", "没有出现 amn't，也没有把 your/its 等混作 you're/it's"], "可以从 I'm...（介绍自己）和 My friends aren't...（介绍朋友状态）入手，写完后把每个缩写还原成全写核对一遍。", key_point="综合缩写写作"),
        ],
    ),
]
