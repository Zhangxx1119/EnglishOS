#!/usr/bin/env python3
"""Build Stage Learning runtime JSON from Tools/stage_content modules and Docs sources.

Python 3.9 compatible. Writes identical copies for the Xcode app bundle and SwiftPM tests.
Usage:
  python3 Tools/build_stage_learning_content.py            # write outputs
  python3 Tools/build_stage_learning_content.py --check    # verify outputs are up to date
"""
import csv
import hashlib
import json
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from Tools.stage_content.schema import normalize_answer  # noqa: E402
from Tools.stage_content.validator import load_modules, validate_gates  # noqa: E402

PKG_DIR = ROOT / "Tools/stage_content"
APP_OUT = ROOT / "App/Resources/stage_learning_content.json"
CORE_OUT = ROOT / "Sources/EnglishOSCore/Resources/StageLearning/stage_learning_content.json"
INVENTORY_OUT = ROOT / "Docs/v2.1.0/StageLearning/Content-Inventory.json"

BUDGETS = [
    {"minutes": 5, "review": 0, "vocab": 0, "teaching": 1, "practice": 3, "wrapUp": 1},
    {"minutes": 15, "review": 2, "vocab": 3, "teaching": 4, "practice": 5, "wrapUp": 1},
    {"minutes": 30, "review": 5, "vocab": 5, "teaching": 9, "practice": 8, "wrapUp": 3},
    {"minutes": 60, "review": 10, "vocab": 15, "teaching": 20, "practice": 10, "wrapUp": 5},
]

BUILT_IN_PACKS = {"B01", "VOCAB-CORE", "VOCAB-PLUS"}

# 本地课包 wordExamples 未覆盖义项的教学例句（按 meaningId 精确对应，人工编写，标明「内置教学例句」）。
CURATED_STARTER_EXAMPLES = {
    "m.v0249.1": ("What do you do on weekends?", "你周末做什么？"),
    "m.v0324.1": ("I want to thank you for your help.", "我想感谢你的帮助。"),
    "m.v0427.1": ("I agree with your idea.", "我同意你的想法。"),
    "m.v0353.1": ("Do you know his name?", "你知道他的名字吗？"),
    "m.v0367.1": ("Please answer my question in English.", "请用英语回答我的问题。"),
    "m.v0396.1": ("Today is a busy day.", "今天是忙碌的一天。"),
    "m.v0522.1": ("There are twelve months in a year.", "一年有十二个月。"),
    "m.v0523.1": ("This year I want to speak English well.", "今年我想把英语说好。"),
    "m.v0399.1": ("Please open the next page.", "请打开下一页。"),
    "m.v0439.1": ("All of us are ready.", "我们全都准备好了。"),
    "m.v0333.1": ("I make breakfast for my family.", "我为家人做早餐。"),
    "m.v0343.1": ("Look at the picture on the wall.", "看墙上的那幅画。"),
    "m.v0348.1": ("Listen to the teacher carefully.", "仔细听老师讲课。"),
    "m.v0349.1": ("She can speak three languages.", "她会说三种语言。"),
    "m.v0879.1": ("We study English together every evening.", "我们每天晚上一起学英语。"),
    "m.v0512.1": ("We eat dinner at seven.", "我们七点吃晚饭。"),
    "m.v0513.1": ("Would you like to drink some water?", "你想喝点水吗？"),
    "m.v0784.1": ("Babies sleep a lot during the day.", "婴儿白天睡很多觉。"),
    "m.v0479.1": ("She is a kind person.", "她是一个善良的人。"),
    "m.v0478.1": ("Many people enjoy walking in the park.", "许多人喜欢在公园散步。"),
    "m.v0481.1": ("My family lives in Shanghai.", "我家人住在上海。"),
    "m.v0748.1": ("The child is playing with a ball.", "那个孩子正在玩球。"),
    "m.v0482.1": ("I go home at six o'clock.", "我六点回家。"),
    "m.v0764.1": ("Our school starts at eight.", "我们学校八点开始上课。"),
    "m.v0760.1": ("Our English teacher is very patient.", "我们的英语老师很有耐心。"),
    "m.v0759.1": ("Every student has a notebook.", "每个学生都有一本笔记本。"),
    "m.v0801.1": ("This city is beautiful in spring.", "这座城市春天很美。"),
    "m.v0488.1": ("This is a quiet place to read.", "这是一个安静阅读的好地方。"),
    "m.v0441.1": ("You did a good job today.", "你今天做得很好。"),
    "m.v0531.1": ("Too much sugar is bad for you.", "糖吃太多对你不好。"),
    "m.v0455.1": ("They live in a big house.", "他们住在一栋大房子里。"),
    "m.v0532.1": ("This bag is old, but I like it.", "这个包旧了，但我喜欢它。"),
    "m.v0453.1": ("She has long black hair.", "她留着长长的黑发。"),
    "m.v0454.1": ("Please give me a short answer.", "请给我一个简短的回答。"),
    "m.v0449.1": ("This train is very fast.", "这趟火车非常快。"),
    "m.v0450.1": ("Please speak in a slow voice.", "请慢一点说。"),
    "m.v0447.1": ("This question is easy to answer.", "这个问题很容易回答。"),
    "m.v0448.1": ("It is hard to learn without practice.", "不练习就很难学会。"),
    "m.v0462.1": ("Sleep is important for health.", "睡眠对健康很重要。"),
    "m.v0442.1": ("Your answer is right.", "你的答案是对的。"),
    "m.v0443.1": ("I took the wrong bus this morning.", "我今天早上坐错了公交车。"),
    "m.v0351.1": ("Please tell me the truth.", "请告诉我实话。"),
    "m.v0350.1": ("Let's talk about your plan.", "我们聊聊你的计划吧。"),
    "m.v0345.1": ("Can you show me the way to the station?", "你能指给我看怎么去车站吗？"),
    "m.v0361.1": ("I want a cup of tea.", "我想要一杯茶。"),
    "m.v0339.1": ("Keep this ticket with you.", "把这张票收好。"),
    "m.v0342.1": ("The rain stopped at noon.", "雨在中午停了。"),
    "m.v0397.1": ("The meeting lasts one hour.", "会议持续一个小时。"),
    "m.v0484.1": ("My phone is on the desk.", "我的电话在桌上。"),
    "m.v0493.1": ("How do you spell this word?", "这个单词怎么拼？"),
    "m.v0490.1": ("That is a great idea.", "那是个很棒的主意。"),
    "m.v0497.1": ("Can you give me an example?", "你能给我举个例子吗？"),
    "m.v0492.1": ("Please tell me every detail.", "请告诉我每一个细节。"),
    "m.v0382.1": ("I made a list of things to buy.", "我列了一张购物清单。"),
    "m.v0346.1": ("She wrote a short note on my desk.", "她在我桌上留了一张简短的字条。"),
    "m.v0378.1": ("Please add some salt to the soup.", "请往汤里加一点盐。"),
    "m.v0489.1": ("We can solve this problem together.", "我们可以一起解决这个问题。"),
    "m.v0320.1": ("The system works well offline.", "这个系统离线也能正常运行。"),
    "m.v0311.1": ("We need more data to decide.", "我们需要更多数据来做决定。"),
}


def _load_starter_lexicon_sources():
    with (ROOT / "Docs/v1.2.3/Vocabulary/EnglishOS-5000.csv").open(encoding="utf-8-sig", newline="") as f:
        csv_by_meaning = {r["meaningId"]: r for r in csv.DictReader(f)}

    vc_path = ROOT / "App/Resources/vocabulary_catalog.json"
    vc_rows = json.loads(vc_path.read_text(encoding="utf-8")) if vc_path.is_file() else []
    vc_by_cand = {e["candidateId"]: e for e in vc_rows if e.get("candidateId")}

    sentences = {}
    examples_by_meaning = {}
    seen_zips = set()
    for folder in (ROOT / "App/Resources", ROOT / "Tools/out"):
        if not folder.is_dir():
            continue
        for zp in sorted(folder.glob("*.eospack")):
            key = (zp.name, zp.stat().st_size)
            if key in seen_zips:
                continue
            seen_zips.add(key)
            try:
                with zipfile.ZipFile(zp) as zf:
                    if "content.json" not in zf.namelist():
                        continue
                    content = json.loads(zf.read("content.json"))
            except (OSError, zipfile.BadZipFile, ValueError):
                continue
            for st in content.get("sentences", []):
                if st.get("id") and st.get("text") and st.get("zh"):
                    sentences.setdefault(st["id"], st)
            for we in content.get("wordExamples", []):
                mid = we.get("meaningId") or ""
                sid = we.get("sentenceId") or ""
                if mid and sid:
                    examples_by_meaning.setdefault(mid, []).append(sid)
    return csv_by_meaning, vc_by_cand, sentences, examples_by_meaning


def _starter_lexicon_for(r, csv_by_meaning, vc_by_cand, sentences, examples_by_meaning):
    mid = r["meaningId"]
    src = csv_by_meaning.get(mid) or {}
    gloss = (src.get("gloss") or "").strip()
    pos = (src.get("pos") or "").strip()
    ipa = (src.get("ipaUs") or "").strip()
    forms = (src.get("forms") or "").strip()

    example_en, example_zh, example_source = "", "", ""
    for sid in examples_by_meaning.get(mid, []):
        st = sentences.get(sid)
        if st and st.get("text") and st.get("zh"):
            example_en, example_zh = st["text"].strip(), st["zh"].strip()
            example_source = "课包例句"
            break
    vc = vc_by_cand.get(r["candidateId"]) or {}
    if not example_en and vc.get("example") and vc.get("translation"):
        example_en, example_zh = vc["example"].strip(), vc["translation"].strip()
        example_source = "词库例句"
    if not example_en:
        curated = CURATED_STARTER_EXAMPLES.get(mid)
        assert curated is not None, "missing curated starter example for " + mid
        example_en, example_zh = curated[0], curated[1]
        example_source = "内置教学例句"

    coll_en, coll_zh = "", ""
    for pair in vc.get("collocations") or []:
        if isinstance(pair, list) and len(pair) >= 2 and pair[0] and pair[1]:
            coll_en, coll_zh = str(pair[0]).strip(), str(pair[1]).strip()
            break

    assert gloss and gloss != r["headword"], "invalid gloss for " + mid
    assert pos and ipa and example_en and example_zh, "incomplete lexicon for " + mid
    return {
        "gloss": gloss,
        "pos": pos,
        "ipaUs": ipa,
        "forms": forms,
        "exampleEn": example_en,
        "exampleZh": example_zh,
        "collocationEn": coll_en,
        "collocationZh": coll_zh,
        "exampleSource": example_source,
    }


def load_starter_batches():
    path = ROOT / "Docs/v2.1.0/StageLearning/Starter-300.csv"
    with path.open(encoding="utf-8-sig", newline="") as f:
        rows = list(csv.DictReader(f))
    assert len(rows) == 300, "Starter-300 must have 300 rows"
    csv_by_meaning, vc_by_cand, sentences, examples_by_meaning = _load_starter_lexicon_sources()
    batches = {}
    order = []
    for i, r in enumerate(rows):
        b = r["batchId"]
        assert b == "F%02d" % (i // 20 + 1), "batch order"
        assert int(r["position"]) == i % 20 + 1, "position order"
        if b not in batches:
            batches[b] = {"batchId": b, "order": len(order) + 1, "theme": r["theme"], "items": []}
            order.append(b)
        item = {
            "position": int(r["position"]),
            "candidateId": r["candidateId"],
            "wordId": r["wordId"],
            "meaningId": r["meaningId"],
            "headword": r["headword"],
            "packId": r["packId"],
            "builtInGroup": r["packId"] in BUILT_IN_PACKS,
            "lexicon": _starter_lexicon_for(r, csv_by_meaning, vc_by_cand, sentences, examples_by_meaning),
        }
        batches[b]["items"].append(item)
    built_in = sum(1 for r in rows if r["packId"] in BUILT_IN_PACKS)
    assert built_in == 226 and 300 - built_in == 74, (built_in, 300 - built_in)
    for field in ("candidateId", "wordId", "meaningId", "headword"):
        assert len({r[field].strip().casefold() for r in rows}) == 300, "duplicate " + field
    return [batches[b] for b in order], built_in


def sha256(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def strip_internal(gate):
    g = dict(gate)
    secs = []
    for s in g["sections"]:
        sd = dict(s)
        sd["practice"] = [clean_item(it) for it in s["practice"]]
        sd["transfer"] = [clean_item(it) for it in s["transfer"]]
        secs.append(sd)
    g["sections"] = secs
    g["checkItems"] = [clean_item(it) for it in g["checkItems"]]
    return g


def clean_item(it):
    return {k: v for k, v in it.items() if not k.startswith("_")}


def build():
    files = sorted(p.stem for p in PKG_DIR.glob("gates_*.py"))
    if not files:
        raise SystemExit("No gates_*.py modules found in " + str(PKG_DIR))
    gates = load_modules(files)
    errors = validate_gates(gates, require_all=True)
    if errors:
        print("Content validation failed (%d errors):" % len(errors))
        for e in errors[:120]:
            print(" -", e)
        raise SystemExit(1)

    roadmap = json.loads((ROOT / "Docs/v2.1.0/StageLearning/Roadmap.json").read_text(encoding="utf-8"))
    assert roadmap["status"] == "editorial-preview" and roadmap["formalEvidence"] is False
    stages = []
    out_gates = []
    for s in roadmap["stages"]:
        stage = {
            "id": s["id"],
            "order": int(s["id"][1:]),
            "name": s["name"],
            "objective": s["objective"],
            "suggestedWeeks": s.get("suggestedWeeks", ""),
            "gateIds": [g["id"] for g in s["gates"]],
        }
        stages.append(stage)
        for g in s["gates"]:
            out_gates.append(strip_internal(gates[g["id"]]))

    batches, built_in = load_starter_batches()
    src_hashes = {
        "Roadmap.json": sha256(ROOT / "Docs/v2.1.0/StageLearning/Roadmap.json"),
        "Starter-300.csv": sha256(ROOT / "Docs/v2.1.0/StageLearning/Starter-300.csv"),
    }
    doc = {
        "schema": "englishos.stage-content/1",
        "routeId": roadmap["routeId"],
        "revision": roadmap["revision"],
        "contentVersion": "2.1.0-stage.2",
        "status": "editorial-preview",
        "formalEvidence": False,
        "reviewNote": "教学内容与题库为教师预览草稿（editorial-preview），未经正式语言审校。练习、预览自测与跟读自评不授予正式验证或长期掌握。",
        "sourceHashes": src_hashes,
        "budgets": BUDGETS,
        "stages": stages,
        "gates": out_gates,
        "starterBatches": batches,
    }
    payload = (json.dumps(doc, ensure_ascii=False, sort_keys=False, indent=1) + "\n").encode("utf-8")

    inventory_gates = []
    for g in out_gates:
        n_practice = sum(len(s["practice"]) for s in g["sections"])
        n_transfer = sum(len(s["transfer"]) for s in g["sections"])
        n_req_sec = sum(1 for s in g["sections"] if s["isRequired"])
        n_opt_sec = sum(1 for s in g["sections"] if not s["isRequired"])
        types = sorted({it["type"] for s in g["sections"] for it in (s["practice"] + s["transfer"])} | {it["type"] for it in g["checkItems"]})
        n_key = sum(1 for it in g["checkItems"] if it["isKeyApplication"])
        n_audio_missing = sum(1 for s in g["sections"] for it in s["practice"] + s["transfer"] if it["requiresAudio"] and not it["audioId"]) + \
            sum(1 for it in g["checkItems"] if it["requiresAudio"] and not it["audioId"])
        inventory_gates.append({
            "gateId": g["id"], "title": g["title"], "stageId": g["stageId"], "focus": g["focus"],
            "requiredSections": n_req_sec, "optionalSections": n_opt_sec,
            "practiceItems": n_practice, "transferItems": n_transfer, "checkItems": len(g["checkItems"]),
            "approvedCheckItems": 0, "keyCheckItems": n_key,
            "canSwapSameFamily": True, "questionTypes": types, "missingAudioItems": n_audio_missing,
        })
    inventory = {
        "contentVersion": doc["contentVersion"],
        "status": doc["status"],
        "formalEvidence": doc["formalEvidence"],
        "totals": {
            "stages": len(stages), "gates": len(out_gates),
            "requiredSections": sum(x["requiredSections"] for x in inventory_gates),
            "optionalSections": sum(x["optionalSections"] for x in inventory_gates),
            "practiceItems": sum(x["practiceItems"] for x in inventory_gates),
            "transferItems": sum(x["transferItems"] for x in inventory_gates),
            "checkItems": sum(x["checkItems"] for x in inventory_gates),
            "approvedCheckItems": 0,
            "starterWords": 300, "starterBuiltInGroup": built_in, "starterMissingPackGroup": 300 - built_in,
        },
        "gates": inventory_gates,
    }

    if "--check" in sys.argv[1:]:
        ok = True
        for p in (APP_OUT, CORE_OUT):
            if not p.is_file() or p.read_bytes() != payload:
                print("STALE/MISSING:", p.relative_to(ROOT))
                ok = False
        if not INVENTORY_OUT.is_file() or json.loads(INVENTORY_OUT.read_text(encoding="utf-8")) != inventory:
            print("STALE/MISSING:", INVENTORY_OUT.relative_to(ROOT))
            ok = False
        if not ok:
            raise SystemExit(1)
        print("PASS stage learning content is up to date:", json.dumps(inventory["totals"], ensure_ascii=False))
        return

    APP_OUT.parent.mkdir(parents=True, exist_ok=True)
    CORE_OUT.parent.mkdir(parents=True, exist_ok=True)
    APP_OUT.write_bytes(payload)
    CORE_OUT.write_bytes(payload)
    INVENTORY_OUT.write_text(json.dumps(inventory, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print("WROTE", APP_OUT.relative_to(ROOT), len(payload), "bytes")
    print("WROTE", CORE_OUT.relative_to(ROOT))
    print("WROTE", INVENTORY_OUT.relative_to(ROOT))
    print("TOTALS", json.dumps(inventory["totals"], ensure_ascii=False))


if __name__ == "__main__":
    build()
