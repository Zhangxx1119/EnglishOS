"""G14 sections 6-7: irregular verbs and -ed vs -s spelling/pronunciation."""
from .schema import make_section, q_choice, q_multi, q_text, q_free


G14_IRREGULAR = make_section(
    "G14",
    "不规则变化",
    "irregular-verbs",
    "不规则变化：分组背最省力",
    order=6,
    objective="学完能按 AAA、ABB、ABC 三组归类并准确写出常见不规则动词的原形、过去式和过去分词（含 cut/cut/cut、find/found/found、have/had/had、make/made/made、send/sent/sent、go/went/gone、write/wrote/written、see/saw/seen、do/did/done）。",
    explanation=(
        "不规则动词的过去式和过去分词不按“加 -ed”的规则走，必须专门记。最有效的办法是按三个形式的相似程度分成三类（每组顺序都是：原形—过去式—过去分词）：\n"
        "① AAA 型（三个完全一样）：cut/cut/cut（切）、put/put/put（放）、let/let/let（让）、cost/cost/cost（花费）、hit/hit/hit（击打）。"
        "还有一个拼写不变读音变的：read/read/read（过去式和过去分词拼写还是 read，但读 /red/）。"
        "注意 cut 的三单和现在分词照样按规则变（cuts、cutting，cutting 要双写 t），不规则只体现在过去式和过去分词上。\n"
        "② ABB 型（后两个一样，最常见的一大类）：find/found/found（找到）、have/had/had（有）、make/made/made（制作）、send/sent/sent（发送）、"
        "buy/bought/bought（买）、bring/brought/brought（带来）、think/thought/thought（想）、meet/met/met（遇见）、tell/told/told（告诉）、"
        "say/said/said（说）、pay/paid/paid（付钱）、sit/sat/sat（坐）、leave/left/left（离开）。\n"
        "③ ABC 型（三个全不一样）：go/went/gone（去）、write/wrote/written（写）、see/saw/seen（看见）、do/did/done（做）、"
        "take/took/taken（拿/拍）、give/gave/given（给）、begin/began/begun（开始）、eat/ate/eaten（吃）、speak/spoke/spoken（说）。\n"
        "额外两类小补充：ABA 型（原形和过去分词一样，过去式不同）：come/came/come（来）、run/ran/run（跑）；"
        "以及变化最大的 be：原形 be，过去式 was/were，过去分词 been。日常用时，最关键的一条判断是：句子没助动词用过去式（第二列），有 have/has/had 用过去分词（第三列）。"
    ),
    why="不规则动词全是日常口语和邮件里的“主角”（go、have、make、do、see、send）。写错 went/gone 或 make/made 就像把句子的骨架装反了，意思立刻扭曲。",
    scenarios=[
        "周末过后跟同事聊去了哪里：I went to the park on Sunday.",
        "汇报已经发出的文件：I have sent the file to the client.",
        "描述做过的决定和看到的结果：We have made a decision. We saw the result.",
        "考试或练习里给一组动词归类、补全五形表中的空格",
    ],
    rules=[
        "按 AAA（cut/cut/cut）、ABB（find/found/found、send/sent/sent）、ABC（go/went/gone）三列分组背，一次记一组，不按字母表硬背。",
        "过去式（第二列）独立作一般过去时的谓语：She made a cake yesterday.",
        "过去分词（第三列）跟在 have/has/had 后（We have found it）或 be 后表被动（The photo was taken）。",
        "did 和 doesn't 后面不管规则不规则，一律回到原形（Did you go? / He doesn't have a car）。",
    ],
    examples=[
        ("They cut the cake at the party yesterday.", "他们在昨天的聚会上切了蛋糕。", "cut/cut/cut 三形一样，过去式仍写 cut"),
        ("I have found my keys.", "我找到钥匙了。", "find/found/found 属 ABB 型，have 后用 found"),
        ("She made a model plane last weekend.", "她上周末做了一架模型飞机。", "make/made/made 属 ABB 型，made 不能写成 maked"),
        ("We have sent you the invoice.", "我们已经把发票发给你了。", "send/sent/sent 属 ABB 型，have 后填 sent"),
        ("I went to Shanghai last year, and my brother has gone there too.", "我去年去了上海，我哥哥也已经去那里了。", "go—went—gone 属 ABC 型，前句过去式 went 独立作谓语，后句 have 后接过去分词 gone"),
        ("I saw a good movie, and I have seen it with my sister too.", "我看了一部好电影，我也和姐姐一起看过它。", "see/saw/seen 属 ABC 型，saw 独立作谓语，seen 跟在 have 后"),
    ],
    contrasts=[
        ("I have wrote to her already.", "I have written to her already.", "write 是 ABC 型（wrote/written），have 后要用第三列 written"),
        ("She maked dinner for us.", "She made dinner for us.", "make 是不规则动词，过去式是 made，不能加 -ed"),
        ("Did you saw him at the gate?", "Did you see him at the gate?", "Did 后面用原形 see，不用过去式 saw"),
        ("We have ran for ten minutes.", "We have run for ten minutes.", "run 是 ABA 型（ran/run），have 后用原形一样的 run 作过去分词"),
    ],
    mistakes=[
        ("把过去式塞进 have 后（have saw / have went）", "have 后面误接了过去式 saw 或 went，而不是过去分词", "先给动词贴标签：go 是 ABC（went/gone），see 是 ABC（saw/seen），have 后用第三列"),
        ("send 写 sended", "把不规则的 send 当成规则动词直接加 -ed", "send—sent—sent 整组背诵"),
        ("do 的过去分词写 did", "混淆 did（过去式）和 done（过去分词）", "do—did—done 和 go—went—gone 同型一起背"),
        ("make 过去式写 maked", "被大量规则动词的 -ed 规律带偏", "单独记 make—made—made（注意不是加 -d 的 maked）"),
    ],
    summary="不规则口诀：AAA 全不变（cut/cut/cut），ABB 后相同（find/found/found、have/had/had、make/made/made、send/sent/sent），ABC 各不同（go/went/gone、write/wrote/written、see/saw/seen、do/did/done）；过去独立用第二列，have/be 后面用第三列。",
    review_tip="做一张三列表格（AAA/ABB/ABC），每天遮住后两列默写 8 个动词，写错的单独抄进错题本第二天重默。",
    prerequisite="先学完过去式（past-tense）与过去分词（past-participle）两节，明白两列各自的用途。",
    avoid_default="填空前先判断这是要过去式还是过去分词，再去对应的那一列找词形。",
    practice=[
        q_text(
            "verbForm",
            "动词形式转换：写出 make 的过去式（只写一个英文单词）",
            ["made"],
            "make 是不规则动词，属于 ABB 型：make—made—made。它的过去式是 made，不能按规则动词那样加 -d 写成 maked（make 以 e 结尾，加 d 也不能套在这里）。",
            hint="make 的过去式和过去分词相同，去掉 e 换成别的字母组合",
            avoid="把 make—made—made 和 have—had—had 放在 ABB 组一起背。",
            key_point="make→made", sec="irregular-verbs",
            wrong={"maked": "make 是不规则变化，过去式是 made，不能写 maked。"},
        ),
        q_text(
            "verbForm",
            "动词形式转换：写出 do 的过去分词（只写一个英文单词）",
            ["done"],
            "do 是不规则动词 ABC 型：do—did—done。过去式是 did，过去分词是 done（常与 have/has 连用，如 I have done my homework）。",
            hint="have 后面要填 do 的第三个形式，不是 did",
            avoid="did 配过去时间独立用，done 跟在 have/has 后面用。",
            key_point="do 的过去分词 done", sec="irregular-verbs",
            wrong={"did": "did 是过去式，do 的过去分词是 done。"},
        ),
        q_text(
            "verbForm",
            "词形转换：写出 write 的过去式（注意不是 written）",
            ["wrote"],
            "write 是 ABC 型不规则动词：write（原形）—wrote（过去式）—written（过去分词）。所以过去式写 wrote，written 是过去分词。",
            hint="write 的三个形式是 write、wrote 和什么？",
            avoid="write—wrote—written 按顺序背，别倒过来写成 write—written—wrote。",
            key_point="write 的过去式 wrote", sec="irregular-verbs",
        ),
        q_text(
            "spelling",
            "拼写练习：写出动词 send 的过去分词（一个英文单词）",
            ["sent"],
            "send 是 ABB 型不规则动词：send—sent—sent，过去式和过去分词都是 sent。它的拼写是 s-e-n-t，不能写成 sendt 或 sended。",
            hint="把 send 词尾的 d 换成 t",
            avoid="send—sent 变化是 d 变 t，不是简单在后面加 t。",
            key_point="send 的过去分词 sent", sec="irregular-verbs",
        ),
        q_text(
            "fillBlank",
            "填空：用括号内动词的过去式填空（只填一个词）— She ____ her homework and went to bed early. (do)",
            "did",
            "空格处的动词通过 and 与 went（go 的过去式）并列，表示昨晚先后发生的两个动作，所以也要用一般过去时。do 的过去式是 did（过去分词 done 需要 have 搭配，这里没有 have），故填 did。",
            hint="and 后面是过去式 went，前面这个动词也要用过去式",
            avoid="并列谓语时态保持一致：went 是过去式，do 的过去式对应写 did。",
            key_point="并列过去式 did", template="She ____ her homework and went to bed early.", sec="irregular-verbs", difficulty=2,
        ),
        q_choice(
            "下列哪一组三个形式完全一样，属于 AAA 型不规则变化？",
            ["find / found / found", "go / went / gone", "write / wrote / written", "cut / cut / cut"],
            3,
            "cut/cut/cut 的原形、过去式、过去分词三个拼写完全一样，属于 AAA 型。find/found/found 后两个相同属 ABB 型；go/went/gone 和 write/wrote/written 三个都不同，属 ABC 型。",
            hint="看看哪一组里三个词拼写毫无变化",
            avoid="把 cut 和 put、let 归到 AAA 组一起记。",
            key_point="AAA 型识别（cut/cut/cut）", sec="irregular-verbs",
        ),
        q_text(
            "errorCorrection",
            "改错：下面句子有一处错误，请写出改正后的完整句子 — He has did his best in the race.",
            ["He has done his best in the race.", "He has done his best in the race", "done"],
            "句中有助动词 has，后面要接过去分词，而 did 是 do 的过去式；do 的过去分词是 done，所以把 did 改成 done。do one's best 表示“尽某人最大努力”。",
            hint="has 后面要用过去分词，did 对应的是过去式那一列",
            avoid="do—did—done 记清两列：has done，不能 has did。",
            key_point="has did → has done 纠错", sec="irregular-verbs",
        ),
        q_multi(
            "下列哪些动词属于“过去式和过去分词相同（ABB 型）”的不规则动词？（多选）",
            ["send", "write", "buy", "go"],
            [0, 2],
            "send（sent/sent）和 buy（bought/bought）都是 ABB 型，过去式和过去分词相同。write 是 write/wrote/written（ABC 型），go 是 go/went/gone（ABC 型），它们的后两列不同。",
            hint="回忆这四个词过去式和过去分词是不是同一个词",
            avoid="把 send/buy/find/have/make 这类 ABB 词放一起，和 write/go/see 这类 ABC 词分开。",
            key_point="ABB 型归类（send/buy）", sec="irregular-verbs",
        ),
    ],
    transfer=[
        q_text(
            "fillBlank",
            "填空：用括号内动词的正确形式填空（只填一个词）— We ____ a lot of photos on our trip last month. (take)",
            "took",
            "last month 表示上个月，句子没有 have/has 助动词，要用一般过去时、动词过去式独立作谓语。take 是不规则 ABC 型：take—took—taken，所以填过去式 took（taken 是过去分词）。",
            hint="last month 用过去式，take 的过去式不是 taken",
            avoid="take—took—taken 和 write—wrote—written 一样，过去式在中间。",
            key_point="take 过去式 took", template="We ____ a lot of photos on our trip last month.", sec="irregular-verbs",
        ),
        q_text(
            "verbForm",
            "词形转换拓展：写出 eat 的过去分词（只写一个英文单词）",
            ["eaten"],
            "eat 是不规则 ABC 型动词：eat（原形）—ate（过去式）—eaten（过去分词）。它的过去分词是 eaten，常和 have/has 连用（如 We have eaten dinner）。",
            hint="eat 的过去式是 ate，过去分词在 eat 后面加三个字母",
            avoid="eat—ate—eaten 三个一起念，注意过去分词末尾是 -en 而不是 -ed。",
            key_point="eat 的过去分词 eaten", sec="irregular-verbs",
        ),
        q_choice(
            "选出 see 的“原形—过去式—过去分词”顺序完全正确的一组",
            ["see / saw / seen", "see / seen / saw", "see / saw / saw", "see / seen / seen"],
            0,
            "see 是 ABC 型不规则动词，三个形式依次是 see—saw—seen。第二组把过去式和过去分词对调了；第三组把过去分词也写成 saw；第四组把过去式也写成 seen，都不符合 ABC 型的排列。",
            hint="过去式是 saw，过去分词是 seen，别排反顺序",
            avoid="看顺序做题：先找中间那列是不是过去式 saw，再找最后是不是 seen。",
            key_point="see—saw—seen 顺序核对", sec="irregular-verbs",
        ),
        q_free(
            "从 AAA、ABB、ABC 三类不规则变化里各挑一个你喜欢的动词，各写一句英文句子（共三句，写完后对照自评）：每句至少用该动词的一个过去形式（过去式或过去分词），并写对位置。",
            "She cut the paper yesterday. I have found my phone. They have gone home early.",
            [
                "三句分别用到了 AAA、ABB、ABC 三类中的动词，且过去式/过去分词拼写准确",
                "独立过去动作用了过去式，配 have/has 的句子用了过去分词，两者没有混用",
                "句中有合适的时间或语境线索（如 yesterday、have already），句子结构完整",
            ],
            "用分类造句是巩固不规则动词最稳的办法：AAA 如 cut/put，ABB 如 find/buy/make/send，ABC 如 go/write/see/do。写完每句检查助动词：有 have 用过去分词，没有 have 用过去式。",
            hint="不确定的动词不要硬写，先挑 cut、send、go 这种最有把握的",
            avoid="写完逐句核对词形属于哪一列，别把过去式写进 have 后面。",
            key_point="三类不规则动词分类造句自评", sec="irregular-verbs",
        ),
    ],
)

G14_ED_AND_S = make_section(
    "G14",
    "-ed 与 -s",
    "ed-and-s",
    "-ed 与 -s：拼写细节与词尾读音",
    order=7,
    objective="学完能并排写对同一动词的 -s（三单）和 -ed（过去式）形式，解释双写与变 y 的区别，并理解词尾读音不同但拼写规则统一（都写 -ed 或 -s/es）。",
    explanation=(
        "-s（三单，表现在）和 -ed（过去式，表过去）是英语动词最常见的两条“小尾巴”，规则有同有异，放在一起对比最不容易混：\n"
        "① 普通词都直接加：work→works / worked；write→writes / wrote（不规则过去式除外）。"
        "② 以 s、x、ch、sh、o 结尾的词：三单加 -es（watch→watches、go→goes），过去式只加 -ed（watch→watched、fix→fixed）。注意 watched 里没有 -es，也不双写。\n"
        "③ 辅音字母 + y 结尾：三单变 ies（study→studies、carry→carries），过去式变 ied（study→studied、carry→carried）；"
        "元音字母 + y 结尾两者都不变 y（play→plays / played、enjoy→enjoys / enjoyed）。"
        "④ 不发音 e 结尾的规则动词：三单直接加 s（live→lives），过去式只加 d（live→lived）。"
        "但 make 要特别小心：三单是 makes（直接加 s），现在分词是 making（去 e 加 ing），过去式却是不规则的 made（不写 maked）；"
        "⑤ 双写规则只属于 -ed 和 -ing，**绝不属于三单 -s**！对比：stop→stops（不双写）/ stopped（双写 p）/ stopping；plan→plans / planned；"
        "run→runs（三单直接加 s）/ running（现在分词双写 n）/ ran（过去式是不规则的 ran）；"
        "而 open 重音在第一个音节，三单、过去式、现在分词都不双写：open→opens / opened / opening（visit→visits / visited / visiting 同理）。\n"
        "最后说读音和拼写的关系（下面音标标的是词尾读音，采用常见美式 IPA，本关音标体系统一）：\n"
        "-ed 有三种读法：在清辅音（如 k、p、sh、ch、f 的音）后读 /t/（worked 词尾读 /t/、stopped 词尾读 /t/）；"
        "在元音或浊辅音后读 /d/（played 词尾读 /d/、cleaned 词尾读 /d/、opened 词尾读 /d/）；"
        "在 /t/ 或 /d/ 音后读 /ɪd/（wanted 词尾读 /ɪd/、needed 词尾读 /ɪd/，多出一个音节）。"
        "不管读 /t/、/d/ 还是 /ɪd/，**拼写一律写 -ed**，不能写成 stopt 或 stopd。\n"
        "-s 也有三种读法：清辅音后读 /s/（works 词尾读 /s/、stops 词尾读 /s/）；元音或浊辅音后读 /z/（runs 词尾读 /z/、plays 词尾读 /z/）；"
        "在咝音（s、z、sh、ch 等音）后读 /ɪz/（watches 词尾读 /ɪz/、washes 词尾读 /ɪz/）。同样，不管读 /s/、/z/ 还是 /ɪz/，拼写都按规则写 -s 或 -es。"
    ),
    why="很多人听力里听不出 stopped 的 /t/ 和 stop 的 /p/，阅读时又把 stops 和 stopped 的拼写规则搞混。弄清拼写规则和词尾读音的对应关系，写句子时就不会再凭感觉乱加字母。",
    scenarios=[
        "区分“他每天都停下”（He stops...）和“他昨天停下了”（He stopped...）的写法",
        "批量写规则动词五形表时，避免把 watches 错写成 watchs 或把 watched 写成 watchd",
        "根据词尾发音判断该读 /t/、/d/ 还是 /ɪd/，但笔下仍写对 -ed",
        "复习时把 run、open、study、make 等易混动词做成一张对比卡片",
    ],
    rules=[
        "三单加 -es 的五种词尾（s、x、ch、sh、o）在变 -ed 时只加 -ed（watches 对 watched，goes 对 went 属不规则）。",
        "辅音加 y：三单变 ies，过去式变 ied（studies/studied）；元音加 y 和加 -ing 都不变 y（plays/played/playing、studying）。",
        "双写只发生在 -ed 和 -ing（stopped/planned/running），三单 -s 不双写（stops/plans/runs）；重音不在最后音节则不双写（open→opens/opened/opening）。",
        "拼写按规则写，读音看词尾音：-ed 读 /t/、/d/ 或 /ɪd/ 都拼 -ed；-s 读 /s/、/z/ 或 /ɪz/ 都按拼写规则写 -s 或 -es。",
    ],
    examples=[
        ("She works hard, and she worked hard yesterday too.", "她很努力，昨天也很努力。", "works 是三单，worked 是过去式，work 不双写"),
        ("He stops at the red light, but yesterday he stopped too late.", "他在红灯前停车，但昨天他停得太晚了。", "stops 不双写 p，stopped 双写 p"),
        ("My sister studies biology; last year she studied chemistry.", "我姐姐学生物；去年她学的是化学。", "studies 变 ies，studied 变 ied"),
        ("The shop opens at nine, and it opened late yesterday.", "这家店九点开门，昨天开门晚了。", "open 重音在前，opens 和 opened 都不双写"),
        ("She is making a card, and she made one yesterday.", "她正在做一张卡片，昨天也做了一张。", "making 去 e 加 ing，made 是不规则过去式"),
        ("run → runs（三单）/ ran（过去式）/ run（过去分词）/ running（现在分词）", "run 的四种变化分别是 runs、ran、run、running。", "run 是 ABA 型：过去式和过去分词不同，只有 running 双写 n"),
    ],
    contrasts=[
        ("He stoped the car at the gate.", "He stopped the car at the gate.", "stop 是重读闭音节，过去式要双写 p 成 stopped"),
        ("She watch TV every night.", "She watches TV every night.", "watch 以 ch 结尾，三单加 -es 成 watches（过去式才是 watched）"),
        ("He planed the trip carefully.", "He planned the trip carefully.", "plan 是重读闭音节，过去式双写 n 成 planned（planed 少了 n）"),
        ("She makeing breakfast now.", "She is making breakfast now.", "make 加 -ing 要去 e 写 making，且前面要有 is"),
    ],
    mistakes=[
        ("把 reads 和 read 的过去式都写成 readed", "混淆三单和过去式后缀，或以为所有过去式都能随意加 -ed", "先分清句子时间在“现在习惯”还是“过去某次”"),
        ("stopped 写成 stopt", "因为 -ed 在清辅音后读 /t/，就按读音把拼写写成 t", "记住发音是 /t/ 也写 -ed，双写的 p 更不能丢"),
        ("watches 和 watched 混淆成 watchs / watchesd", "把 -s/-es 规则和 -ed 规则交叉拼接", "三单记“ch 后加 es”，过去式记“直接加 ed”"),
        ("maked / makeing", "把 make 的不规则过去式和去 e 加 ing 都当成普通规则处理", "make 三兄弟单独记：makes（三单）、made（过去式）、making（现在分词）"),
    ],
    summary="对比口诀：三单加 s（特殊加 es）绝不双写；过去加 ed，闭音节双写、辅音 y 变 ied；open 重音在前全都不双写，run 只 running 双写（过去式 ran）；-ed 读 /t/、/d/、/ɪd/ 都写 -ed，-s 读 /s/、/z/、/ɪz/ 都写 -s/es。",
    review_tip="画一张四列小表（动词、三单、过去式、现在分词），填进 work、watch、study、stop、run、open、make、live 八个词，重点核对双写和 e/y 的处理。",
    prerequisite="先学完三单（third-person-form）、过去式（past-tense）和现在分词（present-participle）。",
    avoid_default="先确认句子要三单还是过去式，再套用对应后缀规则；读音只帮你判断读什么，不改写后缀拼写。",
    practice=[
        q_text(
            "spelling",
            "拼写对比：写出 stop 的第三人称单数形式（只写一个英文单词）",
            ["stops"],
            "stop 的第三人称单数只在词尾加 -s，写成 stops，**不双写 p**。双写规则只用于过去式 stopped 和现在分词 stopping。",
            hint="三单 -s 从来不双写末尾字母",
            avoid="把 stops（不双写）和 stopped（双写）写在一起对照，区分三单与过去式。",
            key_point="三单不双写（stops vs stopped）", sec="ed-and-s",
        ),
        q_text(
            "verbForm",
            "动词形式转换：写出 carry 的过去式（只写一个英文单词）",
            ["carried"],
            "carry 以辅音字母 r 加 y 结尾，变过去式要把 y 改成 i 再加 -ed，写成 carried。对比它的三单形式是 carries（变 ies），两者前半段变化相同，但后缀一个是 -es 一个是 -ed。",
            hint="辅音字母加 y 结尾，先把 y 变成 i",
            avoid="carry→carries（三单）/ carried（过去式），结尾后缀不同但 y 都变 i。",
            key_point="carry→carried 变 y 规则", sec="ed-and-s",
        ),
        q_text(
            "spelling",
            "拼写练习：写出 visit 的过去式（一个英文单词）",
            ["visited"],
            "visit 读作 /ˈvɪzɪt/，重音在第一个音节 vis- 上，最后一个音节 -sit 不重读，所以过去式直接加 -ed，不双写 t，写成 visited。visit 的三单是 visits，现在分词是 visiting，也都不双写。",
            hint="visit 的重音在第一个音节，不在最后一个音节",
            avoid="多音节词先找重音：重音不在最后，t 就不双写。",
            key_point="visit→visited 重音前不双写", sec="ed-and-s",
        ),
        q_choice(
            "选择两个空格都正确的一组 — She ____ at the bus stop every day, but yesterday she ____ there early.",
            ["stops / stoped", "stop / stopped", "stops / stopped", "stops / stops"],
            2,
            "第一空 every day 表示每天的习惯，主语 She 是三单，填 stops（加 s，不双写）；第二空 yesterday 表示昨天，用过去式 stopped（双写 p 再加 -ed）。只有“stops / stopped”两项都正确。",
            hint="第一空看 every day，第二空看 yesterday",
            avoid="一句话里出现两个时间状语时，每个动词分别对齐自己的时间。",
            key_point="同句对比 stops 与 stopped", sec="ed-and-s", difficulty=2,
        ),
        q_text(
            "errorCorrection",
            "改错：下面句子有一处错误，请写出改正后的完整句子 — He stoped the car and got out.",
            ["He stopped the car and got out.", "He stopped the car and got out", "stopped"],
            "stoped 是错误拼写：stop 是短元音 o 加单辅音 p 结尾的重读闭音节，过去式要双写末尾 p 再加 -ed，正确形式是 stopped（和后面的 got 并列，got 也是过去式，保持一致）。",
            hint="stop 后面只有一个辅音字母 p，变过去式要双写",
            avoid="改错后连后面的 and got out 一起读，确认两个动词都是过去式且拼写正确。",
            key_point="stoped → stopped 纠错", sec="ed-and-s",
        ),
        q_choice(
            "发音与拼写规律：worked 的词尾 -ed 读 /t/，下列哪个单词的词尾 -ed 也读 /t/？",
            ["played", "stopped", "wanted", "needed"],
            1,
            "规则是：清辅音后 -ed 读 /t/。stop 词尾是清辅音 /p/，所以 stopped 的 -ed 也读 /t/（work 词尾 /k/ 也是清辅音）。played 的 play 词尾是浊音 /eɪ/（元音），-ed 读 /d/；wanted 和 needed 词尾分别是 /t/ 和 /d/，-ed 读 /ɪd/（多出一个音节）。注意这四个词的过去式拼写都写 -ed。",
            hint="stop 的末尾音 p 是清辅音还是浊辅音？",
            avoid="判断 /t/ 还是 /d/ 看原形词尾那个音的清浊，不看元音字母长什么样。",
            key_point="-ed 词尾音 /t/ 对应关系", sec="ed-and-s", difficulty=2,
        ),
        q_multi(
            "关于动词 -s 和 -ed 的拼写，下列哪些说法是正确的？（多选）",
            [
                "stop 变三单只加 s 成 stops，变过去式双写 p 成 stopped",
                "study 变三单成 studys，变过去式成 studied",
                "watch 变三单成 watches，变过去式只加 -ed 成 watched",
                "open 重音在第一个音节，变过去式 opened 和现在分词 opening 都不双写 n",
            ],
            [0, 2, 3],
            "第 1、3、4 句都对：三单不双写（stops），watch 三单加 -es 成 watches 而过去式直接加 -ed 成 watched，open 重音在前不双写。第 2 句错在 studys——study 是辅音字母加 y，三单应该是 studies（变 y 为 i 加 -es）。",
            hint="重点检查第二句里 studys 的 y 有没有变 i",
            avoid="看到 y 结尾的词先拆成“辅音+y”还是“元音+y”，再决定 ies/ied 还是 ys/yed。",
            key_point="-s/-ed 拼写规则综合判断", sec="ed-and-s", difficulty=2,
        ),
        q_text(
            "fillBlank",
            "填空：用括号内动词的正确形式填空（只填一个词）— My father ____ the news every night at seven. (watch)",
            "watches",
            "every night 表示每天晚上的习惯，主语 My father 是第三人称单数，用三单形式；watch 以 ch 结尾加 -es，写成 watches。如果句首换成 last night 才用过去式 watched。",
            hint="every night 用三单，watch 以 ch 结尾加什么？",
            avoid="watches 和 watched 只差在词尾，先看时间词 every night 还是 last night。",
            key_point="三单 watches 句中运用", template="My father ____ the news every night at seven.", sec="ed-and-s",
        ),
    ],
    transfer=[
        q_text(
            "fillBlank",
            "填空：用括号内动词的现在分词填空（只填一个词）— Look! She is ____ a cake in the kitchen. (make)",
            "making",
            "句前有 is，Look! 提示正在发生，用现在分词构成现在进行时。make 以不发音 e 结尾，去 e 加 -ing 成 making。对比：make 的三单是 makes，过去式却是 made。",
            hint="make 加 -ing 时先把不发音的 e 去掉",
            avoid="同一动词三种形式对照记：makes（三单）、making（现在分词）、made（过去式）。",
            key_point="make→making 句中运用", template="Look! She is ____ a cake in the kitchen.", sec="ed-and-s",
        ),
        q_text(
            "errorCorrection",
            "改错：下面句子有一处错误，请写出改正后的完整句子 — She maked a beautiful card for her mother yesterday.",
            ["She made a beautiful card for her mother yesterday.", "She made a beautiful card for her mother yesterday", "made"],
            "make 是不规则动词，过去式是 made，不能按普通规则在词尾加 -d 写成 maked。句中 yesterday 表示昨天，独立作谓语用过去式 made（不是现在分词 making）。",
            hint="make 的过去式是不规则变化，去掉 e 换成 -de",
            avoid="把 make 列进不规则清单背：make—made—made，不做加 -ed 的机械套用。",
            key_point="maked → made 纠错", sec="ed-and-s",
        ),
        q_text(
            "spelling",
            "拼写辨析：写出 run 的第三人称单数形式（注意不要和 running 混淆）",
            ["runs"],
            "run 的第三人称单数直接加 -s 成 runs，不双写 n。run 的几个形式对比记忆最清楚：三单 runs（不双写）、现在分词 running（双写 n）、过去式 ran（不规则）、过去分词 run。",
            hint="三单加 s 永远不双写，所以 runs 里只有一个 n",
            avoid="把 run—runs—ran—running 排成一行，看清只有 running 里有两个 n。",
            key_point="run 三单 runs 不双写", sec="ed-and-s",
        ),
        q_free(
            "选同一个动词 stop 或 watch，写两句英文形成对比（写完后对照自评）：第一句写每天的习惯（主语用 He/She，动词用三单 -s 形式），第二句写昨天发生的事（加 yesterday，动词用过去式 -ed 形式）。",
            "He watches TV on Sundays. He watched a movie yesterday.",
            [
                "两句主语相同且都是第三人称单数（He 或 She）",
                "第一句动词用了正确的三单形式（如 stops/watches），第二句用了正确的过去式（如 stopped/watched）",
                "第二句带有过去时间词（如 yesterday），且 stop 在两句中体现“三单不双写、过去式双写”",
            ],
            "这两句是检验 -s 与 -ed 区别的最佳练习：同一个主语 He/She，同一个动词，只因为时间从“日常”变成“昨天”，动词就从 stops/watches 变成 stopped/watched。写完特别检查 stop 有没有双写、watch 有没有漏 -es 里的 e。",
            hint="可以参考示例里 She stops... / She stopped... 的骨架换自己的细节",
            avoid="别在第一句用过去式、第二句又用三单，写完对着时间词再核对一遍。",
            key_point="三单与过去式同动词对比自评", sec="ed-and-s",
        ),
    ],
)

G14_SEC_6_7 = [G14_IRREGULAR, G14_ED_AND_S]
