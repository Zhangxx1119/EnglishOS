"""G28 关卡检查题池：覆盖八个必修小节（slug 对应），16 题，不含音频与 passage。"""
from .schema import q_choice, q_multi, q_text, q_order, q_free


G28_CHECK = [
    q_text("spelling", "根据中文和音节提示拼写完整英文单词：“确认、证实”（动词，音节 con-firm，共七个字母，c 开头）。", ["confirm"], "confirm 拼写 c-o-n-f-i-r-m，共七个字母；注意末尾是 -irm 不是 -erme，名词 confirmation 比它长很多。", sec="step-word", key_point="动词拼写检查"),
    q_choice("句子 This label needs a signature. 中的单词 label（标签）是什么词性？", ["名词", "动词", "形容词", "副词"], 0, "label 前面有 This 指示限定词修饰，后面又带 needs a signature 谓语，label 在句中作主语，所以是名词“标签”；作动词“贴标签”时不会放在 This 后接 needs。", sec="step-word", key=False, key_point="限定词辅助判断词性"),
    q_order("按中文意思排列英文短语块：核对这些发货单（动词用 verify，发货单写 the shipping invoices）", "Verify the shipping invoices", "verify 是动词“核对”放最前，the 是限定词，shipping invoices 是复数宾语（shipping 作定语修饰 invoices），整体顺序 verify → the → shipping → invoices。", sec="step-phrase", key=False, key_point="动宾短语组装检查"),
    q_text("errorCorrection", "改错：写出改正后的正确英文短语（中文意思：准时把样品交给经理，交给某人用 hand to sb.，准时用 on time，经理写 the manager）。Please hand the samples to the manager in the time.", ["Please hand the samples to the manager on time.", "Please hand the samples to the manager on time"], "句中只有时间短语写错：in the time 不是“准时/按约定时间”，准时固定用 on time（不加 the）；hand...to... 搭配本身正确。", sec="step-phrase", key=False, key_point="on time 短语块纠正"),
    q_choice("下面哪句是语法正确、主谓一致的简单句？", ["The new printers are connected to the Wi-Fi.", "The new printers is connected to the Wi-Fi.", "The new printers are connect to the Wi-Fi.", "The new printer are connect to Wi-Fi."], 0, "The new printers 是复数主语，表语结构用 are connected（被动/状态 be+过去分词）完全正确；B 单复数不一致，C/D 的 are connect 用了原形不对。", sec="step-sentence", key=True, key_point="主谓一致与被动表状态"),
    q_text("errorCorrection", "改错：写出改正后的完整英文句子（用一般现在时实义动词表示“客户每天收到账单”）。The customer is receives a bill every month.", ["The customer receives a bill every month."], "receives 是实义动词第三人称单数形式，前面不能再加 is；单数主语 The customer 配 receives 即可（is receives 属于双谓语叠加错误）。", sec="step-sentence", key=True, key_point="be 与实义动词叠加改错"),
    q_text("tenseTransform", "时态转换：把句子 Leo writes the shift summary every evening. 改写为“里奥昨晚写了值班总结”（last night），写出完整英文句子。", ["Leo wrote the shift summary last night."], "last night 是过去时间，write 的过去式是不规则变化 wrote（不是 writed 也不是 written），主语 Leo 不变，时间词换到句末。", sec="step-tense", key=False, key_point="write 过去式时态转换"),
    q_text("sentenceTransform", "把句子 They test the API every Tuesday. 改成否定句，保持 every Tuesday 不变。", ["They don't test the API every Tuesday.", "They do not test the API every Tuesday."], "主语 They 是复数，一般现在时实义动词 test 的否定用 don't（do not），后面动词保持原形 test，不能写 don't test 以外的变形。", sec="step-tense", key=False, key_point="一般现在时复数否定"),
    q_text("sentenceTransform", "双宾改写：把 Could you show me the contract? 改写成用 to 引出 me 的同义疑问句。", ["Could you show the contract to me?"], "show sb. sth. = show sth. to sb.，把直接宾语 the contract 紧跟在 show 后，再接 to me，句首 Could you 和句末问号保留。", sec="step-pattern", key=True, key_point="双宾 to 结构改写"),
    q_text("sentenceTransform", "主动改被动：把 We reviewed all customer tickets on Friday. 改写成以 All customer tickets 开头的被动句（用一般过去时被动，可省略 by us）。", ["All customer tickets were reviewed on Friday.", "All customer tickets were reviewed on Friday by us."], "主语 All customer tickets 是复数，过去时被动用 were reviewed（review 加 -ed），by us 省略或保留都正确；不能用 are reviewed 改变过去时间。", sec="step-pattern", key=True, key_point="复数主语过去时被动改写"),
    q_text("sentenceTransform", "用 because 把两句合并成一句（不得同时出现 so）：The flight was delayed. We arrived at the hotel at midnight.（写：因为航班延误，我们午夜才到酒店）", ["We arrived at the hotel at midnight because the flight was delayed.", "Because the flight was delayed, we arrived at the hotel at midnight."], "because 引导原因从句 the flight was delayed 可放句尾不加逗号或放句首加逗号，句中不能出现 so；结果句 We arrived... 用陈述语序。", sec="step-clause", key=False, key_point="because 从句位置与语序"),
    q_text("sentenceTransform", "用 when 把两句合并成一句，注意主将从现。原句：The weather clears up. We will resume outdoor work.（句意：天气一好转/当天气好转时，我们将恢复户外工作。从句用一般现在时）", ["When the weather clears up, we will resume outdoor work.", "We will resume outdoor work when the weather clears up."], "主句 will resume 表将来，when 时间从句用一般现在时，主语 the weather 是单数第三人称所以 clear 加 s 变 clears；从句不用 will clear。", sec="step-clause", key=True, key_point="when 从句主将从现"),
    q_order(
        "中文要点（一段关于“昨晚网站访问变慢处理经过”的三句英文）：①昨晚九点用户反映网页打开很慢；②我们先重启了缓存节点，速度立刻提升；③最后确认所有地区访问恢复正常并关闭工单。请按合理顺序排列这三句英文（每个词块是完整一句）：",
        [
            "At nine last night, users reported that web pages loaded very slowly.",
            "First, we restarted the cache nodes, and the speed improved immediately.",
            "Finally, we confirmed normal access in all regions and closed the ticket.",
        ],
        "先以 At nine last night 点出用户反馈问题的时间起点，再用 First 接初步处置及效果，最后用 Finally 确认全部恢复并关单，时间推进与因果逻辑最连贯。",
        sec="step-paragraph", key=False, difficulty=2, key_point="段落句子顺序检查",
    ),
    q_choice("段落小逻辑：下面哪一句最适合接在 The printer in Room 3 ran out of paper this morning. 和 We replaced the paper tray and printed fifty copies. 之间？", ["As a result, nobody noticed the lights outside.", "Before printing, we also checked that the paper size matched the settings.", "Last year we bought ten chairs for the office.", "Bye bye, see you tomorrow."], 1, "前句说缺纸问题，后句说换纸盘并打印五十份，中间补一句“打印前我们还检查了纸张尺寸设置是否匹配”能自然连接准备动作；其余选项与打印流程无关或突兀道别。", sec="step-paragraph", key_point="句间语义衔接检查"),
    q_choice("情境识别：下面四条消息里，哪一条同时写清了具体故障问题、业务影响范围和下次更新时间，可以直接发给客户群？", ["Our system broke. Sorry, just wait.", "The mobile checkout is timing out since 5:10 p.m. About one in five customers cannot finish payment, and we will post our next update by 6:00 p.m.", "Everything will be fine tomorrow. Don't ask questions now.", "Payment issues exist in the world. We update you never."], 1, "B 第一句写清问题（手机结账从 5:10 超时），第二句写清影响（约五分之一客户无法完成付款），第三句写清下次更新时间（6:00 前更新）；其余选项含糊或缺失要素。", sec="step-message", key=False, key_point="完整三要素消息辨识"),
    q_free(
        "不看示例，书面英文写作迁移：假设你是后勤支持负责人。今天上午 9:05，办公区的无线网络突然中断；这导致三楼大约 40 名同事暂时无法连接内部办公系统；工程师正在抢修，你承诺在上午 10:00 前在工作群发送下一次进展更新。请用英文写一条包含问题、影响和下次更新时间的消息（3 句左右，自评对照）。",
        "Our office Wi-Fi went down at 9:05 a.m. today. As a result, about 40 colleagues on the third floor cannot access our internal office system. Our engineers are working on it, and we will post our next update in the group chat by 10:00 a.m.",
        [
            "问题要素：写明是办公区无线网络（office Wi-Fi）在上午 9:05 左右断网/不可用，对象与异常清楚",
            "影响要素：写明三楼约 40 名同事（40 colleagues on the third floor）暂时无法访问内部办公系统，受影响人群和后果具体",
            "下次更新时间要素：写明下一次更新将在上午 10:00 前发送（如 by 10:00 a.m.，或有等价的明确时间表达）",
            "基本语法与可读性：句子具备完整主谓结构，时态与事件先后匹配（断网过去时、影响现在时、下次计划 will），英文通顺易读",
            "允许合理表达：意思准确覆盖三要素即可，不必逐字复制示例句",
        ],
        "自评时逐条对照五个标准打勾。特别检查第三句有没有明确的时间点（by 10:00 a.m.）而不是只写 soon；第二句有没有写清谁受到了什么具体影响；第一句有没有点明 Wi-Fi 而不是只写 IT has a problem。",
        sec="step-message", key=True, difficulty=3, key_point="书面自由消息独立产出",
    ),
]
