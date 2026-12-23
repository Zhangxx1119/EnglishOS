#!/usr/bin/env python3
"""构建 EnglishOS 2.0 预览课包与 v2 预览清单。

来源：
  - Docs/v2.0.0/Overview/Lesson-U02.json   U02 步骤、目标、题族、证据策略与审校状态
  - Docs/v2.0.0/Overview/EnglishOS-2.0.html   U02 选项、正确答案、解释与示范音频文本（原型内容）
  - Tools/v2_preview_content.py              U01、U03–U08 七个单元的编辑预览内容

产物：
  - App/Resources/V2Preview.eospack        只读内容课包，题目状态为 editorial-preview
  - App/Resources/v2_preview_manifest.json 八个单元的步骤、场景、级别、单元与离线讲解清单

用法：
    python3 Tools/build_v2_preview_pack.py            # 生成两个产物
    python3 Tools/build_v2_preview_pack.py --check    # 只校验产物与源一致

预览内容未经语言审校与听审，全部步骤的 evidencePolicy 为 demo 或 selfCheck，
在客户端只能作为练习出现，不得计为独立掌握。
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from pack_builder import PackBuilder  # noqa: E402
from v2_preview_content import EXTRA_LESSONS  # noqa: E402

ROOT = Path(__file__).resolve().parents[1]
DESIGN = ROOT / "Docs/v2.0.0/Overview/Lesson-U02.json"
PACK_OUT = ROOT / "App/Resources/V2Preview.eospack"
MANIFEST_OUT = ROOT / "App/Resources/v2_preview_manifest.json"

PACK_ID = "EOS2-PREVIEW"
PACK_VERSION = "0.2.0"
# U02 内容未变，保留内容代以延续已有草稿与断点；新增单元共用同一内容代。
CONTENT_VERSION_ID = "cv.eos2.preview.0.1.0"
LESSON_ID = "eos2.work.u02.l01"
COURSE_ID = "EOS2"
SOURCE_ID = "src.englishos.eos2.preview"

# 原型内嵌的 23 条示范音频文本（顺序即原型 lines 下标）。
AUDIO_LINES = [
    "Can we move the meeting to three this afternoon?",
    "Could you confirm the meeting time?",
    "confirm",
    "We are ready to deploy.",
    "Could you repeat that, please?",
    "The release is on Friday.",
    "Please send me the report by five.",
    "repeat",
    "meeting",
    "ready",
    "release",
    "deploy",
    "Is the meeting at three or at four?",
    "Please send the update tomorrow morning.",
    "Did you say thirteen or thirty?",
    "The demo starts at nine.",
    "time",
    "delay",
    "Can we move the meeting to four?",
    "Could you confirm the release date?",
    "Can we meet at two?",
    "Can we deploy on Friday?",
    "Could I have a glass of water, please?",
]

KPS = {
    "listening": ("kp.eos2_u02.listening", "听清改期后的时间与意图"),
    "reading": ("kp.eos2_u02.reading", "读懂请求、词义与日程变更"),
    "writing": ("kp.eos2_u02.writing", "写出礼貌的确认请求"),
    "speaking": ("kp.eos2_u02.speaking", "开口确认会议时间"),
}


def audio_id(index: int) -> str:
    return f"a.eos2.line{index:02d}"


def pt(pid, label, anyof, kind, hint=None, required=True, trap=False):
    rule = {"id": pid, "label": label, "anyOf": anyof, "kind": kind, "required": required}
    if hint:
        rule["hintZh"] = hint
    if trap:
        rule["trap"] = True
    return rule


# 步骤内容。stepKey 必须与 Lesson-U02.json 对齐；r01 与 x01–x05 为原型补充练习。
STEPS = {
    "u02.s01": {
        "questionID": "q.eos2.u02.s01",
        "interaction": "choice",
        "evidenceAbility": "listening",
        "audioLine": 0,
        "audioZh": "我们能把会议改到今天下午三点吗？",
        "stem": "同事想把会议改到几点？",
        "promptZh": "听一句话，选出最接近的意思。",
        "options": ["上午九点", "下午三点", "下午四点"],
        "correct": [1],
        "optionFeedback": ["这里没有出现九点。", "", "这里说的是 three，不是 four。"],
        "explanationZh": "move … to 表示「把……改到」。three this afternoon 是今天下午三点。",
        "successZh": "听对了：改到下午三点。",
        "hints": ["注意听数字和时间词。", "three this afternoon 是今天下午三点。", "句首是 Can we move the meeting to …"],
        "teacherNote": "改期请求的关键是 move … to 后面的时间。先抓数字，再确认是上午还是下午。",
    },
    "u02.s02": {
        "questionID": "q.eos2.u02.s02",
        "interaction": "choice",
        "evidenceAbility": "listening",
        "audioLine": 2,
        "audioZh": "confirm",
        "stem": "confirm 的重音落在哪一部分？",
        "promptZh": "听单词，选出重音位置。",
        "options": ["CON · firm", "con · FIRM"],
        "correct": [1],
        "optionFeedback": ["前半拍轻而短，重音在第二个音节。", ""],
        "explanationZh": "/kənˈfɝm/ 中的 ˈ 在第二个音节前。前半拍轻而短，后半拍读清楚。",
        "successZh": "听对了：重音在 con·FIRM。",
        "hints": ["注意哪个音节读得更重更长。", "前半拍轻，后半拍重。", "重音在第二个音节：con·FIRM。"],
        "teacherNote": "重音位置决定听感。confirm 的重音在第二音节，读请求句时把 firm 读清楚。",
    },
    "u02.s03": {
        "questionID": "q.eos2.u02.s03",
        "interaction": "choice",
        "evidenceAbility": "reading",
        "stem": "Could you confirm the time? 这里的 confirm 是什么意思？",
        "promptZh": "读句子，选出 confirm 在句中的意思。",
        "passageEn": "Could you confirm the time?",
        "passageZh": "你能确认一下时间吗？",
        "options": ["推迟", "确认", "取消"],
        "correct": [1],
        "optionFeedback": ["postpone 才是推迟。", "", "cancel 才是取消。"],
        "explanationZh": "confirm 是动词，后面可以接 time、date 或 details。",
        "successZh": "选对了：confirm 表示确认。",
        "hints": ["看句子在请求什么动作。", "Could you confirm the time? 是请对方确认时间。", "confirm = 确认。"],
        "teacherNote": "同一词在不同句子里可能对应不同义项。这里接 time，表示确认时间。",
        "wordLinks": [{"candidateId": "V0011", "wordId": "confirm", "meaningId": "m.confirm.1"}],
    },
    "u02.s04": {
        "questionID": "q.eos2.u02.s04",
        "interaction": "choice",
        "evidenceAbility": "reading",
        "stem": "Could you ___ the meeting time?",
        "promptZh": "选出空缺处正确的动词形式。",
        "passageEn": "Could you ___ the meeting time?",
        "passageZh": "你能 ___ 会议时间吗？",
        "options": ["confirm", "to confirm", "confirmed"],
        "correct": [0],
        "optionFeedback": ["", "could 后接动词原形，不加 to。", "could 后接动词原形，不用过去式。"],
        "explanationZh": "情态动词 could 后接动词原形。could 在这里表达礼貌。",
        "successZh": "选对了：could 后用原形 confirm。",
        "hints": ["看 could 后面应该跟什么形式。", "情态动词后接动词原形。", "填 confirm。"],
        "teacherNote": "Could you + 动词原形是礼貌请求的骨架。换成 Would you mind 时要接动名词。",
    },
    "u02.s05": {
        "questionID": "q.eos2.u02.s05",
        "interaction": "assembly",
        "evidenceAbility": "writing",
        "stem": "请你确认会议时间，好吗？",
        "promptZh": "按顺序点选词块，组成完整的礼貌问句。可以撤回。",
        "modelAnswer": "Could you confirm the meeting time?",
        "chunks": ["the meeting", "Could", "time?", "confirm", "you"],
        "correctOrder": [1, 4, 3, 0, 2],
        "points": [
            pt("order", "语序完整", [r"(could|can|would)\s+you\s+(please\s+)?confirm\s+the\s+meeting\s+time\s*\?"],
               "structure", hint="语序是 Could you + confirm + the meeting time?"),
            pt("order_trap", "语序颠倒", [r"(could|can|would)\s+confirm\s+you"], "structure",
               hint="请求句应以 Could you 开头，再接动词。", trap=True),
            pt("chunk_request", "Could you", [r"\bcould you\b"], "request", required=False),
            pt("chunk_action", "confirm", [r"\bconfirm\b"], "action", required=False),
            pt("chunk_object", "the meeting time", [r"\bthe meeting time\b"], "object", required=False),
        ],
        "hints": ["先放表示请求的开头。", "接着是动作 confirm。", "最后是对象 the meeting time 和问号。"],
        "explanationZh": "Could you + 动词原形 + 对象？问句以问号结束。",
        "successZh": "组对了：Could you confirm the meeting time?",
        "sentenceStart": "Could you …",
        "teacherNote": "组句先定骨架：请求开头 + 动作 + 对象。语序错了意思会变，撤回重排比猜更快。",
    },
    "u02.s06": {
        "questionID": "q.eos2.u02.s06",
        "interaction": "speaking",
        "evidenceAbility": "speaking",
        "audioLine": 1,
        "audioZh": "你能确认一下会议时间吗？",
        "stem": "听一遍，然后试着自己说。",
        "promptZh": "先听示范，再开口说一遍。可以回听自己的录音，然后自评。",
        "modelAnswer": "Could you confirm the meeting time?",
        "points": [
            pt("request", "说出请求", [r"(could|can|would)\s+you\s+confirm"], "request", hint="说出 Could you confirm …"),
            pt("object", "说出对象", [r"\b(meeting time|time)\b"], "object", hint="补上 the meeting time。", required=False),
        ],
        "hints": ["按 Could you / confirm / the meeting time? 分三段读。", "重读 firm 和 time。", "示范：Could you confirm the meeting time?"],
        "explanationZh": "按 Could you / confirm / the meeting time? 分三段读，重读 firm 和 time。",
        "successZh": "已记录你的自评。",
        "board": [("Could you confirm the meeting time?", "你能确认一下会议时间吗？")],
        "checklist": ["我已完整开口说出一句", "说清了请求开头", "说出了确认动作", "说出了会议时间"],
        "teacherNote": "这一步只记录你实际开口的练习与自评，不产生发音分数，也不计独立口语成绩。",
    },
    "u02.s07": {
        "questionID": "q.eos2.u02.s07",
        "interaction": "choice",
        "evidenceAbility": "reading",
        "stem": "The meeting was at two. It now starts at three. What changed?",
        "promptZh": "读日程变更，选出正确的变化。",
        "passageEn": "The meeting was at two. It now starts at three.",
        "passageZh": "会议原定两点，现在三点开始。",
        "options": ["提前了一个小时", "改到了明天", "推迟了一个小时"],
        "correct": [2],
        "optionFeedback": ["两点到三点是推迟，不是提前。", "原文没有提到明天。", ""],
        "explanationZh": "was 表示原先的时间，now 引出新的时间。两点到三点，推迟一小时。",
        "successZh": "读对了：推迟了一个小时。",
        "hints": ["找出原来的时间和现在的时间。", "was 是原定，now 是现在。", "两点变三点，推迟一小时。"],
        "teacherNote": "读变更先找对比词：was / now。原时间与新时间一比，变化就出来了。",
    },
    "u02.s08": {
        "questionID": "q.eos2.u02.s08",
        "interaction": "writing",
        "evidenceAbility": "writing",
        "stem": "给同事写一句英文，礼貌地请对方确认会议时间。",
        "promptZh": "先自己写，再对照意图清单自评。未提交前不显示示范。",
        "modelAnswer": "Could you confirm the meeting time, please?",
        "points": [
            pt("request", "明确请求", [r"(could|can|would)\s+you\b"], "request", hint="用 Could you 提出请求。"),
            pt("action", "确认动作", [r"\bconfirm\b"], "action", hint="写出确认动作 confirm。"),
            pt("object", "确认对象", [r"\b(meeting|time|date)\b"], "object", hint="写明要确认的对象。"),
            pt("polite", "礼貌程度", [r"\bplease\b", r"\bkindly\b"], "polite", required=False),
        ],
        "hints": ["先写请求开头。", "再写动作 confirm。", "最后写对象 the meeting time。"],
        "explanationZh": "参考表达可以不同。检查有没有明确请求、确认动作和会议时间。",
        "successZh": "已记录你的自评。",
        "gate": {"requiresLatin": True, "patterns": []},
        "checklist": ["有明确请求（Could you / Can you / Would you mind）", "有确认动作 confirm", "写明会议时间", "语气礼貌"],
        "teacherNote": "写完先自查意图、动作、对象和礼貌程度，再决定自评。参考表达不要求照抄。",
    },
    "u02.s09": {
        "questionID": "q.eos2.u02.s09",
        "interaction": "choice",
        "evidenceAbility": "listening",
        "audioLine": 20,
        "audioZh": "我们两点见可以吗？",
        "stem": "同事希望改时间，你要确认具体时间。",
        "promptZh": "听同事的提议，选出最合适的回应。",
        "options": ["Thanks for the report.", "Sure. Just to confirm, do you mean two today?", "Please close the door."],
        "correct": [1],
        "optionFeedback": ["这句与改期无关。", "", "这句与改期无关。"],
        "explanationZh": "用 Just to confirm 接具体信息，给对方一个澄清的机会。",
        "successZh": "选对了：先确认具体时间。",
        "hints": ["对方提了时间，你需要确认哪一天。", "Just to confirm 用来核对具体信息。", "选包含 do you mean two today 的那句。"],
        "teacherNote": "改期后最容易漏的是日期。用 Just to confirm 把时间说完整，再让对方确认。",
    },
    "u02.r01": {
        "questionID": "q.eos2.u02.r01",
        "interaction": "writing",
        "evidenceAbility": "writing",
        "stem": "请把 “Confirm the time.” 改为礼貌的英文请求。",
        "promptZh": "现在不方便开口。写一句同样意思的礼貌请求。",
        "modelAnswer": "Could you confirm the time?",
        "points": [
            pt("request", "改为请求", [r"(could|can|would)\s+you\b", r"would you mind"], "request", hint="加上 Could you 或 Would you mind。"),
            pt("action", "保留动作", [r"\bconfirm\b"], "action", hint="保留 confirm。"),
            pt("object", "保留对象", [r"\b(time|date|meeting)\b"], "object", hint="保留 the time。"),
        ],
        "hints": ["把命令改成请求：加上 Could you。", "Would you mind 后接动名词。", "示范：Could you confirm the time?"],
        "explanationZh": "加上 Could you 或 Would you mind，留意后者接动名词。",
        "successZh": "已记录你的自评。",
        "gate": {"requiresLatin": True, "patterns": [r"(could|can|would)\s+you", r"would you mind"]},
        "checklist": ["以请求形式开头", "保留 confirm", "保留 the time"],
        "teacherNote": "静默改写替代开口练习，意思不变、语气变礼貌。原口语任务保留为待补。",
        "substitutesFor": "u02.s06",
    },
    "u02.x01": {
        "questionID": "q.eos2.u02.x01",
        "interaction": "choice",
        "evidenceAbility": "listening",
        "audioLine": 6,
        "audioZh": "请在五点前把报告发给我。",
        "stem": "这段话要求你完成什么？",
        "promptZh": "听一句话，选出要完成的动作。",
        "options": ["五点前发报告", "五点开会", "明天更新进度"],
        "correct": [0],
        "optionFeedback": ["", "by five 是最晚到五点，不是五点开会。", "原文没有提到明天。"],
        "explanationZh": "by five 是最晚到五点。辨认动作 send 和对象 report。",
        "successZh": "听对了：五点前发报告。",
        "hints": ["先抓动作词。", "by five 表示最晚时间。", "动作是 send the report。"],
        "teacherNote": "听指令先抓动作和对象，再抓最晚时间。by 和 at 的区别会改变要求。",
        "variantRole": "check",
    },
    "u02.x02": {
        "questionID": "q.eos2.u02.x02",
        "interaction": "choice",
        "evidenceAbility": "listening",
        "audioLine": 14,
        "audioZh": "你说的是十三还是三十？",
        "stem": "听到的是哪两个数字？",
        "promptZh": "听一句话，选出听到的两个数字。",
        "options": ["13 和 30", "14 和 40", "3 和 13"],
        "correct": [0],
        "optionFeedback": ["", "thirteen 的尾音是 /n/，thirty 以元音结尾；这里没有 14 或 40。", "没有出现 3。"],
        "explanationZh": "thirteen 的尾音是 /n/，thirty 以元音结尾。",
        "successZh": "听对了：13 和 30。",
        "hints": ["注意尾音是 /n/ 还是元音。", "thirteen 结尾有 /n/。", "是 13 和 30。"],
        "teacherNote": "数字听辨靠尾音：thirteen 有 /n/，thirty 以元音结尾。",
        "variantRole": "check",
    },
    "u02.x03": {
        "questionID": "q.eos2.u02.x03",
        "interaction": "choice",
        "evidenceAbility": "reading",
        "stem": "The build failed, so we need more time. 最恰当的进度说明是？",
        "promptZh": "读情况说明，选出最恰当的进度消息。",
        "passageEn": "The build failed, so we need more time.",
        "passageZh": "构建失败了，所以我们需要更多时间。",
        "options": ["Everything is ready.", "The build failed. We need more time.", "The demo was yesterday."],
        "correct": [1],
        "optionFeedback": ["与原文相反。", "", "与原文无关。"],
        "explanationZh": "先说明问题，再说明影响。",
        "successZh": "选对了：先说问题，再说影响。",
        "hints": ["先看发生了什么。", "再说影响是什么。", "选先说 build failed 的那句。"],
        "teacherNote": "进度消息的顺序是：先问题，再影响，最后下一步。",
        "variantRole": "check",
    },
    "u02.x04": {
        "questionID": "q.eos2.u02.x04",
        "interaction": "choice",
        "evidenceAbility": "listening",
        "audioLine": 18,
        "audioZh": "我们能把会议改到四点吗？",
        "stem": "同事想把会议改到几点？",
        "promptZh": "听一句话，选出最接近的意思。",
        "options": ["两点", "三点", "四点"],
        "correct": [2],
        "optionFeedback": ["这里说的是 four，不是 two。", "这里说的是 four，不是 three。", ""],
        "explanationZh": "move the meeting to four 的目标时间是四点。",
        "successZh": "听对了：改到四点。",
        "hints": ["注意听数字。", "four 是四点。", "改到四点。"],
        "teacherNote": "这是同族换题：结构相同、数字不同。已接触过同族材料时只作练习。",
        "variantRole": "variant",
        "variantOf": "u02.s01",
        "family": "u02.time.dialogue",
        "variantGroup": "u02.transfer",
        "evidencePolicy": "demo",
        "ability": "listening",
        "minutes": 4,
        "topicsInModule": ["K05.22.01", "K05.22.02", "K05.22.03", "K05.22.04", "K05.22.05"],
    },
    "u02.x05": {
        "questionID": "q.eos2.u02.x05",
        "interaction": "choice",
        "evidenceAbility": "reading",
        "stem": "Could you ___ the release date?",
        "promptZh": "选出空缺处正确的动词形式。",
        "passageEn": "Could you ___ the release date?",
        "passageZh": "你能 ___ 发布日期吗？",
        "options": ["confirms", "confirming", "confirm"],
        "correct": [2],
        "optionFeedback": ["could 后用原形，不用第三人称单数。", "could 后用原形，不用 -ing。", ""],
        "explanationZh": "换了宾语，could 后仍然用动词原形。",
        "successZh": "选对了：could 后用原形 confirm。",
        "hints": ["看 could 后面跟什么。", "情态动词后接原形。", "填 confirm。"],
        "teacherNote": "这是同族换题：换了宾语，结构不变。",
        "variantRole": "variant",
        "variantOf": "u02.s04",
        "family": "u02.request.phrase",
        "variantGroup": "u02.transfer",
        "evidencePolicy": "demo",
        "ability": "grammar",
        "minutes": 4,
        "topicsInModule": ["K03.13.01", "K03.13.02", "K03.13.03", "K03.13.04", "K03.13.05"],
    },
}

# 静默改写与补充练习的结构字段。内容定义在 STEPS，这里补齐训练分类、题族与知识地图挂接。
SUPPLEMENT_META = {
    "u02.r01": {
        "ability": "writing", "family": "u02.request.phrase", "variantGroup": "u02.teaching",
        "evidencePolicy": "selfCheck", "minutes": 6,
        "topicsInModule": ["K08.36.01", "K08.36.02", "K08.36.03", "K08.36.04"],
    },
    "u02.x01": {
        "ability": "listening", "family": "u02.deadline.request", "variantGroup": "u02.supplement",
        "evidencePolicy": "demo", "minutes": 5,
        "topicsInModule": ["K05.24.01", "K05.24.02", "K05.24.03", "K05.24.04"],
    },
    "u02.x02": {
        "ability": "listening", "family": "u02.number.pair", "variantGroup": "u02.supplement",
        "evidencePolicy": "demo", "minutes": 4,
        "topicsInModule": ["K05.22.01", "K05.22.02", "K05.22.03", "K05.22.04", "K05.22.05"],
    },
    "u02.x03": {
        "ability": "reading", "family": "u02.status.message", "variantGroup": "u02.supplement",
        "evidencePolicy": "demo", "minutes": 5,
        "topicsInModule": ["K03.15.01", "K03.15.02", "K03.15.03", "K03.15.04", "K03.15.05"],
    },
}

SCENES = [
    {
        "id": "scene.eos2.meeting",
        "moduleID": "K09.42",
        "category": "会议",
        "title": "会议改期",
        "context": "与 Alex 敲定会议时间",
        "rounds": [
            {
                "prompt": "Can we meet at two?",
                "promptZh": "我们两点见可以吗？",
                "audioLine": 20,
                "options": ["Sure. Two today?", "We shipped it yesterday."],
                "correct": 0,
                "explanationZh": "先确认具体时间，再决定是否结束对话。",
            },
            {
                "prompt": "Yes, two this afternoon.",
                "promptZh": "对，今天下午两点。",
                "audioLine": None,
                "options": ["Great. See you then.", "What color is it?"],
                "correct": 0,
                "explanationZh": "确认具体时间后，用 See you then 结束对话。",
            },
        ],
        "note": "场景选择计为理解练习，不产生口语成绩。",
    },
    {
        "id": "scene.eos2.release",
        "moduleID": "K09.43",
        "category": "开发",
        "title": "确认发布计划",
        "context": "提出测试条件，再确认日期",
        "rounds": [
            {
                "prompt": "Can we deploy on Friday?",
                "promptZh": "我们周五能发布吗？",
                "audioLine": 21,
                "options": ["The screen is blue.", "Yes, if the tests pass."],
                "correct": 1,
                "explanationZh": "先用 if 说明条件。",
            },
            {
                "prompt": "When will you have the results?",
                "promptZh": "你什么时候能拿到结果？",
                "audioLine": None,
                "options": ["I will update you by noon.", "Yes, the coffee is hot."],
                "correct": 0,
                "explanationZh": "再用 by 交代最晚更新时间。",
            },
        ],
        "note": "场景选择计为理解练习，不产生口语成绩。",
    },
    {
        "id": "scene.eos2.daily",
        "moduleID": "K09.41",
        "category": "生活",
        "title": "接待来访同事",
        "context": "听懂需要并回应",
        "rounds": [
            {
                "prompt": "Could I have a glass of water, please?",
                "promptZh": "能给我一杯水吗？",
                "audioLine": 22,
                "options": ["Of course. Still or sparkling?", "No, I am a developer."],
                "correct": 0,
                "explanationZh": "先答应，再确认需求。",
            },
            {
                "prompt": "Still, please.",
                "promptZh": "不含气的，谢谢。",
                "audioLine": None,
                "options": ["What is the deadline?", "Here you go."],
                "correct": 1,
                "explanationZh": "still water 是不含气的水。递给对方时可以说 Here you go。",
            },
        ],
        "note": "场景选择计为理解练习，不产生口语成绩。",
    },
]

# 预算档位对应的课内步骤。原型按档位固定选课，应用侧只做过滤、替代与到期复习插入。
BUDGETS = {
    "5": ["u02.s02"],
    "15": ["u02.s01", "u02.s03"],
    "30": ["u02.s01", "u02.s04", "u02.s06", "u02.s08"],
    "60": ["u02.s01", "u02.s02", "u02.s03", "u02.s04", "u02.s05", "u02.s06", "u02.s07", "u02.s08", "u02.s09"],
}

LEVELS = [
    {"id": "L0", "title": "起步", "focus": "音节和数字", "task": "分辨 13 与 30", "startStep": "u02.x02"},
    {"id": "A1", "title": "入门", "focus": "请求澄清", "task": "确认会议时间", "startStep": "u02.s01"},
    {"id": "A2", "title": "基础", "focus": "日期与期限", "task": "听懂截止时间", "startStep": "u02.x01"},
    {"id": "B1", "title": "独立", "focus": "说明问题", "task": "汇报构建失败", "startStep": "u02.x03"},
    {"id": "B2", "title": "工作沟通", "focus": "方案讨论", "task": "协商测试范围", "startStep": None},
    {"id": "C1", "title": "进阶", "focus": "观点整合", "task": "主持技术评审", "startStep": None},
    {"id": "C2", "title": "精通", "focus": "语域与隐含意义", "task": "跨文化谈判", "startStep": None},
]

# 起点自测：原型只演示三道客观题，按第一处薄弱点给出建议起点。
PLACEMENT_STEPS = ["u02.x02", "u02.x01", "u02.x03"]

UNITS = [
    {"id": "U01", "task": "没听清时请求重复", "key": "Could you repeat that?", "grammar": "情态动词", "transfer": "电话里核对名字", "status": "editorial-preview", "lessonID": "eos2.work.u01.l01"},
    {"id": "U02", "task": "确认时间", "key": "Could you confirm …?", "grammar": "问句", "transfer": "核对评审时间与时区", "status": "editorial-preview", "lessonID": LESSON_ID},
    {"id": "U03", "task": "确认范围", "key": "Do you mean …?", "grammar": "指代", "transfer": "排除一个不在范围内的需求", "status": "editorial-preview", "lessonID": "eos2.work.u03.l01"},
    {"id": "U04", "task": "报告进度", "key": "We are working on …", "grammar": "进行时", "transfer": "说明当前阻塞项", "status": "editorial-preview", "lessonID": "eos2.work.u04.l01"},
    {"id": "U05", "task": "说明故障", "key": "The build failed because …", "grammar": "过去时与原因", "transfer": "解释影响和应急措施", "status": "editorial-preview", "lessonID": "eos2.work.u05.l01"},
    {"id": "U06", "task": "商量延期", "key": "Can we move … to …?", "grammar": "时间介词", "transfer": "改期后写跟进消息", "status": "editorial-preview", "lessonID": "eos2.work.u06.l01"},
    {"id": "U07", "task": "确认数据", "key": "Does this include …?", "grammar": "数量和限定", "transfer": "核对库存口径和时间范围", "status": "editorial-preview", "lessonID": "eos2.work.u07.l01"},
    {"id": "U08", "task": "协调发布", "key": "If the tests pass …", "grammar": "条件", "transfer": "带条件地承诺下一次更新时间", "status": "editorial-preview", "lessonID": "eos2.work.u08.l01"},
]

TEACHING = [
    ("Can we move the meeting to three this afternoon?", "我们能把会议改到今天下午三点吗？", "move … to 表示改到；three this afternoon 是今天下午三点。"),
    ("Could you confirm the meeting time?", "你能确认一下会议时间吗？", "Could you + 动词原形，礼貌请求。"),
    ("Sure. Just to confirm, do you mean two today?", "好的。确认一下，你是说今天两点吗？", "Just to confirm 用来核对具体信息。"),
]

# 与原生界面一致的 U02 步骤标题与能力标签；新增单元自带同名字段。
U02_TITLES = {
    "s01": "先听，再选时间",
    "s02": "辨别单词重音",
    "s03": "记住 confirm",
    "s04": "礼貌地提出请求",
    "s05": "组出完整问句",
    "s06": "开口确认时间",
    "s07": "看懂会议变更",
    "s08": "写一条确认消息",
    "s09": "回应同事的改期请求",
    "r01": "改写请求",
    "x01": "听懂截止时间",
    "x02": "数字听辨",
    "x03": "阅读短消息",
    "x04": "确认新的会议时间",
    "x05": "确认发布日期",
}
U02_ABILITY_LABELS = {
    "s01": "听力", "s02": "发音", "s03": "词汇", "s04": "语法", "s05": "句型",
    "s06": "口语", "s07": "阅读", "s08": "写作", "s09": "实战", "r01": "写作",
    "x01": "听辨", "x02": "听辨", "x03": "认读", "x04": "听辨", "x05": "认读",
}
EXPRESSIONS = {
    "u02": ("Could you confirm the meeting time?", "可以请你确认一下会议时间吗？", "confirm"),
    "u01": ("Could you repeat that, please?", "你能再说一遍吗？", "repeat"),
    "u03": ("Is this change in scope?", "这个改动在范围内吗？", "scope"),
    "u04": ("Here is a short progress update.", "这里有一份简短的进度更新。", "progress"),
    "u05": ("The test failed with an error message.", "测试失败并报了一条错误信息。", "error"),
    "u06": ("Can we move the deadline to Friday?", "我们能把报告截止时间改到周五吗？", "move"),
    "u07": ("Please check the total number of items.", "请核对商品的总数。", "check"),
    "u08": ("We will release the new version after the tests.", "测试之后我们会发布新版本。", "release"),
}


def load_design() -> dict:
    return json.loads(DESIGN.read_text(encoding="utf-8"))


def step_records(design: dict) -> list[dict]:
    """合并设计稿与内容定义。设计稿字段优先，缺内容直接报错。"""
    records: list[dict] = []
    for step in design["steps"]:
        key = step["stepKey"]
        if key not in STEPS:
            raise SystemExit(f"设计稿步骤缺少内容定义：{key}")
        content = STEPS[key]
        records.append({
            "stepKey": key,
            "questionID": content["questionID"],
            "objectiveID": step["objectiveID"],
            "ability": step["ability"],
            "evidenceAbility": content["evidenceAbility"],
            "interaction": content["interaction"],
            "minutes": step["minutes"],
            "prompt": step["prompt"],
            "family": step["family"],
            "variantGroup": step["variantGroup"],
            "evidencePolicy": step["evidencePolicy"],
            "reviewStatus": step["reviewStatus"],
            "topicsInModule": step["topicsInModule"],
            "variantRole": content.get("variantRole", "check"),
            **{k: v for k, v in content.items() if k not in {"questionID", "evidenceAbility", "interaction", "variantRole"}},
        })
    for key, content in STEPS.items():
        if any(r["stepKey"] == key for r in records):
            continue
        content = {**content, **SUPPLEMENT_META.get(key, {})}
        records.append({
            "stepKey": key,
            "questionID": content["questionID"],
            "objectiveID": "eos2.confirm.meeting",
            "ability": content["ability"],
            "evidenceAbility": content["evidenceAbility"],
            "interaction": content["interaction"],
            "minutes": content["minutes"],
            "prompt": content["stem"],
            "family": content["family"],
            "variantGroup": content["variantGroup"],
            "evidencePolicy": content["evidencePolicy"],
            "reviewStatus": "needs-review",
            "topicsInModule": content["topicsInModule"],
            "variantRole": content.get("variantRole", "check"),
            **{k: v for k, v in content.items() if k not in {"questionID", "evidenceAbility", "interaction", "variantRole", "ability", "minutes", "family", "variantGroup", "evidencePolicy", "topicsInModule"}},
        })
    order = [s["stepKey"] for s in design["steps"]] + ["u02.r01", "u02.x01", "u02.x02", "u02.x03", "u02.x04", "u02.x05"]
    by_key = {r["stepKey"]: r for r in records}
    return [by_key[k] for k in order]


def unit_key(lesson_id: str) -> str:
    return lesson_id.split(".")[2]


def extra_kps(lesson_id: str, title: str) -> dict:
    unit = unit_key(lesson_id)
    return {
        "listening": (f"kp.eos2_{unit}.listening", f"听清{title}的关键信息"),
        "reading": (f"kp.eos2_{unit}.reading", f"读懂{title}的表达与语境"),
        "writing": (f"kp.eos2_{unit}.writing", f"写出{title}的英文表达"),
        "speaking": (f"kp.eos2_{unit}.speaking", f"开口完成{title}的表达"),
    }


def expression_of(unit: str) -> dict:
    en, zh, focus = EXPRESSIONS[unit.lower()]
    return {"en": en, "zh": zh, "focusWord": focus}


def u02_lesson(design: dict, records: list[dict]) -> dict:
    return {
        "lessonID": design["lessonID"],
        "unitID": "U02",
        "title": "确认会议时间",
        "objective": design["objective"],
        "level": design["level"],
        "intent": design["intent"],
        "prerequisites": design["prerequisites"],
        "budgetMinutes": design["budgetMinutes"],
        "wordLinks": design["wordLinks"],
        "records": records,
        "budgets": BUDGETS,
        "variants": {"u02.s01": "u02.x04", "u02.s04": "u02.x05"},
        "silentSubstitutes": {"u02.s06": "u02.r01"},
        "teaching": TEACHING,
        "kps": KPS,
        "goal": "在改期后听清新时间并礼貌确认",
        "objectiveText": "Could you confirm the meeting time? → Sure. Just to confirm, do you mean two today?",
        "explanation": "改期后先听清新时间，再用 Could you confirm …? 核对；确认具体日期后结束对话。",
        "examTip": "礼貌请求可以是 Can you、Could you 或 Would you mind + doing。漏掉日期会改变事实。",
        "nextHint": "先听清时间，再确认，最后写一条对方可以行动的消息。",
        "expression": expression_of("u02"),
    }


def extra_lesson(spec: dict) -> dict:
    unit = spec["unitID"].lower()
    return {
        "lessonID": spec["lessonID"],
        "unitID": spec["unitID"],
        "title": spec["title"],
        "objective": spec["objective"],
        "level": spec.get("level", "A1"),
        "intent": spec["intent"],
        "prerequisites": spec["prerequisites"],
        "budgetMinutes": spec["budgetMinutes"],
        "wordLinks": spec["wordLinks"],
        "records": spec["records"],
        "budgets": spec["budgets"],
        "variants": spec["variants"],
        "silentSubstitutes": spec["silentSubstitutes"],
        "teaching": spec["teaching"],
        "kps": extra_kps(spec["lessonID"], spec["title"]),
        "goal": spec["objective"],
        "objectiveText": f"{spec['key']} · {spec['grammar']}",
        "explanation": f"{spec['title']}：先听懂关键信息，再按 {spec['key']} 组织表达；本课为编辑预览，未经审校。",
        "examTip": f"留意{spec['grammar']}在职场沟通中的用法：{spec['transfer']}。",
        "nextHint": "先完成听力与词义，再练组句、口语和写作，最后用补充练习核对。",
        "expression": expression_of(unit),
    }


def build_pack(lessons: list[dict], out_zip: Path) -> Path:
    b = PackBuilder(
        pack_id=PACK_ID,
        version=PACK_VERSION,
        title="EnglishOS 2.0 预览课包 · 八个单元",
        summary="2.0 编辑预览课包：U01–U08 八个单元，每单元九步核心内容、一个静默替代与五个补充练习。全部题目为编辑预览状态，未经语言审校与听审，只作练习，不计入正式成绩。",
        license_text="自编预览内容；示范音频由 macOS 系统英语语音合成，待听审，仅用于学习示范。",
        attribution="EnglishOS 课程组（预览）",
        released_at="2026-12-22",
        content_version_id=CONTENT_VERSION_ID,
        min_client="1.0.0",
        required_packs=[],
        out_dir="/tmp/englishos-v2-preview-pack",
    )
    b.content["sources"].append({
        "id": SOURCE_ID,
        "title": "EnglishOS 2.0 U01–U08 职场沟通（预览）",
        "organization": "EnglishOS 课程组",
        "url": "",
        "license": "自编预览内容",
        "attribution": "EnglishOS 课程组",
        "notes": "U02 来自确认版原型与 Lesson-U02.json，其余单元为自编编辑预览内容；全部未审校，不得进入正式发行包。",
    })
    b.content["courses"].append({
        "id": COURSE_ID, "stage": "A1", "seq": 1, "title": "2.0 预览 · 职场沟通",
        "summary": "U01–U08 八个单元的编辑预览课程。全部内容未经审校，只作练习。", "installed": True, "kind": "core",
    })
    for seq, lesson_data in enumerate(lessons, start=1):
        lesson_id = lesson_data["lessonID"]
        b.content["lessons"].append({
            "id": lesson_id, "courseId": COURSE_ID, "seq": seq, "title": lesson_data["title"],
            "goal": lesson_data["goal"], "objective": lesson_data["objectiveText"],
            "minutes": lesson_data["budgetMinutes"], "kind": "lesson", "primaryAbility": "listening",
            "prereq": lesson_data["prerequisites"], "teaching": [],
            "explanation": lesson_data["explanation"], "examTip": lesson_data["examTip"],
            "nextHint": lesson_data["nextHint"], "installed": True,
        })
        for ability, (kp_id, title) in lesson_data["kps"].items():
            b.content["knowledgePoints"].append({
                "id": kp_id, "lessonId": lesson_id, "ability": ability, "title": title,
                "difficulty": "basic", "kind": "intent", "targetId": None,
            })

    # 示范音频只登记媒体，不写入句子表，避免答案与板书进入普通搜索。
    used_lines: dict[int, str] = {}
    for lesson_data in lessons:
        for record in lesson_data["records"]:
            if record.get("audioLine") is not None:
                used_lines[record["audioLine"]] = record["audioZh"]
    for scene in SCENES:
        for rnd in scene["rounds"]:
            if rnd["audioLine"] is not None:
                used_lines[rnd["audioLine"]] = rnd["promptZh"]
    for index in sorted(used_lines):
        text = AUDIO_LINES[index]
        b.audio(audio_id(index), f"line{index:02d}", text, voice="Samantha", rate=165, kind="audio_sentence")
    for lesson_data in lessons:
        for record in lesson_data["records"]:
            if record.get("audioLine") is None and record.get("audioEn"):
                step_key = record["stepKey"]
                b.audio(f"a.eos2.{step_key}", f"audio_{step_key.replace('.', '_')}", record["audioEn"],
                        voice="Samantha", rate=165, kind="audio_sentence")

    for lesson_data in lessons:
        lesson_id = lesson_data["lessonID"]
        unit = unit_key(lesson_id)
        for i, (en, zh, note) in enumerate(lesson_data["teaching"]):
            if unit == "u02":
                aid = b.audio(f"a.eos2.teach{i + 1}", f"teach{i + 1}", en, voice="Samantha", rate=165, kind="audio_sentence")
            else:
                aid = b.audio(f"a.eos2.teach.{unit}.{i + 1}", f"teach_{unit}_{i + 1}", en, voice="Samantha", rate=165, kind="audio_sentence")
            for lesson in b.content["lessons"]:
                if lesson["id"] == lesson_id:
                    lesson["teaching"].append({
                        "id": f"teach.{lesson_id}.{i + 1}", "en": en, "zh": zh, "note": note,
                        "audioId": aid, "voice": "Samantha",
                    })

    for lesson_data in lessons:
        lesson_id = lesson_data["lessonID"]
        kps = lesson_data["kps"]
        for record in lesson_data["records"]:
            qid = record["questionID"]
            ability = record["evidenceAbility"]
            kp_id = kps[ability][0]
            payload: dict = {"promptZh": record["promptZh"]}
            if record.get("audioLine") is not None:
                payload["audioId"] = audio_id(record["audioLine"])
                payload["audioText"] = AUDIO_LINES[record["audioLine"]]
                payload["audioZh"] = record["audioZh"]
            elif record.get("audioEn"):
                payload["audioId"] = f"a.eos2.{record['stepKey']}"
                payload["audioText"] = record["audioEn"]
                payload["audioZh"] = record["audioZh"]
            if record["interaction"] == "choice":
                kind = "listening_choice" if ability == "listening" else "reading_choice"
                payload["options"] = [{"text": text} for text in record["options"]]
                payload["correctIndices"] = record["correct"]
                payload["optionFeedback"] = record["optionFeedback"]
                payload["explanationZh"] = record["explanationZh"]
                payload["successZh"] = record["successZh"]
                payload["hints"] = record["hints"]
                if kind == "reading_choice":
                    payload["passageEn"] = record["passageEn"]
                    payload["passageZh"] = record["passageZh"]
            else:
                kind = "speaking_response" if ability == "speaking" else "writing_prompt"
                payload["modelAnswer"] = record["modelAnswer"]
                payload["points"] = record["points"]
                payload["hints"] = record["hints"]
                payload["explanationZh"] = record["explanationZh"]
                payload["successZh"] = record["successZh"]
                if record.get("sentenceStart"):
                    payload["sentenceStart"] = record["sentenceStart"]
                board = []
                for i, (en, zh) in enumerate(record.get("board", [])):
                    aid = b.audio(f"a.eos2.board.{record['stepKey']}.{i + 1}", f"board_{record['stepKey'].replace('.', '_')}_{i + 1}",
                                  en, voice="Samantha", rate=165, kind="audio_sentence")
                    board.append({"en": en, "zh": zh, "audioId": aid})
                if board:
                    payload["board"] = board
            b.content["questions"].append({
                "id": qid, "lessonId": lesson_id, "knowledgePointId": kp_id, "ability": ability,
                "kind": kind, "difficulty": "basic", "seq": int(record["stepKey"][-2:]) if record["stepKey"][-2:].isdigit() else 1,
                "sourceFamily": record["family"], "variantRole": record["variantRole"],
                "status": "editorial-preview", "stem": record["stem"], "payload": payload, "rubricVersion": "r1",
            })
    return b.write(out_zip)


def manifest_step(record: dict) -> dict:
    suffix = record["stepKey"].split(".")[1]
    entry = {
        "stepKey": record["stepKey"],
        "questionID": record["questionID"],
        "objectiveID": record["objectiveID"],
        "ability": record["ability"],
        "evidenceAbility": record["evidenceAbility"],
        "interaction": record["interaction"],
        "minutes": record["minutes"],
        "title": record.get("title") or U02_TITLES[suffix],
        "abilityLabel": record.get("abilityLabel") or U02_ABILITY_LABELS[suffix],
        "prompt": record["prompt"],
        "family": record["family"],
        "variantGroup": record["variantGroup"],
        "evidencePolicy": record["evidencePolicy"],
        "reviewStatus": record["reviewStatus"],
        "topicsInModule": record["topicsInModule"],
        "hints": record["hints"],
        "teacherNote": record["teacherNote"],
    }
    for key in ("audioLine", "audioZh", "chunks", "correctOrder", "wordLinks", "substitutesFor", "variantOf"):
        if key in record:
            entry[key] = record[key]
    if record["interaction"] == "writing" and record.get("gate"):
        entry["gate"] = record["gate"]
    if record.get("checklist"):
        entry["checklist"] = record["checklist"]
    if record.get("audioLine") is not None:
        entry["audioID"] = audio_id(record["audioLine"])
        entry["audioText"] = AUDIO_LINES[record["audioLine"]]
    elif record.get("audioEn"):
        entry["audioID"] = f"a.eos2.{record['stepKey']}"
        entry["audioText"] = record["audioEn"]
    return entry


def build_manifest(lessons: list[dict]) -> dict:
    lesson_entries = []
    for lesson_data in lessons:
        prefix = unit_key(lesson_data["lessonID"])
        entries = [manifest_step(r) for r in lesson_data["records"]]
        lesson_entries.append({
            "lessonID": lesson_data["lessonID"],
            "courseID": COURSE_ID,
            "unitID": lesson_data["unitID"],
            "title": lesson_data["title"],
            "objective": lesson_data["objective"],
            "level": lesson_data["level"],
            "intent": lesson_data["intent"],
            "prerequisites": lesson_data["prerequisites"],
            "budgetMinutes": lesson_data["budgetMinutes"],
            "wordLinks": lesson_data["wordLinks"],
            "expression": lesson_data["expression"],
            "steps": [e for e in entries if e["stepKey"].startswith(f"{prefix}.s")],
            "silentSubstitute": next(e for e in entries if e["stepKey"] == f"{prefix}.r01"),
            "supplementary": [e for e in entries if e["stepKey"].startswith(f"{prefix}.x")],
            "budgets": lesson_data["budgets"],
            "variants": lesson_data["variants"],
            "silentSubstitutes": lesson_data["silentSubstitutes"],
        })

    scenes = []
    for scene in SCENES:
        rounds = []
        for rnd in scene["rounds"]:
            item = {
                "prompt": rnd["prompt"],
                "promptZh": rnd["promptZh"],
                "options": rnd["options"],
                "correct": rnd["correct"],
                "explanationZh": rnd["explanationZh"],
            }
            if rnd["audioLine"] is not None:
                item["audioID"] = audio_id(rnd["audioLine"])
            rounds.append(item)
        scenes.append({
            "id": scene["id"], "moduleID": scene["moduleID"], "category": scene["category"],
            "title": scene["title"], "context": scene["context"], "note": scene["note"], "rounds": rounds,
        })

    first = lesson_entries[0]
    return {
        "schema": "englishos.v2-preview/2",
        "version": "2.0.0",
        "packId": PACK_ID,
        "packVersion": PACK_VERSION,
        "contentVersionId": CONTENT_VERSION_ID,
        "status": "editorial-preview",
        "reviewStatus": "needs-review",
        "evidenceNote": "全部步骤为 demo 或 selfCheck，只能作为练习，不计入正式成绩。",
        "lesson": first,
        "lessons": lesson_entries,
        "variants": first["variants"],
        "budgets": first["budgets"],
        "silentSubstitutes": first["silentSubstitutes"],
        "placement": {"steps": PLACEMENT_STEPS, "note": "三道客观题，只给建议起点；说写分项保持未评估。"},
        "levels": LEVELS,
        "units": UNITS,
        "scenes": scenes,
    }


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true", help="只校验，不写文件")
    args = parser.parse_args()

    design = load_design()
    records = step_records(design)
    lessons = [u02_lesson(design, records)] + [extra_lesson(spec) for spec in EXTRA_LESSONS]
    manifest = build_manifest(lessons)
    payload = json.dumps(manifest, ensure_ascii=False, indent=1) + "\n"

    if args.check:
        if not MANIFEST_OUT.exists() or not PACK_OUT.exists():
            print("FAIL 缺少预览产物", file=sys.stderr)
            return 1
        if MANIFEST_OUT.read_text(encoding="utf-8") != payload:
            print("FAIL 预览清单与源不一致，请重新生成", file=sys.stderr)
            return 1
        print("OK 预览清单与源一致")
        return 0

    PACK_OUT.parent.mkdir(parents=True, exist_ok=True)
    build_pack(lessons, PACK_OUT)
    MANIFEST_OUT.write_text(payload, encoding="utf-8")
    total_steps = sum(len(lesson["records"]) for lesson in lessons)
    print(f"OK 写入 {PACK_OUT.relative_to(ROOT)} ({PACK_OUT.stat().st_size / 1024:.0f} KB)")
    print(f"OK 写入 {MANIFEST_OUT.relative_to(ROOT)}：{len(lessons)} 个单元 / {total_steps} 步骤 / {len(SCENES)} 场景 / {len(LEVELS)} 级别")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
