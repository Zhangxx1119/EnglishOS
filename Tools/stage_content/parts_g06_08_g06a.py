"""G06 句子成分：主语、谓语、宾语、表语（每文件不超过 5 个 make_section）。"""
from .schema import make_section, q_choice, q_multi, q_tf, q_text, q_order, q_free

G06_SEC_1_4 = [
    make_section(
        "G06", "主语", "subject", "主语：句子里“谁或什么”站出来", order=1,
        objective="学完能用“谁或什么做动作/处于状态”定位主语，识别名词短语与主格代词作主语。",
        explanation="主语就像一出戏的主角，回答“谁”或“什么”来做这件事、或处于某种状态。最稳的找法是倒着找：先找到句子里的动词（如 fixed、arrived、is），再问“谁修？什么到达？谁怎么样？”，答案就是主语。主语不一定只有一个词，常常带着修饰语组成名词短语，比如 The young engineer（那位年轻的工程师）整体作主语；用人称代词时要用主格 I、you、he、she、we、they，不能用宾格 me、him。注意别把时间、地点开头词误当主语，Yesterday 回答“何时”，不是做事的人。",
        why="主语决定了动词用什么形式（如 he 用 is，they 用 are），找错主语就会连带选错 be 动词和谓语形式。",
        scenarios=["写工作汇报时说明“哪个团队负责发布”，先锁定主语避免句子无主。", "读报错日志时快速找出“哪个进程或服务出了问题”，不被前面的时间词带偏。"],
        rules=[
            "先圈出句中动词，再向前问“谁/什么做这个动作或处于这个状态”，答案就是主语。",
            "主语常是名词短语或代词主格；Yesterday、In the office 这类时间地点短语通常不是主语。",
        ],
        examples=[
            ("The new intern fixed the laptop.", "新来的实习生修好了这台笔记本电脑。", "主语 The new intern 整体回答“谁修好了”。"),
            ("Yesterday the build failed.", "昨天构建失败了。", "Yesterday 是时间状语，真正的主语是 the build。"),
            ("We are ready for the demo.", "我们已经为演示准备好了。", "代词主格 We 作主语，不能用 Us。"),
        ],
        contrasts=[
            ("Yesterday fixed the server.", "Yesterday he fixed the server.", "Yesterday 表示时间不能充当做事的主语，需补上主语 he。"),
            ("Him is our tester.", "He is our tester.", "主语位置要用主格 He，Him 是宾格常放在动词或介词后。"),
        ],
        mistakes=[
            ("把句首时间词当主语", "时间词回答何时发生，不回答谁做动作，因此不是主语。", "先找动词再问谁做，跳过开头的 Yesterday 等词"),
            ("主语用宾格代词 Me", "英文主语位置通常要求主格形式，Me 只能作宾语或介词宾语。", "看到 Me/Him 站在句首做主语，优先改成 I/He"),
        ],
        summary="口诀：先找动词往前问，谁或什么站出来；名词短语打包算，代词记得用主格。",
        review_tip="隔天拿 5 句课文例句遮住后半句，只凭动词说出主语，再核对修饰语有没有漏圈。",
        avoid_default="先找动词并问“谁/什么”，不要只看句首第一个词就下结论。",
        practice=[
            q_text("constituentAnalysis", "句子「The young engineer fixed the server yesterday.」中，【The young engineer】是什么句子成分？（填中文：主语/谓语/宾语/表语/定语/状语/补语）", ["主语"], "The young engineer 整体回答“谁修服务器”，所以作主语；young 只是修饰它的定语，不是独立主语。", key_point="名词短语作主语"),
            q_choice("句子 The first train left at six. 的主语是哪一部分？", ["The first train", "left", "at six", "The first"], 0, "left 是动词，问“什么离开”得到 The first train；只选 The first 漏掉了中心名词 train。", key_point="主语范围要完整"),
            q_multi("（多选）下面哪些成分适合直接充当句子的主语？", ["名词短语 the project manager", "主格代词 They", "时间副词 Yesterday", "宾格代词 Us"], [0, 1], "主语常用名词（短语）或主格代词；Yesterday 多作时间状语，Us 是宾格通常不作主语。", key_point="主语常见形式"),
            q_text("fillBlank", "用正确的代词形式填空：Tom and I are classmates. ____ are in Grade Two.（填一个词）", "We", "Tom and I 等于“我们”，在句首作主语要用主格 We；Us 是宾格不合适。只填 We 或写整句 We are in Grade Two 都可以。", template="____ are in Grade Two.", key_point="主格代词作主语"),
            q_order("按中文意思排列英文词块：这位细心的护士检查了体温。", "The careful nurse checked the temperature.", "主语 The careful nurse 放在句首，后面接动词 checked 和宾语，形容词 careful 紧贴名词前修饰。", key_point="主语在陈述句中的位置"),
            q_tf("在句子 In the morning my sister runs in the park. 中，主语是 In the morning。", False, "In the morning 是时间状语；动词是 runs，问“谁跑步”得到 my sister，才是主语。", key_point="区分状语与主语"),
            q_text("errorCorrection", "改错：下面句子主语用了宾格代词，请写出改正后的完整英文句子。Her is a good cook.", "She is a good cook.", "Her 在这里要作主语，应改为第三人称单数主格 She；句意“她是个好厨师”不变。", key_point="主语用主格", wrong={"Her is a good cook": "整句仍保留了错误的主语 Her，需要换成主格 She。"}),
            q_choice("句子 My older brother works from home 中，哪个选项是最完整、最标准的主语成分？", ["My", "brother", "My older brother", "works from home"], 2, "问“谁在家办公”答案是 My older brother 整个名词短语；My 或 brother 单独都只是其中一部分，划分成分要把限定修饰语一起算上。", key_point="名词短语作主语"),
        ],
        transfer=[
            q_text("constituentAnalysis", "句子「A small bird landed on the window.」中，【A small bird】是什么句子成分？（填中文：主语/谓语/宾语/表语/定语/状语/补语）", ["主语"], "landed 是动作，A small bird 回答“什么落下来”，作主语；on the window 说明地点，是状语。", key_point="含修饰语的主语"),
            q_choice("句子 The product team will reply tomorrow. 的主语是？", ["The product team", "reply", "tomorrow", "The product"], 0, "will reply 是谓语动词组，问“谁将回复”得到 The product team；tomorrow 是时间状语。", key_point="问“谁”锁定主语"),
            q_text("fillBlank", "用代词主格填空：My friends are visiting Beijing. ____ arrive this afternoon.（填一个词）", "They", "替代复数主语 My friends 并在句首作主语，要用主格 They；Them 是宾格不能用。", template="____ arrive this afternoon.", key_point="复数主语的代词替换"),
            q_free("造一个主语为 My colleague and neighbor（同一个人既是我的同事又是邻居）的英文句子，描述他每天骑单车上班。", "My colleague and neighbor rides his bike to work every day.", ["主语完整写出 My colleague and neighbor 且放在句首", "谓语动词用第三人称单数形式 rides，后面没有直接再接多余主语", "句意包含“骑单车上班”且英文表达通顺"], "这里指同一个人，谓语用第三人称单数 rides 最稳；不要写成两个谓语并列或漏掉 rides 后面的宾语/去向。", key_point="综合写出含主语的句子"),
        ],
    ),

    make_section(
        "G06", "谓语", "predicate", "谓语：做什么、怎么样，时间藏在动词里", order=2,
        objective="学完能找出句子的谓语动词组，分清核心动词与助动词，并理解“谓语部分”和“谓语动词”两种口径。",
        explanation="谓语回答主语“做什么”或“怎么样”，是句子的发动机。这里一定要分清两种常见口径：第一种是五大句型里的“谓语部分”，指主语后面的整个后半截，包括宾语、表语和后面的状语，例如 We will send the report tomorrow. 的谓语部分可指 will send the report tomorrow；第二种是我们平时拆句子最常找的“谓语动词（谓语动词组）”，指承载时态、否定和语态的动词组合，把助动词和核心动词看作整体：will send（将发送）、has finished（已完成）、didn't check（没检查）整体都是谓语动词。其中 will、has、didn't 里的助动词负责时间和否定，send、finish、check 才是核心动词。本关练习若考“谓语”，会用【】明确框出谓语动词组（不混进宾语状语）或简单动词，答案统一填“谓语”。",
        why="谓语是句子的骨架和时间信号，分清助动词与核心动词，才能看懂时态、把陈述句改成疑问句和否定句。",
        scenarios=["阅读技术文档时判断动作是“将要发生（will send）”还是“已经完成（has finished）”。", "改错时检查句子有没有谓语动词，避免只写一串名词或形容词而没有完整谓语。"],
        rules=[
            "谓语动词组要打包看：will send、has finished、didn't check 中的助动词与核心动词属于同一个谓语核心。",
            "注意两种划分口径：本课成分标注把【谓语动词组】标为谓语；说“谓语部分”时才可延伸到宾语和状语。",
            "系动词 be/look/seem 等也是谓语核心（如 is happy 中的 is），后面接的名词或形容词另叫表语。",
        ],
        examples=[
            ("We will send the report tomorrow.", "我们明天会发送这份报告。", "谓语动词是 will send（助动词 will + 动词原形 send）；tomorrow 是时间状语。"),
            ("She has finished the design.", "她已经完成了设计。", "谓语动词是 has finished，has 不能单独丢掉；the design 是宾语。"),
            ("They didn't check the logs.", "他们没有检查日志。", "didn't check 整体是谓语动词（助动词否定 didn't + 核心动词原形 check）。"),
        ],
        contrasts=[
            ("He will sending the report.", "He will send the report.", "助动词 will 后接动词原形 send，will send 合起来作谓语，will 后面不能用 -ing 形式。"),
            ("He a developer every day.", "He is a developer.", "英文名词性表语前需要系动词 is 作谓语核心，不能直接让两个名词硬碰硬。"),
        ],
        mistakes=[
            ("把 has finished 拆成两个独立谓语", "has 是助动词，不单独表示动作，与过去分词 finished 合起来才构成谓语。", "看到 have/has/had + done 先整体圈出来"),
            ("把宾语一起圈进谓语动词答案", "成分填空若只问谓语动词组，宾语属于另一成分，混圈会导致口径不清。", "做题先看【】框的范围，再判断属于哪类成分"),
        ],
        summary="口诀：谓语就是发动机，助动核心合一体；will send 不拆开，口径先看框哪段。",
        review_tip="复习时把 will send、has finished、didn't check 各抄一遍，在旁边标出助动词和核心动词。",
        avoid_default="先找动词组合并区分助动词与核心动词，不要漏掉 has、will 或 didn't。",
        practice=[
            q_text("constituentAnalysis", "句子「We will send the report tomorrow.」中，【will send】是谓语动词组（不含宾语和状语），它属于哪类成分？（填中文：谓语）", ["谓语"], "will send 是谓语动词组，承载动作“发送”和将来时间；the report 是宾语，tomorrow 是状语，不计入本题标注范围。", key_point="助动词+核心动词整体是谓语"),
            q_choice("句子 She didn't check the email. 中的谓语动词组是哪一个？", ["check", "didn't", "didn't check", "check the email"], 2, "didn't 是助动词否定形式，check 是核心动词原形，二者合成谓语动词组；the email 是宾语不放进谓语动词组。", key_point="否定句谓语动词组"),
            q_text("constituentAnalysis", "句子「The train arrived on time.」中，【arrived】是什么句子成分？（填中文：主语/谓语/宾语/表语/定语/状语/补语）", ["谓语"], "The train 是主语，arrived 是核心谓语动词（过去式），on time 是状语，所以 arrived 标为谓语。", key_point="简单谓语动词识别"),
            q_multi("（多选）下面哪些表达整体可以作为句子的谓语动词组？", ["will arrive", "has finished", "didn't know", "the new plan"], [0, 1, 2], "前三个都含动词或助动词组合，可作谓语；the new plan 是名词短语，只能作主语或宾语。", key_point="谓语动词组构成"),
            q_text("posTagging", "指出句子 We build small tools 中单词 build 的词性（填中文：名词/动词/形容词/副词/代词/介词）", ["动词"], "build 表示“建造”这一动作，在句中作谓语核心，词性是动词；small 才是形容词。", key_point="动词词性识别"),
            q_choice("句子 I am reading a book 里，am reading 这一串在句中主要起什么作用？", ["构成谓语动词组合（助动词 am + reading）", "充当主语", "充当宾语", "修饰名词 book"], 0, "am 在这里是构成进行结构的助动词，与 reading 合成谓语组合；现在进行时规则后面 G16 会细讲，这里只认它是谓语动词部分。", key_point="助动词+doing 是谓语组合"),
            q_tf("在 I will call you 中，will 和 call 合起来表达谓语动作，只写 call 就漏掉了将来时间信息。", True, "will 表示将来，call 是核心动词原形，will call 整体才完整说明“将要打（电话）”。", key_point="will 的作用"),
            q_text("errorCorrection", "改错：句子 He has finish the work. 的谓语动词形式写错了，请写出改正后的完整英文句子（保持 has）。", "He has finished the work.", "助动词 has 后面的核心动词要用过去分词 finished，构成 has finished；不能把 finish 原形直接接在 has 后。", key_point="助动词后接正确动词形式"),
        ],
        transfer=[
            q_text("constituentAnalysis", "句子「Mia has packed her bag.」中，【has packed】是谓语动词组，它属于哪类成分？（填中文：主语/谓语/宾语/表语/定语/状语/补语）", ["谓语"], "has packed 由助动词 has 和核心动词过去分词 packed 组成，是谓语；her bag 是宾语。", key_point="完成时谓语组归类"),
            q_choice("在句子 The guests will arrive soon. 中，谓语动词组是哪一个？", ["The guests", "will arrive", "arrive soon", "will"], 1, "will arrive 合起来表示“将会到达”；单独 will 只是助动词，arrive soon 里 soon 是状语。", key_point="谓语动词组边界"),
            q_order("按中文意思排列英文词块：我们明天将不召开团队会议。（用 won't 表示将不）", "We won't have a team meeting tomorrow.", "主语 We 后接 won't have 这一整体谓语（won't 是 will not 的缩写，后接动词原形 have），再排宾语和 tomorrow。", key_point="will not + 动词原形"),
            q_free("用 will check 写一句英文，表达“他们今晚将检查这些设备”（设备用 the equipment）。", "They will check the equipment tonight.", ["句中包含完整谓语动词组 will check，且 check 用原形", "主语用 They，句首大写并加句号", "宾语 the equipment 和 tonight 的位置符合基本语序"], "will check 是谓语动词核心，不要写成 will checks 或 will to check；时间词 tonight 放句尾最自然。", key_point="用谓语动词组写完整句"),
        ],
    ),

    make_section(
        "G06", "宾语", "object", "宾语：动作落到“谁或什么”身上", order=3,
        objective="学完能在及物动词后找到动作对象（直接宾语），识别宾格代词，并区分宾语与时间地点状语。",
        explanation="如果说主语是“射箭的人”，宾语就是“被射中的靶子”——动作直接落到谁或什么身上，宾语就回答“谁/什么”。比如 We checked the logs 里，动词是 checked，问“检查了什么”答案是 the logs，它就是宾语。宾语通常跟在及物动词后面（like music、send an email、read a book），如果用人称代词充当宾语，要换成宾格 me、you、him、her、it、us、them。注意：arrive、sleep 这类不及物动词后面不能直接挂宾语；另外 today、in Beijing 回答“何时、何地”，是状语，不是动作对象。",
        why="分不清宾语和状语，就会把“谁被怎样对待”理解错，也写不对 Please help me 里的代词宾格。",
        scenarios=["读需求描述时看清“系统保存什么数据”，避免把保存对象和保存位置混淆。", "发消息请人帮忙时正确使用宾格代词，如 Please help us，而不是 Please help we。"],
        rules=[
            "找到及物动词后问“动作落到谁/什么身上”，紧跟其后的名词（短语）或宾格代词就是宾语。",
            "宾格代词清单要记牢：me、you、him、her、it、us、them，不能把它们放在主语位置。",
            "表示时间、地点、方式的词组即使排在动词后面，回答何时何地怎样时仍属于状语而非宾语。",
        ],
        examples=[
            ("We checked the logs.", "我们检查了日志。", "动词 checked 的对象是 the logs，回答“检查了什么”。"),
            ("Please send it to me.", "请把它发给我。", "it 是 send 的直接宾语；me 在介词 to 后作介词宾语，用宾格。"),
            ("She bought three notebooks yesterday.", "她昨天买了三本笔记本。", "three notebooks 是宾语，yesterday 是时间状语。"),
        ],
        contrasts=[
            ("He helps I with my homework.", "He helps me with my homework.", "help 是及物动词，后面接宾语要用宾格 me，不能用主格 I。"),
            ("She arrived the station early.", "She arrived at the station early.", "arrive 是不及物动词，车站要放在介词 at 后面，the station 是介词宾语。"),
        ],
        mistakes=[
            ("动词后接主格代词 We/They", "代词作宾语时要用宾格形式，主格放在动词后容易把成分弄混。", "动词后缺人作对象时，先想 me/him/us/them"),
            ("把句尾地点短语当宾语", "in the room 回答“在哪里做”，是地点状语，不是动作落到的对象。", "对句尾短语问“做什么对象”，答不上来就是状语"),
        ],
        summary="口诀：动作落点找宾语，及物动词后面跟；代词要用 me 和 us，时间地点别乱进。",
        review_tip="用 10 个常见动词（read/write/send/help/like 等）各配一个宾语默写一遍，再用代词替换一遍。",
        avoid_default="问“动作落到谁/什么身上”，答不上对象就检查该动词是否及物或是否用了介词。",
        practice=[
            q_text("constituentAnalysis", "句子「The team updated the website last night.」中，【the website】是什么句子成分？（填中文：主语/谓语/宾语/表语/定语/状语/补语）", ["宾语"], "updated（更新）的对象是 the website，回答“更新了什么”，所以是宾语；last night 是时间状语。", key_point="宾语是动作对象"),
            q_choice("句子 Nora bought a new keyboard 中，a new keyboard 是什么成分？", ["主语", "谓语", "宾语", "表语"], 2, "bought（买）是及物动词，问“买了什么”得到 a new keyboard，是动作对象宾语。", key_point="买/读/写后的宾语"),
            q_text("fillBlank", "用代词正确形式填空：I like this song. Please sing it for ____.（用 I 的宾格）", "me", "for 是介词，后面的人称代词用宾格 me，不能用主格 I；介词后的宾语也叫介词宾语。", key_point="介词后用宾格"),
            q_multi("（多选）在句子 Lily sent us two photos. 中，哪些部分是宾语相关成分？", ["us（间接宾语/接收人）", "two photos（直接宾语/事物）", "Lily（主语）", "sent（谓语）"], [0, 1], "本句有两个宾语：接收人 us 和被发送的 two photos；Lily 是主语，sent 是谓语。", key_point="双宾初步感受"),
            q_text("posTagging", "指出句子 He opened the window 中单词 window 的词性（填中文：名词/动词/形容词/副词/代词/介词）", ["名词"], "window 表示“窗户”这一事物名称，放在动词 opened 后作宾语中心词，词性是名词。", key_point="宾语中心词的词性"),
            q_order("按中文意思排列英文词块：我明天读这份报告。", "I will read the report tomorrow.", "read 的宾语是 the report 紧跟其后，tomorrow 是时间状语放句末；will read 是谓语动词组。", key_point="宾语紧跟及物动词"),
            q_text("errorCorrection", "改错：句子 Please call I after lunch. 的宾语代词错了，请写出改正后的完整英文句子。", "Please call me after lunch.", "call 后缺动作对象，要用宾格 me；after lunch 是时间状语保留不动。", key_point="动词后接宾格"),
            q_choice("句子 They live in Hangzhou 中，in Hangzhou 是宾语吗？", ["是，因为它紧跟在动词 live 后面", "不是，它说明居住地点，属于状语（live 在此为不及物用法）", "是，因为它是句子的主语", "不是，因为它是表语"], 1, "live in 里的 in Hangzhou 回答“在哪里住”，是地点状语；不能仅凭“在动词后面”就判定为宾语。", key_point="动词后不一定是宾语"),
        ],
        transfer=[
            q_text("constituentAnalysis", "句子「The chef tastes the soup carefully.」中，【the soup】是什么句子成分？（填中文：主语/谓语/宾语/表语/定语/状语/补语）", ["宾语"], "tastes（品尝）的对象是 the soup，回答“品尝什么”；carefully 说明怎样品尝，是状语。", key_point="宾语与状语区分"),
            q_choice("句子 Our neighbor lent us an umbrella 中，动作借出的物品（直接宾语）是？", ["Our neighbor", "lent", "us", "an umbrella"], 3, "an umbrella 是被借出的东西（直接宾语），us 是借给谁（人），Our neighbor 是主语。", key_point="直接宾语指物"),
            q_text("fillBlank", "用 them 或 they 填空：I found my keys and put ____ in my bag.（填一个词）", "them", "put 后面接宾语，指代复数 keys 要用宾格 them；They 是主格不能放在 put 后。", template="I found my keys and put ____ in my bag.", key_point="代词宾格替换宾语"),
            q_free("用“主语 + 动词 bought + 宾语”写一句话：我的妹妹昨天买了一副耳机（headphones）。", "My sister bought headphones yesterday.", ["句首主语为 My sister，首字母大写", "谓语用过去式 bought，后面直接接宾语 headphones（可带 a pair of 也可不带）", "没有把时间词 yesterday 错当成宾语"], "bought 是 buy 的过去式，宾语 headphones 紧跟 bought 后面，yesterday 放在句尾作时间状语。", key_point="独立写出主谓宾结构"),
        ],
    ),

    make_section(
        "G06", "表语", "predicative", "表语：跟在系动词后说明主语“是什么/怎么样”", order=4,
        objective="学完能识别系动词（be/look/seem/become/feel 等）及其后的表语，分清表语与宾语。",
        explanation="表语是跟在“系动词”后面、专门用来描述主语身份或状态的成分。系动词不像动作动词那样“做一个动作”，而像一座桥（等号 ≈）：am/is/are 是“是”，look 是“看起来”，seem 是“似乎”，become 是“变得”，feel 是“感觉”。桥后面接的那块说明主语的名片或标签就是表语，可以是名词（She is a nurse 中的 a nurse，说明主语是什么身份）或形容词（The soup tastes good 中的 good，说明主语怎么样）。检验表语有个好办法：看前面的动词是不是系动词——如果是系动词，后面那块就是表语；如果是吃、打、看（具体动作）这类实义动词，后面才是宾语。",
        why="中文常省略“是”（如“今天很热”直译成 Today very hot 就漏了系动词），掌握表语能让你写出完整正确的英文状态句。",
        scenarios=["自我介绍或描述职业：She is a designer.（名词表语说明身份）。", "反馈问题或评价体验：The interface looks clean.（形容词表语描述状态）。"],
        rules=[
            "先认系动词：be（am/is/are）、look、seem、become、feel、taste 等后面接说明主语的成分时叫表语。",
            "表语常用名词（身份/名称）或形容词（特征/状态），回答“主语是什么/怎么样”。",
            "实义动词（如 eat、fix、like）后面接的是动作对象宾语，不要把两种“动词后成分”混为一谈。",
        ],
        examples=[
            ("He is a developer.", "他是一名开发者。", "is 是系动词，名词短语 a developer 作表语说明主语身份。"),
            ("The room looks bright.", "这个房间看起来很明亮。", "looks 意为“看起来”，形容词 bright 作表语描述主语状态。"),
            ("The plan became clear.", "这个计划变得清晰了。", "became 是 become 的过去式（变得），形容词 clear 作表语。"),
        ],
        contrasts=[
            ("She a kind teacher.", "She is a kind teacher.", "缺少系动词 is，中文“她是一位和善的老师”不能直接把两个名词短语硬拼。"),
            ("The food tastes well today.", "The food tastes good today.", "taste 表示“尝起来”时是系动词，后接形容词 good 作表语，而不是副词 well。"),
        ],
        mistakes=[
            ("漏掉系动词直接写名词或形容词", "中文可以省略“是”，但英文状态句必须有系动词连接主语和表语。", "写“某人是……/很……”先检查句中有没有 am/is/are"),
            ("把表语当成宾语", "is、seem 不发出实际动作，后面的成分是在说明主语而不是承受动作。", "看到系动词就把后面成分改判为表语"),
        ],
        summary="口诀：系动词像一座桥，主语身份和状态；桥后名词或形容，名字叫做表语郎。",
        review_tip="整理一张系动词小卡片（be/look/seem/become/feel），每张配一个名词表语和一个形容词表语例句。",
        avoid_default="先看前面的动词是不是系动词，再决定后面是表语还是宾语。",
        practice=[
            q_text("constituentAnalysis", "句子「The result is good.」中，【good】是什么句子成分？（填中文：主语/谓语/宾语/表语/定语/状语/补语）", ["表语"], "is 是系动词，good 紧跟在系动词后说明主语 The result 的状态，所以是表语，不是宾语。", key_point="形容词作表语"),
            q_text("constituentAnalysis", "句子「My cousin is a doctor.」中，【a doctor】是什么句子成分？（填中文：主语/谓语/宾语/表语/定语/状语/补语）", ["表语"], "is 是系动词（相当于等号），a doctor 说明主语 My cousin 的职业身份，作名词性表语。", key_point="名词短语作表语"),
            q_choice("下面哪个句子包含表语？", ["The dog barks loudly.", "The leaves turn yellow in autumn.", "Mia bought yellow flowers.", "They play football after school."], 1, "turn 在这里意为“变得”，是系动词，yellow 描述主语 leaves 的变化后状态，是表语；其余选项是实义动作动词。", key_point="识别系动词+表语"),
            q_multi("（多选）下列哪些动词后面常接形容词或名词作表语？", ["is", "seem", "look", "break"], [0, 1, 2], "is、seem（似乎）、look（看起来）都可作系动词接表语；break（打破）是实义动词，后接宾语。", key_point="常见系动词"),
            q_text("fillBlank", "用合适的系动词填空：The sky ____ blue after the rain.（用 be 的一般现在时，主语 The sky）", "is", "The sky 是单数主语，描述“天空是蓝色的”要用系动词 is，is blue 构成系表结构。", template="The sky ____ blue after the rain.", key_point="系动词 is 与表语"),
            q_text("posTagging", "指出句子 She looks tired 中单词 tired 的词性（填中文：形容词/名词/动词/副词/介词）", ["形容词"], "tired 意为“疲惫的”，描述主语 She 的状态，词性是形容词，在 looks 后作表语。", key_point="表语常为形容词"),
            q_tf("在 The music sounds nice. 中，nice 跟在系动词 sounds（听起来）后，是表语。", True, "sounds 表示“听起来”，像桥一样连接主语和 nice，nice 描述音乐怎么样，是形容词表语。", key_point="感官系动词后的表语"),
            q_text("errorCorrection", "改错：句子 He feel happy today. 系动词后结构没问题但系动词形式不对（feel 也是系动词），若改为 feel 的正确形式请写出完整句；本句请用 feel 的一般现在时正确形式改写整句。", "He feels happy today.", "feel 表示“感觉”时可作系动词，主语 He 是第三人称单数，一般现在时要变为 feels；happy 作表语。", key_point="系动词 feel 的人称变化"),
        ],
        transfer=[
            q_text("constituentAnalysis", "句子「The milk smells sour.」中，【sour】是什么句子成分？（填中文：主语/谓语/宾语/表语/定语/状语/补语）", ["表语"], "smells 在这里不是“去闻”的动作，而是系动词“闻起来”，sour（酸的）说明牛奶状态，作表语。", key_point="感官动词作系动词"),
            q_choice("在句子 This idea seems reasonable. 中，reasonable 属于哪类成分？", ["宾语", "状语", "表语", "主语"], 2, "seems（似乎）是系动词，形容词 reasonable 描述主语 This idea 的性质，跟在系动词后作表语。", key_point="seem 后接表语"),
            q_text("sentenceTransform", "用名词 a teacher 把句子 She is happy. 改写为“她是一名老师”的主系表句子（主语 She，一般现在时）。", "She is a teacher.", "is 是系动词，名词短语 a teacher 替换形容词 happy 作表语，主语 She 不变。", key_point="名词表语造句转换"),
            q_free("用 feel 或 look 作系动词写一句描述自己或朋友状态的英文句子（如“我看起来很累”或“这个建议听起来不错”需用 sound）。", "I feel much better today.", ["使用了 feel 或 look 或 sound 作系动词，且人称形式正确", "系动词后接形容词（如 better、happy、clean）作表语", "主语明确、句首大写且意思完整"], "系动词后面接形容词描述状态，比如 feel relaxed；不要误写成 feel happily 来表达“感到开心”。", key_point="运用系表结构造句"),
        ],
    ),
]
