#!/usr/bin/env python3
"""构建 B02 拼读体验包（示例主题扩展包），用于验证“从磁盘导入主题包”的完整流程。

用法：python3 Tools/build_b02_demo_pack.py [输出 zip 路径]
默认输出到 Tools/out/B02-拼读体验包.eospack（不随应用分发）。
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from pack_builder import PackBuilder  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_OUT = ROOT / "Tools" / "out" / "B02-拼读体验包.eospack"


def pt(pid, label, anyof, kind, hint=None, required=True, trap=False):
    d = {"id": pid, "label": label, "anyOf": anyof, "kind": kind, "required": required}
    if hint:
        d["hintZh"] = hint
    if trap:
        d["trap"] = True
    return d


def build(out_zip: Path, *, builder=None):
    b = builder or PackBuilder(
        pack_id="B02", version="1.0.0",
        title="B02 拼读体验包（示例）",
        summary="示例主题扩展包：B02《把声音和文字连起来》第 1 课「拼读姓名」，含 2 道听力检查、1 道口头回应与词卡。用于演示从磁盘导入主题包。",
        license_text="自编示例内容；示例音频由 macOS 系统英语语音合成，仅用于学习示范。",
        attribution="EnglishOS 示例扩展包",
        released_at="2026-12-19", content_version_id="cv.B02.demo.1.0.0",
        required_packs=[],
        out_dir="/tmp/englishos-b02-demo-pack",
    )
    b.content["sources"].append({
        "id": "src.englishos.b02.demo", "title": "EnglishOS B02 拼读姓名示例课", "organization": "EnglishOS 课程组",
        "url": "", "license": "自编示例内容", "attribution": "EnglishOS 课程组", "notes": "演示主题包导入；未经审校，不进入正式发行包。",
    })
    b.content["courses"].append({
        "id": "B02", "stage": "L0", "seq": 2, "title": "把声音和文字连起来",
        "summary": "示例包：已安装第 1 课「拼读姓名」；其余课时待补齐", "installed": True, "kind": "core",
    })
    b.content["lessons"].append({
        "id": "B02-01", "courseId": "B02", "seq": 1, "title": "拼读姓名", "goal": "听清并拼出姓名的字母",
        "objective": "Can you spell your name? → Sure. J-A-C-K.", "minutes": 5, "kind": "lesson",
        "primaryAbility": "listening", "prereq": ["spell", "name"],
        "teaching": [], "explanation": "拼读姓名时逐字母读，每个字母单独发音；听不清时可以请对方再说一遍，也可以复述确认。",
        "examTip": "注意 J 和 G 容易混；J-A-C-K 与 J-A-K-E 的第三、四个字母不同。",
        "nextHint": "先听清要拼写什么，再逐个字母确认。", "installed": True,
    })
    teaching = [
        ("Can you spell your name?", "你能拼一下你的名字吗？", "spell 拼写；name 名字。"),
        ("Sure. J-A-C-K.", "当然。J-A-C-K。", "逐个字母读出来。"),
        ("Is it J-A-C-K?", "是 J-A-C-K 吗？", "确认拼写用 Is it…?"),
    ]
    for i, (en, zh, note) in enumerate(teaching):
        sid = f"s.B02-01.t{i + 1}"
        aid = b.sentence(sid, en, zh, "B02-01", "teaching", source_id="src.englishos.b02.demo")
        for lesson in b.content["lessons"]:
            if lesson["id"] == "B02-01":
                lesson["teaching"].append({"id": f"teach.B02-01.{i + 1}", "en": en, "zh": zh, "note": note, "audioId": aid, "voice": "Samantha"})

    kps = [
        ("kp.b02_01.listening", "B02-01", "listening", "听清要拼写的名字和字母"),
        ("kp.b02_01.speaking", "B02-01", "speaking", "拼出姓名并确认"),
    ]
    for kp_id, lesson_id, ability, title in kps:
        b.content["knowledgePoints"].append({"id": kp_id, "lessonId": lesson_id, "ability": ability, "title": title, "difficulty": "basic", "kind": "intent", "targetId": None})

    def listening(qid, fam, seq, stem, audio_text, audio_zh, options, feedback, explanation, success):
        sid = "s." + qid
        aid = b.sentence(sid, audio_text, audio_zh, "B02-01", "check_audio", source_id="src.englishos.b02.demo")
        b.content["questions"].append({
            "id": qid, "lessonId": "B02-01", "knowledgePointId": "kp.b02_01.listening", "ability": "listening",
            "kind": "listening_choice", "difficulty": "basic", "seq": seq, "sourceFamily": fam, "variantRole": "check",
            "status": "published", "stem": stem,
            "payload": {"promptZh": "听一句话，选出最接近的意思。", "audioId": aid, "audioText": audio_text, "audioZh": audio_zh,
                        "options": [{"text": o} for o in options], "correctIndices": [0], "optionFeedback": feedback,
                        "explanationZh": explanation, "successZh": success},
            "rubricVersion": "r1",
        })

    listening("q.b02_01.l1", "fam.b02_01.l1", 1, "同事请你做什么？", "Can you spell your name?", "你能拼一下你的名字吗？",
              ["你能拼一下你的名字吗？", "你叫什么名字？", "你的名字怎么读？"],
              ["", "spell 是拼写，不只是问叫什么名字。", "消息请你说出每个字母，不是问发音。"],
              "spell 拼写、name 名字。Can you spell… 是请你拼出来。", "听对了：请你拼一下名字。")
    listening("q.b02_01.l2", "fam.b02_01.l2", 2, "对方拼的是哪个名字？", "It's J, A, C, K.", "是 J-A-C-K。",
              ["J-A-C-K", "J-A-K-E", "G-A-C-K"],
              ["", "第三个字母是 C，不是 K；结尾是 C-K。", "第一个字母是 J，不是 G。"],
              "逐个字母听：J、A、C、K。J 和 G 容易混，C 和 K 要分清。", "听对了：J-A-C-K。")

    sid = "s.q.b02_01.sp.prompt"
    aid = b.sentence(sid, "Can you spell your name?", "你能拼一下你的名字吗？", "B02-01", "check_audio", source_id="src.englishos.b02.demo")
    board = []
    for i, (en, zh, wid) in enumerate([("Sure. J-A-C-K.", "当然。J-A-C-K。", "spell")]):
        bid = f"s.q.b02_01.sp.board.{i + 1}"
        baid = b.sentence(bid, en, zh, "B02-01", "board", source_id="src.englishos.b02.demo")
        board.append({"en": en, "zh": zh, "audioId": baid, "wordId": wid})
    points = [
        pt("agree", "答应对方", [r"\b(sure|okay|ok|yes|no problem|of course|i can|of course i can)\b"], "commitment", hint="先答应对方，比如 Sure."),
        pt("spell", "拼出 J-A-C-K", [r"j[\s\-\.]*a[\s\-\.]*c[\s\-\.]*k"], "action", hint="逐个字母拼出：J-A-C-K。"),
        pt("confirm", "请对方确认拼写", [r"\bis it\b.*\b(j|a|c|k)\b", r"\bdoes that match\b", r"\bcorrect\b", r"\bright\b"], "polite", hint="可以用 Is it J-A-C-K? 向对方确认。", required=False),
    ]
    b.content["questions"].append({
        "id": "q.b02_01.sp", "lessonId": "B02-01", "knowledgePointId": "kp.b02_01.speaking", "ability": "speaking",
        "kind": "speaking_response", "difficulty": "basic", "seq": 1, "sourceFamily": "fam.b02_01.sp", "variantRole": "check",
        "status": "published", "stem": "拼出你的名字并确认",
        "payload": {
            "promptZh": "同事请你拼一下名字。拼出 J-A-C-K，并向对方确认。",
            "audioId": aid, "audioText": "Can you spell your name?", "audioZh": "你能拼一下你的名字吗？",
            "modelAnswer": "Sure. J-A-C-K. Is it J-A-C-K?", "acceptedAnswers": ["Sure. J-A-C-K.", "Yes. J-A-C-K, right?"],
            "sentenceStart": "Sure. J-A-C-K…", "points": points,
            "hints": ["再听一次：对方请你 spell your name。", "中文提示：当然，J-A-C-K。对吗？", "句首：Sure. J-A-C-K…"],
            "explanationZh": "先答应，再逐个字母拼出 J-A-C-K，最后用 Is it…? 或 …, right? 确认。",
            "successZh": "拼读清楚，也向对方确认了拼写。", "board": board, "boardLinkWord": "spell",
        },
        "rubricVersion": "r1",
    })
    for i, a in enumerate(["Sure. J-A-C-K.", "Yes. J-A-C-K, right?"]):
        b.content["answerVariants"].append({"id": f"av.q.b02_01.sp.{i + 1}", "questionId": "q.b02_01.sp", "text": a, "note": "可接受变体"})

    # 词卡
    b.sentence("s.ex.spell", "Can you spell your name?", "你能拼一下你的名字吗？", "B02-01", "example", source_id="src.englishos.b02.demo")
    b.word("spell", "spell", "动词", "/spel/",
           [{"cn": "拼写，拼读", "en": "to say or write the letters of a word in order", "keywords": ["拼写", "拼读", "拼"]}],
           forms=[("spells", "third_person"), ("spelled", "past"), ("spelled", "past_participle"), ("spelling", "gerund")],
           phrases=[("spell your name", "拼写你的名字")], examples=["s.ex.spell", "s.B02-01.t1"])
    b.word("name", "name", "名词", "/neɪm/",
           [{"cn": "名字，姓名", "en": "the word or words that a person or thing is called", "keywords": ["名字", "姓名", "名称"]}],
           forms=[("names", "plural")], examples=["s.B02-01.t1", "s.B02-01.t2"])

    return b.write(out_zip)


if __name__ == "__main__":
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else DEFAULT_OUT
    result = build(out)
    print(f"已生成 {result} ({result.stat().st_size / 1024:.0f} KB)")
