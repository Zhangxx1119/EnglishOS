"""G28 翻译与自主造句：第 5–6 小目标（句型、复句）。每文件不超过 5 个小节。"""
from .schema import make_section, q_choice, q_multi, q_text, q_order


G28_B = [
    make_section(
        "G28", "句型", "step-pattern", "第五步·句型：肯定否定疑问、主动被动与双宾改写", order=5,
        objective="学完能把简单句在肯定、否定、一般疑问句之间改写，能做一般现在/过去时的主动变被动、双宾语两种位置互换，并正确使用 there be。",
        explanation="这一步只练什么？前面你已经能写出一条带正确时态的短句了，这一步只练“给同一句话换外壳（句式改写）”：意思和核心信息尽量不变，只改变句子的形式结构。具体练四组高频变换：第一组，肯定↔否定↔疑问。有 be 动词（is/are/was）的直接在 be 后加 not（变否定）或把 be 提到句首（变疑问）；只有实义动词的一般现在/过去时句子，要请 do/does/did 帮忙，否定加 not（don't/doesn't/didn't），疑问句把 do/does/did 提句首，并且后面的实义动词一律回到原形（Does she work...? / She doesn't work...，不是 works）。第二组，主动变被动：把原来的宾语提到句首当主语，谓语变成 be + 过去分词（done），原主语可用 by 引出或省略（We updated the app. → The app was updated (by us).），be 的时态要跟原句一致（updated 是过去，所以用 was updated 而不是 is updated）。第三组，双宾句互换：give/send/show sb. sth. 等于 give/send/show sth. to sb.（把人放后面时前面要加介词 to），例如 She sent me the file. = She sent the file to me.。第四组，there be 句型表示“某地/某时有某物”，be 单复数跟着紧跟其后的名词走（There is a ticket... / There are two tickets...）。为什么前一步稳了才走到这里？因为否定句、疑问句和被动句都高度依赖“动词原形、过去式、过去分词”的准确区分——这正是第四步时态练的内容；时态骨架不稳，改写时就会出现 does she works、was update 这类错误。这一步先给完整原句让你套公式，后面撤掉公式提示，直接给你目标句式让你独立改写。",
        why="邮件里写否定漏 do、提问把动词三单保留，或被动语态把 was done 写成 is did，都会让句子意思扭曲甚至完全错误。",
        scenarios=["把故障结论改成否定句避免误判：The cache is not cleared yet. / We did not clear the cache yet.", "正式周报强调结果而不是人：The issue was resolved by the ops team.（该问题已由运维团队解决。）"],
        rules=[
            "有 be 用 be：否定在 be 后加 not，疑问把 be 提句首；无 be 用 do：do/does/did 一提一出现，后面的实义动词立刻还原原形。",
            "主动变被动三步走：原宾语提前作主语 → 谓语改“对应时态的 be + 过去分词” → 原主语需要时用 by 接宾格（by us/them/him）。",
            "双宾变换看介词：give sb. sth. = give sth. to sb.（to 不能丢）；there be 看紧跟其后的第一个名词单复数决定 is 还是 are。",
        ],
        examples=[
            ("She checks the email. → She doesn't check the email. → Does she check the email?", "她检查邮件。→ 她不检查邮件。→ 她检查邮件吗？", "doesn't 和 Does 里的 s 把“第三人称”标掉了，后面 check 都用原形。"),
            ("The team fixed the server. → The server was fixed (by the team).", "团队修好了服务器。→ 服务器（被团队）修好了。", "fixed 是过去时，被动用 was fixed；主语 The server 是单数用 was。"),
            ("He gave me a hand. = He gave a hand to me.", "他帮我忙。", "give 双宾结构互换时，把 a hand 提前后加介词 to me。"),
            ("There is a small bug in this page. / There are two bugs in this page.", "这一页有一个小缺陷。/ 这一页有两个缺陷。", "a bug 单数配 is，two bugs 复数配 are。"),
        ],
        contrasts=[
            ("Does she sends the report?", "Does she send the report?", "疑问句首已经用了助动词 Does，动词 send 必须回到原形，不能保留三单 s。"),
            ("The report was send yesterday.", "The report was sent yesterday.", "被动语态要用 be + 过去分词，send 的过去分词是 sent 不是原形 send。"),
        ],
        mistakes=[
            ("there have 代替 there be", "中文“有”有两类，存在某处有某物用 there be，表示某人拥有用 have/has；there have 是中式错误。", "说“这里有/存在……”就写 There is/are，不用 have"),
            ("否定句里主谓一起变：He doesn't goes", "助动词否定 doesn't 后面的实义动词只能用原形 go。", "默读口诀：一见 does/did，动词脱 s、脱 ed"),
        ],
        summary="口诀：be 后 not、be 提前，无 be 请 do 动词还原；被动宾语当头 be 加分词；双宾加 to，there be 就近定单复。",
        review_tip="选三个时态不同的小句（She sends it / They sent it / It is ready），各做肯定、否定、疑问三种改写。",
        prerequisite="已完成 G28 第 4 步（step-tense），熟悉一般现在/过去时动词形式与 will 将来结构。",
        avoid_default="先看原句有没有 be 动词，再决定加 not/提前 be 还是用 do/did，动词形式跟着助动词还原。",
        practice=[
            q_choice("把句子 He checks the logs every day. 改成否定句，哪句正确？", ["He doesn't check the logs every day.", "He doesn't checks the logs every day.", "He isn't check the logs every day.", "He not checks the logs every day."], 0, "实义动词 checks 的否定要借助 doesn't（does not），后面的 check 还原成原形；isn't check 混淆了 be 动词句与实义动词句。", key_point="一般现在时否定转换"),
            q_text("sentenceTransform", "句式转换：把一般疑问句改写为肯定陈述句（主语是 she，用一般现在时）。原句：Does she write the report?", ["She writes the report."], "Does she...? 变肯定句时去掉句首 Does，主语 she 放句首（句首大写 She），动词 write 恢复第三人称单数 writes，句末句号。", key_point="疑问句还原陈述句三单形式", wrong={"She write the report": "去掉助动词 Does 后，主语 she 是第三人称单数，write 要加 s 成 writes。"}),
            q_text("sentenceTransform", "句式转换：把主动句改成被动句（省略 by 短语）。原句：We cleaned the office yesterday.", ["The office was cleaned yesterday.", "The office was cleaned by us yesterday."], "原宾语 the office 提到句首，原句 yesterday 是一般过去时，被动用 was cleaned；可补 by us 或省略，均正确。不要写成 was clean 或 is cleaned。", key_point="过去时主动变被动"),
            q_text("sentenceTransform", "双宾句型改写：把 She gave her colleague a badge. 改写成用介词 to 接同事作宾语的同义句。", ["She gave a badge to her colleague."], "双宾句 give sb. sth. 换成 give sth. to sb. 时，把物 a badge 放在动词 gave 后直接宾语位置，再加 to her colleague；to 不能省略。", key_point="双宾语句 to 介词结构"),
            q_text("fillBlank", 'there be 填空：根据横线后名词的单复数，填入正确的 there be 结构（两个英文词）。 英文句子：____ three new servers in this rack.', ["There are", "there are"], "横线后第一个名词是 three new servers（复数），所以用 There are；不要受后面的 one 或 nearby 影响，there be 遵循就近原则看紧挨的名词。", template="____ three new servers in this rack.", key_point="there be 就近单复数"),
            q_choice("下面哪句被动语态是正确的？", ["These photos were taken by Mia.", "These photos was took by Mia.", "These photos are took by Mia.", "These photos were tooked by Mia."], 0, "photos 是复数用 were，take 的过去分词是 taken（不规则变化 t-a-k-e-n），所以 were taken；B/C/D 错在 was 配复数或误用过去式 took/tooked。", key_point="被动语态 be+过去分词"),
            q_order("按中文意思排列英文疑问句：你们昨天发送测试邮件了吗？（用 Did you 开头）", "Did you send the test email yesterday?", "句首 Did 后接主语 you，再排动词原形 send，宾语 the test email 和 yesterday 依次在后，句末问号。", key_point="一般过去时疑问句词序"),
            q_text("errorCorrection", "改错：写出改正后的完整英文句子。There have two empty meeting rooms on the third floor.", ["There are two empty meeting rooms on the third floor."], "表示“某处有两个空会议室”的存在句型是 There are，不是 There have；rooms 是复数所以用 are。", key_point="there be 误写 there have 改错"),
        ],
        transfer=[
            q_text("sentenceTransform", "句式转换：把含有 be 动词的句子 The meeting is in Room 5. 改为一般疑问句，再写出它的否定句——本题只写【一般疑问句】。", ["Is the meeting in Room 5?", "Is the meeting in room 5?"], "句中有 be 动词 is，变一般疑问句直接把 Is 提到句首并大写，其他词照排，句末改问号；不要加 Do 或 Does。", key_point="be 句变一般疑问句"),
            q_text("sentenceTransform", "句式转换：把主动句 Someone has moved my chair. 改写成以 My chair 开头的被动句（用现在完成时被动 has been + 过去分词）。", ["My chair has been moved.", "My chair has been moved by someone."], "现在完成时被动结构是 have/has been + 过去分词；主语 My chair 是单数用 has been moved，move 的过去分词是 moved。", key_point="现在完成时被动转换"),
            q_text("fillBlank", "双宾改写填空：补全同义句的介词。句：Please pass me the salt. = Please pass the salt ____ me.（填介词）", "to", "pass sb. sth. = pass sth. to sb.，把 the salt 提前后，后面的接收对象 me 前必须加介词 to。", template="Please pass the salt ____ me.", key_point="双宾 pass sth. to sb."),
            q_text("errorCorrection", "改错：写出改正后的完整英文句子。She don't sends the invoice to me on Mondays.", ["She doesn't send the invoice to me on Mondays."], "主语 She 是第三人称单数，否定助动词要用 doesn't（不是 don't）；doesn't 后面动词用原形 send（不是 sends）。", key_point="三单否定助动词与动词原形"),
        ],
    ),

    make_section(
        "G28", "复句", "step-clause", "第六步·复句：用连接词把两句合起来并守规矩", order=6,
        objective="学完能用 because、so、when、if、which 把两个简单句合并成复合句，掌握主将从现、从句陈述语序以及 because 与 so 不同句同用。",
        explanation="这一步只练什么？不再写孤零零的单句，而是把两句有逻辑关系的话用一根“连接词”桥接成一句复合句，同时守住三条硬规矩。第一条规矩：because（因为）和 so（所以）在英语标准句里不能同时放在同一句的前后两个分句开头——因为中文说“因为……所以……”，但英语要么写 A because B（用 because 指原因），要么写 B so A（用 so 指结果），二选一，不要写 Because it rained, so we stayed home。第二条规矩：主将从现。当主句表达将来（will do）时，if（如果）或 when（当……时）引导的条件/时间从句要用一般现在时表示将来，例如 If it rains tomorrow, we will stay at home.（从句写 rains，不写 will rain）。第三条规矩：从句内部用陈述语序（主语在前、动词在后），不要把疑问句倒装直接塞进连接词后面。另外 which 引导的定语从句用来修饰前面的“事物名词”（注意 which 前面通常修饰物，修饰人常用 who）：I fixed the bug which you reported yesterday. 里 which 代替前面的 bug 并在从句里作 reported 的宾语，所以从句写 you reported yesterday（不再重复写 it）。为什么前一步稳了才走到这里？复合句的每个零件都是第五步的完整句子；只有单句的时态、否定和主谓一致已经很稳，合并时才能只处理“连接词选哪个、从句用哪种语序和时态”，而不会两边一起乱。这一步前半段给两句完整原句和指定连接词（强支架），后半段只给中文逻辑关系让你自己选连接词合并（撤支架）。",
        why="把 because...so... 叠用或在 if 后写 will，是中式英语最典型的两个标志；掌握这三条规则能让你的长句立刻地道、逻辑清楚。",
        scenarios=["写故障原因与处置结果：We restarted the service because the memory was full.", "写未来计划与前提条件：If the tests pass tonight, we will release the update tomorrow.", "补充说明某个东西：Please check the log which shows the error at noon."],
        rules=[
            "because 后接原因小句，so 后接结果小句；一个句子里用了 because 就不要再用 so 连接另一分句，反之亦然。",
            "主将从现：主句是 will + 动词原形表将来时，if/when 引导的条件/时间从句用一般现在时（主语三单记得动词加 s，如 If she comes...）。",
            "which 引导定语从句修饰前面的物，which 本身已代替那个名词在从句里充当成分，从句里不要再用 it/they 重复指代一次。",
        ],
        examples=[
            ("We stayed home because it was raining outside.", "因为外面在下雨，我们待在家里。", "because 引出原因 it was raining，主句用结果 stayed home，不加 so。"),
            ("It was raining outside, so we stayed home.", "外面在下雨，所以我们待在家里。", "so 引出结果，前面用逗号隔开，整句不再出现 because。"),
            ("If the server goes down tomorrow, we will switch to the backup.", "如果明天服务器宕机，我们就切到备用服务器。", "主句 will switch 用将来，if 从句 goes down 用一般现在时三单 goes。"),
            ("She is the colleague who fixed the printer yesterday.（物则用 which）The printer which she fixed works well now.", "她修好的那台打印机现在运转很好。", "which 代替 The printer 作 fixed 的宾语，从句写 she fixed 即可，不写 which she fixed it。"),
        ],
        contrasts=[
            ("Because the network was slow, so we delayed the upload.", "Because the network was slow, we delayed the upload. / The network was slow, so we delayed the upload.", "because 和 so 不能在同一句里成对当关联连词使用，二者留一个即可。"),
            ("If it will rain tomorrow, we will cancel the picnic.", "If it rains tomorrow, we will cancel the picnic.", "主将从现：主句有 will cancel，if 条件从句用一般现在时 rains 表示将来。"),
        ],
        mistakes=[
            ("从句用疑问倒装：I don't know where is the file.", "连词后面的从句内部语序要变成主语在前谓语在后（where the file is），疑问句语序不能照搬。", "合并句子时把从句主语放到从句谓语前面"),
            ("which 后多写一个 it：the book which I bought it yesterday", "which 本身就是 bought 的宾语，再加 it 等于同一个宾语写了两遍。", "检查 which 指代的先行名词是否在从句里缺成分，缺就直接填 which 后不加代词"),
        ],
        summary="口诀：because 不配 so；主句 will 从句现（主将从现）；从句语序主在前，which 代物不重复 it。",
        review_tip="把两句简单句分别用 because/so（互换位置）、if（主将从现）和 which 各合并一遍，检查有没有多写 it 或 so。",
        prerequisite="已完成 G28 第 5 步（step-pattern），能准确写出简单句的时态、否定和主谓一致形式。",
        avoid_default="先找逻辑关系选连接词，再检查 because/so 是否只留一个、if 从句是否用了一般现在时。",
        practice=[
            q_choice("把两个句子 The internet was down. We couldn't join the call. 用 because 合并成一句，哪句完全正确？", ["Because the internet was down, so we couldn't join the call.", "Because the internet was down, we couldn't join the call.", "We couldn't join the call because of the internet was down.", "So the internet was down, because we couldn't join the call."], 1, "because 后接完整原因小句 the internet was down，后面主句 we couldn't join... 前不再加 so；C 错在 because of 后接完整句，A 多加了 so。", key_point="because 合并因果句"),
            q_choice("同样两句 The internet was down. We couldn't join the call. 这次改用 so 表达结果，正确合并句是哪句？", ["So the internet was down, we couldn't join the call.", "The internet was down so that we couldn't join, because.", "The internet was down, so we couldn't join the call.", "We couldn't join the call, so the internet was down."], 2, "先说原因 The internet was down，逗号后用 so 引出结果 we couldn't join the call；D 把原因和结果的位置弄反了（逻辑上变成因为没开会所以断网，不合理）。", key_point="so 引导结果分句"),
            q_text("sentenceTransform", "用 if 把下面两句合并成含将来计划的复合句（遵守主将从现）。句意：明天不下雨，我们就在公园集合。给出事实骨架：It doesn't rain tomorrow. We will meet in the park.（用 If 开头）", ["If it doesn't rain tomorrow, we will meet in the park.", "We will meet in the park if it doesn't rain tomorrow."], "If 引导的条件从句用一般现在时 it doesn't rain tomorrow，主句用 will meet；if 从句放句首加逗号或放主句后面不加逗号都对，注意从句不能写 won't rain（这里用 won't rain 也有人讲将来否定，但主将从现标准教学是 doesn't rain，按题干骨架它保持 doesn't rain）。", key_point="主将从现 if 合并句"),
            q_text("fillBlank", '从句语序填空：选出引导词后应紧跟的主语+谓语组合（只填两词 the server）。横线后已给 went down，请补全主语 the server 使从句语序正确——观察模板先读再填。 英文句子：We left the office when ____ went down.', "the server", "when 引导时间状语从句时内部用陈述语序：when the server went down（主语 the server 在谓语 went down 前）；横线在 went down 前，故填主语 the server。", template="We left the office when ____ went down.（句意：服务器宕机时我们离开了办公室）", key_point="when 从句陈述语序", wrong={"did the server": "when 后不能倒装成 did the server went，正确陈述语序是主语 the server 直接放在 went 前。"}),
            q_text("sentenceTransform", "用 which 把两句合并成一句（which 修饰并指代前面的 The tool，在从句里作 bought 的宾语）。原句：The tool is very useful. We bought the tool last year.", ["The tool which we bought last year is very useful."], "把后句的 the tool 换成 which 放到主句名词 The tool 后面，从句写 we bought last year（不要多写 it）：The tool which we bought last year 作主语，谓语 is very useful 不变。", key_point="which 引导定语从句合并", wrong={"The tool which we bought it last year is very useful": "which 已充当 bought 的宾语，从句里不要再加 it。"}, rules=[(r"\bwhich\s+\w+\s+\w+\s+it\b", "which 从句内宾语已由 which 充当，删掉重复的代词 it。")]),
            q_text("errorCorrection", "改错：写出改正后的完整英文句子。If she will come tomorrow, we will discuss the budget together.", ["If she comes tomorrow, we will discuss the budget together."], "主句 we will discuss 用了 will 表将来，if 条件从句要遵循主将从现，will come 改为一般现在时第三人称单数 comes（she 配 comes）。", key_point="主将从现三单形式改错"),
            q_multi("（多选）下面哪些复合句在连接词和语序上完全正确？", ["We left early because the traffic was getting bad.", "Because it was late, so we ordered pizza instead.", "Call me when you arrive at the hotel.", "I don't know where the manual is."], [0, 2, 3], "A 的 because 原因句、C 的 when 从句（you arrive 陈述语序）、D 的宾语从句（where the manual is 陈述语序）都正确；B 错在 Because 和 so 成对同用，去掉 so 即可。", key_point="复合句连接词与语序综合判断"),
            q_order("按中文意思排列英文复合句：如果你能按时完成设计，我们就会准时上线。（用 If you finish... 开头）", "If you can finish the design on time, we will launch on time.", "If 引导条件从句用陈述语序 you can finish...（有情态动词 can 时用 can finish 表示能力/条件，不用 will can），逗号后主句 we will launch on time。", extra=["We will launch on time if you can finish the design on time"], key_point="条件复合句语序"),
        ],
        transfer=[
            q_choice("同事解释为什么改用另一个工具：“原来的工具太慢了，所以我们换了一个。” 用 so 连接，哪句最地道？", ["The old tool was too slow, so we switched to another one.", "Because the old tool was too slow, so we switched to another one.", "So the old tool was too slow, because we switched to another one.", "The old tool was too slow because we switched to another one."], 0, "原因 The old tool was too slow 在前，so 后接结果 we switched...；D 用 because 把逻辑关系颠倒成了“因为换工具所以旧工具慢”，B 因为和 so 叠用。", key_point="so 逻辑方向判断"),
            q_text("fillBlank", '填空：用 when 或 if 把从句时态配对正确（横线上填谓语动词原形或三单：动词 arrive，主语 they）。句意：他们一到机场，就会给我们发消息（他们现在还没到）。 英文句子：They will text us as soon as they ____ at the airport.', "arrive", "主句 will text us 表将来，when 时间状语从句遵循主将从现用一般现在时；主语 they 是复数，动词用原形 arrive，不要写 will arrive。", template="They will text us as soon as they ____ at the airport.", key_point="when/as soon as 主将从现", wrong={"will arrive": "从句 already 前有 they will text 表达将来，从句遵循主将从现用 arrive 不加 will。"}),
            q_text("sentenceTransform", "用 which 把下面两句合并成一句限定性定语从句：句意是“我们今早修好的那个缺陷导致了昨天的崩溃”。原句：The bug caused yesterday's crash. We fixed the bug this morning.（从句内用 we fixed，不写 it）", ["The bug which we fixed this morning caused yesterday's crash."], "把修饰 The bug 的从句紧跟在 The bug 后：The bug which we fixed this morning 作主语，后面接谓语 caused yesterday's crash；which 已作 fixed 的宾语，不能再写 it。", key_point="which 定语从句自主合并"),
            q_text("translation", "翻译：如果明天下雨，比赛就会延期。（用 If 开头，下雨写 it rains，延期写 will be postponed）", ["If it rains tomorrow, the match will be postponed.", "The match will be postponed if it rains tomorrow."], "主句用将来被动 will be postponed，if 条件从句用一般现在时 it rains tomorrow（不写 will rain）；if 从句放句首带逗号或放主句后不带逗号均正确。", key_point="主将从现含被动翻译"),
        ],
    ),
]
