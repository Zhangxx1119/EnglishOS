#!/usr/bin/env python3
"""构建 EnglishOS 内置起步包 B01（六节核心课 + 综合任务 + 词卡 + 示范音频）。

用法：python3 Tools/build_b01_starter_pack.py [输出 zip 路径]
默认输出到 App/Resources/StarterPack.eospack，并打印内容统计。
"""
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from pack_builder import PackBuilder  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_OUT = ROOT / "App" / "Resources" / "StarterPack.eospack"

# ---------------------------------------------------------------------------
# 1. 28 个主题目录（PRD 5.2）；B01 为完整内置课，其余作为目录占位（未安装）
# ---------------------------------------------------------------------------

TOPICS = [
    ("B01", "L0", "第一次回应", ["听清请求", "请求重说", "表达需要", "确认改期", "说明进度", "解释原因"], "听任务、口头确认、写进展"),
    ("B02", "L0", "把声音和文字连起来", ["拼读姓名", "读字母组合", "区分相近音", "辨别数字", "听清日期", "拼写邮箱"], "从语音登记一条联络信息"),
    ("B03", "L0", "把词组成句", ["自我介绍", "说动作", "说位置", "说所属", "否定信息", "提出问题"], "向新同事介绍自己并问清分工"),
    ("B04", "L0", "短消息", ["看懂通知", "问地点", "提出时间", "表达忙碌", "请求帮助", "礼貌结束"], "改约并发简短消息"),
    ("B05", "L1", "生活安排", ["讲作息", "报时间", "谈频率", "询问路线", "表达喜好", "提出邀请"], "一起安排半天活动"),
    ("B06", "L1", "服务沟通", ["询问价格", "点餐", "确认数量", "询问尺寸", "提出更换", "核对账单"], "处理一份有误的订单"),
    ("B07", "L1", "团队协作", ["介绍角色", "说明职责", "请求文件", "确认收到", "询问位置", "说明缺少内容"], "完成一次文件交接"),
    ("B08", "L1", "现在与过去", ["说正在做", "说已做", "说没做", "说计划", "区分时间", "回答追问"], "进行简短站会汇报"),
    ("B09", "L2", "旅行出行", ["订房", "问交通", "确认班次", "报告延误", "改签", "说明遗失"], "调整因延误改变的行程"),
    ("B10", "L2", "描述经历", ["交代背景", "排序事件", "表达情绪", "补充原因", "说明结果", "询问经历"], "讲述并追问一次周末经历"),
    ("B11", "L2", "对齐需求", ["复述请求", "区分必须与可选", "确认范围", "询问截止时间", "澄清例外", "确认优先级"], "把口头要求整理成任务清单"),
    ("B12", "L2", "问题处理", ["描述异常", "确认发生时间", "询问步骤", "复现问题", "说明临时做法", "约定回访"], "完成一次问题受理"),
    ("B13", "L3", "叙述与转述", ["提取主旨", "区分观点", "引用他人", "补充背景", "表达不确定", "概括结论"], "把短访谈讲给第三人"),
    ("B14", "L3", "协商计划", ["比较时间", "说明冲突", "提出替代", "讨论条件", "确认负责人", "重述约定"], "重新安排一项共同计划"),
    ("B15", "L3", "技术进展", ["描述影响", "汇报已查内容", "区分现象与推断", "说明阻塞", "请求支持", "承诺更新"], "汇报故障并回答追问"),
    ("B16", "L3", "文档与邮件", ["扫读目录", "找关键限制", "拆解长句", "整理步骤", "写询问", "写摘要"], "读说明后向团队解释操作条件"),
    ("B17", "L4", "观点讨论", ["表明立场", "给证据", "举反例", "追问依据", "承认局限", "归纳共识"], "讨论一个有争议的日常话题"),
    ("B18", "L4", "会议协作", ["设定议程", "礼貌打断", "拉回主题", "邀请发言", "澄清歧义", "记录结论"], "主持一段跨团队讨论"),
    ("B19", "L4", "方案评审", ["交代约束", "解释原理", "比较成本", "表达风险", "回应反对", "提出建议"], "比较迁移方案并推荐一个"),
    ("B20", "L4", "复盘与改进", ["建立时间线", "量化影响", "说明因果", "区分责任与事实", "提出预防", "确认跟进"], "口头复盘并写行动项"),
    ("B21", "L5", "多来源阅读", ["比较口径", "判断证据", "识别假设", "查找矛盾", "整理引文", "综合摘要"], "基于两份材料撰写简报"),
    ("B22", "L5", "演讲与问答", ["设计开场", "解释图表", "自然过渡", "突出重点", "应对未知", "收束观点"], "做一次有问答的专题分享"),
    ("B23", "L5", "协商分歧", ["识别立场", "挖掘需求", "设置条件", "委婉拒绝", "交换让步", "明确承诺"], "协调资源冲突并写会后邮件"),
    ("B24", "L5", "专业写作", ["调整受众", "分层论证", "压缩冗句", "统一术语", "保留限定", "回应评审"], "向管理者和工程师分别解释同一提案"),
    ("B25", "L6", "语气与隐含意义", ["识别暗示", "判断保留意见", "辨别反讽", "处理模糊", "确认边界", "修复误解"], "解释同一句话在不同情境的含义"),
    ("B26", "L6", "多人快速讨论", ["区分说话人", "追踪指代", "恢复遗漏", "整合插话", "归纳分歧", "即时回应"], "为多人讨论总结共识和待决事项"),
    ("B27", "L6", "跨语体表达", ["口语转书面", "专业转通俗", "正式转自然", "精简论证", "保持立场", "保留微妙语气"], "为三类听众改写同一段材料"),
    ("B28", "L6", "综合项目", ["确定问题", "整理来源", "准备报告", "应答质疑", "修正结论", "形成成稿"], "完成一次研究、演讲、答辩和书面总结"),
]

# ---------------------------------------------------------------------------
# 2. B01 六节课 + 综合任务的教学信息
# ---------------------------------------------------------------------------

B01_LESSONS = [
    {
        "id": "B01-01", "seq": 1, "title": "听清请求", "goal": "听出动作和对象，答应现在查",
        "objective": "Can you check the file? → Sure. I'll check it now.", "minutes": 5,
        "primaryAbility": "listening", "prereq": ["check", "file"],
        "nextHint": "先试一次只听，不用先看原文。",
        "explanation": "听请求时先抓两样东西：动作（check 还是 send）和对象（file 还是 link）。句首 Can you… 是在请你做事。",
        "examTip": "先听清 check 和 file，再判断对方要你做什么。",
        "teaching": [
            ("Can you check the file?", "你能检查一下这个文件吗？", "check = 检查；先听动作和对象。"),
            ("Can you send the file?", "你能把文件发一下吗？", "对比 check（检查）和 send（发送）。"),
            ("Sure. I'll check it now.", "好的，我现在就查。", "答应对方，并说明现在就做。"),
        ],
    },
    {
        "id": "B01-02", "seq": 2, "title": "请求重说", "goal": "没听清时主动要求重说",
        "objective": "Let's meet downstairs. → Sorry, could you say that again?", "minutes": 5,
        "primaryAbility": "listening", "prereq": ["meet", "downstairs", "say", "again"],
        "nextHint": "这次换一句没听清的话，先开口请对方重说。",
        "explanation": "听不清时先确认关键词，比如 meet、downstairs。Could you say that again? 是最稳妥的澄清说法。",
        "examTip": "upstairs 是楼上，downstairs 是楼下；请求对方再说一遍要说完整。",
        "teaching": [
            ("Let's meet downstairs.", "我们在楼下见。", "downstairs 是楼下；听不清时别猜。"),
            ("Sorry, could you say that again?", "抱歉，你能再说一遍吗？", "礼貌地请对方重复。"),
            ("Let's meet at four.", "我们四点见。", "at four 是时间。"),
        ],
    },
    {
        "id": "B01-03", "seq": 3, "title": "表达需要", "goal": "表达自己还需要时间",
        "objective": "Do you need help? → Yes, I need more time.", "minutes": 5,
        "primaryAbility": "listening", "prereq": ["need", "help", "time"],
        "nextHint": "上次你能说出需要，这次直接告诉对方还需要时间。",
        "explanation": "Do you need help? 是对方主动帮你。需要时间就直接说 I need more time.，不用勉强说 I'm fine.",
        "examTip": "接受帮助与还需要时间可以同时成立：Yes, I need more time.",
        "teaching": [
            ("Do you need help?", "你需要帮忙吗？", "对方在问你是否需要帮助。"),
            ("Yes, I need more time.", "是的，我还需要一点时间。", "需要时间就直说。"),
            ("No, thanks. I'm fine.", "不用了，谢谢。我没事。", "不需要帮助时这样回答。"),
        ],
    },
    {
        "id": "B01-04", "seq": 4, "title": "确认改期", "goal": "听出时间变化，换新时间确认",
        "objective": "Can we move the meeting from two to three? → Three o'clock, right?", "minutes": 5,
        "primaryAbility": "listening", "prereq": ["meeting", "move", "two", "three", "time"],
        "nextHint": "这句里有旧时间和新时间，先听 to 后面的词。",
        "explanation": "听到改期时，新时间常在 to / at / now 后面；not seven 和 instead of five 后面跟的是被否定的旧时间。先听句尾，再把整句听一遍。",
        "examTip": "新题里两个数字都会出现。听到 was at nine. Now it's at ten. 时，新时间是 ten。",
        "teaching": [
            ("Can we move the meeting from two to three?", "我们能把会议从两点改到三点吗？", "from two 是旧时间，to three 是新时间；先听句尾。"),
            ("Let's meet at four instead of five.", "我们四点见吧，别五点。", "instead of 后面是被替换掉的旧时间。"),
            ("Dinner is at six now, not seven.", "晚餐现在改到六点，不是七点。", "not seven 否定了旧时间。"),
        ],
    },
    {
        "id": "B01-05", "seq": 5, "title": "说明进度", "goal": "说明还没修好，正在测试",
        "objective": "Is it ready? → Not yet. I'm testing it.", "minutes": 5,
        "primaryAbility": "listening", "prereq": ["ready", "test", "now"],
        "nextHint": "上次你能看懂这句话，今天先关掉字幕试一次。",
        "explanation": "Not yet. 表示还没完成；I'm testing it. 表示正在做。被问到 Have you fixed it yet? 时，不要用 I fixed it.，那表示已经修好了。",
        "examTip": "先判断完成状态（Not yet.），再补一句正在做什么（I'm checking it.）。",
        "teaching": [
            ("Is it ready?", "准备好了吗？", "ready 准备好了。"),
            ("Not yet. I'm testing it.", "还没有，我正在测试。", "Not yet 还没有；I'm + 动词 ing 表示正在做。"),
            ("I test it every day.", "我每天都测试它。", "every day 是习惯，不是正在做。"),
        ],
    },
    {
        "id": "B01-06", "seq": 6, "title": "解释原因", "goal": "给出原因和下一步行动",
        "objective": "Why can't you open it? → The link is broken. I'll ask for a new one.", "minutes": 5,
        "primaryAbility": "listening", "prereq": ["link", "broken", "ask", "new"],
        "nextHint": "先说原因，再给下一步行动。",
        "explanation": "解释原因用 The link is broken. / The link doesn't work.；给出下一步用 I'll ask for a new one.，one 指代前面的 link。",
        "examTip": "先说原因，再说下一步行动，两件事都要有。",
        "teaching": [
            ("Why can't you open it?", "你为什么打不开它？", "Why can't… 在问原因。"),
            ("The link is broken. I'll ask for a new one.", "链接坏了。我去要一个新的。", "先说原因，再说下一步。"),
            ("The file is too big.", "文件太大了。", "too big 太大了，也是一种原因。"),
        ],
    },
    {
        "id": "B01-X", "seq": 7, "title": "听清任务并跟进", "goal": "听任务、口头确认、写进展",
        "objective": "Could you check the link before three?", "minutes": 10,
        "primaryAbility": "listening", "prereq": ["check", "link", "before", "three"],
        "nextHint": "按听、说、读、写四步完成一次完整沟通，每一步单独记录。",
        "explanation": "综合任务把听、说、读、写拆成四个独立检查：漏听时间只补时间练习，保留其他已通过的结果。",
        "examTip": "每一步只检查本步目标，前一步的错误不会影响整组评估。",
        "teaching": [],
        "kind": "comprehensive",
    },
]

# ---------------------------------------------------------------------------
# 3. 附加例句（词卡引用，带音频）
# ---------------------------------------------------------------------------

EXTRA_EXAMPLES = [
    ("s.ex.check_logs", "I'm checking the logs now.", "我正在查看日志。", "B01-05"),
    ("s.ex.letme", "Let me check it now.", "我现在就查。", "B01-01"),
    ("s.ex.progress", "I'll give you a progress update this afternoon.", "我今天下午会给你更新进展。", "B01-05"),
    ("s.ex.tomorrow", "I need it by tomorrow.", "我明天前需要。", "B01-05"),
    ("s.ex.model_progress", "I'll give you an update this afternoon.", "我今天下午会给你更新进度。", "B01-05"),
    ("s.ex.model_fix", "Not yet. I'm checking it.", "还没有，我正在查。", "B01-05"),
    ("s.ex.model_link", "The link is broken. I'll ask for a new one.", "链接坏了。我去要一个新的。", "B01-06"),
    ("s.ex.model_mia", "Hi Mia, the link isn't working. Could you send me a new one?", "嗨 Mia，链接打不开。你能发我一个新的吗？", "B01-X"),
    ("s.ex.three_oclock", "Three o'clock, right?", "三点，对吗？", "B01-04"),
    ("s.ex.model_b01_01", "Sure. I'll check it now.", "好的，我现在就查。", "B01-01"),
    ("s.ex.model_b01_02", "Sorry, could you say that again?", "抱歉，你能再说一遍吗？", "B01-02"),
    ("s.ex.model_b01_03", "Yes, I need more time.", "是的，我还需要一点时间。", "B01-03"),
    ("s.ex.model_b01_x_speak", "Sure, I'll check it before three.", "好的，我会在三点前检查。", "B01-X"),
]


def add_listening(b, qid, lesson, kp, fam, seq, stem, prompt_zh, audio_text, audio_zh, options, correct,
                  feedback, explanation, success=None, voice="Samantha"):
    sid = "s." + qid
    audio_id = b.sentence(sid, audio_text, audio_zh, lesson, "check_audio", voice=voice)
    payload = {
        "promptZh": prompt_zh,
        "audioId": audio_id,
        "audioText": audio_text,
        "audioZh": audio_zh,
        "voice": voice,
        "options": [{"text": o} for o in options],
        "correctIndices": correct,
        "optionFeedback": feedback,
        "explanationZh": explanation,
        "successZh": success,
    }
    b.content["questions"].append({
        "id": qid, "lessonId": lesson, "knowledgePointId": kp, "ability": "listening", "kind": "listening_choice",
        "difficulty": "basic", "seq": seq, "sourceFamily": fam, "variantRole": "check", "status": "published",
        "stem": stem, "payload": payload, "rubricVersion": "r1",
    })


def add_reading(b, qid, lesson, kp, fam, seq, stem, prompt_zh, passage_en, passage_zh, options, correct,
                feedback, explanation, success, point_labels=None):
    payload = {
        "promptZh": prompt_zh,
        "passageEn": passage_en,
        "passageZh": passage_zh,
        "options": [{"text": o} for o in options],
        "correctIndices": correct,
        "optionFeedback": feedback,
        "explanationZh": explanation,
        "successZh": success,
        "readingPointLabels": point_labels,
    }
    b.content["questions"].append({
        "id": qid, "lessonId": lesson, "knowledgePointId": kp, "ability": "reading", "kind": "reading_choice",
        "difficulty": "basic", "seq": seq, "sourceFamily": fam, "variantRole": "check", "status": "published",
        "stem": stem, "payload": payload, "rubricVersion": "r1",
    })


def add_speaking(b, qid, lesson, kp, fam, seq, stem, prompt_zh, prompt_audio, model, accepted, board,
                 sentence_start, points, hints, explanation, success, sentence_start_feedback=None,
                 board_link_word=None, feedback_detail=None):
    payload = {
        "promptZh": prompt_zh,
        "modelAnswer": model,
        "acceptedAnswers": accepted,
        "sentenceStart": sentence_start,
        "points": points,
        "hints": hints,
        "explanationZh": explanation,
        "successZh": success,
        "feedbackDetailZh": feedback_detail,
        "boardLinkWord": board_link_word,
        "board": [],
    }
    if prompt_audio:
        text, zh = prompt_audio
        sid = "s." + qid + ".prompt"
        payload["audioId"] = b.sentence(sid, text, zh, lesson, "check_audio")
        payload["audioText"] = text
        payload["audioZh"] = zh
    for i, (en, zh, wid) in enumerate(board):
        bid = "s." + qid + f".board.{i + 1}"
        aid = b.sentence(bid, en, zh, lesson, "board")
        payload["board"].append({"en": en, "zh": zh, "audioId": aid, "wordId": wid})
    b.content["questions"].append({
        "id": qid, "lessonId": lesson, "knowledgePointId": kp, "ability": "speaking", "kind": "speaking_response",
        "difficulty": "basic", "seq": seq, "sourceFamily": fam, "variantRole": "check", "status": "published",
        "stem": stem, "payload": payload, "rubricVersion": "r1",
    })
    for i, a in enumerate(accepted):
        b.content["answerVariants"].append({"id": f"av.{qid}.{i + 1}", "questionId": qid, "text": a, "note": "可接受变体"})


def add_writing(b, qid, lesson, kp, fam, seq, stem, task_zh, model, accepted, sentence_start, points, hints,
                explanation, success, feedback_title=None, feedback_note=None, feedback_detail=None):
    payload = {
        "taskZh": task_zh,
        "promptZh": task_zh,
        "modelAnswer": model,
        "acceptedAnswers": accepted,
        "sentenceStart": sentence_start,
        "points": points,
        "hints": hints,
        "explanationZh": explanation,
        "successZh": success,
        "feedbackTitleZh": feedback_title,
        "feedbackNoteZh": feedback_note,
        "feedbackDetailZh": feedback_detail,
    }
    b.content["questions"].append({
        "id": qid, "lessonId": lesson, "knowledgePointId": kp, "ability": "writing", "kind": "writing_prompt",
        "difficulty": "basic", "seq": seq, "sourceFamily": fam, "variantRole": "check", "status": "published",
        "stem": stem, "payload": payload, "rubricVersion": "r1",
    })
    for i, a in enumerate(accepted):
        b.content["answerVariants"].append({"id": f"av.{qid}.{i + 1}", "questionId": qid, "text": a, "note": "可接受变体"})


def pt(pid, label, anyof, kind, hint=None, required=True, trap=False):
    d = {"id": pid, "label": label, "anyOf": anyof, "kind": kind, "required": required}
    if hint:
        d["hintZh"] = hint
    if trap:
        d["trap"] = True
    return d


# ---------------------------------------------------------------------------
# 4. 构建
# ---------------------------------------------------------------------------


def build(out_zip: Path):
    b = PackBuilder(
        pack_id="B01", version="1.0.0",
        title="B01 第一次回应 · 内置起步包",
        summary="L0 第一次回应：六节核心课与一个综合任务，含教学、检查、词卡与示范音频。",
        license_text="自编教学文本与题库；示例音频由 macOS 系统英语语音合成，仅用于学习示范。",
        attribution="EnglishOS 课程组 · 依据 EnglishOS PRD v1.0 第 5 章样张与第 18 章综合任务编写",
        released_at="2026-12-19", content_version_id="cv.B01.1.0.0",
        out_dir="/tmp/englishos-starter-pack",
    )

    b.content["sources"].append({
        "id": "src.englishos.b01", "title": "EnglishOS B01 自编课程、题组与示范音频",
        "organization": "EnglishOS 课程组", "url": "",
        "license": "自编内容随应用分发；语音由 Apple 系统 TTS（say）离线生成",
        "attribution": "EnglishOS 课程组", "notes": "样课 B01-04 依据 PRD 5.5；B01-05 课堂依据 PRD 9.3。",
    })

    # --- 28 个主题目录 ---
    for idx, (cid, stage, title, goals, comp) in enumerate(TOPICS):
        installed = cid == "B01"
        summary = "听清常用请求，作简短回应" if cid == "B01" else f"六个核心目标 + 综合任务：{comp}"
        b.content["courses"].append({
            "id": cid, "stage": stage, "seq": idx + 1, "title": title, "summary": summary,
            "installed": installed, "kind": "core",
        })

    # --- lessons ---
    for lesson in B01_LESSONS:
        is_b01 = lesson["id"].startswith("B01-")
        teaching_records = []
        if is_b01 and lesson["id"] != "B01-X":
            for ti, (en, zh, note) in enumerate(lesson["teaching"]):
                sid = f"s.{lesson['id']}.t{ti + 1}"
                aid = b.sentence(sid, en, zh, lesson["id"], "teaching")
                teaching_records.append({
                    "id": f"teach.{lesson['id']}.{ti + 1}", "en": en, "zh": zh, "note": note,
                    "audioId": aid, "voice": "Samantha",
                })
        b.content["lessons"].append({
            "id": lesson["id"], "courseId": "B01", "seq": lesson["seq"], "title": lesson["title"],
            "goal": lesson["goal"], "objective": lesson["objective"], "minutes": lesson["minutes"],
            "kind": lesson.get("kind", "lesson"), "primaryAbility": lesson["primaryAbility"],
            "prereq": lesson["prereq"], "teaching": teaching_records, "explanation": lesson["explanation"],
            "examTip": lesson["examTip"], "nextHint": lesson["nextHint"], "installed": True,
        })

    for cid, stage, title, goals, comp in TOPICS:
        if cid == "B01":
            continue
        for gi, goal in enumerate(goals):
            lid = f"{cid}-{gi + 1:02d}"
            b.content["lessons"].append({
                "id": lid, "courseId": cid, "seq": gi + 1, "title": goal, "goal": goal, "objective": "",
                "minutes": 5, "kind": "lesson", "primaryAbility": "listening", "prereq": [], "teaching": [],
                "explanation": "", "examTip": "", "nextHint": "", "installed": False,
            })
        b.content["lessons"].append({
            "id": f"{cid}-X", "courseId": cid, "seq": 7, "title": comp, "goal": comp, "objective": "",
            "minutes": 10, "kind": "comprehensive", "primaryAbility": "listening", "prereq": [], "teaching": [],
            "explanation": "", "examTip": "", "nextHint": "", "installed": False,
        })

    # --- 知识点 ---
    KPS = [
        ("kp.b01_01.listening", "B01-01", "listening", "听清「要我做什么」"),
        ("kp.b01_01.speaking", "B01-01", "speaking", "答应现在就查"),
        ("kp.b01_01.reading", "B01-01", "reading", "看懂文字里的请求"),
        ("kp.b01_01.writing", "B01-01", "writing", "写一句答应的话"),
        ("kp.b01_02.listening", "B01-02", "listening", "听清见面的地点"),
        ("kp.b01_02.speaking", "B01-02", "speaking", "请对方再说一遍"),
        ("kp.b01_02.reading", "B01-02", "reading", "从消息里找地点"),
        ("kp.b01_02.writing", "B01-02", "writing", "写出请求重说的句子"),
        ("kp.b01_03.listening", "B01-03", "listening", "听出对方在问需不需要帮助"),
        ("kp.b01_03.speaking", "B01-03", "speaking", "表达还需要时间"),
        ("kp.b01_03.reading", "B01-03", "reading", "读懂对方的提议"),
        ("kp.b01_03.writing", "B01-03", "writing", "写下需要更多时间"),
        ("kp.b01_04.listening", "B01-04", "listening", "听出改期后的新时间"),
        ("kp.b01_04.speaking", "B01-04", "speaking", "用确认语气复述新时间"),
        ("kp.b01_04.reading", "B01-04", "reading", "读懂改期通知"),
        ("kp.b01_04.writing", "B01-04", "writing", "写一句确认新时间的消息"),
        ("kp.b01_05.listening", "B01-05", "listening", "听出事情是否已经完成"),
        ("kp.b01_05.speaking", "B01-05", "speaking", "说明还没完成、正在查"),
        ("kp.b01_05.reading", "B01-05", "reading", "读懂询问进度的消息"),
        ("kp.b01_05.writing", "B01-05", "writing", "写一条进展消息"),
        ("kp.b01_06.listening", "B01-06", "listening", "听出打不开的原因"),
        ("kp.b01_06.speaking", "B01-06", "speaking", "说明原因和下一步行动"),
        ("kp.b01_06.reading", "B01-06", "reading", "读懂问题说明里的行动"),
        ("kp.b01_06.writing", "B01-06", "writing", "写下原因和下一步"),
        ("kp.b01_x.listening", "B01-X", "listening", "听清任务里的动作、对象和时间"),
        ("kp.b01_x.speaking", "B01-X", "speaking", "口头确认能在三点前检查"),
        ("kp.b01_x.reading", "B01-X", "reading", "读懂条件里的求助对象"),
        ("kp.b01_x.writing", "B01-X", "writing", "给 Mia 写消息要新链接"),
    ]
    for kp_id, lesson_id, ability, title in KPS:
        b.content["knowledgePoints"].append({
            "id": kp_id, "lessonId": lesson_id, "ability": ability, "title": title,
            "difficulty": "basic", "kind": "intent", "targetId": None,
        })

    # --- 词卡例句 ---
    for sid, en, zh, lesson in EXTRA_EXAMPLES:
        b.sentence(sid, en, zh, lesson, "example")

    # ======================= B01-01 =======================
    L = "B01-01"
    add_listening(b, "q.b01_01.l1", L, "kp.b01_01.listening", "fam.b01_01.l1", 1,
                  "听清同事要你做什么", "听一句话，选出最接近的意思。",
                  "Can you check the link?", "你能检查一下链接吗？",
                  ["你能检查一下链接吗？", "你能把链接发给我吗？", "你能打开这个文件吗？"], [0],
                  ["", "你听到的是 check（检查），不是 send（发送）。", "对象是 link（链接），不是 file（文件）。"],
                  "check 检查、link 链接。先听 Can you 后面的动作词。", "听对了：检查链接。")
    add_listening(b, "q.b01_01.l2", L, "kp.b01_01.listening", "fam.b01_01.l2", 2,
                  "听清今天的请求", "听一句话，选出最接近的意思。",
                  "Can you send the report today?", "你今天能把报告发过来吗？",
                  ["你今天能把报告发过来吗？", "你今天能检查一下报告吗？", "报告今天能写完吗？"], [0],
                  ["", "send 是发送，不是 check（检查）。", "Can you send… 是在请你发报告，不是问报告写完没有。"],
                  "send the report 发报告；today 今天。", "听对了：今天把报告发过来。")
    add_listening(b, "q.b01_01.l3", L, "kp.b01_01.listening", "fam.b01_01.l3", 3,
                  "听清午饭前的安排", "听一句话，选出最接近的意思。",
                  "Can you call the client before lunch?", "午饭前你能给客户打个电话吗？",
                  ["午饭前能给客户打个电话吗？", "午饭前能和客户见面吗？", "客户午饭前会打电话来吗？"], [0],
                  ["", "call the client 是给客户打电话，不是见面。", "是请你打电话给客户，不是客户打来。"],
                  "call 打电话；before lunch 午饭前。", "听对了：午饭前给客户打电话。")

    agree_check_now = [
        pt("agree", "答应对方", [r"\b(sure|okay|ok|yes|no problem|of course|got it|i'?ll|i will|let me)\b"], "commitment",
           hint="先答应对方，比如 Sure. 或 I'll…"),
        pt("action", "说明检查这个动作", [r"\bcheck\b", r"\bchecks\b", r"\bchecking\b", r"\blook at\b", r"\btake a look\b", r"\breview\b"], "action",
           hint="说出要做的动作：check。"),
        pt("now", "说明现在就做", [r"\bnow\b", r"\bright away\b", r"\bright now\b", r"\bat once\b", r"\bimmediately\b", r"\bin a minute\b"], "time",
           hint="别忘了说明现在就做：now。"),
        pt("trap_later", "把时间推到了以后", [r"\blater\b", r"\btomorrow\b", r"\bnext week\b", r"\btonight\b"], "time",
           hint="对方希望你尽快查，别把时间推到 later 或 tomorrow。", required=False, trap=True),
    ]
    add_speaking(b, "q.b01_01.sp", L, "kp.b01_01.speaking", "fam.b01_01.sp", 1,
                 "答应现在就查", "同事请你帮忙。告诉对方你现在就查。",
                 ("Can you check the file?", "你能检查一下这个文件吗？"),
                 "Sure. I'll check it now.",
                 ["Sure, I'll check it now.", "Okay, I'll check the file now.", "Let me check it now."],
                 [("Sure. I'll check it now.", "好的，我现在就查。", "check"),
                  ("Let me check it now.", "我现在就查。", "check")],
                 "Sure, I'll…", agree_check_now,
                 ["再听一次，注意 Can you 后面的动作词。", "中文提示：答应对方，现在就检查。", "句首：Sure, I'll…"],
                 "先答应，再说动作和时间：Sure, I'll check it now.",
                 "答应得清楚：现在就去查。")
    add_reading(b, "q.b01_01.rd", L, "kp.b01_01.reading", "fam.b01_01.rd", 1,
                "消息要求你做什么？", "读这条消息，回答下面问题。",
                "Can you check the file before noon? It's in the shared folder.",
                "你能在中午前检查一下这个文件吗？它在共享文件夹里。",
                ["中午前检查共享文件夹里的文件", "下午把文件放进共享文件夹", "中午前把文件发出去"], [0],
                ["", "before noon 是中午前，不是下午；消息是请你检查，不是把文件放进文件夹。", "消息没有说要发送文件，check 是检查。"],
                "before noon 中午前、check 检查、shared folder 共享文件夹。",
                "读懂了：中午前检查共享文件夹里的文件。")
    add_writing(b, "q.b01_01.wr", L, "kp.b01_01.writing", "fam.b01_01.wr", 1,
                "写一句答应的话", "同事请你检查文件。写一句回复，答应现在就检查。",
                "Sure, I'll check the file now.", ["Sure, I'll check the file now.", "Okay, I'll check the file now.", "Let me check the file now."],
                "Sure, I'll…", agree_check_now,
                ["先答应对方，再说明现在就做。", "中文提示：好的，我现在就检查文件。", "句首：Sure, I'll…"],
                "答应 + 动作 + 时间，一句话就够了：Sure, I'll check the file now.",
                "回复清楚，答应得也很自然。")

    # ======================= B01-02 =======================
    L = "B01-02"
    add_listening(b, "q.b01_02.l1", L, "kp.b01_02.listening", "fam.b01_02.l1", 1,
                  "听清见面的地点", "听一句话，选出最接近的意思。",
                  "Let's meet upstairs.", "我们在楼上见吧。",
                  ["我们在楼上见吧。", "我们在楼下见吧。", "我们去外面见吧。"], [0],
                  ["", "upstairs 是楼上，downstairs 才是楼下。", "消息没有说外面，地点是 upstairs 楼上。"],
                  "upstairs 楼上、downstairs 楼下。", "听对了：楼上见。")
    add_listening(b, "q.b01_02.l2", L, "kp.b01_02.listening", "fam.b01_02.l2", 2,
                  "听清对方的邀请", "听一句话，选出最接近的意思。",
                  "Let's have lunch together.", "我们一起吃午饭吧。",
                  ["我们一起吃午饭吧。", "我们一起吃晚饭吧。", "我们一起买午饭吧。"], [0],
                  ["", "lunch 是午饭，dinner 才是晚饭。", "have lunch 是吃午饭，不是买午饭。"],
                  "have lunch 吃午饭；together 一起。", "听对了：一起吃午饭。")
    add_listening(b, "q.b01_02.l3", L, "kp.b01_02.listening", "fam.b01_02.l3", 3,
                  "听清会议地点", "听一句话，选出最接近的意思。",
                  "The meeting is in Room 3.", "会议在三号房间。",
                  ["会议在三号房间。", "会议在三点开始。", "会议要开三小时。"], [0],
                  ["", "Room 3 是三号房间，不是 three o'clock 三点。", "消息说的是地点 Room 3，不是时长。"],
                  "Room 3 三号房间；in 表示地点。", "听对了：会议在三号房间。")
    repeat_points = [
        pt("repeat", "请对方再说一遍", [r"\b(say|repeat)\b.*\bagain\b", r"\bagain\b.*\b(say|repeat)\b", r"\bpardon\b", r"\bcome again\b", r"\brepeat that\b"], "action",
           hint="请对方再说一遍，比如 Sorry, could you say that again?"),
        pt("polite", "用礼貌语气开头", [r"\bsorry\b", r"\bpardon\b", r"\bcould you\b", r"\bcan you\b", r"\bwould you\b", r"\bexcuse me\b"], "polite",
           hint="加上 Sorry 或 Could you 会更自然。", required=False),
    ]
    add_speaking(b, "q.b01_02.sp", L, "kp.b01_02.speaking", "fam.b01_02.sp", 1,
                 "请对方再说一遍", "同事说了一句话，但你没听清。请对方再说一遍。",
                 ("Let's meet downstairs.", "我们在楼下见。"),
                 "Sorry, could you say that again?",
                 ["Sorry, could you say that again?", "Sorry, could you repeat that?", "Sorry, can you say that again?", "Pardon?"],
                 [("Sorry, could you say that again?", "抱歉，你能再说一遍吗？", "say"),
                  ("Sorry, could you repeat that?", "抱歉，你能重复一遍吗？", "again")],
                 "Sorry, could you…", repeat_points,
                 ["没听清时不用猜，直接请对方再说一遍。", "中文提示：抱歉，你能再说一遍吗？", "句首：Sorry, could you…"],
                 "Could you say that again? 是礼貌的澄清请求，比只说 What? 更自然。",
                 "礼貌地请对方再说了一遍。")
    add_reading(b, "q.b01_02.rd", L, "kp.b01_02.reading", "fam.b01_02.rd", 1,
                "你们在哪里见？", "读这条消息，回答下面问题。",
                "Let's meet downstairs at 4. If you can't find me, call me.",
                "我们四点楼下见。找不到我就给我打电话。",
                ["楼下", "四楼", "会议室"], [0],
                ["", "four 是四点，不是四楼；downstairs 才是地点。", "消息里没有提到会议室。"],
                "downstairs 是楼下。at 4 是时间，不要把它当成楼层。",
                "读懂了：在楼下见。")
    add_writing(b, "q.b01_02.wr", L, "kp.b01_02.writing", "fam.b01_02.wr", 1,
                "写一句请求重说", "没听清同事的话，写一句请对方再说一遍。",
                "Sorry, could you say that again?", ["Sorry, could you say that again?", "Sorry, could you repeat that?", "Sorry, can you say that again?"],
                "Sorry, could you…", repeat_points,
                ["礼貌开头 + 请对方重复。", "中文提示：抱歉，你能再说一遍吗？", "句首：Sorry, could you…"],
                "Sorry 开头是礼貌，could you say that again 是请求对方重复。",
                "写得很自然，对方一看就懂。")

    # ======================= B01-03 =======================
    L = "B01-03"
    add_listening(b, "q.b01_03.l1", L, "kp.b01_03.listening", "fam.b01_03.l1", 1,
                  "听清对方在问什么", "听一句话，选出最接近的意思。",
                  "Do you need more time?", "你还需要时间吗？",
                  ["你还需要更多时间吗？", "你现在有时间吗？", "你需要帮忙吗？"], [0],
                  ["", "是问还需不需要更多时间，不是问现在有没有时间。", "问的是 need more time 需不需要更多时间，不是 need help 需要帮忙。"],
                  "more time 更多时间。对比 Do you have time?（有时间吗）。", "听对了：问你还需不需要时间。")
    add_listening(b, "q.b01_03.l2", L, "kp.b01_03.listening", "fam.b01_03.l2", 2,
                  "谁要帮谁？", "听一句话，选出最接近的意思。",
                  "Can I help you with the report?", "我能帮你做这份报告吗？",
                  ["我能帮你做这份报告吗？", "你能帮我做这份报告吗？", "报告你写完了吗？"], [0],
                  ["", "Can I help you 是我帮你，不是请你帮忙。", "消息是在主动帮忙，不是问写完没有。"],
                  "Can I help you… 是主动提出帮忙。", "听对了：对方想帮你做报告。")
    add_listening(b, "q.b01_03.l3", L, "kp.b01_03.listening", "fam.b01_03.l3", 3,
                  "还剩多少时间？", "听一句话，选出最接近的意思。",
                  "We still have ten minutes.", "我们还有十分钟。",
                  ["我们还有十分钟。", "我们要等十分钟。", "我们已经花了十分钟。"], [0],
                  ["", "have ten minutes 是有十分钟，不是等十分钟。", "still have 是还有，不是已经花了。"],
                  "still 还；have ten minutes 有十分钟。", "听对了：还有十分钟。")
    need_time_points = [
        pt("need_time", "说明还需要时间", [r"\bneed\b.*\b(time|minutes?|moment)\b", r"\bmore time\b", r"\bgive me\b.*\b(time|minutes?|moment)\b", r"\b(a little|some|a bit of) (more )?time\b", r"\bstill working\b"], "action",
           hint="告诉对方你还需要时间：I need more time."),
        pt("agree", "回应对方", [r"\byes\b", r"\bthanks?\b", r"\bthank you\b", r"\bsure\b", r"\bokay\b", r"\bok\b"], "polite",
           hint="开头加上 Yes 或 Thanks 会更自然。", required=False),
    ]
    add_speaking(b, "q.b01_03.sp", L, "kp.b01_03.speaking", "fam.b01_03.sp", 1,
                 "告诉对方还需要时间", "同事想帮忙，但你还需要一些时间。告诉对方。",
                 ("Do you need help?", "你需要帮忙吗？"),
                 "Yes, I need more time.",
                 ["Yes, I need more time.", "Yes, I need a little more time.", "Yes, thanks. I need more time."],
                 [("Yes, I need more time.", "是的，我还需要一点时间。", "time"),
                  ("Yes, I need a little more time.", "是的，我还需要一点时间。", "need")],
                 "Yes, I need…", need_time_points,
                 ["再听一次：对方问 Do you need help?。", "中文提示：是的，我还需要更多时间。", "句首：Yes, I need…"],
                 "Yes, I need more time. 既回答了对方，也说清了自己的状态。",
                 "说清楚了：你还需要一点时间。")
    add_reading(b, "q.b01_03.rd", L, "kp.b01_03.reading", "fam.b01_03.rd", 1,
                "说话的人是什么意思？", "读这条消息，回答下面问题。",
                "I can help with the report, but I need 20 more minutes.",
                "我可以帮忙做报告，但我还需要二十分钟。",
                ["他愿意帮忙，但还需要二十分钟", "他现在就需要别人帮忙", "报告已经做完了"], [0],
                ["", "I can help 是他愿意帮你，不是请你帮忙。", "I need 20 more minutes 说明还没做完。"],
                "I can help 表示愿意帮忙；but I need 20 more minutes 说明还需要时间。",
                "读懂了：他愿意帮忙，还需要二十分钟。")
    add_writing(b, "q.b01_03.wr", L, "kp.b01_03.writing", "fam.b01_03.wr", 1,
                "写下还需要时间", "同事问你需要帮忙吗。你还需要一些时间，写一句回复。",
                "Yes, I need more time.", ["Yes, I need more time.", "Yes, I need a little more time.", "Yes, thanks. I need more time."],
                "Yes, I need…", need_time_points,
                ["先回应对方，再说还需要时间。", "中文提示：是的，我还需要更多时间。", "句首：Yes, I need…"],
                "回应 + 需要时间，清楚又不失礼貌：Yes, I need more time.",
                "回复清楚，还留了余地。")

    # ======================= B01-04 =======================
    L = "B01-04"
    add_listening(b, "q.b01_04.l1", L, "kp.b01_04.listening", "fam.b01_04.l1", 1,
                  "听出新时间 A", "一句话里出现两个时间。听清现在改到了几点。",
                  "The call was at nine. Now it's at ten.", "通话原来在九点。现在改到十点了。",
                  ["通话改到十点了。", "通话改到九点了。", "通话取消了。"], [0],
                  ["", "was at nine 是原来的时间；Now it's at ten 才是新时间。", "消息只是改了时间，没有取消。"],
                  "was at nine 是旧时间；now 后面的 ten 才是新时间。", "听对了：改到十点。")
    add_listening(b, "q.b01_04.l2", L, "kp.b01_04.listening", "fam.b01_04.l2", 2,
                  "听出新时间 B", "一句话里出现两个时间。听清约在几点。",
                  "Can we meet at eight instead of six?", "我们八点见吧，别六点。",
                  ["我们八点见吧，别六点。", "我们六点见吧，别八点。", "我们八点之前见吧。"], [0],
                  ["", "instead of 后面是旧时间 six，新时间在 at 后面：eight。", "消息说的是八点见，不是八点之前。"],
                  "at eight 是新时间，instead of six 否定了六点。", "听对了：八点见，不是六点。")
    add_listening(b, "q.b01_04.l3", L, "kp.b01_04.listening", "fam.b01_04.l3", 3,
                  "听出午餐时间", "一句话里出现两个时间。听清午餐改到了几点。",
                  "Let's change lunch from twelve to one.", "午餐从十二点改到一点。",
                  ["午餐从十二点改到一点。", "午餐从一点改到十二点。", "午餐取消，一点开始。"], [0],
                  ["", "from twelve 是旧时间，to one 才是新时间。", "change… from… to… 是改时间，不是取消。"],
                  "from twelve 旧时间；to one 新时间。", "听对了：午餐改到一点。")
    add_listening(b, "q.b01_04.l4", L, "kp.b01_04.listening", "fam.b01_04.l4", 4,
                  "听清哪个是被否定的时间", "听一句话，选出最接近的意思。",
                  "The meeting is at two now, not four.", "会议现在改到两点，不是四点。",
                  ["会议现在改到两点，不是四点。", "会议现在改到四点，不是两点。", "会议四点钟结束。"], [0],
                  ["", "now 后面是两点；not four 否定了四点。", "not four 是“不是四点”，不是结束时间。"],
                  "at two now 新时间两点；not four 否定四点。", "听对了：两点，不是四点。")
    confirm_three = [
        pt("new_time", "说出新时间", [r"\bthree\b", r"\b3\b", r"\b3:00\b", r"\bthree o'?clock\b", r"\b3 o'?clock\b", r"\bthree pm\b", r"\b3 pm\b"], "time",
           hint="新时间是三点：Three o'clock, right?"),
        pt("confirm", "用确认语气结尾", [r"\bright\b", r"\bcorrect\b", r"\bis that right\b", r"\bconfirm\b", r"\bokay\b", r"\bok\b", r"\bgot it\b", r"\bsure\b", r"\byes\b"], "commitment",
           hint="用确认语气结尾：…, right?", required=False),
        pt("trap_old_time", "把新时间说成了两点", [r"^\s*(at\s+)?(two|2)(\s*o'?clock|\s*oclock|:00|\s*pm)?\s*[.,?!]*\s*(right|correct)?\s*[?.!]*\s*$"], "time",
           hint="from two to three 里，two 是旧时间，新时间是 three。", required=False, trap=True),
    ]
    add_speaking(b, "q.b01_04.sp", L, "kp.b01_04.speaking", "fam.b01_04.sp", 1,
                 "确认新时间", "同事想把会议改时间。听到新时间后，向对方确认。",
                 ("Can we move the meeting from two to three?", "我们能把会议从两点改到三点吗？"),
                 "Three o'clock, right?",
                 ["Three o'clock, right?", "From two to three — so three o'clock, right?", "So three o'clock, right?"],
                 [("Three o'clock, right?", "三点，对吗？", "clock"),
                  ("From two to three — so three o'clock, right?", "从两点改到三点，所以是三点对吗？", "move")],
                 "Three o'clock, …", confirm_three,
                 ["再听一次句尾：to three。", "中文提示：向对方确认是不是三点。", "句首：Three o'clock, …"],
                 "听到 from two to three，新时间在 to 后面：三点。用 …right? 向对方确认。",
                 "新时间确认对了：三点。")
    add_reading(b, "q.b01_04.rd", L, "kp.b01_04.reading", "fam.b01_04.rd", 1,
                "会议改到什么时候？", "读这条通知，回答下面问题。",
                "The meeting is moved from 2 p.m. to 3 p.m. on Thursday.",
                "会议从周四下午两点改到下午三点。",
                ["周四下午三点", "周四下午两点", "周二下午三点"], [0],
                ["", "from 2 p.m. 是原来的时间，新时间在 to 后面：3 p.m.。", "Thursday 是周四，不是周二。"],
                "moved from 2 p.m. to 3 p.m.：新时间是下午三点，on Thursday 是周四。",
                "读懂了：会议改到周四下午三点。")
    confirm_write = [
        pt("new_time", "写出新时间", [r"\bthree\b", r"\b3\b", r"\b3:00\b", r"\b3 pm\b"], "time",
           hint="别忘了写出新时间：three。"),
        pt("confirm", "说明是在确认会议改期", [r"\bconfirm\b", r"\bright\b", r"\bmeeting\b", r"\bmoved\b", r"\bmove\b", r"\bnew time\b", r"\bok\b", r"\bokay\b", r"\bworks\b", r"\bchanged\b"], "commitment",
           hint="说明你是在确认改期后的会议时间。"),
    ]
    add_writing(b, "q.b01_04.wr", L, "kp.b01_04.writing", "fam.b01_04.wr", 1,
                "写确认新时间的消息", "请给同事写一句简短消息，确认会议改到三点。",
                "Hi, just to confirm — the meeting is at three now, right?",
                ["Hi, just to confirm — the meeting is at three now, right?", "Hi, so the meeting is at three now, right?", "Just to confirm: the meeting is moved to three, right?"],
                "Hi, just to confirm — …", confirm_write,
                ["把新时间写清楚，再用 right? 结尾。", "中文提示：确认一下，会议现在改到三点了，对吗？", "句首：Hi, just to confirm — …"],
                "写确认消息时，把新时间 three 写清楚，再用 right? 或 just to confirm 表明是在确认。",
                "消息简短，确认了新时间。")

    # ======================= B01-05 =======================
    L = "B01-05"
    add_listening(b, "q.b01_05.l1", L, "kp.b01_05.listening", "fam.b01_05.l1", 1,
                  "同事想确认什么？", "你们正在讨论订单服务。听一句话，选出最接近的意思。",
                  "Have you fixed it yet?", "你修好了吗？",
                  ["订单服务的问题修好了吗？", "订单服务几点开始测试？", "能帮忙修一下订单服务吗？"], [0],
                  ["", "问题里没有问几点开始测试，fixed 是“修好”，yet 是“已经”。", "Have you fixed… 是问修好了没有，不是请你帮忙修。"],
                  "fix 修好；yet 在疑问句里是“已经”。Have you fixed it yet? = 你修好了吗？",
                  "听对了：对方在问修好了没有。")
    add_listening(b, "q.b01_05.l2", L, "kp.b01_05.listening", "fam.b01_05.l2", 2,
                  "对方在问什么？", "听一句话，选出最接近的意思。",
                  "Is the report ready?", "报告准备好了吗？",
                  ["报告准备好了吗？", "报告是谁写的？", "报告发给谁了？"], [0],
                  ["", "ready 是准备好了，不是问 who wrote 谁写的。", "消息没有提到发给谁。"],
                  "ready 准备好的；Is the report ready? = 报告好了吗？", "听对了：问报告是否准备好。")
    add_listening(b, "q.b01_05.l3", L, "kp.b01_05.listening", "fam.b01_05.l3", 3,
                  "还在测试吗？", "听一句话，选出最接近的意思。",
                  "Are you still testing it?", "你还在测试它吗？",
                  ["你还在测试它吗？", "你已经测试完了吗？", "你什么时候测试？"], [0],
                  ["", "still 是还在、仍然，不是已经完成。", "消息问的是是否还在测试，不是什么时候测试。"],
                  "still 仍然、还在；testing 正在测试。", "听对了：问你是否还在测试。")
    not_yet_points = [
        pt("not_fixed", "先说还没有修好", [r"\bnot yet\b", r"\bno,\s*not yet\b", r"\bhaven'?t fixed\b", r"\bhave not fixed\b", r"\bisn'?t fixed\b", r"\bis not fixed\b", r"\bnot fixed\b", r"\bnot ready\b", r"^\s*no\b"], "negation",
           hint="对方现在还不知道做好了没。你能先说还没有吗？"),
        pt("checking", "补充正在做什么", [r"\bchecking\b", r"\blooking into\b", r"\binvestigating\b", r"\bworking on\b", r"\btesting\b", r"\bdebugging\b", r"\btrying to fix\b", r"\bon it\b"], "action",
           hint="再补一句你正在做什么，比如 I'm checking it."),
        pt("trap_fixed", "说成已经修好", [r"\bi (have |'ve )?(just )?fixed\b", r"\bi fixed\b", r"\bit'?\s*is fixed\b", r"\bit'?s fixed\b", r"\bworks now\b", r"^\s*yes\b"], "negation",
           hint="这句话的意思是「我已经修好了」。", required=False, trap=True),
    ]
    add_speaking(b, "q.b01_05.sp", L, "kp.b01_05.speaking", "fam.b01_05.sp", 1,
                 "告诉同事，目前还在查", "任务是说明问题还没有修好，并且你正在排查。",
                 ("Have you fixed it yet?", "你修好了吗？"),
                 "Not yet. I'm checking it.",
                 ["Not yet. I'm checking it.", "No, not yet. I'm still checking it.", "It's not fixed yet. I'm looking into it.", "Not yet. I'm testing it.", "No, not yet. I'm working on it."],
                 [("Not yet.", "还没有。", None), ("I'm checking it.", "我正在查。", "check")],
                 "Not yet. I'm…", not_yet_points,
                 ["再听一次对方的问题：Have you fixed it yet?", "中文提示：还没有，我正在查。", "句首：Not yet. I'm…"],
                 "先说 Not yet. 表明还没修好，再用 I'm checking it. 补充正在做什么。",
                 "说清楚了：还没有修好，并且你正在查。",
                 board_link_word="check", feedback_detail="先告诉对方还没有修好，再试着补充你在做什么。")
    add_reading(b, "q.b01_05.rd", L, "kp.b01_05.reading", "fam.b01_05.rd", 1,
                "对方想知道什么？", "读这条消息，回答下面问题。",
                "Hi, just checking in — is the report ready? No rush, but I need it by tomorrow.",
                "嗨，问一下，报告准备好了吗？不着急，但我明天前需要。",
                ["报告是否准备好，以及明天前要用", "报告已经写完了", "今天必须交报告"], [0],
                ["", "is the report ready 是在问，不是已经完成。", "by tomorrow 是明天前，不是今天。"],
                "is the report ready 询问是否完成；by tomorrow 是明天前。No rush 是不着急。",
                "读懂了：对方在问报告是否准备好，明天前需要。")
    progress_points = [
        pt("time", "说明下午更新", [r"\b(this )?afternoon\b", r"\bafter lunch\b", r"\bpm\b", r"\blater today\b"], "time",
           hint="告诉对方时间：this afternoon。"),
        pt("update", "说明会更新进度", [r"\bupdate\b", r"\bupdates\b", r"\bget back to you\b", r"\blet you know\b", r"\bkeep you posted\b", r"\bshare\b.*\bprogress\b"], "action",
           hint="说说你下午会做什么：更新进度（update / let you know）。"),
        pt("trap_fix", "承诺了下午修好", [r"\bi'?ll fix\b", r"\bi will fix\b", r"\bi'?m going to fix\b", r"\bi am going to fix\b", r"\bi can fix\b", r"\bi'?ve fixed\b", r"\bi fixed\b", r"\bit'?s fixed\b", r"\bwill be fixed\b"], "commitment",
           hint="这句话承诺了在下午修好。", required=False, trap=True),
    ]
    add_writing(b, "q.b01_05.wr", L, "kp.b01_05.writing", "fam.b01_05.wr", 1,
                "写一条进展消息", "同事在等处理结果。请告诉对方，你下午会更新进度。",
                "I'll give you an update this afternoon.",
                ["I'll give you an update this afternoon.", "I'll update you this afternoon.", "I'll let you know how it's going this afternoon.", "I'll give you an update later today."],
                "I'll give you an update…", progress_points,
                ["先确认你确定的事：下午更新进度，不是修好。", "中文提示：我下午会更新进度。", "句首：I'll give you an update…"],
                "更新进度是 give you an update / update you；修好是 fix。只承诺你确定的事。",
                "意思准确：只承诺更新进度，没有改成承诺修好。",
                feedback_title="意思有变化", feedback_note="更新时间 ≠ 修复时间",
                feedback_detail="你只知道下午能提供新进展，还不能确认何时修好。")

    # ======================= B01-06 =======================
    L = "B01-06"
    add_listening(b, "q.b01_06.l1", L, "kp.b01_06.listening", "fam.b01_06.l1", 1,
                  "链接怎么了？", "听一句话，选出最接近的意思。",
                  "The link is broken.", "链接坏了。",
                  ["链接坏了。", "链接太慢了。", "链接发错了。"], [0],
                  ["", "broken 是坏了、不能用，不是 slow 慢。", "消息说 link 坏了，没有说发错。"],
                  "broken 坏了的。", "听对了：链接坏了。")
    add_listening(b, "q.b01_06.l2", L, "kp.b01_06.listening", "fam.b01_06.l2", 2,
                  "下一步怎么做？", "听一句话，选出最接近的意思。",
                  "I'll ask Mia for a new link.", "我会向 Mia 要一个新链接。",
                  ["我会向 Mia 要一个新链接。", "我会把新链接发给 Mia。", "Mia 会向我要一个新链接。"], [0],
                  ["", "ask Mia for a new link 是我向 Mia 要，不是发给 Mia。", "是我向 Mia 要，不是 Mia 向我要。"],
                  "ask somebody for something：向某人要某物。", "听对了：向 Mia 要新链接。")
    add_listening(b, "q.b01_06.l3", L, "kp.b01_06.listening", "fam.b01_06.l3", 3,
                  "文件怎么了？", "听一句话，选出最接近的意思。",
                  "The file won't open.", "这个文件打不开。",
                  ["这个文件打不开。", "这个文件已经打开了。", "这个文件被删除了。"], [0],
                  ["", "won't open 是打不开，不是已经打开。", "消息里没有说删除。"],
                  "won't open 打不开。", "听对了：文件打不开。")
    broken_link_points = [
        pt("reason", "说明原因是链接坏了", [r"\bbroken\b", r"\bdoesn'?t work\b", r"\bdoes not work\b", r"\bisn'?t working\b", r"\bis not working\b", r"\bwon'?t open\b", r"\bnot working\b"], "fact",
           hint="先说原因：The link is broken. 或 The link doesn't work."),
        pt("next", "说明下一步行动", [r"\b(ask|get|request|need)\b.*\b(new|another|fresh)\b", r"\bnew (link|one|file)\b", r"\banother (link|one|file)\b"], "action",
           hint="再说下一步：I'll ask for a new one."),
        pt("object", "点明是 link 坏了", [r"\blink\b"], "object",
           hint="点明是 link 坏了。", required=False),
        pt("trap_fixed", "说成已经解决", [r"\bi'?ve fixed\b", r"\bi fixed\b", r"\bit'?s fixed\b", r"\bworks now\b", r"\bfixed it\b"], "fact",
           hint="问题还没解决，别说成已经修好。", required=False, trap=True),
    ]
    add_speaking(b, "q.b01_06.sp", L, "kp.b01_06.speaking", "fam.b01_06.sp", 1,
                 "说明原因和下一步", "同事问你为什么打不开。说明原因和下一步行动。",
                 ("Why can't you open it?", "你为什么打不开它？"),
                 "The link is broken. I'll ask for a new one.",
                 ["The link is broken. I'll ask for a new one.", "The link doesn't work. I'll ask for a new link.", "The link is broken. I'll get a new one."],
                 [("The link is broken.", "链接坏了。", "broken"), ("I'll ask for a new one.", "我去要一个新的。", "ask")],
                 "The link is broken. I'll…", broken_link_points,
                 ["再听一次：为什么打不开？", "中文提示：链接坏了，我去要一个新的。", "句首：The link is broken. I'll…"],
                 "先说原因，再说下一步行动：The link is broken. I'll ask for a new one.",
                 "原因和下一步都说清楚了。")
    add_reading(b, "q.b01_06.rd", L, "kp.b01_06.reading", "fam.b01_06.rd", 1,
                "你应该怎么做？", "读这条消息，回答下面问题。",
                "The link is broken. Please ask Mia for a new one.",
                "链接坏了。请向 Mia 要一个新的。",
                ["找 Mia 要一个新链接", "把坏链接发给 Mia", "自己修好链接"], [0],
                ["", "ask Mia for a new one 是向她要新的，不是把坏链接发给她。", "消息让你去找 Mia 要新链接，不是自己修。"],
                "ask somebody for something：向某人要某物。one 指代 link。",
                "读懂了：找 Mia 要一个新链接。")
    add_writing(b, "q.b01_06.wr", L, "kp.b01_06.writing", "fam.b01_06.wr", 1,
                "写下原因和下一步", "链接打不开。给同事写一句话，说明原因和你的下一步。",
                "The link is broken. I'll ask for a new one.",
                ["The link is broken. I'll ask for a new one.", "The link doesn't work. I'll ask for a new link."],
                "The link is broken. I'll…", broken_link_points,
                ["先说原因，再说下一步。", "中文提示：链接坏了，我去要一个新的。", "句首：The link is broken. I'll…"],
                "两句话就够：The link is broken. + I'll ask for a new one.",
                "一句话说清了原因和下一步。")

    # ======================= B01-X 综合任务 =======================
    L = "B01-X"
    add_listening(b, "q.b01_x.l1", L, "kp.b01_x.listening", "fam.b01_x.l1", 1,
                  "听清任务", "同事需要你帮忙。听一句话，选出最接近的意思。",
                  "Could you check the link before three?", "你能在三点前检查一下链接吗？",
                  ["请在三点前检查链接", "请在三点前发链接", "请在三点后检查链接"], [0],
                  ["", "check 是检查，不是 send；对方要你检查链接。", "before three 是三点前，不是三点后。"],
                  "check 检查、link 链接、before three 三点前。", "听对了：三点前检查链接。")
    x_speak_points = [
        pt("agree", "答应对方", [r"\b(sure|okay|ok|yes|no problem|of course|got it|i'?ll|i will|let me)\b"], "commitment",
           hint="先答应对方。"),
        pt("action", "确认会做检查", [r"\bcheck\b", r"\bchecks\b", r"\blook at\b", r"\btake a look\b"], "action",
           hint="确认你会做的动作：check the link。"),
        pt("before_three", "确认三点前完成", [r"\b(before|by) (three|3)\b", r"\b(before|by) 3 o'?clock\b", r"\bthree o'?clock or before\b"], "time",
           hint="别忘了时间：before three / by three。"),
    ]
    add_speaking(b, "q.b01_x.sp", L, "kp.b01_x.speaking", "fam.b01_x.sp", 1,
                 "确认你会在三点前检查", "任务卡：确认你会在三点前检查。",
                 None, "Sure, I'll check it before three.",
                 ["Sure, I'll check it before three.", "Okay, I'll check the link before three.", "No problem, I'll check it by three."],
                 [("Sure, I'll check it before three.", "好的，我会在三点前检查。", "check")],
                 "Sure, I'll…", x_speak_points,
                 ["任务卡：确认你会在三点前检查。", "中文提示：好的，我会在三点前检查。", "句首：Sure, I'll…"],
                 "确认时把动作、对象和时间说全：Sure, I'll check it before three.",
                 "确认完整：检查链接、三点前。")
    add_reading(b, "q.b01_x.rd", L, "kp.b01_x.reading", "fam.b01_x.rd", 1,
                "打不开时该找谁、要什么？", "读这条消息，回答下面问题。",
                "If it doesn't work, please ask Mia for a new link.",
                "如果链接打不开，请向 Mia 要一个新链接。",
                ["找 Mia 要一个新链接", "找 Mia 修一下链接", "等 Mia 发消息"], [0],
                ["", "ask Mia for a new link 是要新链接，不是修链接。", "消息请你主动去问 Mia，不是等她发消息。"],
                "ask Mia for a new link：向 Mia 要新链接；if it doesn't work 是打不开的条件。",
                "读懂了条件：打不开时找 Mia 要新链接。", point_labels=["找 Mia 要一个新链接"])
    x_write_points = [
        pt("problem", "说明链接打不开", [r"\blink\b.*\b(isn'?t working|is not working|doesn'?t work|does not work|won'?t open|not working|is broken|broken)\b", r"\b(can'?t|cannot) open (the )?link\b", r"\bit (isn'?t|is not|doesn'?t|does not) work\b"], "fact",
           hint="先说明问题：the link isn't working / the link is broken。"),
        pt("request", "向对方要新链接", [r"\b(send|share|give|get|need|ask)\b.*\b(new|another)\b", r"\bnew (link|one)\b", r"\banother (link|one)\b"], "action",
           hint="再提出请求：Could you send me a new one?"),
        pt("greeting", "称呼对方", [r"\bhi\b", r"\bhello\b", r"\bdear\b", r"\bhey\b"], "polite",
           hint="开头加上 Hi Mia, 更自然。", required=False),
        pt("trap_fix", "说成链接已经修好", [r"\bi'?ve fixed\b", r"\bi fixed\b", r"\bit'?s fixed\b", r"\bworks now\b"], "fact",
           hint="问题还没解决，别说成已经修好。", required=False, trap=True),
    ]
    add_writing(b, "q.b01_x.wr", L, "kp.b01_x.writing", "fam.b01_x.wr", 1,
                "写进展消息", "链接打不开，请给 Mia 写一条消息，说明问题并要一个新链接。",
                "Hi Mia, the link isn't working. Could you send me a new one?",
                ["Hi Mia, the link isn't working. Could you send me a new one?", "Hi Mia, the link is broken. Could you send me a new link?", "Hi Mia, I can't open the link. Could you share a new one?"],
                "Hi Mia, the link isn't working…", x_write_points,
                ["先说明链接出了什么问题。", "中文提示：嗨 Mia，链接打不开，请发我一个新的好吗？", "首句：Hi Mia, the link isn't working…"],
                "一条消息说清三件事：称呼、问题（链接打不开）、请求（要一个新链接）。",
                "消息写清楚了：说明问题并向 Mia 要新链接。")

    # ======================= 词卡 =======================
    def W(wid, lemma, pos, ipa, meanings, forms=None, keywords=None, phrases=None, examples=None, ipa_uk=None):
        b.word(wid, lemma, pos, ipa, meanings, forms=forms, keywords=keywords, phrases=phrases, examples=examples, ipa_uk=ipa_uk)

    W("check", "check", "动词", "/tʃek/",
      [{"cn": "检查，核对", "en": "to look at something carefully to make sure it is right or works", "keywords": ["检查", "核对", "查看", "查", "核实"]}],
      forms=[("checks", "third_person"), ("checked", "past"), ("checked", "past_participle"), ("checking", "gerund")],
      phrases=[("check the file", "检查文件"), ("check the logs", "查看日志"), ("check the link", "检查链接")],
      examples=["s.ex.check_logs", "s.b01_01.t1", "s.ex.model_fix"])
    W("file", "file", "名词", "/faɪl/",
      [{"cn": "文件，档案", "en": "a collection of information stored on a computer", "keywords": ["文件", "档案"]}],
      forms=[("files", "plural")],
      examples=["s.b01_01.t1", "s.b01_01.t2"])
    W("link", "link", "名词", "/lɪŋk/",
      [{"cn": "链接，网址", "en": "a connection you can click to open a web page", "keywords": ["链接", "网址"]}],
      forms=[("links", "plural")],
      phrases=[("check the link", "检查链接"), ("a new link", "一个新链接")],
      examples=["s.ex.model_link", "s.b01_x.l1"])
    W("send", "send", "动词", "/send/",
      [{"cn": "发送，寄", "en": "to make something go to another person or place", "keywords": ["发送", "发", "寄", "发送给"]}],
      forms=[("sends", "third_person"), ("sent", "past"), ("sent", "past_participle"), ("sending", "gerund")],
      phrases=[("send the report", "把报告发过去")],
      examples=["s.b01_01.t2", "s.b01_01.l2"])
    W("report", "report", "名词", "/rɪˈpɔːrt/",
      [{"cn": "报告", "en": "a written or spoken description of a situation", "keywords": ["报告", "汇报"]}],
      forms=[("reports", "plural")],
      examples=["s.b01_05.l2", "s.b01_01.l2"])
    W("meeting", "meeting", "名词", "/ˈmiːtɪŋ/",
      [{"cn": "会议", "en": "an event where people come together to discuss something", "keywords": ["会议", "开会", "会"]}],
      forms=[("meetings", "plural")],
      phrases=[("move the meeting", "改会议时间")],
      examples=["s.b01_04.t1", "s.b01_04.l4"])
    W("move", "move", "动词", "/muːv/",
      [{"cn": "移动；改（时间）", "en": "to change the time or place of something", "keywords": ["移动", "改期", "改到", "挪"]}],
      forms=[("moves", "third_person"), ("moved", "past"), ("moved", "past_participle"), ("moving", "gerund")],
      phrases=[("move the meeting", "改会议时间")],
      examples=["s.b01_04.t1", "s.b01_04.l3"])
    W("ready", "ready", "形容词", "/ˈredi/",
      [{"cn": "准备好的", "en": "fully prepared for something", "keywords": ["准备好", "准备好了", "准备", "好了"]}],
      examples=["s.b01_05.t1", "s.b01_05.l2"])
    W("test", "test", "动词", "测试；检验",
      [{"cn": "测试；检验", "en": "to try something to see if it works", "keywords": ["测试", "检测", "检验", "试"]}],
      forms=[("tests", "third_person"), ("tested", "past"), ("tested", "past_participle"), ("testing", "gerund")],
      examples=["s.b01_05.t2", "s.b01_05.t3"])
    W("fix", "fix", "动词", "/fɪks/",
      [{"cn": "修好，修复", "en": "to repair something that is broken", "keywords": ["修好", "修复", "修", "解决"]}],
      forms=[("fixes", "third_person"), ("fixed", "past"), ("fixed", "past_participle"), ("fixing", "gerund")],
      examples=["s.b01_05.l1", "s.ex.model_fix"])
    W("yet", "yet", "副词", "/jet/",
      [{"cn": "还（没）；已经", "en": "until now; used in questions and negatives", "keywords": ["还", "已经", "还没", "尚未"]}],
      examples=["s.b01_05.l1", "s.b01_05.t2"])
    W("help", "help", "动词", "/help/",
      [{"cn": "帮助，帮忙", "en": "to make it easier for someone to do something", "keywords": ["帮助", "帮忙", "帮"]}],
      forms=[("helps", "third_person"), ("helped", "past"), ("helped", "past_participle"), ("helping", "gerund")],
      examples=["s.b01_03.t1"])
    W("need", "need", "动词", "/niːd/",
      [{"cn": "需要", "en": "to require something because it is necessary", "keywords": ["需要", "要"]}],
      forms=[("needs", "third_person"), ("needed", "past"), ("needed", "past_participle"), ("needing", "gerund")],
      phrases=[("need more time", "需要更多时间")],
      examples=["s.ex.model_b01_03", "s.b01_03.t1"])
    W("time", "time", "名词", "/taɪm/",
      [{"cn": "时间；次数", "en": "what is measured in minutes, hours and days", "keywords": ["时间", "时候", "次数"]}],
      forms=[("times", "plural")],
      phrases=[("more time", "更多时间")],
      examples=["s.ex.model_b01_03", "s.b01_03.l1"])
    W("sorry", "sorry", "感叹词", "/ˈsɑːri/",
      [{"cn": "抱歉，对不起", "en": "used to apologize or to politely ask for something again", "keywords": ["抱歉", "对不起", "不好意思"]}],
      examples=["s.ex.model_b01_02"])
    W("again", "again", "副词", "/əˈɡen/",
      [{"cn": "再一次，又", "en": "one more time", "keywords": ["再一次", "再说一遍", "又", "再"]}],
      phrases=[("say that again", "再说一遍")],
      examples=["s.ex.model_b01_02"])
    W("say", "say", "动词", "/seɪ/",
      [{"cn": "说，讲", "en": "to speak words", "keywords": ["说", "讲", "说了"]}],
      forms=[("says", "third_person"), ("said", "past"), ("said", "past_participle"), ("saying", "gerund")],
      phrases=[("say that again", "再说一遍")],
      examples=["s.ex.model_b01_02"])
    W("meet", "meet", "动词", "/miːt/",
      [{"cn": "见面，开会", "en": "to come together with someone at a place", "keywords": ["见面", "见", "开会", "碰面"]}],
      forms=[("meets", "third_person"), ("met", "past"), ("met", "past_participle"), ("meeting", "gerund")],
      phrases=[("meet downstairs", "楼下见")],
      examples=["s.b01_02.t1", "s.b01_04.t2"])
    W("downstairs", "downstairs", "副词", "/ˌdaʊnˈsterz/",
      [{"cn": "楼下", "en": "on or to a lower floor of a building", "keywords": ["楼下", "楼下见"]}],
      examples=["s.b01_02.t1"])
    W("broken", "broken", "形容词", "/ˈbroʊkən/",
      [{"cn": "坏了的，破损的", "en": "not working or damaged", "keywords": ["坏了", "破损", "坏的", "不能用"]}],
      examples=["s.b01_06.t2", "s.b01_06.l1"])
    W("ask", "ask", "动词", "/æsk/",
      [{"cn": "询问，请求", "en": "to say or write something in order to get an answer or something you need", "keywords": ["问", "询问", "请求", "要"]}],
      forms=[("asks", "third_person"), ("asked", "past"), ("asked", "past_participle"), ("asking", "gerund")],
      phrases=[("ask for", "请求，索取")],
      examples=["s.b01_06.t2", "s.b01_06.l2"])
    W("new", "new", "形容词", "/nuː/",
      [{"cn": "新的", "en": "not existing before", "keywords": ["新的", "新"]}],
      forms=[("newer", "comparative"), ("newest", "superlative")],
      phrases=[("a new one", "一个新的")],
      examples=["s.b01_06.l2", "s.ex.model_link"])
    W("open", "open", "动词", "/ˈoʊpən/",
      [{"cn": "打开", "en": "to make something ready to use or look at", "keywords": ["打开", "开"]}],
      forms=[("opens", "third_person"), ("opened", "past"), ("opened", "past_participle"), ("opening", "gerund")],
      examples=["s.b01_06.t1"])
    W("why", "why", "副词", "/waɪ/",
      [{"cn": "为什么", "en": "for what reason", "keywords": ["为什么", "为啥"]}],
      examples=["s.b01_06.t1"])
    W("afternoon", "afternoon", "名词", "/ˌæftərˈnuːn/",
      [{"cn": "下午", "en": "the time between noon and evening", "keywords": ["下午", "午后"]}],
      forms=[("afternoons", "plural")],
      examples=["s.ex.model_progress"])
    W("update", "update", "名词", "/ˈʌpdeɪt/",
      [{"cn": "更新，最新进展", "en": "new information about the current situation", "keywords": ["更新", "进展", "最新消息", "同步"]},
       {"cn": "更新（动词）", "en": "to give someone the newest information", "keywords": ["更新"], "weight": 1}],
      forms=[("updates", "plural"), ("updated", "past"), ("updating", "gerund")],
      examples=["s.ex.model_progress", "s.ex.progress"])
    W("progress", "progress", "名词", "/ˈprɑːɡres/",
      [{"cn": "进展，进度", "en": "movement towards finishing something", "keywords": ["进展", "进度"]}],
      examples=["s.ex.progress"])
    W("before", "before", "介词", "/bɪˈfɔːr/",
      [{"cn": "在…之前", "en": "earlier than a particular time", "keywords": ["在…之前", "之前", "以前"]}],
      examples=["s.b01_x.l1"])
    W("still", "still", "副词", "/stɪl/",
      [{"cn": "仍然，还在", "en": "continuing until now", "keywords": ["仍然", "还在", "还"]}],
      examples=["s.b01_05.l3"])
    W("work", "work", "动词", "/wɜːrk/",
      [{"cn": "工作；运转", "en": "to operate correctly; to do a job", "keywords": ["工作", "运转", "运行", "起作用"]},
       {"cn": "工作（名词）", "en": "a job or activity", "keywords": ["工作"], "weight": 1}],
      forms=[("works", "third_person"), ("worked", "past"), ("worked", "past_participle"), ("working", "gerund")],
      examples=["s.ex.model_mia"])
    W("lunch", "lunch", "名词", "/lʌntʃ/",
      [{"cn": "午饭，午餐", "en": "the meal you eat in the middle of the day", "keywords": ["午饭", "午餐"]}],
      forms=[("lunches", "plural")],
      examples=["s.b01_02.l2"])
    W("room", "room", "名词", "/ruːm/",
      [{"cn": "房间", "en": "a part of a building with walls and a door", "keywords": ["房间", "室"]}],
      forms=[("rooms", "plural")],
      examples=["s.b01_02.l3"])
    W("upstairs", "upstairs", "副词", "/ˌʌpˈsterz/",
      [{"cn": "楼上", "en": "on or to a higher floor of a building", "keywords": ["楼上"]}],
      examples=["s.b01_02.l1"])
    W("two", "two", "数词", "/tuː/",
      [{"cn": "二，两个", "en": "the number 2", "keywords": ["二", "两个", "两点"]}],
      examples=["s.b01_04.t1"])
    W("three", "three", "数词", "/θriː/",
      [{"cn": "三，三个", "en": "the number 3", "keywords": ["三", "三个", "三点"]}],
      examples=["s.b01_04.t1", "s.ex.three_oclock"])
    W("four", "four", "数词", "/fɔːr/",
      [{"cn": "四，四个", "en": "the number 4", "keywords": ["四", "四个", "四点"]}],
      examples=["s.b01_04.t2"])
    W("call", "call", "名词", "/kɔːl/",
      [{"cn": "通话；打电话", "en": "a conversation on the phone; to phone someone", "keywords": ["通话", "电话", "打电话", "呼叫"]}],
      forms=[("calls", "third_person"), ("called", "past"), ("called", "past_participle"), ("calling", "gerund")],
      examples=["s.b01_04.l1"])
    W("change", "change", "动词", "/tʃeɪndʒ/",
      [{"cn": "改变，更换", "en": "to make something different", "keywords": ["改变", "更换", "改", "更改"]}],
      forms=[("changes", "third_person"), ("changed", "past"), ("changed", "past_participle"), ("changing", "gerund")],
      examples=["s.b01_04.l3"])
    W("instead", "instead", "副词", "/ɪnˈsted/",
      [{"cn": "代替，而不是", "en": "in place of something else", "keywords": ["代替", "而不是", "反而"]}],
      phrases=[("instead of", "而不是")],
      examples=["s.b01_04.t2"])
    W("sure", "sure", "感叹词", "/ʃʊr/",
      [{"cn": "当然，好的", "en": "used to agree", "keywords": ["当然", "好的", "没问题", "行"]}],
      examples=["s.ex.model_b01_01"])
    W("let", "let", "动词", "/let/",
      [{"cn": "让，允许", "en": "to allow someone to do something", "keywords": ["让", "允许"]}],
      forms=[("lets", "third_person"), ("letting", "gerund")],
      phrases=[("let me", "让我")],
      examples=["s.ex.letme"])
    W("tomorrow", "tomorrow", "副词", "/təˈmɔːroʊ/",
      [{"cn": "明天", "en": "the day after today", "keywords": ["明天", "明日"]}],
      examples=["s.ex.tomorrow"])
    W("minute", "minute", "名词", "/ˈmɪnɪt/",
      [{"cn": "分钟", "en": "a unit of time equal to 60 seconds", "keywords": ["分钟", "分"]}],
      forms=[("minutes", "plural")],
      examples=["s.b01_03.l3"])
    W("clock", "clock", "名词", "/klɑːk/",
      [{"cn": "时钟；…点钟", "en": "an instrument that shows the time; used in o'clock", "keywords": ["时钟", "点钟", "点"]}],
      forms=[("clocks", "plural")],
      phrases=[("three o'clock", "三点钟")],
      examples=["s.ex.three_oclock"])

    # 修正 test 的 IPA（构造时漏写）
    for w in b.content["words"]:
        if w["id"] == "test":
            w["ipaUs"] = "/test/"
    for p in b.content["wordPhonetics"]:
        if p["id"] == "ph.test.us":
            p["ipa"] = "/test/"

    def fix_ref(sid: str) -> str:
        m = re.match(r"^s\.b01_(\d\d)\.(l\d+)$", sid)
        if m:
            return f"s.q.b01_{m.group(1)}.{m.group(2)}"
        m = re.match(r"^s\.b01_(\d\d)\.(t\d+)$", sid)
        if m:
            return f"s.B01-{m.group(1)}.{m.group(2)}"
        m = re.match(r"^s\.b01_x\.(l\d+)$", sid)
        if m:
            return f"s.q.b01_x.{m.group(1)}"
        return sid

    for we in b.content["wordExamples"]:
        we["sentenceId"] = fix_ref(we["sentenceId"])

    return b.write(out_zip)


if __name__ == "__main__":
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else DEFAULT_OUT
    result = build(out)
    import json
    content = json.loads((Path("/tmp/englishos-starter-pack") / "content.json").read_text(encoding="utf-8"))
    size_mb = result.stat().st_size / 1024 / 1024
    print(f"已生成 {result} ({size_mb:.1f} MB)")
    print("统计：", {k: len(v) for k, v in content.items() if isinstance(v, list)})
