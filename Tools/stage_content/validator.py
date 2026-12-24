"""Strict validator for Stage Learning gate content (Python 3.9)."""
import importlib
import re
import sys

from .schema import (
    ALL_TYPES, OBJECTIVE_TEXT_TYPES, load_roadmap, normalize_answer, roadmap_gate,
)

FORBIDDEN_FOUNDATION_PROMPT = re.compile(r"(听录音|听音频|听写|听完|请听|录音|朗读并|跟读|口头回答|开口说)")
FORBIDDEN_G31_PROMPT = re.compile(r"(录音|录下来)")
SLUG_RE = re.compile(r"^[a-z0-9][a-z0-9-]*$")
PROSE_GATE_CODE_RE = re.compile(r"(?<![A-Za-z0-9])G\d{2}(?![A-Za-z0-9])")
PROSE_RUBRIC_KEY_RE = re.compile(r"\brubric\b")
G04_BATCH_CODE_RE = re.compile(r"(?<![A-Za-z0-9])F\d{2}(?![A-Za-z0-9])")
G04_PACK_CODE_RE = re.compile(r"(?<![A-Za-z0-9])B0[1-8](?![A-Za-z0-9])")
PREREQ_SLUG_PARENS = (
    "（base-form）", "（past-tense）", "（past-participle）", "（third-person-form）",
    "（present-participle）", "（step-word）", "（step-phrase）", "（step-sentence）",
    "（step-tense）", "（step-pattern）", "（step-clause）",
)
G04_STALE_PACK_PHRASES = ("缺包", "扩展包", "内置包", "VOCAB-CORE", "VOCAB-PLUS")


def _has_cjk(s):
    return bool(re.search(r"[\u4e00-\u9fff]", s or ""))


def _check_prose_hygiene(text, where, errors, gid="", is_prerequisite=False):
    if not isinstance(text, str) or not text:
        return
    if PROSE_GATE_CODE_RE.search(text):
        errors.append("%s prose leaks internal gate code (Gxx): %r" % (where, text[:60]))
    if "audioId" in text or "audioScript" in text:
        errors.append("%s prose leaks internal field name audioId/audioScript" % where)
    if PROSE_RUBRIC_KEY_RE.search(text):
        errors.append("%s prose leaks internal field name rubric" % where)
    if is_prerequisite and any(p in text for p in PREREQ_SLUG_PARENS):
        errors.append("%s prerequisite leaks internal slug parentheses" % where)
    if gid == "G04" and (
        G04_BATCH_CODE_RE.search(text) or G04_PACK_CODE_RE.search(text)
        or any(k in text for k in G04_STALE_PACK_PHRASES)
    ):
        errors.append("%s G04 prose leaks F-batch code or stale built-in/extension pack attribution" % where)


def _validate_item(it, where, errors, seen_ids, seen_eg, seen_prompts, demo_prompts):
    def err(msg):
        errors.append("%s: %s" % (where, msg))

    iid = it.get("id", "")
    if not iid or iid in seen_ids:
        err("duplicate or empty item id %r" % iid)
    seen_ids.add(iid)
    eg = it.get("exposureGroup", "")
    if not eg or eg in seen_eg:
        err("duplicate or empty exposureGroup %r on %s" % (eg, iid))
    seen_eg.add(eg)
    np = normalize_answer(it.get("prompt", ""))
    if len(np) < 6:
        err("prompt too short: %r" % it.get("prompt"))
    if np in seen_prompts:
        err("duplicate normalized prompt: %r" % it.get("prompt"))
    if np in demo_prompts:
        err("prompt repeats Roadmap demo verbatim: %r" % it.get("prompt"))
    seen_prompts.add(np)

    t = it.get("type")
    if t not in ALL_TYPES:
        err("unknown type %r" % t)
    if len(it.get("explanation", "")) < 15 or not _has_cjk(it.get("explanation", "")):
        err("%s explanation must be >=15 chars Chinese explanation" % iid)
    if len(it.get("hint", "")) < 6:
        err("%s hint missing/too short" % iid)
    if len(it.get("avoidTip", "")) < 8:
        err("%s avoidTip missing/too short" % iid)
    if len(it.get("keyPoint", "")) < 2:
        err("%s keyPoint missing" % iid)
    if it.get("difficulty") not in (1, 2, 3):
        err("%s bad difficulty" % iid)
    if it.get("reviewStatus") != "editorial-preview" or it.get("formalEvidence") is not False:
        err("%s must be editorial-preview / formalEvidence=false" % iid)
    if not it.get("sectionId"):
        err("%s missing sectionId" % iid)

    opts = it.get("options") or []
    cids = it.get("correctOptionIds") or []
    opt_ids = [o["id"] for o in opts]
    if t in ("singleChoice", "multiChoice", "audioChoice"):
        if len(opts) < 2:
            err("%s choice needs >=2 options" % iid)
        if len(set(opt_ids)) != len(opt_ids):
            err("%s duplicate option ids" % iid)
        texts = [normalize_answer(o["text"]) for o in opts]
        if len(set(texts)) != len(texts):
            err("%s duplicate option texts" % iid)
        if not cids or any(c not in opt_ids for c in cids):
            err("%s correctOptionIds not subset of options" % iid)
        if t in ("singleChoice", "audioChoice") and len(cids) != 1:
            err("%s %s must have exactly 1 correct option" % (iid, t))
        if t == "multiChoice" and len(cids) < 2:
            err("%s multiChoice must have >=2 correct options" % iid)
        if not it.get("sampleAnswer"):
            err("%s missing sampleAnswer" % iid)
    elif t == "trueFalse":
        if set(opt_ids) != {"true", "false"} or len(cids) != 1 or cids[0] not in ("true", "false"):
            err("%s bad trueFalse options" % iid)
    elif t in OBJECTIVE_TEXT_TYPES:
        if it.get("gradingMode") != "objective":
            err("%s text type must be objective" % iid)
        acc = it.get("acceptedAnswers") or []
        if not acc:
            err("%s acceptedAnswers empty" % iid)
        for a in acc:
            if a != normalize_answer(a):
                err("%s acceptedAnswers not normalized: %r" % (iid, a))
        if not it.get("sampleAnswer"):
            err("%s sampleAnswer empty" % iid)
    elif t == "wordOrder":
        if len(it.get("tokens") or []) < 3:
            err("%s wordOrder needs >=3 tokens" % iid)
        if not it.get("acceptedAnswers"):
            err("%s wordOrder acceptedAnswers empty" % iid)
    elif t == "freeSentence":
        if it.get("gradingMode") != "selfCheck":
            err("%s freeSentence must have gradingMode=selfCheck" % iid)
        if len(it.get("sampleAnswer", "")) < 8 or not re.search(r"[A-Za-z]", it.get("sampleAnswer", "")):
            err("%s freeSentence needs English sampleAnswer" % iid)
        if len(it.get("rubric") or []) < 3:
            err("%s freeSentence needs >=3 rubric items" % iid)
        if it.get("acceptedAnswers"):
            err("%s freeSentence must not have string-only acceptedAnswers" % iid)
    if it.get("gradingMode") == "selfCheck" and t != "freeSentence":
        err("%s unexpected selfCheck gradingMode on %s" % (iid, t))
    for r in it.get("diagnosticRules") or []:
        try:
            re.compile(r["pattern"])
        except Exception as e:
            err("%s bad diagnostic regex %r: %s" % (iid, r.get("pattern"), e))
    for k in (it.get("wrongAnswers") or {}):
        if k != normalize_answer(k):
            err("%s wrongAnswers key not normalized: %r" % (iid, k))

    item_gid = iid.split(".")[1] if iid.startswith("foundation.") and len(iid.split(".")) > 2 else ""
    for f in ("prompt", "explanation", "keyPoint", "hint", "avoidTip", "sampleAnswer"):
        _check_prose_hygiene(it.get(f, ""), where + "/" + iid + "." + f, errors, gid=item_gid)
    for o in opts:
        _check_prose_hygiene(o.get("text", ""), where + "/" + iid + ".option." + str(o.get("id")), errors, gid=item_gid)
    if t == "singleChoice" and len(cids) == 1 and all(c in opt_ids for c in cids):
        expected_sa = next(o["text"] for o in opts if o["id"] == cids[0])
        if it.get("sampleAnswer") != expected_sa:
            err("%s singleChoice sampleAnswer differs from correct option text" % iid)


def validate_gates(gates, require_all=True):
    errors = []
    roadmap = load_roadmap()
    all_r_gates = [g for s in roadmap["stages"] for g in s["gates"]]
    all_r_ids = [g["id"] for g in all_r_gates]
    if require_all:
        missing = [g for g in all_r_ids if g not in gates]
        extra = [g for g in gates if g not in all_r_ids]
        if missing:
            errors.append("missing gates: %s" % missing)
        if extra:
            errors.append("unknown gates: %s" % extra)

    demo_prompts = set(normalize_answer(g["demo"]["prompt"]) for g in all_r_gates)
    seen_ids, seen_eg, seen_prompts = set(), set(), set()

    for gid in sorted(gates.keys()):
        gate = gates[gid]
        rg, _ = roadmap_gate(gid)
        if gate["id"] != gid:
            errors.append("%s gate id mismatch" % gid)
        if gate["topics"] != rg["topics"] or gate["title"] != rg["title"]:
            errors.append("%s topics/title differ from Roadmap" % gid)
        _check_prose_hygiene(gate.get("prerequisiteText", ""), gid + ".prerequisiteText", errors, gid=gid)
        _check_prose_hygiene(gate.get("focusNote", ""), gid + ".focusNote", errors, gid=gid)
        secs = gate["sections"]
        if not secs:
            errors.append("%s has no sections" % gid)
            continue
        orders = [s["order"] for s in secs]
        if orders != list(range(1, len(secs) + 1)):
            errors.append("%s section orders not 1..N contiguous: %s" % (gid, orders))
        sec_ids = [s["id"] for s in secs]
        if len(set(sec_ids)) != len(sec_ids):
            errors.append("%s duplicate section ids" % gid)
        slugs = [s["slug"] for s in secs]
        if len(set(slugs)) != len(slugs):
            errors.append("%s duplicate section slugs" % gid)
        for s in secs:
            sw = "%s/%s" % (gid, s["slug"])
            if not SLUG_RE.match(s["slug"]) or s["id"] != "foundation.%s.%s" % (gid, s["slug"]):
                errors.append("%s bad slug/id %s" % (sw, s["id"]))
            if s["topic"] not in rg["topics"]:
                errors.append("%s topic %r not in Roadmap topics" % (sw, s["topic"]))
            if len(s["objective"]) < 12 or not _has_cjk(s["objective"]):
                errors.append("%s objective too short" % sw)
            if len(s["explanation"]) < 70 or not _has_cjk(s["explanation"]):
                errors.append("%s explanation too short (need >=70 Chinese-rich chars)" % sw)
            if len(s["why"]) < 25 or not _has_cjk(s["why"]):
                errors.append("%s why too short (need >=25 chars)" % sw)
            if len(s["scenarios"]) < 2 or any(len(x) < 8 for x in s["scenarios"]):
                errors.append("%s needs >=2 scenarios" % sw)
            if len(s["rules"]) < 2 or any(len(x) < 10 for x in s["rules"]):
                errors.append("%s needs >=2 specific rules (>=10 chars)" % sw)
            if len(s["examples"]) < 3:
                errors.append("%s needs >=3 examples" % sw)
            for e in s["examples"]:
                if len(e.get("en", "")) < 3 or not re.search(r"[A-Za-z]", e.get("en", "")) or not _has_cjk(e.get("zh", "")):
                    errors.append("%s example needs English en + Chinese zh: %r" % (sw, e))
            if len(s["contrasts"]) < 2:
                errors.append("%s needs >=2 contrasts" % sw)
            for c in s["contrasts"]:
                if not c.get("wrong") or not c.get("right") or c.get("wrong") == c.get("right") or len(c.get("why", "")) < 8:
                    errors.append("%s invalid contrast %r" % (sw, c))
            if len(s["mistakes"]) < 2:
                errors.append("%s needs >=2 mistakes" % sw)
            for m in s["mistakes"]:
                if len(m.get("reason", "")) < 8 or len(m.get("avoid", "")) < 6 or not m.get("error"):
                    errors.append("%s invalid mistake entry" % sw)
            if len(s["summary"]) < 25 or not _has_cjk(s["summary"]):
                errors.append("%s summary too short" % sw)
            if len(s["reviewTip"]) < 15:
                errors.append("%s reviewTip too short" % sw)
            for f in ("objective", "explanation", "why", "summary", "reviewTip", "prerequisite"):
                _check_prose_hygiene(s.get(f, ""), sw + "." + f, errors, gid=gid, is_prerequisite=(f == "prerequisite"))
            for f in ("scenarios", "rules"):
                for idx, txt in enumerate(s.get(f) or []):
                    _check_prose_hygiene(txt, "%s.%s[%d]" % (sw, f, idx), errors, gid=gid)
            for idx, e in enumerate(s.get("examples") or []):
                _check_prose_hygiene(e.get("note") or "", "%s.examples[%d].note" % (sw, idx), errors, gid=gid)
            for idx, c in enumerate(s.get("contrasts") or []):
                _check_prose_hygiene(c.get("why", ""), "%s.contrasts[%d].why" % (sw, idx), errors, gid=gid)
            for idx, m in enumerate(s.get("mistakes") or []):
                for mk in ("error", "reason", "avoid"):
                    _check_prose_hygiene(m.get(mk, ""), "%s.mistakes[%d].%s" % (sw, idx, mk), errors, gid=gid)
            if len(s["practice"]) < 8:
                errors.append("%s needs >=8 practice items (has %d)" % (sw, len(s["practice"])))
            if len(s["transfer"]) < 4:
                errors.append("%s needs >=4 transfer items (has %d)" % (sw, len(s["transfer"])))
            types_here = set()
            for label, arr in (("practice", s["practice"]), ("transfer", s["transfer"])):
                for it in arr:
                    _validate_item(it, sw + "/" + label, errors, seen_ids, seen_eg, seen_prompts, demo_prompts)
                    types_here.add(it.get("type"))
                    if it.get("sectionId") != s["id"]:
                        errors.append("%s item %s wrong sectionId %s" % (sw, it.get("id"), it.get("sectionId")))
            if len(types_here) < 3:
                errors.append("%s practice+transfer must span >=3 question types (has %s)" % (sw, sorted(types_here)))

        covered_topics = {s["topic"] for s in secs}
        missing_topics = set(rg["topics"]) - covered_topics
        if missing_topics:
            errors.append("%s Roadmap topics not covered by any section: %s" % (gid, sorted(missing_topics)))
        req_topics = {s["topic"] for s in secs if s["isRequired"]}
        if gid == "G20":
            if req_topics != {"先学过去进行，再学过去完成"} or len([s for s in secs if s["isRequired"]]) != 1:
                errors.append("G20 must have exactly 1 required section on 先学过去进行，再学过去完成 (past continuous)")
        else:
            miss_req = set(rg["topics"]) - req_topics
            if miss_req:
                errors.append("%s Roadmap topics missing a required section: %s" % (gid, sorted(miss_req)))

        if gid == "G17":
            if len(secs) != 7 or any(not s["isRequired"] for s in secs):
                errors.append("G17 must have exactly 7 required sections per PRD section 5")
            kws = ["先看时间", "规则变化", "不规则", "否定", "疑问", "be", "新语境"]
            for s, kw in zip(secs, kws):
                if kw not in s["title"]:
                    errors.append("G17 section %d title %r must include %r" % (s["order"], s["title"], kw))
        if gid == "G28":
            if len(secs) != 8 or [s["topic"] for s in secs] != rg["topics"] or any(not s["isRequired"] for s in secs):
                errors.append("G28 must have 8 required sections in Roadmap topic order (8 small goals)")
        if gid == "G04" and gate.get("wordSet") != "Starter-300.csv":
            errors.append("G04 must reference Starter-300.csv")

        check_items = gate["checkItems"]
        min_check = 14 if gid == "G17" else 12
        if len(check_items) < min_check:
            errors.append("%s needs >=%d check items (has %d)" % (gid, min_check, len(check_items)))
        sec_id_set = set(sec_ids)
        checked_sec_ids = set()
        for it in check_items:
            _validate_item(it, gid + "/check", errors, seen_ids, seen_eg, seen_prompts, demo_prompts)
            if it.get("sectionId") not in sec_id_set:
                errors.append("%s check item %s sectionId not in this gate" % (gid, it["id"]))
            checked_sec_ids.add(it.get("sectionId"))
        for s in secs:
            if s["isRequired"] and s["id"] not in checked_sec_ids:
                errors.append("%s required section %s has no check item pointing to it" % (gid, s["slug"]))
        key_n = sum(1 for c in check_items if c.get("isKeyApplication"))
        if key_n < 3:
            errors.append("%s needs >=3 key application check items (has %d)" % (gid, key_n))

        all_items = [it for s in secs for it in (s["practice"] + s["transfer"])] + check_items
        sc_items = [it for it in all_items if it["type"] == "singleChoice"]
        if sc_items:
            a_ratio = sum(1 for it in sc_items if it["correctOptionIds"] == ["A"]) / float(len(sc_items))
            if a_ratio > 0.6:
                errors.append("%s too many singleChoice answers on A: %.2f (>0.6)" % (gid, a_ratio))

        if rg["focus"] == "foundation":
            for it in all_items:
                if it.get("requiresAudio") or it.get("type") == "audioChoice":
                    errors.append("%s G01-G28 item %s must not require audio" % (gid, it["id"]))
                if it.get("passage"):
                    errors.append("%s G01-G28 item %s must keep passage empty (no forced passage reading)" % (gid, it["id"]))
                if FORBIDDEN_FOUNDATION_PROMPT.search(it.get("prompt", "")):
                    errors.append("%s G01-G28 prompt mentions listening/dictation/recording/speaking requirement: %r" % (gid, it["prompt"][:60]))
        elif gid == "G29":
            n_passage = sum(1 for it in all_items if it.get("passage"))
            if n_passage < 8:
                errors.append("G29 needs >=8 items with reading passage material (has %d)" % n_passage)
        elif gid == "G30":
            aud = [it for it in all_items if it["type"] == "audioChoice"]
            if len(aud) < 6:
                errors.append("G30 needs >=6 audioChoice items (has %d)" % len(aud))
            for it in aud:
                if not it.get("requiresAudio") or not it.get("audioScript"):
                    errors.append("G30 audioChoice %s needs requiresAudio=True and audioScript" % it["id"])
        if rg["focus"] != "listening":
            for it in all_items:
                if it.get("type") == "audioChoice" or it.get("requiresAudio"):
                    errors.append("%s non-listening gate item %s must not be audioChoice/requireAudio" % (gid, it["id"]))
        if gid == "G30":
            n_text_check = sum(1 for it in check_items if not it.get("requiresAudio"))
            if n_text_check < 6:
                errors.append("G30 needs >=6 non-audio check items for text/strategy self-check (has %d)" % n_text_check)
        elif gid == "G31":
            for it in all_items:
                if it.get("requiresAudio"):
                    errors.append("G31 item %s must not require audio device" % it["id"])
                if FORBIDDEN_G31_PROMPT.search(it.get("prompt", "")):
                    errors.append("G31 prompt must not require recording: %r" % it["prompt"][:50])

    return errors


def load_modules(module_files):
    merged = {}
    for mf in module_files:
        mod_name = "Tools.stage_content." + mf
        mod = importlib.import_module(mod_name)
        for gid, g in mod.GATES.items():
            if gid in merged:
                raise ValueError("Duplicate gate %s in %s" % (gid, mf))
            merged[gid] = g
    return merged


if __name__ == "__main__":
    files = [a for a in sys.argv[1:] if a.endswith(".py") or not a.startswith("-")]
    mods = [a[:-3] if a.endswith(".py") else a for a in files]
    data = load_modules(mods)
    errs = validate_gates(data, require_all=False)
    if errs:
        print("FAILED (%d errors):" % len(errs))
        for e in errs[:80]:
            print(" -", e)
        sys.exit(1)
    print("PASS %d gates (%s)" % (len(data), sorted(data.keys())))
