#!/usr/bin/env python3
"""EnglishOS v1.2.0 vocabulary content pipeline.

Sub-commands:
  validate      检查 Docs/v1.2.0/Vocabulary/vocabulary.v1.json 基线，输出核对报告
  build-catalog 校验后生成 App/Resources/vocabulary_catalog.json
  build-pack    生成格式 2 的纯词典 eospack（默认新增 292 词 + 本机合成发音）
  all           依次执行以上步骤

只读输入，不访问个人学习数据库，不修改 Docs/v1.2.0/Vocabulary/vocabulary.v1.json。
"""
import argparse
import concurrent.futures
import csv
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import threading
import zipfile
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "Docs/v1.2.0/Vocabulary/vocabulary.v1.json"
REPORT_MD = ROOT / "Docs/v1.2.0/Vocabulary/Vocabulary-Validation-Report.md"
CATALOG_OUT = ROOT / "App/Resources/vocabulary_catalog.json"
PACK_OUT = ROOT / "App/Resources/VocabularyCore.eospack"
WEEK1_DATA = ROOT / "Docs/v1.2.1/Vocabulary/data"
WEEK1_OUT = ROOT / "App/Resources/Week1.eospack"
WEEK1_CACHE = ROOT / "Tools/out/week1-audio-cache"
OUT_DIR = ROOT / "Tools/out"

PACK_ID = "VOCAB-CORE"
PACK_VERSION = "1.2.2"
CONTENT_VERSION_ID = "cv.VOCAB-CORE.1.2.2.v1"
WEEK1_PACK_ID = "WEEK1"
WEEK1_PACK_VERSION = "1.2.1"
WEEK1_CONTENT_VERSION_ID = "cv.WEEK1.1.2.1.v1"
WEEK1_TEXT_VERSION = "v1.2.1"
VOICE = "Samantha"
VOICE_B = "Daniel"
RATE = 165
VOICE_ACCENTS = {"Samantha": "en-US", "Daniel": "en-GB"}
FORM_KINDS = {
    "动词": ["third_person", "past", "past_participle", "gerund"],
}

# 技术方案要求修订的两个旧义项词性；legacySenses 原值保持不变。
POS_FIXES = {
    "m.update.2": ("v.", "动词"),
    "m.work.2": ("n.", "名词"),
}
POS_MAP = {
    "名词": "n.", "不可数名词": "n.", "动词": "v.", "形容词": "adj.", "副词": "adv.",
    "数词": "num.", "感叹词": "interj.", "介词": "prep.", "代词": "pron.", "限定词": "det.",
    "连词": "conj.", "冠词": "art.", "情态动词": "modal", "短语": "phrase",
    "疑问副词": "adv.",
}


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def normalize_pos(pos: str, meaning_id: str = "") -> str:
    if meaning_id in POS_FIXES:
        return POS_FIXES[meaning_id][0]
    return POS_MAP.get(pos.strip(), pos.strip())


def load_rows(path: Path = SRC):
    rows = json.loads(path.read_text(encoding="utf-8"))
    assert isinstance(rows, list), "顶层必须是数组"
    return rows


def validate_rows(rows):
    problems = []
    candidates = [x["candidateId"] for x in rows]
    heads = [x["headword"].strip().casefold() for x in rows]
    if len(rows) != 5000:
        problems.append(f"词头数量 {len(rows)} != 5000")
    if len(set(candidates)) != 5000:
        problems.append("candidateId 存在重复")
    if len(set(heads)) != 5000:
        dup = [h for h, n in Counter(heads).items() if n > 1]
        problems.append(f"headword 折叠后重复: {dup[:5]}")
    if [x["rank"] for x in rows] != list(range(1, 5001)):
        problems.append("rank 不是 1..5000 连续序列")
    if not all(bool(x["gloss"].strip()) == (x["rank"] <= 2000) for x in rows):
        problems.append("gloss 非空范围不是前 2000 条")
    legacy_500 = sum(bool(x["legacyId"]) for x in rows[:500])
    if legacy_500 != 208:
        problems.append(f"前 500 中 legacyId 数 {legacy_500} != 208")
    if sum(len(x["legacySenses"]) for x in rows) != 210:
        problems.append("legacySenses 总数 != 210")
    examples = sum(bool(x["example"] and x["translation"]) for x in rows)
    if examples != 60:
        problems.append(f"双语例句数 {examples} != 60")
    # 字段完整性
    required = ["rank", "candidateId", "headword", "domain", "topic", "stage", "gloss", "sourcePack", "legacyId", "legacySenses", "collocations", "example", "translation", "status"]
    for x in rows[:]:
        for key in required:
            if key not in x:
                problems.append(f"{x.get('candidateId')} 缺字段 {key}")
                break
    legacy_ids = [x["legacyId"] for x in rows if x["legacyId"]]
    if len(legacy_ids) != 208 or len(set(legacy_ids)) != 208:
        problems.append("legacyId 不是 208 个唯一值")
    return problems


def legacy_pos_issues(rows):
    issues = []
    for x in rows:
        for sid, cn, pos in x["legacySenses"]:
            if sid in POS_FIXES and POS_MAP.get(pos.strip()) != POS_FIXES[sid][0]:
                issues.append({"candidateId": x["candidateId"], "headword": x["headword"], "meaningId": sid, "legacyPos": pos, "correctedPos": POS_FIXES[sid][0], "cn": cn})
    return issues


def validation_report(rows, packs_dir=None):
    problems = validate_rows(rows)
    domains = Counter(x["domain"] for x in rows)
    stages = Counter(x["stage"] for x in rows)
    status = Counter(x["status"] for x in rows)
    first500 = rows[:500]
    new500 = [x for x in first500 if not x["legacyId"]]
    fixed = legacy_pos_issues(rows)
    pack_check = None
    if packs_dir and Path(packs_dir).is_dir():
        legacy = {x["legacyId"]: x for x in rows if x["legacyId"]}
        found = set()
        sense_hits = 0
        for p in sorted(Path(packs_dir).glob("*.eospack")):
            with zipfile.ZipFile(p) as z:
                c = json.loads(z.read("content.json"))
            for w in c.get("words", []):
                if w["id"] in legacy:
                    found.add(w["id"])
                    senses = {m["id"] for m in c.get("wordMeanings", []) if m["wordId"] == w["id"]}
                    for sid, _, _ in legacy[w["id"]]["legacySenses"]:
                        if sid in senses:
                            sense_hits += 1
        pack_check = {"packs": str(packs_dir), "legacyWordsFound": len(found), "legacySensesFound": sense_hits}
        if len(found) != 208 or sense_hits != 210:
            problems.append(f"课包旧词头/义项映射不完整: {len(found)}/208, {sense_hits}/210")
    return {
        "problems": problems,
        "total": len(rows),
        "gloss": sum(bool(x["gloss"]) for x in rows),
        "newGloss": sum(bool(x["gloss"]) for x in rows if not x["legacyId"]),
        "legacy": sum(bool(x["legacyId"]) for x in rows),
        "legacySenses": sum(len(x["legacySenses"]) for x in rows),
        "examples": sum(bool(x["example"] and x["translation"]) for x in rows),
        "collocationAssociations": sum(len(x["collocations"]) for x in rows),
        "collocationWords": sum(bool(x["collocations"]) for x in rows),
        "first500Legacy": sum(bool(x["legacyId"]) for x in first500),
        "first500New": len(new500),
        "first500Gloss": sum(bool(x["gloss"]) for x in first500),
        "first500MissingGloss": [x["headword"] for x in first500 if not x["gloss"]],
        "first500Status": dict(Counter(x["status"] for x in first500)),
        "domains": dict(domains),
        "stages": dict(sorted(stages.items())),
        "status": dict(status),
        "posFixes": fixed,
        "packCheck": pack_check,
        "problemsCount": len(problems),
    }


def write_report_md(rep):
    lines = [
        "# EnglishOS 词汇清单核对报告（自动生成）",
        "",
        "工具：`python3 Tools/vocabulary_tool.py validate`；输入：`Docs/v1.2.0/Vocabulary/vocabulary.v1.json`（只读）。",
        "",
        "## 基线结果",
        "",
        f"- 检查问题数：**{rep['problemsCount']}**" + ("（通过）" if rep["problemsCount"] == 0 else ""),
        f"- 候选词头：{rep['total']}（候选编号唯一、headword 折叠后唯一、rank 连续）",
        f"- 中文简义：{rep['gloss']}（前 2000 条）其中新增候选 {rep['newGloss']} 条",
        f"- 沿用课包旧词头：{rep['legacy']}；旧义项：{rep['legacySenses']}",
        f"- 首周双语例句：{rep['examples']} 对；搭配关联：{rep['collocationAssociations']} 条（{rep['collocationWords']} 个词头）",
        f"- 首批 500：旧词头 {rep['first500Legacy']} + 新增候选 {rep['first500New']}；缺简义 {len(rep['first500MissingGloss'])} 个",
        f"- 首批状态：{rep['first500Status']}",
        "",
        "## 场景分布（全量 5000）",
        "",
        "| 主分类 | 词头数 |",
        "|---|---:|",
    ]
    for k, v in sorted(rep["domains"].items(), key=lambda kv: -kv[1]):
        lines.append(f"| {k} | {v} |")
    lines += ["", "## 阶段分布", "", "| stage | 词头数 |", "|---:|---:|"]
    for k, v in rep["stages"].items():
        lines.append(f"| {k} | {v} |")
    lines += ["", "## 旧词性修订对照（保留 legacySenses 原值，运行时映射修订）", "", "| candidateId | headword | meaningId | 旧词性 | 修订词性 | 中文 |", "|---|---|---|---|---|---|"]
    for item in rep["posFixes"]:
        lines.append(f"| {item['candidateId']} | {item['headword']} | {item['meaningId']} | {item['legacyPos']} | {item['correctedPos']} | {item['cn']} |")
    if rep.get("packCheck"):
        lines += ["", "## 课包映射核对", "", f"- 课包目录：`{rep['packCheck']['packs']}`；命中旧词头 {rep['packCheck']['legacyWordsFound']}/208，旧义项 {rep['packCheck']['legacySensesFound']}/210。"]
    if rep["problems"]:
        lines += ["", "## 问题", ""] + [f"- {p}" for p in rep["problems"]]
    lines += [
        "",
        "## 数据边界",
        "",
        "- 清单只用于编辑与候选管理，不直接替换学习数据库，也不作为 .eospack 导入。",
        "- 新增候选（非 legacy）只有英文、场景、中文简义；音标、词形、搭配、例句、独立检查材料待逐批补齐，生成词典包时统一标记 reviewStatus=待完善。",
    ]
    REPORT_MD.write_text("\n".join(lines) + "\n", encoding="utf-8")


def run_validate(args):
    rows = load_rows()
    rep = validation_report(rows, args.packs)
    write_report_md(rep)
    print(json.dumps({k: rep[k] for k in ["problemsCount", "total", "gloss", "legacy", "legacySenses", "examples", "first500Legacy", "first500New", "problems"]}, ensure_ascii=False, indent=2))
    if rep["problems"]:
        sys.exit(1)
    print("候选词表 v1.0 基线通过")


def guard_legacy_output(path: Path, expected_legacy_sha: str, label: str):
    """v1.2.3 起 App/Resources 由新入口维护，旧版 2,000 简义工具不得覆盖新清单或 1.2.3 词典。"""
    if not path.exists():
        return
    actual = sha256_bytes(path.read_bytes())
    if actual != expected_legacy_sha:
        raise SystemExit(f"拒绝用旧版 v1.2.0 流程覆盖 {path.relative_to(ROOT)}（{label}）。请使用 Tools/sync_vocabulary_5000.py 或显式 --out。")


def run_build_catalog(args):
    rows = load_rows()
    if validate_rows(rows):
        raise SystemExit("校验失败，拒绝生成目录")
    guard_legacy_output(CATALOG_OUT, "3a56d2c37412ffcd442aa3e8523f36603f0f7d9a065e699a1a707875c5ea026f", "旧 2,000 简义清单")
    CATALOG_OUT.parent.mkdir(parents=True, exist_ok=True)
    CATALOG_OUT.write_bytes(SRC.read_bytes())
    print(f"已生成 {CATALOG_OUT.relative_to(ROOT)} ({CATALOG_OUT.stat().st_size} bytes, {len(rows)} 条)")


def compact(text: str) -> str:
    return " ".join(text.strip().split())


def audio_duration_ms(path: Path) -> int:
    out = subprocess.run(["afinfo", str(path)], capture_output=True, text=True, check=True).stdout
    m = re.search(r"estimated duration:\s*([0-9.]+)\s*sec", out)
    if not m:
        raise RuntimeError(f"无法读取音频时长: {path}")
    return int(round(float(m.group(1)) * 1000))


def synth_audio(word: str, index: int, audio_dir: Path, tmp_dir: Path) -> dict:
    stem = f"vw{index:06d}"
    aiff = tmp_dir / f"{stem}.aiff"
    m4a = audio_dir / f"{stem}.m4a"
    subprocess.run(["say", "-v", VOICE, "-r", str(RATE), "-o", str(aiff), word], check=True, capture_output=True)
    subprocess.run(["afconvert", "-f", "m4af", "-d", "aac", "-b", "32000", str(aiff), str(m4a)], check=True, capture_output=True)
    aiff.unlink(missing_ok=True)
    duration = audio_duration_ms(m4a)
    if duration <= 0:
        raise RuntimeError(f"音频时长异常: {word}")
    return {"durationMs": duration}


def synth_one(word: str, index: int, tmp_dir: Path) -> int:
    rel = f"audio/vw{index:06d}.m4a"
    try:
        return synth_audio(word, index, (tmp_dir / "audio"), tmp_dir)["durationMs"]
    except Exception as exc:  # pragma: no cover
        raise RuntimeError(f"生成发音失败 {word}: {exc}") from exc


def week1_new_cards(rows):
    src = {x["candidateId"]: x for x in rows}
    cards = _csv_rows(WEEK1_DATA / "week1.csv")
    return {c["candidateId"]: c for c in cards if not src[c["candidateId"]]["legacyId"]}


def build_dictionary_content(rows, limit=500, new_limit=None, with_audio=True):
    selected = [x for x in rows[:limit] if not x["legacyId"]]
    if new_limit:
        selected = selected[:new_limit]
    selected = [x for x in selected if x["gloss"].strip()]
    new_cards = week1_new_cards(rows)
    words, meanings, forms, keywords, phrases, sentences, examples, media, mappings = [], [], [], [], [], [], [], [], []
    for i, x in enumerate(selected, 1):
        wid = "w." + x["candidateId"].lower()
        mid = "m." + x["candidateId"].lower() + ".1"
        lemma = x["headword"].strip()
        gloss = x["gloss"].strip()
        media_id = f"media.{x['candidateId'].lower()}.word"
        card = new_cards.get(x["candidateId"])
        word_pos = normalize_pos(card["pos"], mid) if card else ""
        ipa = card["ipaUS"] if card else ""
        en_gloss = card["enGloss"] if card else ""
        words.append({
            "id": wid, "lemma": lemma, "pos": word_pos, "ipaUs": ipa, "ipaUk": None,
            "audioId": media_id if with_audio else None, "freqRank": None,
            "reviewStatus": "待完善",
        })
        meanings.append({
            "id": mid, "wordId": wid, "pos": word_pos, "cn": gloss, "enGloss": en_gloss,
            "senseOrder": 1, "isPrimary": True, "reviewStatus": "待完善",
        })
        # 中文关键词：完整简义优先，再按标点拆出短词；首周词追加搭配中文
        seen = set()
        for kw, weight in [(gloss, 10)] + [(p.strip(), 5) for p in re.split(r"[，,；;、/\s]+", gloss) if p.strip()]:
            if kw and kw not in seen:
                seen.add(kw)
                keywords.append({"keyword": kw, "meaningId": mid, "weight": weight})
        if card:
            if card["phraseZh"].strip() and card["phraseZh"].strip() not in seen:
                seen.add(card["phraseZh"].strip())
                keywords.append({"keyword": card["phraseZh"].strip(), "meaningId": mid, "weight": 6})
            for kind, form in zip(card_form_kinds(card["pos"], card["lemma"], card["forms"]), card["forms"].split()):
                forms.append({"id": f"f.{mid}.{kind}", "wordId": wid, "form": form, "formType": kind})
            phrases.append({
                "id": f"phrase.{mid}.1", "text": card["phrase"], "cn": card["phraseZh"],
                "lessonId": None, "wordId": wid,
            })
            sentence_id = "w1.ex." + mid
            example_audio_id = "teach." + mid
            sentences.append({
                "id": sentence_id, "text": x["example"], "zh": x["translation"],
                "lessonId": None, "role": "teaching", "audioId": example_audio_id,
                "sourceId": "src.vocab.week1.v122",
            })
            examples.append({
                "id": f"we.{mid}.1", "wordId": wid, "sentenceId": sentence_id,
                "meaningId": mid, "lessonId": None,
            })
            if with_audio:
                media.append({
                    "id": example_audio_id, "kind": "example", "relPath": f"audio/teach/{example_audio_id}.m4a",
                    "voice": VOICE, "accent": "en-US", "durationMs": 0, "mime": "audio/mp4",
                    "text": x["example"], "sentenceId": sentence_id,
                    "purpose": "teaching", "sourceId": "src.vocab.week1.v122",
                })
        if with_audio:
            media.append({
                "id": media_id, "kind": "word", "relPath": f"audio/vw{i:06d}.m4a",
                "voice": VOICE, "accent": "en-US", "durationMs": 0,
                "mime": "audio/mp4", "text": lemma, "sentenceId": None,
            })
        mappings.append({"fromId": x["candidateId"], "toId": wid, "kind": "candidate_word", "note": lemma})
        mappings.append({"fromId": x["candidateId"], "toId": mid, "kind": "candidate_meaning", "note": gloss})
    content = {
        "catalogVersion": "1.1",
        "courses": [], "lessons": [], "knowledgePoints": [], "questions": [], "answerVariants": [],
        "words": words, "wordMeanings": meanings, "wordForms": forms, "wordPhonetics": [],
        "wordKeywords": keywords, "phrases": phrases, "sentences": sentences, "wordExamples": examples,
        "media": media,
        "sources": [{
            "id": "src.vocabulary.v1", "title": "EnglishOS 单词模块候选清单 v1.0",
            "organization": "EnglishOS", "url": "",
            "license": "内部学习草案，待语言与发布审校",
            "attribution": "EnglishOS 词汇项目",
            "notes": "新增候选释义为释义草案；发音为本机合成语音 Samantha，仅供个人学习测试，非人工审校音频。",
        }, {
            "id": "src.vocab.week1.v122", "title": "EnglishOS 首周 17 个新词词典同步 v1.2.2",
            "organization": "EnglishOS", "url": "",
            "license": "内部学习草案，待语言与发布审校",
            "attribution": "EnglishOS 词汇项目（来源：WEEK1 1.2.1 编辑草案与 v1.2.0 候选清单）",
            "notes": "只合并 17 个新词的 IPA、词性、词形、搭配与教学例句，保留待完善审校状态；不包含听辨题、复测答案或对话题干；例句音频复用 WEEK1 合成音。",
        }],
        "idMappings": mappings,
    }
    return selected, content


def build_manifest(files, selected_count, with_audio, content_sha):
    manifest = {
        "packId": PACK_ID,
        "packVersion": PACK_VERSION,
        "formatVersion": 2,
        "minClientVersion": "1.0.0",
        "resourceType": "dictionary",
        "title": "EnglishOS 核心词汇 · 新增候选",
        "summary": f"纯词典资源包：首批 500 中的 {selected_count} 个新增候选词条（释义草案，待完善），并同步首周 17 个新词的 IPA、词性、词形、搭配与教学例句。旧课包 208 词继续由课程包提供。",
        "license": "内部学习草案，待语言与发布审校",
        "attribution": "EnglishOS 词汇项目",
        "releasedAt": "2026-12-22",
        "requiredPacks": [],
        "contentVersionId": CONTENT_VERSION_ID,
        "files": files,
    }
    return manifest


def load_pack_media(path: Path):
    if not path.exists():
        return {}
    result = {}
    with zipfile.ZipFile(path) as z:
        content = json.loads(z.read("content.json"))
        for m in content.get("media", []):
            try:
                data = z.read(m["relPath"])
            except KeyError:
                continue
            result[m["id"]] = (data, dict(m))
    return result


def synth_text_to_file(text: str, voice: str, m4a: Path, tmp_dir: Path):
    m4a.parent.mkdir(parents=True, exist_ok=True)
    key = sha256_bytes(f"synth|{voice}|{RATE}|{text}".encode("utf-8"))[:16]
    aiff = tmp_dir / f"{key}.aiff"
    subprocess.run(["say", "-v", voice, "-r", str(RATE), "-o", str(aiff), text], check=True, capture_output=True)
    subprocess.run(["afconvert", "-f", "m4af", "-d", "aac", "-b", "32000", str(aiff), str(m4a)], check=True, capture_output=True)
    aiff.unlink(missing_ok=True)


def run_build_pack(args):
    rows = load_rows()
    if validate_rows(rows):
        raise SystemExit("校验失败，拒绝生成词典包")
    out = Path(args.out) if args.out else PACK_OUT
    if out == PACK_OUT:
        guard_legacy_output(PACK_OUT, "0d08ba6f194be29454386f9d17bd7f74e693738e317b4b18286909d02ef25360", "旧 1.2.2 词典")
    out.parent.mkdir(parents=True, exist_ok=True)
    # 先读取既有词典与 WEEK1 音频，避免重复合成已有内容
    reusable = load_pack_media(PACK_OUT)
    reusable.update(load_pack_media(WEEK1_OUT))
    with tempfile.TemporaryDirectory(prefix="englishos-vocab-pack-") as tmp:
        tmp_dir = Path(tmp)
        audio_dir = tmp_dir / "audio"
        audio_dir.mkdir(parents=True, exist_ok=True)
        selected, content = build_dictionary_content(rows, limit=args.limit, new_limit=args.new_limit, with_audio=not args.no_audio)
        if not selected:
            raise SystemExit("没有可打包的新增候选")
        files = []
        if not args.no_audio:
            for m in content["media"]:
                p = tmp_dir / m["relPath"]
                p.parent.mkdir(parents=True, exist_ok=True)
                source = reusable.get(m["id"])
                if source and source[1].get("text") == m["text"]:
                    data, meta = source
                    p.write_bytes(data)
                    m["durationMs"] = int(meta.get("durationMs") or 0)
                    if m["durationMs"] <= 0:
                        m["durationMs"] = audio_duration_ms(p)
                else:
                    synth_text_to_file(m["text"], m.get("voice") or VOICE, p, tmp_dir)
                    m["durationMs"] = audio_duration_ms(p)
                if m["durationMs"] <= 0:
                    raise RuntimeError(f"音频时长异常 {m['id']}")
                data = p.read_bytes()
                files.append({"path": m["relPath"], "sha256": sha256_bytes(data), "bytes": len(data), "kind": "media"})
        else:
            for m in content["media"]:
                m["durationMs"] = max(1, int(m.get("durationMs") or 0))
        content_bytes = json.dumps(content, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
        files.insert(0, {"path": "content.json", "sha256": sha256_bytes(content_bytes), "bytes": len(content_bytes), "kind": "content"})
        manifest = build_manifest(files, len(selected), not args.no_audio, files[0]["sha256"])
        manifest_bytes = json.dumps(manifest, ensure_ascii=False, indent=2).encode("utf-8")
        with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
            zi = zipfile.ZipInfo("pack.json", date_time=(2026, 12, 22, 0, 0, 0))
            zi.compress_type = zipfile.ZIP_DEFLATED
            zi.external_attr = 0o644 << 16
            z.writestr(zi, manifest_bytes)
            zi = zipfile.ZipInfo("content.json", date_time=(2026, 12, 22, 0, 0, 0))
            zi.compress_type = zipfile.ZIP_DEFLATED
            zi.external_attr = 0o644 << 16
            z.writestr(zi, content_bytes)
            for f in files[1:]:
                p = tmp_dir / f["path"]
                zi = zipfile.ZipInfo(f["path"], date_time=(2026, 12, 22, 0, 0, 0))
                zi.compress_type = zipfile.ZIP_STORED
                zi.external_attr = 0o644 << 16
                z.writestr(zi, p.read_bytes())
    print(f"已生成词典包 {out} ({out.stat().st_size} bytes)")
    print(json.dumps({
        "packId": PACK_ID, "version": PACK_VERSION, "newWords": len(selected),
        "meanings": len(content["wordMeanings"]), "forms": len(content["wordForms"]),
        "phrases": len(content["phrases"]), "sentences": len(content["sentences"]),
        "examples": len(content["wordExamples"]), "media": len(content["media"]),
        "keywords": len(content["wordKeywords"]), "sha256": sha256_bytes(out.read_bytes()),
    }, ensure_ascii=False, indent=2))


def _csv_rows(path: Path):
    with path.open(encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))


def week1_inputs(rows):
    cards = _csv_rows(WEEK1_DATA / "week1.csv")
    listening = _csv_rows(WEEK1_DATA / "listening.csv")
    sessions = json.loads((WEEK1_DATA / "sessions.json").read_text(encoding="utf-8"))
    transfers = json.loads((WEEK1_DATA / "transfer.json").read_text(encoding="utf-8"))
    src = {x["candidateId"]: x for x in rows}
    return cards, listening, sessions, transfers, src


def card_primary_meaning(x):
    if x["legacyId"] and x["legacySenses"]:
        return x["legacySenses"][0][0]
    return "m." + x["candidateId"].lower() + ".1"


def card_word_id(x):
    return x["legacyId"] or ("w." + x["candidateId"].lower())


def card_form_kinds(pos, lemma, forms):
    if pos == "动词":
        return ["third_person", "past", "past_participle", "gerund"]
    if pos == "名词":
        return [] if lemma == "progress" else ["plural"]
    return []


def narration_items(rows):
    cards, listening, sessions, transfers, src = week1_inputs(rows)
    items = []
    for k in cards:
        c = src[k["candidateId"]]
        mid = k["meaningId"]
        items.append({
            "asset": "teach." + mid, "kind": "example", "side": "teach",
            "script": c["example"], "voice": VOICE, "purpose": "teaching",
        })
    for d in sessions:
        for i, (speaker, en, zh) in enumerate(d["dialogue"], 1):
            items.append({
                "asset": f"dialogue.{d['day']}.{i}", "kind": "dialogue", "side": "teach",
                "script": en, "voice": VOICE if speaker == "A" else VOICE_B, "purpose": "dialogue",
            })
    for r in listening:
        items.append({
            "asset": r["family"], "kind": "listening", "side": "check",
            "script": r["script"], "voice": VOICE, "purpose": "listening",
        })
    for t in transfers:
        items.append({
            "asset": t["family"], "kind": "transfer", "side": "check",
            "script": t["audioText"], "voice": VOICE, "purpose": "transfer",
        })
    return items


def validate_week1_inputs(rows):
    problems = []
    cards, listening, sessions, transfers, src = week1_inputs(rows)
    if len(cards) != 60:
        problems.append(f"week1 卡片数 {len(cards)} != 60")
    if len(listening) != 120:
        problems.append(f"听辨条数 {len(listening)} != 120")
    if len(sessions) != 6:
        problems.append(f"sessions 数 {len(sessions)} != 6")
    if len(transfers) != 6:
        problems.append(f"transfer 数 {len(transfers)} != 6")
    meanings = {}
    families = set()
    seen_day = Counter()
    new_count = 0
    total_forms = 0
    for k in cards:
        cid = k["candidateId"]
        if cid not in src:
            problems.append(f"未知候选 {cid}")
            continue
        c = src[cid]
        mid = c["legacySenses"][0][0] if (c["legacyId"] and c["legacySenses"]) else "m." + cid.lower() + ".1"
        if k["lemma"] != c["headword"] or k["meaningId"] != mid:
            problems.append(f"{cid} 词头或主义项不匹配")
        expected_day = (c["rank"] - 1) // 10 + 1
        if int(k["day"]) != expected_day:
            problems.append(f"{cid} 天数 {k['day']} != {expected_day}")
        if not c["example"] or not c["translation"]:
            problems.append(f"{cid} 缺少双语教学句")
        if not k["promptZh"] or not k["model"] or not k["enGloss"] or not k["phrase"]:
            problems.append(f"{cid} 缺少教学字段")
        if not re.fullmatch(r"/[^/]+/", k["ipaUS"]):
            problems.append(f"{cid} IPA 格式错误")
        kinds = card_form_kinds(k["pos"], k["lemma"], k["forms"])
        forms = k["forms"].split()
        if len(kinds) != len(forms):
            problems.append(f"{cid} 词形 {len(forms)} != {len(kinds)}")
            continue
        total_forms += len(forms)
        if not c["legacyId"]:
            new_count += 1
        meanings[mid] = cid
        seen_day[int(k["day"])] += 1
    if new_count != 17:
        problems.append(f"首周新词数 {new_count} != 17")
    if total_forms != 122:
        problems.append(f"词形总数 {total_forms} != 122")
    if any(seen_day[d] != 10 for d in range(1, 7)):
        problems.append(f"每天卡片数异常: {dict(seen_day)}")
    for r in listening:
        fam, mid = r["family"], r["meaningId"]
        if fam in families:
            problems.append(f"重复听辨族 {fam}")
        families.add(fam)
        if mid not in meanings:
            problems.append(f"听辨 {fam} 引用未知义项 {mid}")
        if not r["script"] or not r["correctZh"] or not r["distractorZh"] or r["correctZh"] == r["distractorZh"]:
            problems.append(f"听辨 {fam} 字段异常")
    expected_families = {f"w1.{cid.lower()}.{side}" for cid in (x["candidateId"] for x in cards) for side in "ab"}
    if families != expected_families:
        problems.append(f"听辨族不完整: 少 {sorted(expected_families - families)[:3]}")
    days = set()
    for d in sessions:
        day = d.get("day")
        if day in days or day not in range(1, 7):
            problems.append(f"lesson 天数异常 {day}")
        days.add(day)
        if len(set(d.get("focus", []))) != 3 or len(set(d.get("frames", []))) != 2 or len(d.get("dialogue", [])) != 4:
            problems.append(f"D{day} 结构异常")
        if not all(str(d.get(k, "")).strip() for k in ("goal", "cue", "swap", "exit")):
            problems.append(f"D{day} 缺字段")
        for speaker, en, zh in d.get("dialogue", []):
            if speaker not in ("A", "B") or not en.strip() or not zh.strip():
                problems.append(f"D{day} 对话异常")
    for t in transfers:
        fam = t.get("family", "")
        if not fam.startswith("w1.transfer.") or t.get("fromDay") not in days:
            problems.append(f"复测 {fam} 引用异常")
        if len(t.get("must", [])) < 2 or len(set(t.get("oral", []))) < 2 or t.get("reject") in t.get("oral", []):
            problems.append(f"复测 {fam} 规则异常")
        if not all(str(v).strip() for v in t.values()):
            problems.append(f"复测 {fam} 存在空字段")
    items = narration_items(rows)
    assets = [x["asset"] for x in items]
    if len(items) != 210 or len(set(assets)) != 210:
        problems.append(f"配音条目 {len(items)} / 唯一 {len(set(assets))} != 210")
    scripts = [re.sub(r"[^a-z0-9]", "", x["script"].lower()) for x in items]
    if len(set(scripts)) != len(scripts):
        problems.append("配音脚本规范化后重复")
    return problems, {
        "cards": len(cards), "newWords": new_count, "forms": total_forms,
        "listening": len(listening), "transfers": len(transfers), "narration": len(items),
        "newWordIds": sorted({k["candidateId"] for k in cards if not src[k["candidateId"]]["legacyId"]}),
    }


def ensure_week1_audio(text: str, voice: str, cache_dir: Path):
    accent = VOICE_ACCENTS[voice]
    key = sha256_bytes(f"audio.v1|{WEEK1_TEXT_VERSION}|{voice}|{accent}|{RATE}|en|{text}".encode("utf-8"))
    m4a = cache_dir / f"{key}.m4a"
    meta = cache_dir / f"{key}.json"
    if m4a.exists() and meta.exists():
        try:
            duration = int(json.loads(meta.read_text(encoding="utf-8"))["durationMs"])
            if duration > 0:
                return key, m4a, duration
        except Exception:
            pass
    cache_dir.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="englishos-w1-audio-") as tmp:
        aiff = Path(tmp) / "speech.aiff"
        out = Path(tmp) / "speech.m4a"
        subprocess.run(["say", "-v", voice, "-r", str(RATE), "-o", str(aiff), text], check=True, capture_output=True)
        subprocess.run(["afconvert", "-f", "m4af", "-d", "aac", "-b", "32000", str(aiff), str(out)], check=True, capture_output=True)
        duration = audio_duration_ms(out)
        if duration <= 0:
            raise RuntimeError(f"音频时长异常: {text}")
        tmp_final = cache_dir / f".{key}.{os.getpid()}.{threading.get_ident()}.m4a"
        shutil.copyfile(out, tmp_final)
        os.replace(tmp_final, m4a)
        meta.write_text(json.dumps({"durationMs": duration, "voice": voice, "accent": accent, "rate": RATE, "text": text}, ensure_ascii=False), encoding="utf-8")
    return key, m4a, duration


def synth_week1_one(item, cache_dir, out_audio_dir: Path):
    key, cache_path, duration = ensure_week1_audio(item["script"], item["voice"], cache_dir)
    subdir = out_audio_dir / item["side"]
    subdir.mkdir(parents=True, exist_ok=True)
    target = subdir / f"{item['asset']}.m4a"
    shutil.copyfile(cache_path, target)
    return duration, key


def build_week1_content(rows):
    cards, listening, sessions, transfers, src = week1_inputs(rows)
    sentences, media, mappings = [], [], []
    items = narration_items(rows)
    media_by_asset = {}
    for item in items:
        asset = item["asset"]
        rel = f"audio/{item['side']}/{asset}.m4a"
        mid = asset[6:] if asset.startswith("teach.") else ""
        media_rec = {
            "id": asset, "kind": item["kind"], "relPath": rel, "voice": item["voice"],
            "accent": VOICE_ACCENTS[item["voice"]], "durationMs": 0, "mime": "audio/mp4",
            "text": item["script"], "sentenceId": None,
            "purpose": item["purpose"], "sourceId": "src.week1.v121",
        }
        media.append(media_rec)
        media_by_asset[asset] = media_rec
    card_records = []
    for k in cards:
        cid = k["candidateId"]
        c = src[cid]
        mid = k["meaningId"]
        wid = card_word_id(c)
        ex_id = "w1.ex." + mid
        forms_kinds = card_form_kinds(k["pos"], k["lemma"], k["forms"])
        forms = [{"kind": kind, "form": form} for kind, form in zip(forms_kinds, k["forms"].split())]
        sentences.append({
            "id": ex_id, "text": c["example"], "zh": c["translation"],
            "lessonId": None, "role": "teaching", "audioId": "teach." + mid,
            "sourceId": "src.week1.v121",
        })
        card_records.append({
            "candidateId": cid, "meaningId": mid, "wordId": wid, "lemma": k["lemma"],
            "day": int(k["day"]), "pos": k["pos"], "ipaUs": k["ipaUS"], "forms": forms,
            "phrase": k["phrase"], "phraseZh": k["phraseZh"], "promptZh": k["promptZh"],
            "model": k["model"], "enGloss": k["enGloss"], "example": c["example"],
            "translation": c["translation"], "exampleSentenceId": ex_id,
            "exampleAudioId": "teach." + mid,
        })
        mappings.append({"fromId": cid, "toId": wid, "kind": "candidate_word", "note": k["lemma"]})
        mappings.append({"fromId": cid, "toId": mid, "kind": "candidate_meaning", "note": k["phraseZh"]})
    lesson_records = []
    dialogues = []
    for d in sessions:
        lesson_records.append({
            "day": int(d["day"]), "goal": d["goal"], "focus": d["focus"], "frames": d["frames"],
            "cue": d["cue"], "swap": d["swap"], "exit": d["exit"],
        })
        for i, (speaker, en, zh) in enumerate(d["dialogue"], 1):
            dialogues.append({
                "day": int(d["day"]), "line": i, "speaker": speaker, "en": en, "zh": zh,
                "audioId": f"dialogue.{d['day']}.{i}",
            })
    listening_records = [{
        "family": r["family"], "meaningId": r["meaningId"], "script": r["script"],
        "correctZh": r["correctZh"], "distractorZh": r["distractorZh"], "audioId": r["family"],
    } for r in listening]
    transfer_records = [{
        "family": t["family"], "fromDay": int(t["fromDay"]), "script": t["audioText"],
        "prompt": t["prompt"], "must": t["must"], "oral": t["oral"], "message": t["message"],
        "reject": t["reject"], "why": t["why"], "audioId": t["family"],
    } for t in transfers]
    content = {
        "catalogVersion": "1.1",
        "courses": [], "lessons": [], "knowledgePoints": [], "questions": [], "answerVariants": [],
        "words": [], "wordMeanings": [], "wordForms": [], "wordPhonetics": [], "wordKeywords": [],
        "phrases": [], "sentences": sentences, "wordExamples": [],
        "media": media,
        "sources": [{
            "id": "src.week1.v121", "title": "EnglishOS 首周词汇教材 v1.2.1（编辑草案）",
            "organization": "EnglishOS", "url": "",
            "license": "内部学习草案，待语言、音频与发布审校",
            "attribution": "EnglishOS 词汇课程项目",
            "notes": "首周 60 词教学卡与双语教学句来自 v1.2.0 候选清单及 v1.2.1 编辑数据；听辨与第 7 天复测脚本仅保存在独立课程表与媒体引用中，不进入普通词典搜索。发音为本机合成语音，非人工审校音频。",
        }],
        "idMappings": mappings,
        "week1": {
            "lessons": lesson_records, "dialogues": dialogues, "cards": card_records,
            "listening": listening_records, "transfers": transfer_records,
        },
    }
    return content, media_by_asset


def build_week1_manifest(files, content_sha):
    return {
        "packId": WEEK1_PACK_ID,
        "packVersion": WEEK1_PACK_VERSION,
        "formatVersion": 2,
        "minClientVersion": "1.2.1",
        "resourceType": "course",
        "title": "EnglishOS 首周词汇课程",
        "summary": "首周 60 词、6 天主题课程与第 7 天综合复测；包含 60 条教学句、24 句对话、120 条听辨与 6 组迁移任务的离线数据与配音。需配合内置词典和课程包使用，词条发音按已装包提供。",
        "license": "内部学习草案，待语言、音频与发布审校",
        "attribution": "EnglishOS 词汇课程项目",
        "releasedAt": "2026-12-21",
        "requiredPacks": [],
        "contentVersionId": WEEK1_CONTENT_VERSION_ID,
        "files": files,
    }


def run_validate_week1(args):
    rows = load_rows()
    problems, stats = validate_week1_inputs(rows)
    print(json.dumps({"problemsCount": len(problems), "problems": problems, **stats}, ensure_ascii=False, indent=2))
    if problems:
        sys.exit(1)
    print("首周教材 v1.2.1 输入校验通过")


def run_build_week1(args):
    rows = load_rows()
    problems, _ = validate_week1_inputs(rows)
    if problems:
        raise SystemExit("首周教材校验失败：" + "；".join(problems))
    out = Path(args.out) if args.out else WEEK1_OUT
    out.parent.mkdir(parents=True, exist_ok=True)
    cache_dir = Path(args.cache) if getattr(args, "cache", None) else WEEK1_CACHE
    content, media_by_asset = build_week1_content(rows)
    items = narration_items(rows)
    with tempfile.TemporaryDirectory(prefix="englishos-w1-pack-") as tmp:
        tmp_dir = Path(tmp)
        audio_root = tmp_dir / "audio"
        with concurrent.futures.ThreadPoolExecutor(max_workers=6) as pool:
            futures = [pool.submit(synth_week1_one, item, cache_dir, audio_root) for item in items]
            for item, future in zip(items, futures):
                duration, _ = future.result()
                media_by_asset[item["asset"]]["durationMs"] = duration
        for m in content["media"]:
            if m["durationMs"] <= 0:
                raise RuntimeError(f"缺少音频时长 {m['id']}")
        files = []
        for m in content["media"]:
            p = tmp_dir / m["relPath"]
            if not p.exists():
                raise RuntimeError(f"缺少音频 {m['relPath']}")
            data = p.read_bytes()
            files.append({"path": m["relPath"], "sha256": sha256_bytes(data), "bytes": len(data), "kind": "media"})
        content_bytes = json.dumps(content, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
        files.insert(0, {"path": "content.json", "sha256": sha256_bytes(content_bytes), "bytes": len(content_bytes), "kind": "content"})
        manifest = build_week1_manifest(files, files[0]["sha256"])
        manifest_bytes = json.dumps(manifest, ensure_ascii=False, indent=2).encode("utf-8")
        with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
            for name, payload in (("pack.json", manifest_bytes), ("content.json", content_bytes)):
                zi = zipfile.ZipInfo(name, date_time=(2026, 12, 21, 0, 0, 0))
                zi.compress_type = zipfile.ZIP_DEFLATED
                zi.external_attr = 0o644 << 16
                z.writestr(zi, payload)
            for f in files[1:]:
                zi = zipfile.ZipInfo(f["path"], date_time=(2026, 12, 21, 0, 0, 0))
                zi.compress_type = zipfile.ZIP_STORED
                zi.external_attr = 0o644 << 16
                z.writestr(zi, (tmp_dir / f["path"]).read_bytes())
    print(f"已生成首周课程包 {out} ({out.stat().st_size} bytes)")
    print(json.dumps({
        "packId": WEEK1_PACK_ID, "version": WEEK1_PACK_VERSION, "cards": len(content["week1"]["cards"]),
        "lessons": len(content["week1"]["lessons"]), "dialogue": len(content["week1"]["dialogues"]),
        "listening": len(content["week1"]["listening"]), "transfer": len(content["week1"]["transfers"]),
        "sentences": len(content["sentences"]), "media": len(content["media"]),
        "sha256": sha256_bytes(out.read_bytes()),
    }, ensure_ascii=False, indent=2))


def run_all_v121(args):
    run_validate(args)
    run_validate_week1(args)
    run_build_week1(args)


def run_all(args):
    run_validate(args)
    run_build_catalog(args)
    run_build_pack(args)


def run_build_dictionary_v122(args):
    run_build_pack(args)


def run_all_v122(args):
    run_validate(args)
    run_validate_week1(args)
    run_build_pack(args)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("command", choices=["validate", "build-catalog", "build-pack", "all", "validate-week1", "build-week1", "all-v121", "build-dictionary-v122", "all-v122"])
    parser.add_argument("--packs", type=Path, default=None, help="可选：已解压九包目录，用于核对旧词头/义项映射")
    parser.add_argument("--out", type=Path, default=None)
    parser.add_argument("--cache", type=Path, default=None)
    parser.add_argument("--limit", type=int, default=500)
    parser.add_argument("--new-limit", type=int, default=None)
    parser.add_argument("--no-audio", action="store_true")
    args = parser.parse_args()
    {"validate": run_validate, "build-catalog": run_build_catalog, "build-pack": run_build_pack, "all": run_all,
     "validate-week1": run_validate_week1, "build-week1": run_build_week1, "all-v121": run_all_v121,
     "build-dictionary-v122": run_build_dictionary_v122, "all-v122": run_all_v122}[args.command](args)


if __name__ == "__main__":
    main()
