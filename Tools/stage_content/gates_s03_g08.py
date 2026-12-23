"""G06、G07、G08 关卡组装与独立检查题库。"""
from .schema import make_gate, q_choice, q_multi, q_tf, q_text, q_order, q_free  # noqa: F401
from .parts_g06_08_g06a import G06_SEC_1_4
from .parts_g06_08_g06b import G06_SEC_5_7
from .parts_g06_08_g07 import G07_SECTIONS
from .parts_g06_08_g08a import G08_SEC_1_3
from .parts_g06_08_g08b import G08_SEC_4_6

G06_CHECK = [
    q_text("constituentAnalysis", "检查：句子「The small bakery opens at seven.」中，【The small bakery】是什么句子成分？（填中文：主语/谓语/宾语/表语/定语/状语/补语）", ["主语"], "opens（开门营业）是不及物动词，The small bakery 回答“什么开门”，作主语；at seven 是时间状语。", sec="subject", key_point="主语定位"),
    q_text("errorCorrection", "改错：句子 Me and my cousin enjoy hiking on weekends. 的主语代词顺序与格都需按正式规范修正（把“我”放后面用主格 I），请写出改正后的完整英文句子。", "My cousin and I enjoy hiking on weekends.", "在正式英语里主语用主格 I，且出于礼貌把第一人称放后面：My cousin and I，谓语 enjoy 保持不变。", sec="subject", key=True, key_point="主语主格与并列语序"),
    q_text("constituentAnalysis", "检查：句子「The guests will arrive at nine.」中，【will arrive】是谓语动词组（不含时间状语），它属于哪类成分？（填中文：主语/谓语/宾语/表语/定语/状语/补语）", ["谓语"], "will 是助动词，arrive 是核心动词原形，will arrive 合起来是谓语动词组；at nine 是时间状语。", sec="predicate", key_point="谓语动词组边界"),
    q_choice("检查：句子 Lucy has not replied to our email yet. 中完整的谓语动词组是哪一个？", ["replied", "has not replied", "has not replied yet", "Lucy"], 1, "has not replied 由助动词 has、否定词 not 和核心动词过去分词 replied 构成谓语核心；yet 是时间/语气状语，不放进谓语动词组。", sec="predicate", key_point="含否定助动词的谓语组"),
    q_text("constituentAnalysis", "检查：句子「We borrowed two books from the library.」中，【two books】是什么句子成分？（填中文：主语/谓语/宾语/表语/定语/状语/补语）", ["宾语"], "borrowed（借入）的直接对象是 two books，回答“借了什么”；from the library 是介词短语作状语。", sec="object", key_point="动词直接宾语"),
    q_text("fillBlank", "情境填空：这份礼物是给 Sarah 的，想请别人转交，说 Please give it to ____.（用 she 的正确代词形式填空，填一个词）", "her", "to 是介词，后面接宾语要用 she 的宾格 her；不能写主格 she，句意是“请把它交给她”。", template="Please give it to ____.", sec="object", key=True, key_point="介词宾格代词", avoid="看到介词 to/for 后面有人称代词时，先换成 her/him/us/them 等宾格形式。"),
    q_text("constituentAnalysis", "检查：句子「The weather seems mild today.」中，【mild】是什么句子成分？（填中文：主语/谓语/宾语/表语/定语/状语/补语）", ["表语"], "seems（似乎）是系动词，形容词 mild（温和的）跟在系动词后描述主语 The weather 的状态，是表语；today 是状语。", sec="predicative", key_point="系动词 seem 后接表语"),
    q_choice("检查：下面哪一句含有“表语”成分？", ["Birds fly south in autumn.", "The leaves are bright green.", "He drinks warm tea.", "They live near the lake."], 1, "are 是系动词，bright green 是形容词短语作表语描述 leaves；A、C、D 中 fly south、drinks tea、live near... 都不是系表结构。", sec="predicative", key_point="表语识别"),
    q_text("constituentAnalysis", "检查：句子「We met an old friend of mine.」中，【old】是什么句子成分？（填中文：主语/谓语/宾语/表语/定语/状语/补语）", ["定语"], "old 放在名词 friend 前面修饰它（一位老朋友），回答“什么样的朋友”，属于定语；句中表语/宾语等成分各司其职，old 本身只修饰名词。", sec="attributive", key_point="形容词前置定语"),
    q_text("errorCorrection", "改错：句子 We visited a museum very big and modern. 中单个形容词短语位置不地道（把 very big and modern 提到名词 museum 前），请写出调整后的完整英文句子。", "We visited a very big and modern museum.", "形容词短语 very big and modern 放在冠词 a 与名词 museum 之间作前置定语，英文单个或多重形容词集中放名词前最自然。", sec="attributive", key=True, key_point="定语位置调整"),
    q_text("constituentAnalysis", "检查：句子「The plane landed safely at dawn.」中，【at dawn】是什么句子成分？（填中文：主语/谓语/宾语/表语/定语/状语/补语）", ["状语"], "at dawn 回答“何时着陆”（黎明时分），是时间状语；safely 是方式状语，主语是 The plane。", sec="adverbial", key_point="时间状语识别"),
    q_multi("（多选）检查：句子 Quietly, the students left the classroom after the bell. 中，哪些部分属于状语？", ["Quietly", "after the bell", "the students", "the classroom"], [0, 1], "Quietly 是句首方式状语，after the bell 是介词短语作时间状语；the students 是主语，the classroom 是 left 的宾语。", sec="adverbial", key_point="多选甄别状语"),
    q_text("constituentAnalysis", "检查：句子「They made him captain of the team.」中，【captain of the team】是什么句子成分？（填中文：主语/谓语/宾语/表语/定语/状语/补语）", ["补语"], "him 是宾语，captain of the team（队长）补充说明 him 被推选后的身份（He is captain of the team），是名词作补语。", sec="complement", key_point="名词短语作宾补"),
    q_text("translation", "情境翻译：把“这个笑话让我们哈哈大笑”译成英文宾补句（笑话 The joke，动词“笑”用 laugh，让……做用 make 的过去式 made，宾语用 us）。", ["The joke made us laugh."], "The joke（主语）+ made（谓语）+ us（宾语）+ laugh（动词原形补语说明宾语做的动作），动词原形 laugh 前不加 to。", sec="complement", key=True, key_point="动词原形补语翻译"),
]

G07_CHECK = [
    q_text("constituentAnalysis", "检查：句子「The baby slept peacefully all afternoon.」的核心句型是什么？（填固定标签：主谓/主谓宾/主系表/双宾/宾补，也可填 SV）", ["主谓", "SV"], "slept 是不及物动词 sleep 的过去式，peacefully 是方式状语，all afternoon 是时间状语，核心骨架只有 主语+谓语，属主谓。", sec="sv", key_point="主谓句型判定"),
    q_choice("检查：下列哪个句子的核心句型是“主谓”而不是主谓宾？", ["The rain stopped our picnic.", "The old machine stopped suddenly.", "She opened the wooden box.", "My uncle grows tomatoes in spring."], 1, "stopped（停下/停止运转）在此作不及物动词，suddenly 是方式状语，骨架为主谓；A、C、D 的 stopped our picnic、opened the box、grows tomatoes 都是动词后紧跟直接宾语的主谓宾。", sec="sv", key_point="不及物动词句型判断"),
    q_text("errorCorrection", "改错：句子 We looked the beautiful sunset from the hill. 中动词用法不对（look 表示“看”是不及物动词，要用介词），请写出补上正确介词后的完整英文句子。", "We looked at the beautiful sunset from the hill.", "look（看）是不及物动词，后接看的对象要加介词 at；looked at 后接宾语 sunset，句型按介词结构处理，不能直接裸接 the sunset。", sec="sv", key=True, key_point="不及物动词加介词改错"),
    q_text("constituentAnalysis", "检查：句子「My brother enjoys classical music.」的核心句型是什么？（填固定标签：主谓/主谓宾/主系表/双宾/宾补，也可填 SVO）", ["主谓宾", "SVO"], "enjoys 是及物动词（喜欢），classical music 是它后面的宾语，回答“喜欢什么”，结构为主谓宾。", sec="svo", key_point="主谓宾标签识别"),
    q_choice("检查：下面哪一句属于主谓宾句型？", ["The flowers smell sweet.", "The birds fly south in autumn.", "Anna plays the piano every day.", "The music stopped at ten."], 2, "plays（弹奏）后紧跟宾语 the piano，every day 是时间状语，核心骨架为主谓宾；A 是主系表，B 的 fly south 为“主语+不及物动词+副词状语”，D 的 stopped 为不及物动词后接时间状语，都是主谓。", sec="svo", key_point="主谓宾典型结构"),
    q_text("translation", "情境翻译：把“我每天打扫我的房间”译成英文主谓宾句（打扫用 clean，房间 my room，每天 every day，用一般现在时）。", ["I clean my room every day.", "Every day I clean my room.", "Every day, I clean my room."], "I（主语）+ clean（及物动词）+ my room（宾语）+ every day（时间状语），构成干净的 SVO 句型。", sec="svo", key=True, key_point="SVO 翻译应用"),
    q_text("constituentAnalysis", "检查：句子「The soup tastes a little salty.」的核心句型是什么？（填固定标签：主谓/主谓宾/主系表/双宾/宾补）", ["主系表", "SVC"], "tastes 在此是系动词“尝起来”，形容词 salty 作表语描述汤的味道，属于主系表。", sec="linking", key_point="感官系动词句型"),
    q_choice("检查：句子 The little boy became a soldier years later. 属于哪种句型？", ["主谓", "主谓宾", "主系表", "双宾"], 2, "became（变成/成为）是系动词 become 的过去式，a soldier 是名词表语说明主语身份变化，故为主系表。", sec="linking", key_point="become 后名词表语"),
    q_text("sentenceTransform", "情境改写：朋友觉得屋子很安静，你想说“这个房间似乎很安静”（这个房间 This room，似乎 seem 用单数现在时，安静 quiet），请写出完整英文句子。", "This room seems quiet.", "主语 This room 为单数，seem 用 seems 作系动词，形容词 quiet 作表语，构成主系表句型。", sec="linking", key=True, key_point="主系表情境造句"),
    q_text("constituentAnalysis", "检查：句子「Grandma told me a funny story.」的核心句型是什么？（填固定标签：主谓/主谓宾/主系表/双宾/宾补）", ["双宾", "SVOO"], "told 后紧接“人 me”（间接宾语，听故事的人）和“物 a funny story”（直接宾语，讲的内容），是典型的双宾句型。", sec="double-object", key_point="双宾识别"),
    q_text("sentenceTransform", "情境改写：别人向你展示了旅行照片，请把句子 He showed us his travel photos. 改写成“物在前、用 to 引出接收人”的完整英文句子（He 开头，一般过去时保持 showed）。", "He showed his travel photos to us.", "show sb sth = show sth to sb；把物 his travel photos 提前，人 us 放到介词 to 后面，时态和意思不变。", sec="double-object", key=True, key_point="双宾改 to 句式"),
    q_choice("检查：My mother made me a delicious breakfast. 若改成“物在前”的形式，哪一句最正确？", ["My mother made a delicious breakfast to me.", "My mother made a delicious breakfast for me.", "My mother made a delicious breakfast me.", "My mother for a delicious breakfast made me."], 1, "make sb sth（为某人制作某物）换序用介词 for 引出受益人，即 made a delicious breakfast for me；to 强调传送方向，不用于这里的烹饪服务。", sec="double-object", key_point="make 双宾用 for"),
    q_text("constituentAnalysis", "检查：句子「The long walk made us tired.」的核心句型是什么？（填固定标签：主谓/主谓宾/主系表/双宾/宾补）", ["宾补", "SVOC"], "us 是宾语，tired 补充说明我们走完后变累的状态（We are tired 成立），属宾补句型而非双宾。", sec="object-complement", key_point="宾补句型判定"),
    q_text("fillBlank", "情境填空：请让这个小孩先走。补全句子 Please let the child ____.（用动词 go 的正确形式填空，填一个词）", "go", "let sb. do sth 结构中，let 的宾语是 the child，后面用不带 to 的动词原形 go 作宾语补足语。", template="Please let the child ____", sec="object-complement", key_point="let 宾补形式", avoid="记住 let/make 后接宾语再接光杆动词原形，不加 to 也不加 -s。"),
]

G08_CHECK = [
    q_text("fillBlank", "检查填空：I'm sorry, I ____ not ready to order yet.（用 am/is/are 填空，与后面的 not 构成标准否定）", "am", "主语是 I，be 动词用 am，I am not ready... 表示“我还没准备好……”；此处用完整 am + not 最稳妥。", template="I'm sorry, I ____ not ready to order yet.", sec="am", key_point="I am not 结构"),
    q_text("sentenceTransform", "情境改句：有人猜你是新来的志愿者，其实你不是。请把句子 I am a volunteer here. 改成标准否定句（要求使用 I'm 缩写或 I am not，切勿使用 amn't）。", ["I'm not a volunteer here.", "I am not a volunteer here."], "I am 的否定写 I am not 或把 I am 缩写成 I'm 再加 not（I'm not）；amn't 不是标准英语通用缩写。", sec="am", key=True, key_point="I am 否定情境表达"),
    q_text("fillBlank", "检查填空：The milk ____ fresh today, let's use it for breakfast.（用 is/are/am 填空）", "is", "主语 The milk 是不可数名词，描述今天的状态用单数 is；are 配复数或 you，am 配 I。", template="The milk ____ fresh today, let's use it for breakfast.", sec="is", key_point="不可数主语配 is"),
    q_text("sentenceTransform", "检查改句：把陈述句 Your phone is on the desk. 改成一般疑问句，询问“你的手机在桌上吗”（写出完整英文问句）。", "Is your phone on the desk?", "含系动词 is 的陈述句变一般疑问句，把 is 提到主语 your phone 前面，Is 大写、句末加问号。", sec="is", key_point="is 提前构成疑问句"),
    q_text("fillBlank", "检查填空：My friends ____ from different cities in China.（用 am/is/are 填空）", "are", "my friends（我的朋友们）是复数名词短语，现在时 be 动词用 are；后面 from different cities 作表语。", template="My friends ____ from different cities in China.", sec="are", key_point="复数主语配 are"),
    q_choice("检查：句子 The list of names ____ on the noticeboard.（主语中心词是 list，noticeboard 前用 on）空格处应填什么（一般现在时）？", ["are", "is", "am", "were"], 1, "of names 是介词短语修饰 list，主语中心词 The list 是单数名词，be 动词跟中心词走用 is；不要被紧挨空格前的复数 names 迷惑。", sec="are", key_point="主语中心词决定单复数"),
    q_text("errorCorrection", "改错：句子 The children is playing happily in the yard. 中的 be 动词与主语不一致，请写出改正后的完整英文句子。", "The children are playing happily in the yard.", "children 是 child 的不规则复数（孩子们），虽然不带 -s 但仍是复数主语，be 动词要用 are 而不是 is。", sec="are", key=True, key_point="不规则复数 children 用 are"),
    q_text("fillBlank", "检查填空：My wallet ____ on the chair a minute ago, but now it's gone.（a minute ago 为一分钟前，用 was/were 填空）", "was", "a minute ago 是过去时间信号，my wallet（我的钱包）是单数名词，过去时 be 用 was；now 后面那句用 it's 描述现在。", template="My wallet ____ on the chair a minute ago, but now it's gone.", sec="was", key_point="过去时间单数 was"),
    q_choice("检查：问句 Was she busy yesterday afternoon? 的正确肯定简略回答是哪一句？", ["Yes, she is.", "Yes, she was.", "Yes, she were.", "Yes, she's."], 1, "以 Was she 开头的过去时一般疑问句，肯定回答用 Yes, she was.；A 是现在时，C 用了 were，D 简短答句末尾不用缩写。", sec="was", key_point="was 疑问句的简短回答"),
    q_text("fillBlank", "检查填空：We ____ all surprised by the final score last night.（用 was/were 填空）", "were", "last night 表过去，主语 We 是复数第一人称，be 过去式用 were；was 只配单数。", template="We ____ all surprised by the final score last night.", sec="were", key_point="过去复数 we were"),
    q_text("sentenceTransform", "检查改句：把陈述句 You were in Room 204 yesterday. 改成一般疑问句，询问对方昨天是否在 204 室（写出完整英文问句）。", "Were you in Room 204 yesterday?", "you 的过去式 be 是 were，疑问句把 were 提到句首写成 Were you...，时间词 yesterday 保留句末。", key_point="Were you 疑问句", sec="were"),
    q_choice("检查：表达“我不累”（现在时），下面哪一种是符合标准英语规范的否定写法？", ["I amn't tired.", "I'm not tired.", "Amn't I tired.", "I aren't tired."], 1, "am 没有通用否定缩写 amn't，标准写法是 I am not 或 I'm not；I aren't tired 是非标准口语用法，规范考试与写作不用，故选 I'm not tired。", sec="contractions", key_point="am 否定无 amn't"),
    q_text("errorCorrection", "改错：句子 Your in the wrong queue. 把“你是”误写成了“你的”，请写出改正后的完整英文句子（用缩写形式）。", ["You're in the wrong queue.", "You are in the wrong queue."], "这里要表达“你正在错误的队伍里”，主语+be 应是 You are，缩写为 You're（撇号在 r 后）；Your 是“你的”不能放在这个谓语位置。", sec="contractions", key=True, key_point="you're 与 your 纠错"),
    q_multi("（多选）检查：下面哪些缩写形式完全正确、符合标准英语拼写？", ["they're（= they are）", "wasn't（= was not）", "amn't（= am not）", "are'nt（= are not）"], [0, 1], "they're 和 wasn't 拼写正确；amn't 不是标准通用缩写，are'nt 的撇号位置错误（正确写法是 aren't）。", sec="contractions", key_point="缩写拼写综合检查"),
]

GATES = {
    "G06": make_gate(
        "G06",
        G06_SEC_1_4 + G06_SEC_5_7,
        G06_CHECK,
        prerequisite_text="已学过 G01–G05 的基础词汇、词性与基本简单句认读，认识常见动词和名词。",
        prerequisite_gate_ids=["G05"],
        focus_note="统一口径：表语单独归类；补语专指宾语补足语；谓语动词组含时态/否定助动词与核心动词，谓语部分口径见小节讲解。所有成分填空用【】框定明确短语。",
    ),
    "G07": make_gate(
        "G07",
        G07_SECTIONS,
        G07_CHECK,
        prerequisite_text="已完成 G06 句子成分学习，能分辨主语、谓语动词、宾语、表语、定语、状语和宾语补足语。",
        prerequisite_gate_ids=["G06"],
        focus_note="用五大核心骨架判断句型，附加时间/地点状语不改变句型身份；双宾与宾补用“宾语+be+补语”测试区分。",
    ),
    "G08": make_gate(
        "G08",
        G08_SEC_1_3 + G08_SEC_4_6,
        G08_CHECK,
        prerequisite_text="已完成 G07 五大基本句型学习，理解主系表（系动词+表语）句子的基本结构。",
        prerequisite_gate_ids=["G07"],
        focus_note="聚焦 be 动词一般现在与过去时的人称/单复数/时间匹配及肯定、否定缩写；is 后接 doing 只作结构辨认点到为止，现在进行时细则留到 G16。",
    ),
}
