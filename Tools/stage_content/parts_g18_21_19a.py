'第 19 关现在完成时（第 1–3 节）：have/has + 过去分词、already、yet。'
from .schema import make_section, q_choice, q_multi, q_tf, q_text, q_order, q_free

G19_SECTIONS_A = [
    make_section(
        "G19", "have/has + 过去分词", "have-has-done", "have/has + 过去分词：结果与现在的联系",
        order=1,
        objective="学完能正确用 have/has + 过去分词写出“过去发生、对现在有影响”的句子，并区分一般过去时与现在完成时。",
        explanation=(
            "现在完成时的公式是“have 或 has + 动词过去分词（done）”。I、you、we、they 用 have；he、she、it 和单数人名、单数事物用 has（三单变化只落在 have→has 上，has 后仍是过去分词）。"
            "特别注意：过去分词不等于过去式！go 的过去式是 went，过去分词是 gone，所以 He has went 是错的，必须写 He has gone。规则动词的过去分词大多和过去式一样加 -ed（如 finished、checked），不规则的要单独记（如 write→wrote→written，do→did→done）。"
            "核心用法一是“过去做了某事，结果影响到现在”：I have finished the report. 字面是我已经写完报告了，言下之意是“报告现在好了，可以给你了”。"
            "用法二是“从过去一直持续到现在”，常和 since/for 连用（后面两节细讲）。"
            "最重要的时间词红线：现在完成时强调“和现在有联系”，绝不能和 yesterday、two days ago、last week 这种已经彻底结束的过去时间连用！I have seen him yesterday 是错的，昨天见过了就写一般过去时 I saw him yesterday。"
        ),
        why="工作中说“报告已经好了”和“昨天写了报告”用的时态完全不同：混用过去分词（has went）或乱加 yesterday 会让客户误解交付状态。",
        scenarios=[
            "向上级汇报任务已经完成、文件已经发出，对方现在可以查看。",
            "说明某人去了某地还没回来或刚回来：He has gone to Beijing. / He has been to Beijing.（初识即可）。",
            "区分“昨天发了邮件”（I sent... yesterday）和“邮件已经发了”（I have sent...）。",
            "写邮件前检查三单主语用 has，复数或 I/you 用 have。",
        ],
        rules=[
            "结构是 have/has + 过去分词（done）：has 用于 he/she/it 和单数名词，其余用 have。",
            "过去分词不能写成过去式：went→gone、wrote→written、saw→seen、did→done、ate→eaten。",
            "强调过去动作对现在的结果或影响时用现在完成时，句中常用 already、just（刚刚）等。",
            "句中出现 yesterday、last night、...ago、last week 等明确结束的过去时间，改用一般过去时。",
        ],
        examples=[
            ("I have finished the report.", "我已经写完报告了（现在报告好了）。", "过去动作对现在的结果：主语 I 用 have，finish 过去分词 finished。"),
            ("She has gone to the meeting room.", "她去会议室了（现在不在这里）。", "三单 She 用 has；go 的过去分词是 gone，不是 went。"),
            ("We have sent the contract to the client.", "我们已经把合同发给客户了。", "规则动词 send→sent 这里用过去分词 sent。"),
            ("I saw him yesterday.", "我昨天见过他。", "有明确过去时间 yesterday，用一般过去时 saw，不用 have seen。"),
        ],
        contrasts=[
            ("He has went to lunch.", "He has gone to lunch.", "has 后要接过去分词 gone，went 是过去式。"),
            ("I have seen him yesterday.", "I saw him yesterday.", "yesterday 是明确结束的过去时间，现在完成时不能与它连用。"),
            ("She have already left.", "She has already left.", "主语 She 是第三人称单数，have 要变成 has。"),
        ],
        mistakes=[
            ("把过去分词写成过去式，如 has went / has saw", "没分清动词的过去式和过去分词两个不同形式", "背不规则变化表时按“原形—过去式—过去分词”三格一起记"),
            ("have/has 后加动词原形或 -ing，如 has finish", "漏掉了过去分词的变化", "看到 have/has 先问：后面的词是不是过去分词"),
            ("现在完成时句尾加 yesterday / ago", "把表示截止现在的时态硬塞进已结束的时间点", "看到 yesterday 就改用 did/saw/sent 等过去式"),
        ],
        summary="现在完成时 = have（非三单）/ has（三单）+ 过去分词（done，不是过去式）；表结果影响或持续到现在；有 yesterday 等死时间就用一般过去时。",
        review_tip="整理 10 个高频不规则动词的“过去式 vs 过去分词”小卡片（go/went/gone 等），每天抽查一遍。",
        prerequisite='前置知识：第 14 关动词五种形式（重点区分过去式与过去分词）、第 17 关一般过去时。',
        avoid_default="检查两点：主语是不是三单（决定 have/has），动词有没有写成过去分词。",
        practice=[
            q_choice(
                "他想表达“她已经把钥匙拿走了”，主语 She，动词 take 的过去分词是 taken，正确句子是？",
                ["She have taken the keys.", "She has took the keys.", "She has taken the keys.", "She has taking the keys."],
                2,
                "She 是三单用 has，take 的过去分词是 taken（took 是过去式）。A 的 have 未变 has，B 用了过去式 took，D 误用 -ing。",
                key_point="has + 过去分词 taken",
            ),
            q_choice(
                "同事问你报告准备好了吗，你回答 I have finished the report. 这句话强调的是？",
                ["我昨天写报告花了两小时", "报告现在写好了，可以用这个结果了", "我每周都写报告", "我明天准备去写报告"],
                1,
                "I have finished the report. 强调过去完成动作对现在的影响/结果——报告现在已经完成。A 的具体过去时长和过去过程不是这句话的重点。",
                key_point="现在完成时表现在的结果",
            ),
            q_choice(
                "下面哪个句子正确使用了 have/has 和过去分词？",
                ["They has done the homework.", "My father have wrote a letter.", "He has do the cleaning.", "The team has finished the test."],
                3,
                "The team（这个团队，单数概念）配 has，finish 的过去分词 finished，完全正确。A 的 They 应用 have；B 的 father 应用 has 且 wrote 应改 written；C 的 do 应改 done。",
                key_point="主谓一致与过去分词形式",
            ),
            q_text(
                "verbForm",
                "写出下列不规则动词的过去分词：go（提示：不是过去式 went，要填 has 后面那个形式）",
                "gone",
                "go 的三格变化是 go → went → gone。has gone 用于现在完成时；went 只能用于一般过去时。",
                key_point="不规则过去分词 go→gone",
                wrong={"went": "went 是过去式；has 后面要接过去分词 gone。"},
            ),
            q_text(
                "verbForm",
                "写出 write 的过去分词（用于 She has ____ 结构中）",
                "written",
                "write → wrote（过去式）→ written（过去分词），注意双写 t 再加 -en（w-r-i-t-t-e-n），不要漏掉中间的 t。",
                template="She has ____ a message to her boss.",
                key_point="不规则过去分词 write→written",
                wrong={"wrote": "wrote 是过去式，has 后要接 written。", "writen": "拼写漏了一个 t，正确拼写是 written。"},
            ),
            q_text(
                "tenseTransform",
                "时态转换：把时间词 yesterday 去掉，并将句子改为现在完成时，主语改为 She（写出完整句子）：I wrote the report yesterday.",
                "She has written the report.",
                "去掉明确过去时间 yesterday，主语换成三单 She 用 has，wrote（过去式）改成过去分词 written。不能保留 yesterday 或写成 has wrote。",
                key=True,
                key_point="一般过去时转现在完成时",
                wrong={"She has wrote the report": "wrote 是过去式，应改为过去分词 written。"},
            ),
            q_text(
                "sentenceTransform",
                "句子 I have seen that film. 要加上明确的过去时间 last Friday 表示“我上周五看过那部电影”。请改写成正确的一般过去时完整句子。",
                "I saw that film last Friday.",
                "加上 last Friday 后动作落在明确的过去时间点，必须用一般过去时，see 的过去式是 saw，同时去掉 have。",
                key_point="有 last Friday 用一般过去时",
                rules=[(r"\bhave\s+seen\b", "句中有 last Friday，不能保留 have seen，要改成一般过去时 saw。")],
            ),
            q_text(
                "errorCorrection",
                "改错（写出改正后的完整句子）：I have seen him yesterday.",
                "I saw him yesterday.",
                "现在完成时不能和 yesterday 连用。既然明确说是昨天见的，就用一般过去时 I saw him yesterday（去掉 have，seen 改 saw）。",
                key=True,
                key_point="现在完成时不与 yesterday 连用",
                wrong={"I have see him yesterday": "既用错了时间结构，see 也没有变成过去式 saw。"},
            ),
        ],
        transfer=[
            q_text(
                "errorCorrection",
                "改错（写出改正后的完整句子）：He has went to the bank an hour ago.",
                "He went to the bank an hour ago.",
                "句中有明确过去时间 an hour ago（一小时前），不能用现在完成时，改为一般过去时 He went to the bank an hour ago（go 的过去式 went 正好派上用场）。",
                key=True,
                key_point="ago 与一般过去时改错",
            ),
            q_text(
                "fillBlank",
                "填空（用括号内动词的现在完成时形式）：我已经把文件发给经理了。I ____ the file to my manager.（用 send 的适当形式，空格内写两个词）",
                "have sent",
                "主语 I 用 have，send 的过去分词是 sent（不是 sended），所以填 have sent。",
                template="I ____ the file to my manager.",
            ),
            q_choice(
                "客户说“订单有问题”，你检查后发现问题已经解决了，想发消息告诉客户“我们已经解决了这个问题”（不说具体时间），选哪句？",
                ["We solved the problem at 9 a.m. yesterday.", "We have solved this problem.", "We has solve this problem.", "We have solv this problem."],
                1,
                "强调问题现在已经解决的结果用现在完成时，We 配 have，solve 的过去分词是 solved。A 绑定昨天具体时间是另一层意思，C、D 形式错误。",
                key_point="迁移用现在完成时汇报结果",
            ),
            q_free(
                "用现在完成时写一句话告诉家人“我已经吃过晚饭了”，再用一般过去时加 yesterday 写一句“我昨天吃了很多面条”。注意 eat 的三格变化。",
                "I have eaten dinner. I ate a lot of noodles yesterday.",
                [
                    "第一句使用 have + eaten（不是 ate）且不带 yesterday",
                    "第二句使用一般过去时 ate 并带有 yesterday，且不带 have",
                    "两句主语一致，句子大小写和标点正确",
                ],
                "对照自评：eat 的过去式是 ate、过去分词是 eaten，检查两句有没有张冠李戴。",
            ),
        ],
    ),
    make_section(
        "G19", "already", "already", "already：已经（位置与肯否分工）",
        order=2,
        objective="学完能把 already 正确放在肯定句的 have/has 后、过去分词前，并把它改写成 not...yet 否定句。",
        explanation=(
            "already 意思是“已经”，最经典的用法是放在肯定句里，位置非常好记：夹在 have/has 和过去分词中间，也就是 have/has + already + 过去分词。"
            "比如 I have already checked the logs.（我已经查过日志了）——already 站在 have 和 checked 中间。"
            "千万别把 already 放在句首主语后（I already have checked 也能见到，但初学者先固定掌握最稳妥的标准位置）或者放在动词后。"
            "为什么它“多用于肯定句”？因为 already 是在确认一个已经完成的事实；当你想表达“还没有”时，就要换成 yet 的搭档 not...yet："
            "例如把 I have already finished lunch.（我已经吃过午饭了）改成否定“我还没吃午饭”，英语习惯说 I haven't finished lunch yet.，而不是 I haven't already finished lunch.（后者意思变成“我不是已经吃过午饭了吗/我没那么早吃”）。"
        ),
        why="发消息汇报进度时，把 already 放错位置或用它表达“还没有”，会直接颠倒工作进度是“做完了”还是“没做完”。",
        scenarios=[
            "同事催进度时，自信地回复“我已经发给你了”：I have already sent it to you.",
            "说明自己出发前已经检查过设备或文件。",
            "把“已经做完”的肯定句改写成“还没做完”的 not...yet 否定句。",
            "区分 I have already done it（肯定做完了）和 I haven't done it yet（还没做）。",
        ],
        rules=[
            "already 最常用在肯定句，标准位置是 have/has 之后、过去分词之前。",
            "表达“还没有”时不用 already 放 not 后面，改用 not...yet：haven't/hasn't + 过去分词 + yet。",
            "already 句改 not...yet 否定句口诀：already 下岗，have/has 后加 not，句末请出 yet。",
            "already 修饰的动词仍然用过去分词，不要受中文“已经”影响写成别的形态。",
        ],
        examples=[
            ("I have already finished my homework.", "我已经写完作业了。", "have 和 finished 之间插入 already。"),
            ("She has already booked the tickets.", "她已经订好票了。", "has + already + booked（book 的过去分词）。"),
            ("I haven't finished my homework yet.", "我还没写完作业。", "对应否定：haven't + finished + 句末 yet，去掉 already。"),
            ("They have already arrived at the airport.", "他们已经到了机场。", "arrive 的过去分词 arrived，位置在 already 后。"),
        ],
        contrasts=[
            ("I have checked already the logs.", "I have already checked the logs.", "already 放在 have 与过去分词之间，不要插在宾语中间拆开动词短语。"),
            ("I haven't already finished the report yet.", "I haven't finished the report yet.", "already 不和 haven't...yet 叠着用；表达“还没做完”用 not...yet，去掉 already，把 yet 放句末。"),
            ("He have already gone home.", "He has already gone home.", "主语 He 是三单，用 has already gone。"),
        ],
        mistakes=[
            ("把 already 塞在句末否定句里表达“还没有”", "混淆了 already（肯定已经）与 yet（否定还没有）的分工", "否定句想写“还没”，条件反射找 not...yet"),
            ("写 I have already went...", "注意力全放在 already 位置上，忘了后面接过去分词", "位置对了还要查第二个词：gone、done、seen"),
            ("漏掉 have/has 直接写 I already finished", "把一般过去时误当成了现在完成时，少了助动词 have/has", "写标准书面完成时一定带上 have 或 has"),
        ],
        summary="already = 已经，爱站肯定句中间（have/has + already + 过去分词）；否定“还没有”请换成 not...yet，且 yet 站句尾。",
        review_tip="拿 5 句自己写的 already 肯定句做“换装练习”，逐句改写成对应的 haven't/hasn't...yet 否定句。",
        prerequisite="前置知识：本关第 1 节 have/has + 过去分词结构。",
        avoid_default="默念位置口诀：have/has 后、过去分词前夹 already。",
        practice=[
            q_choice(
                "你想告诉队友“我已经回复那封邮件了”（already），最标准的位置是哪一句？",
                ["I already have been replied the email.", "I have already replied to the email.", "I have already replied to the email yesterday.", "I have replied to already the email."],
                1,
                "标准位置是 have + already + 过去分词 replied，后接 to the email（reply 是不及物动词，接对象要加 to）。A 误用被动，C 混入了现在完成时不能搭配的 yesterday，D 把 already 硬塞进介词短语里。",
                key_point="already 的标准位置",
            ),
            q_choice(
                "把肯定句 I have already packed my bag.（我已经收拾好包了）改成“我还没收拾好包”，正确的是？",
                ["I haven't packed my bag yet.", "I don't already pack my bag yet.", "I haven't already packed my bag yet.", "I am not packed my bag yet."],
                0,
                "肯定 already 对应否定 not...yet：have 改 haven't，去掉 already，句末加 yet。B 错用一般现在时 don't pack 且保留 already，C 把 already 和 yet 挤在一句，D 误用被动结构。",
                key_point="already 肯定句转 not...yet",
            ),
            q_choice(
                "主语是 My boss（三单），要表达“老板已经批准了这个计划”（approve），正确形式是？",
                ["My boss have already approved the plan.", "My boss has already approve the plan.", "My boss has already approved the plan.", "My boss is already approved the plan."],
                2,
                "三单用 has，already 夹在 has 与 approved 之间，approve 的过去分词是 approved。A 的 have 错，B 的 approve 没变成过去分词，D 误用了 is。",
                key_point="has + already + 过去分词",
            ),
            q_tf(
                "判断：在标准基础用法中，already 多用于肯定句，而“还没有”通常用 not...yet 表达。",
                True,
                "正确。already 表肯定的“已经”，否定句表达“还没有”用 haven't/hasn't + 过去分词 + yet。",
            ),
            q_text(
                "fillBlank",
                "填空（用 finish 的过去分词）：我们已经完成了第一阶段的测试。We have already ____ the test of the first stage.",
                "finished",
                "have already 后面必须接过去分词，finish 是规则动词，过去分词加 -ed 为 finished。",
                template="We have already ____ the test of the first stage.",
            ),
            q_text(
                "sentenceTransform",
                "把肯定句改成否定句（用 not...yet 写出完整句子）：She has already sent the invitation.",
                "She has not sent the invitation yet.",
                "has already sent 改否定时，has 后加 not（has not / hasn't），删去 already，句末加 yet，sent 保持过去分词不变。",
                key=True,
                key_point="sentenceTransform 肯转否 not...yet",
                wrong={"She has not already sent the invitation yet": "不要把 already 留在否定句中，直接去掉 already、句末放 yet。"},
            ),
            q_text(
                "errorCorrection",
                "改错（写出改正后的完整句子）：They has already bought the tickets.",
                "They have already bought the tickets.",
                "主语 They 是复数，助动词用 have 而不是 has；bought 是 buy 的正确过去分词，位置在 already 后。",
            ),
            q_order(
                "把词块排成一句：我已经把报告发给你了。",
                "I have already sent the report to you",
                "语序是主语 I + have + already + 过去分词 sent + 宾语 the report + 介词短语 to you。",
            ),
        ],
        transfer=[
            q_text(
                "sentenceTransform",
                "把肯定句改成否定句（用 not...yet 写出完整句子）：We have already updated the software.",
                "We have not updated the software yet.",
                "去掉 already，在 have 后加 not（have not / haven't），过去分词 updated 不动，句末加 yet。",
                key_point="迁移 already→not...yet",
            ),
            q_text(
                "translation",
                "用 already 翻译成英文：她已经把这个好消息告诉了妈妈。（提示：tell 的过去分词是 told）",
                ["She has already told her mother the good news", "She has already told her mum the good news", "She has already told the good news to her mother"],
                "She 用 has，already 放 has 和 told 之间，tell 的过去分词是 told（不是 telled）。",
                key=True,
                key_point="already 句型翻译",
            ),
            q_text(
                "fillBlank",
                "填空（补全助动词）：我的父母已经看过这部电影了。My parents ____ already seen this movie.",
                "have",
                "My parents 是复数主语，用 have，空格后 already seen 结构完整。不能填 has。",
                template="My parents ____ already seen this movie.",
            ),
            q_free(
                "想象同事以为你还没做两件事，你用英文纠正他，连续写两句“我已经……了”，都用 have/has already + 过去分词（比如倒垃圾、回消息）。",
                "I have already replied to his message. I have already taken out the rubbish.",
                [
                    "两句都是肯定句，且包含 have/has already + 过去分词",
                    "already 的位置都在助动词之后、过去分词之前",
                    "过去分词拼写正确（如 replied、taken）",
                ],
                "对照自评：检查 already 有没有夹在正确的位置，动词有没有用过去分词。",
            ),
        ],
    ),
    make_section(
        "G19", "yet", "yet", "yet：还没与已经（否定和疑问句尾）",
        order=3,
        objective="学完能在否定句中用 not...yet 表达“还没有”，在疑问句句末用 Have you...yet? 询问“你已经……了吗”。",
        explanation=(
            "yet 常翻译为“还、已经”，但它的岗位非常固定：主要站在句子的末尾，而且主要出现在两种句子里。"
            "第一种是否定句 not...yet，意思是“还没有”。结构是 have not（haven't）或 has not（hasn't）+ 过去分词 + yet，比如 I haven't finished the report yet.（我还没写完报告）。注意中文的“没”对应 haven't，不要只写 I not finish yet。"
            "第二种是一般疑问句，把 Have/Has 提到主语前，句末加 yet，意思是“你已经……了吗？”，比如 Have you finished the report yet?（你报告写完了吗？——潜台词是到了该写完的时间了）。"
            "对方回答“还没有”时，有一个超高频口语短句 Not yet.（还没有）。反过来，肯定句里想说“已经做完了”请用上一节的 already，一般不说 I have finished yet。"
            "位置对比记牢：already 爱站中间（have already done），yet 爱站队尾（haven't done yet / Have you done yet?）。"
        ),
        why="催别人交东西或回答别人催办时，not...yet（还没弄好）和 already（已经弄好）只差一个词但意思完全相反，位置错就会闹笑话。",
        scenarios=[
            "别人问进度时，礼貌说明“还没做完”：Sorry, I haven't finished it yet.",
            "用简短口语 Not yet. 回答“还没有”。",
            "询问同事是否已经把文件发出：Have you sent the file yet?。",
            "把“还没”改成“已经”：把句末 yet 换成句中 already，同时去掉 not。",
        ],
        rules=[
            "否定句用 have not / has not + 过去分词 + yet，yet 放在句末。",
            "一般疑问句用 Have / Has + 主语 + 过去分词 + yet?，yet 也放在句末问号前。",
            "回答 Have you...yet? 的“还没有”可以说 No, I haven't (done it yet). 或干脆 Not yet.。",
            "肯定句表达“已经”用 already 放句中，不要写成 I have done yet。",
        ],
        examples=[
            ("I haven't finished the report yet.", "我还没写完报告。", "haven't + finished + 句末 yet。"),
            ("Have you sent the email yet?", "你已经把邮件发了吗？", "句首 Have 提问，句末 yet 落在问号前。"),
            ("— Have you called the client yet? — Not yet.", "——你给客户打电话了吗？——还没打。", "Not yet. 是“还没有”的地道简短回答。"),
            ("He hasn't woken up yet.", "他还没醒。", "wake 的过去分词是 woken（he hasn't 的缩写 hasn't 别漏 has 的 s）。"),
        ],
        contrasts=[
            ("I didn't finish the report yet.", "I haven't finished the report yet.", "not...yet 配现在完成时 haven't/hasn't 表达“到现在还没完成”，不与一般过去时 didn't 搭配。"),
            ("Have you yet finished your lunch?", "Have you finished your lunch yet?", "基础用法中 yet 放在疑问句末尾，不塞在主语和过去分词中间。"),
            ("I have finished my work yet.", "I have finished my work already.", "肯定句表“已经”用 already，不用 yet 收尾。"),
        ],
        mistakes=[
            ("写 I haven't finished yet 时漏掉 have，写成 I not finished yet", "把中文“还没”直译成 not，忘了完成时必须有助动词 have", "先写 haven't / hasn't，再写过去分词，最后挂 yet"),
            ("疑问句漏掉主语或把 yet 放在句首，如 Yet you have finished?", "不清楚 yet 在疑问句中固定守句尾", "背熟句架 Have you + done + yet?"),
            ("把 not...yet 写成 not...already", "两个副词的语义阵营记反", "肯定 already、否疑 yet，成对记忆"),
        ],
        summary="yet 守句尾：否定句 haven't/hasn't + 过去分词 + yet（还没）；疑问句 Have/Has... + 过去分词 + yet?（……了吗）；“还没有”的短答就是 Not yet.。",
        review_tip="自己设计一问一答小对话：用 Have you...yet? 问三句，分别用 Yes, I have. 和 Not yet. 回答。",
        prerequisite="前置知识：本关第 1 节过去分词、第 2 节 already 的对比。",
        avoid_default="检查 have/has 是否在场，以及 yet 是否放在了句末。",
        practice=[
            q_choice(
                "你想说“我还没给房东转账”（transfer 转账），正确句子是？",
                ["I don't transfer yet.", "I haven't transferred yet.", "I haven't yet to transfer.", "I not have transferred yet."],
                1,
                "现在完成时的否定是 haven't + 过去分词 transferred + 句末 yet。A 用一般现在时且没动词变化，C 多了 to，D 词序完全混乱。",
                key_point="not...yet 否定结构",
            ),
            q_choice(
                "朋友问你“你已经吃过午饭了吗？”，用 yet 提问的正确英文是？",
                ["Did you eat lunch yet?", "Do you have lunch yet?", "Have you eaten lunch yet?", "Have you ate lunch yet?"],
                2,
                "现在完成时疑问句 Have you + 过去分词 eaten + yet?。D 用了过去式 ate；A、B 错用一般过去/现在时助动词。",
                key_point="Have you...yet? 疑问句",
            ),
            q_choice(
                "别人问 Have you finished the slides yet?，你还没做完，想用地道的简短回答，选哪句？",
                ["Yet not.", "Not yet.", "No, I already did.", "Yes, not yet."],
                1,
                "“还没有”的地道简短回答是 Not yet.（或 No, I haven't finished it yet.）。A 语序错，C 说“不，我已经做了”自相矛盾，D 的 Yes 和 not yet 冲突。",
                key_point="Not yet. 简短回答",
            ),
            q_multi(
                "（多选）下面哪两句话都能正确表达“她还没回复我的消息”？（reply→replied）",
                ["She hasn't replied to my message yet.", "She hasn't replied to my message already.", "She has not replied to my message yet.", "She didn't replies to my message yet."],
                [0, 2],
                "has not 和 hasn't 完全等价，句末配 yet，replied 是过去分词，所以 A 和 C 都正确。B 把 already 放在否定句末搭配错误；D 的 didn't 后不能加 replies。",
                key_point="hasn't 与 has not 等价",
            ),
            q_text(
                "fillBlank",
                "填空（补全句末词）：任务还没完成。We haven't finished the task ____.（只填一个词）",
                "yet",
                "否定句表达“还没有”在句末放 yet。这里不能填 already，因为 already 不放在 haven't 句的末尾。",
                template="We haven't finished the task ____.",
            ),
            q_text(
                "sentenceTransform",
                "把肯定句改成否定句（用 not...yet 写出完整句子）：He has paid the bill.",
                "He has not paid the bill yet.",
                "在 has 后加 not（has not / hasn't），过去分词 paid 不变，句末加 yet。意思从“他付过账了”变成“他还没付账”。",
                key=True,
                key_point="肯句转 not...yet 否定句",
            ),
            q_text(
                "sentenceTransform",
                "把陈述句 I have returned the library books.（我已经还了图书馆的书）改成一般疑问句，并在句末加上 yet 表示“你还书了吗？”。注意主语换成 you。",
                "Have you returned the library books yet?",
                "现在完成时疑问句把 Have 提到主语 you 前，returned 保持过去分词，句末加 yet。",
                key=True,
                key_point="疑问句 Have you...yet? 转换",
            ),
            q_text(
                "errorCorrection",
                "改错（写出改正后的完整句子）：She hasn't wrote back to me yet.",
                "She hasn't written back to me yet.",
                "hasn't 后必须接过去分词，wrote 是 write 的过去式，要改成过去分词 written。",
            ),
        ],
        transfer=[
            q_text(
                "sentenceTransform",
                "把句子 I have cleaned the kitchen. 改成“我还没打扫厨房”（写出完整英文否定句）。",
                "I have not cleaned the kitchen yet.",
                "have 后加 not，cleaned 保持过去分词，句末加 yet。若用缩写 I haven't cleaned the kitchen yet. 也正确。",
                key_point="否定句迁移未做家务场景",
            ),
            q_text(
                "translation",
                "用 Have...yet? 句型翻译：你找到你的护照了吗？（提示：find 的过去分词是 found）",
                ["Have you found your passport yet?"],
                "疑问句把 Have 放句首，主语 you，过去分词 found 后接宾语 your passport，句末问号前放 yet。",
                key=True,
                key_point="Have you...yet 翻译",
            ),
            q_choice(
                "同事问你“票订好了吗”，你查看手机后发现还没付款出票，最合适的书面英文回复是？",
                ["I have booked it already yet.", "I haven't booked it yet. I will do it now.", "I don't booked it yet.", "I am not book it yet."],
                1,
                "说明还没订好用 I haven't booked it yet.，再补一句马上办很得体。A 混用 already 和 yet，C、D 动词形式错误。",
                key_point="情境回复还没完成",
            ),
            q_free(
                "写一组两句对话：A 用 Have you...yet? 问 B 是否做完某件事；B 用含 haven't/hasn't...yet 的完整句子回答还没做。",
                "A: Have you sent the invoice yet? B: No, I haven't sent it yet.",
                [
                    "A 句以 Have 开头、yet 结尾，且动词用了过去分词（如 sent）",
                    "B 句正确使用了 haven't 或 hasn't + 过去分词，并在句末放 yet",
                    "问答内容指向同一件事，逻辑一致",
                ],
                "对照自评：检查问答双方动词形态是否一致，yet 是否都在句尾。",
            ),
        ],
    ),
]
