"""Helpers and validation schema for Stage Learning content (Python 3.9 compatible)."""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ROADMAP_PATH = ROOT / "Docs/v2.1.0/StageLearning/Roadmap.json"
STARTER_PATH = ROOT / "Docs/v2.1.0/StageLearning/Starter-300.csv"

OBJECTIVE_TEXT_TYPES = (
    "fillBlank", "spelling", "posTagging", "constituentAnalysis",
    "verbForm", "tenseTransform", "sentenceTransform",
    "errorCorrection", "translation",
)
CHOICE_TYPES = ("singleChoice", "trueFalse", "audioChoice")
ALL_TYPES = CHOICE_TYPES + ("multiChoice",) + OBJECTIVE_TEXT_TYPES + ("wordOrder", "freeSentence")

_LETTERS = "ABCDEFGH"


def load_roadmap():
    return json.loads(ROADMAP_PATH.read_text(encoding="utf-8"))


def roadmap_gate(gate_id):
    for s in load_roadmap()["stages"]:
        for g in s["gates"]:
            if g["id"] == gate_id:
                return g, s["id"]
    raise ValueError("Unknown gate " + str(gate_id))


def normalize_answer(text):
    s = str(text or "")
    for a, b in (("\u2019", "'"), ("\u2018", "'"), ("\u201c", '"'), ("\u201d", '"')):
        s = s.replace(a, b)
    s = s.lower().strip()
    s = re.sub(r"\s+", " ", s)
    s = re.sub(r"\s+([.?!,])", r"\1", s)
    s = s.rstrip(".?!")
    s = s.replace(",", "")
    return s.strip()


_CONTRACTION_PAIRS = [
    ("didn't", "did not"), ("don't", "do not"), ("doesn't", "does not"),
    ("isn't", "is not"), ("aren't", "are not"), ("wasn't", "was not"), ("weren't", "were not"),
    ("can't", "cannot"), ("couldn't", "could not"), ("won't", "will not"),
    ("wouldn't", "would not"), ("shouldn't", "should not"),
    ("hasn't", "has not"), ("haven't", "have not"), ("hadn't", "had not"),
    ("i'm", "i am"), ("you're", "you are"), ("we're", "we are"), ("they're", "they are"),
    ("he's", "he is"), ("she's", "she is"), ("it's", "it is"),
    ("i've", "i have"), ("we've", "we have"), ("they've", "they have"), ("you've", "you have"),
    ("let's", "let us"), ("that's", "that is"), ("there's", "there is"),
    ("who's", "who is"), ("what's", "what is"), ("here's", "here is"),
]


def expand_variants(answers):
    seeds = []
    for a in answers:
        s = str(a).strip()
        if s and s.lower() not in [x.lower() for x in seeds]:
            seeds.append(s)
    variants = []

    def add(v):
        if v and v.lower() not in [x.lower() for x in variants] and len(variants) < 64:
            variants.append(v)

    for seed in seeds:
        queue = [seed.lower()]
        seen = set()
        while queue and len(seen) < 24:
            cur = queue.pop(0)
            if cur in seen:
                continue
            seen.add(cur)
            add(cur)
            add(cur.replace("'", ""))
            for c, full in _CONTRACTION_PAIRS:
                for src, dst in ((c, full), (full, c)):
                    nxt = re.sub(r"(?<![a-z])" + re.escape(src) + r"(?![a-z])", dst, cur)
                    if nxt != cur and nxt not in seen:
                        queue.append(nxt)
    out = []
    for v in variants:
        n = normalize_answer(v)
        if n and n not in out:
            out.append(n)
    return out


def _rules(rule_pairs):
    out = []
    for item in rule_pairs or []:
        if isinstance(item, dict):
            d = item
        else:
            d = {"pattern": item[0], "message": item[1]}
        re.compile(d["pattern"])
        out.append({"pattern": d["pattern"], "message": d["message"]})
    return out


def _wrong_map(wrong):
    out = {}
    for k, v in (wrong or {}).items():
        nk = normalize_answer(k)
        if nk:
            out[nk] = str(v)
    return out


def _base_item(qtype, prompt, explanation, kw):
    q = {
        "type": qtype,
        "prompt": str(prompt).strip(),
        "passage": kw.get("passage", "") or "",
        "options": [],
        "correctOptionIds": [],
        "tokens": [],
        "acceptedAnswers": [],
        "sampleAnswer": "",
        "rubric": [],
        "gradingMode": "objective",
        "keyPoint": kw.get("key_point") or "",
        "explanation": str(explanation).strip(),
        "hint": kw.get("hint") or "",
        "avoidTip": kw.get("avoid") or "",
        "wrongAnswers": _wrong_map(kw.get("wrong")),
        "diagnosticRules": _rules(kw.get("rules")),
        "isKeyApplication": bool(kw.get("key", False)),
        "difficulty": int(kw.get("difficulty", 1)),
        "requiresAudio": bool(kw.get("requires_audio", False)),
        "audioId": kw.get("audio_id"),
        "audioScript": kw.get("audio_script", "") or "",
        "reviewStatus": "editorial-preview",
        "formalEvidence": False,
        "_family": kw.get("family"),
        "_exposure_group": kw.get("exposure_group"),
        "_sec": kw.get("sec"),
        "_template": kw.get("template"),
    }
    return q


def q_choice(prompt, options, correct, explanation, **kw):
    q = _base_item("singleChoice", prompt, explanation, kw)
    q["options"] = [{"id": _LETTERS[i], "text": str(t).strip()} for i, t in enumerate(options)]
    if isinstance(correct, str):
        idx = _LETTERS.index(correct.upper())
    else:
        idx = int(correct)
    if idx < 0 or idx >= len(q["options"]):
        raise ValueError("Bad correct index for " + prompt)
    q["correctOptionIds"] = [q["options"][idx]["id"]]
    q["sampleAnswer"] = q["options"][idx]["text"]
    return q


def q_multi(prompt, options, correct, explanation, **kw):
    q = _base_item("multiChoice", prompt, explanation, kw)
    q["options"] = [{"id": _LETTERS[i], "text": str(t).strip()} for i, t in enumerate(options)]
    ids = []
    for c in correct:
        idx = _LETTERS.index(c.upper()) if isinstance(c, str) else int(c)
        ids.append(q["options"][idx]["id"])
    q["correctOptionIds"] = ids
    q["sampleAnswer"] = "；".join(o["text"] for o in q["options"] if o["id"] in ids)
    return q


def q_audio(prompt, options, correct, script, explanation, **kw):
    kw = dict(kw)
    kw["requires_audio"] = True
    kw["audio_script"] = script
    kw["audio_id"] = kw.get("audio_id")
    q = q_choice(prompt, options, correct, explanation, **kw)
    q["type"] = "audioChoice"
    return q


def q_tf(prompt, correct, explanation, **kw):
    q = _base_item("trueFalse", prompt, explanation, kw)
    q["options"] = [{"id": "true", "text": "正确"}, {"id": "false", "text": "错误"}]
    q["correctOptionIds"] = ["true" if correct else "false"]
    q["sampleAnswer"] = "正确" if correct else "错误"
    return q


def q_text(qtype, prompt, answers, explanation, **kw):
    if qtype not in OBJECTIVE_TEXT_TYPES:
        raise ValueError("Bad text type " + str(qtype))
    q = _base_item(qtype, prompt, explanation, kw)
    raw_answers = [answers] if isinstance(answers, str) else list(answers)
    tmpl = kw.get("template")
    if tmpl:
        expanded = list(raw_answers)
        for a in raw_answers:
            expanded.append(tmpl.replace("____", a).replace("___", a))
        raw_answers = expanded
    q["acceptedAnswers"] = expand_variants(raw_answers)
    q["sampleAnswer"] = str(raw_answers[0]).strip()
    return q


def _tokenize(s):
    raw = str(s).strip().split()
    tokens = []
    for t in raw:
        if t in (".", "?", "!", ",") and tokens:
            tokens[-1] = tokens[-1] + t
        else:
            tokens.append(t)
    return tokens


def q_order(prompt, sentence_or_tokens, explanation, **kw):
    q = _base_item("wordOrder", prompt, explanation, kw)
    tokens = _tokenize(sentence_or_tokens) if isinstance(sentence_or_tokens, str) else [str(t) for t in sentence_or_tokens]
    q["tokens"] = tokens
    sentences = [" ".join(tokens)] + list(kw.get("extra", []) or [])
    q["acceptedAnswers"] = expand_variants(sentences)
    q["sampleAnswer"] = " ".join(tokens)
    return q


def q_free(prompt, sample, rubric, explanation, **kw):
    q = _base_item("freeSentence", prompt, explanation, kw)
    q["gradingMode"] = "selfCheck"
    q["sampleAnswer"] = str(sample).strip()
    q["rubric"] = [str(r).strip() for r in rubric]
    q["acceptedAnswers"] = []
    return q


def _finalize_item(raw, item_id, section_id, gate_id, default_key_point, default_hint, default_avoid, default_family):
    q = dict(raw)
    sec = q.pop("_sec", None)
    family = q.pop("_family", None) or default_family
    eg = q.pop("_exposure_group", None) or ("eg." + item_id)
    tmpl = q.pop("_template", None)
    q["id"] = item_id
    q["sectionId"] = section_id
    q["itemFamilyId"] = family
    q["exposureGroup"] = eg
    if not q["keyPoint"]:
        q["keyPoint"] = default_key_point
    if not q["hint"]:
        q["hint"] = default_hint
    if not q["avoidTip"]:
        q["avoidTip"] = default_avoid
    return q, sec


def make_section(gate_id, topic, slug, title, *, order, objective, explanation, why,
                 scenarios, rules, examples, contrasts, mistakes, summary, review_tip,
                 prerequisite="", avoid_default="", practice, transfer, required=True):
    g, stage_id = roadmap_gate(gate_id)
    if topic not in g["topics"]:
        raise ValueError("%s topic %r not in roadmap topics %r" % (gate_id, topic, g["topics"]))
    sid = "foundation.%s.%s" % (gate_id, slug)
    ex_objs = []
    for e in examples:
        if isinstance(e, (tuple, list)):
            ex_objs.append({"en": e[0], "zh": e[1], "note": e[2] if len(e) > 2 else ""})
        else:
            ex_objs.append(dict(e))
    ct_objs = []
    for c in contrasts:
        if isinstance(c, (tuple, list)):
            ct_objs.append({"wrong": c[0], "right": c[1], "why": c[2]})
        else:
            ct_objs.append(dict(c))
    ms_objs = []
    for m in mistakes:
        if isinstance(m, (tuple, list)):
            ms_objs.append({"error": m[0], "reason": m[1], "avoid": m[2]})
        else:
            ms_objs.append(dict(m))
    default_avoid = avoid_default or (ms_objs[0]["avoid"] if ms_objs else "先对照规则检查助动词与动词形式。")
    default_hint = rules[0][:70] if rules else explanation[:70]
    default_kp = "%s（%s）" % (title, topic)

    def build_items(items, prefix, is_check=False):
        out = []
        for idx, it in enumerate(items, 1):
            iid = "%s.%s%02d" % (sid, prefix, idx)
            fq, _ = _finalize_item(it, iid, sid, gate_id, default_kp, default_hint, default_avoid, sid)
            out.append(fq)
        return out

    return {
        "id": sid,
        "gateId": gate_id,
        "stageId": stage_id,
        "order": int(order),
        "slug": slug,
        "topic": topic,
        "title": title,
        "isRequired": bool(required),
        "objective": objective.strip(),
        "explanation": explanation.strip(),
        "why": why.strip(),
        "scenarios": [s.strip() for s in scenarios],
        "rules": [r.strip() for r in rules],
        "examples": ex_objs,
        "contrasts": ct_objs,
        "mistakes": ms_objs,
        "summary": summary.strip(),
        "reviewTip": review_tip.strip(),
        "prerequisite": prerequisite.strip(),
        "practice": build_items(practice, "p"),
        "transfer": build_items(transfer, "t"),
    }


def make_gate(gate_id, sections, check, prerequisite_text="", prerequisite_gate_ids=None, focus_note=""):
    g, stage_id = roadmap_gate(gate_id)
    sections = sorted(sections, key=lambda s: s["order"])
    slug_to_sec = {s["slug"]: s for s in sections}
    id_to_sec = {s["id"]: s for s in sections}
    for s in sections:
        for it in s["practice"] + s["transfer"]:
            if not it["hint"]:
                it["hint"] = s["rules"][0][:70]
            if not it["avoidTip"]:
                it["avoidTip"] = s["mistakes"][0]["avoid"]
            if not it["keyPoint"]:
                it["keyPoint"] = s["title"]
    check_out = []
    for idx, raw in enumerate(check, 1):
        sec_slug = raw.get("_sec")
        target_sec = None
        if sec_slug:
            target_sec = slug_to_sec.get(sec_slug) or id_to_sec.get(sec_slug)
        if target_sec is None:
            raise ValueError("%s check #%d missing/unknown sec slug %r" % (gate_id, idx, sec_slug))
        it = dict(raw)
        for k in ("_sec", "_family", "_exposure_group", "_template"):
            it.pop(k, None)
        it["id"] = "foundation.%s.check.c%02d" % (gate_id, idx)
        it["sectionId"] = target_sec["id"]
        it["itemFamilyId"] = raw.get("_family") or target_sec["id"]
        it["exposureGroup"] = raw.get("_exposure_group") or ("eg." + it["id"])
        if not it["keyPoint"]:
            it["keyPoint"] = target_sec["title"]
        if not it["hint"]:
            it["hint"] = target_sec["rules"][0][:70]
        if not it["avoidTip"]:
            it["avoidTip"] = target_sec["mistakes"][0]["avoid"]
        check_out.append(it)
    demo = dict(g["demo"])
    return {
        "id": gate_id,
        "stageId": stage_id,
        "order": int(gate_id[1:]),
        "previous": g["previous"],
        "title": g["title"],
        "focus": g["focus"],
        "topics": list(g["topics"]),
        "rule": g["rule"],
        "example": dict(g["example"]),
        "application": g["application"],
        "relatedSkillIds": list(g["relatedSkillIds"]),
        "wordSet": g.get("wordSet"),
        "demo": demo,
        "prerequisiteText": prerequisite_text or "",
        "prerequisiteGateIds": list(prerequisite_gate_ids or []),
        "focusNote": focus_note or "",
        "sections": sections,
        "checkItems": check_out,
    }
