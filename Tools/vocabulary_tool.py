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
import hashlib
import json
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "Docs/v1.2.0/Vocabulary/vocabulary.v1.json"
REPORT_MD = ROOT / "Docs/v1.2.0/Vocabulary/Vocabulary-Validation-Report.md"
CATALOG_OUT = ROOT / "App/Resources/vocabulary_catalog.json"
PACK_OUT = ROOT / "App/Resources/VocabularyCore.eospack"
OUT_DIR = ROOT / "Tools/out"

PACK_ID = "VOCAB-CORE"
PACK_VERSION = "1.2.0"
CONTENT_VERSION_ID = "cv.VOCAB-CORE.1.2.0.v1"
VOICE = "Samantha"
RATE = 165

# 技术方案要求修订的两个旧义项词性；legacySenses 原值保持不变。
POS_FIXES = {
    "m.update.2": ("v.", "动词"),
    "m.work.2": ("n.", "名词"),
}
POS_MAP = {
    "名词": "n.", "不可数名词": "n.", "动词": "v.", "形容词": "adj.", "副词": "adv.",
    "数词": "num.", "感叹词": "interj.", "介词": "prep.", "代词": "pron.", "限定词": "det.",
    "连词": "conj.", "冠词": "art.", "情态动词": "modal", "短语": "phrase",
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


def run_build_catalog(args):
    rows = load_rows()
    if validate_rows(rows):
        raise SystemExit("校验失败，拒绝生成目录")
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


def build_dictionary_content(rows, limit=500, new_limit=None, with_audio=True):
    selected = [x for x in rows[:limit] if not x["legacyId"]]
    if new_limit:
        selected = selected[:new_limit]
    selected = [x for x in selected if x["gloss"].strip()]
    words, meanings, keywords, media, mappings = [], [], [], [], []
    for i, x in enumerate(selected, 1):
        wid = "w." + x["candidateId"].lower()
        mid = "m." + x["candidateId"].lower() + ".1"
        lemma = x["headword"].strip()
        gloss = x["gloss"].strip()
        media_id = f"media.{x['candidateId'].lower()}.word"
        words.append({
            "id": wid, "lemma": lemma, "pos": "", "ipaUs": "", "ipaUk": None,
            "audioId": media_id if with_audio else None, "freqRank": None,
            "reviewStatus": "待完善",
        })
        meanings.append({
            "id": mid, "wordId": wid, "pos": "", "cn": gloss, "enGloss": "",
            "senseOrder": 1, "isPrimary": True, "reviewStatus": "待完善",
        })
        # 中文关键词：完整简义优先，再按标点拆出短词
        seen = set()
        for kw, weight in [(gloss, 10)] + [(p.strip(), 5) for p in re.split(r"[，,；;、/\s]+", gloss) if p.strip()]:
            if kw and kw not in seen:
                seen.add(kw)
                keywords.append({"keyword": kw, "meaningId": mid, "weight": weight})
        if with_audio:
            media.append({
                "id": media_id, "kind": "word", "relPath": f"audio/vw{i:06d}.m4a",
                "voice": VOICE, "accent": "en-US", "durationMs": 0,
                "mime": "audio/mp4", "text": lemma, "sentenceId": None,
            })
        mappings.append({"fromId": x["candidateId"], "toId": wid, "kind": "candidate_word", "note": lemma})
        mappings.append({"fromId": x["candidateId"], "toId": mid, "kind": "candidate_meaning", "note": gloss})
    content = {
        "catalogVersion": "1.0",
        "courses": [], "lessons": [], "knowledgePoints": [], "questions": [], "answerVariants": [],
        "words": words, "wordMeanings": meanings, "wordForms": [], "wordPhonetics": [],
        "wordKeywords": keywords, "phrases": [], "sentences": [], "wordExamples": [],
        "media": media,
        "sources": [{
            "id": "src.vocabulary.v1", "title": "EnglishOS 单词模块候选清单 v1.0",
            "organization": "EnglishOS", "url": "",
            "license": "内部学习草案，待语言与发布审校",
            "attribution": "EnglishOS 词汇项目",
            "notes": "新增候选释义为释义草案；发音为本机合成语音 Samantha，仅供个人学习测试，非人工审校音频。",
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
        "summary": f"纯词典资源包：首批 500 中的 {selected_count} 个新增候选词条（释义草案，待完善）。旧课包 208 词继续由课程包提供。",
        "license": "内部学习草案，待语言与发布审校",
        "attribution": "EnglishOS 词汇项目",
        "releasedAt": "2026-12-21",
        "requiredPacks": [],
        "contentVersionId": CONTENT_VERSION_ID,
        "files": files,
    }
    return manifest


def run_build_pack(args):
    rows = load_rows()
    if validate_rows(rows):
        raise SystemExit("校验失败，拒绝生成词典包")
    out = Path(args.out) if args.out else PACK_OUT
    out.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="englishos-vocab-pack-") as tmp:
        tmp_dir = Path(tmp)
        audio_dir = tmp_dir / "audio"
        audio_dir.mkdir(parents=True, exist_ok=True)
        selected, content = build_dictionary_content(rows, limit=args.limit, new_limit=args.new_limit, with_audio=not args.no_audio)
        if not selected:
            raise SystemExit("没有可打包的新增候选")
        if not args.no_audio:
            with concurrent.futures.ThreadPoolExecutor(max_workers=6) as pool:
                futures = [pool.submit(synth_one, x["headword"].strip(), idx, tmp_dir) for idx, x in enumerate(selected, 1)]
                durations = [f.result() for f in futures]
            for m, d in zip(content["media"], durations):
                m["durationMs"] = d
        # compute file metadata
        files = []
        if not args.no_audio:
            for m in content["media"]:
                p = tmp_dir / m["relPath"]
                if not p.exists():
                    raise RuntimeError(f"缺少音频 {m['relPath']}")
                data = p.read_bytes()
                files.append({"path": m["relPath"], "sha256": sha256_bytes(data), "bytes": len(data), "kind": "media"})
        content_bytes = json.dumps(content, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
        files.insert(0, {"path": "content.json", "sha256": sha256_bytes(content_bytes), "bytes": len(content_bytes), "kind": "content"})
        manifest = build_manifest(files, len(selected), not args.no_audio, files[0]["sha256"])
        manifest_bytes = json.dumps(manifest, ensure_ascii=False, indent=2).encode("utf-8")
        with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
            zi = zipfile.ZipInfo("pack.json", date_time=(2026, 12, 21, 0, 0, 0))
            zi.compress_type = zipfile.ZIP_DEFLATED
            zi.external_attr = 0o644 << 16
            z.writestr(zi, manifest_bytes)
            zi = zipfile.ZipInfo("content.json", date_time=(2026, 12, 21, 0, 0, 0))
            zi.compress_type = zipfile.ZIP_DEFLATED
            zi.external_attr = 0o644 << 16
            z.writestr(zi, content_bytes)
            for f in files[1:]:
                p = tmp_dir / f["path"]
                zi = zipfile.ZipInfo(f["path"], date_time=(2026, 12, 21, 0, 0, 0))
                zi.compress_type = zipfile.ZIP_STORED
                zi.external_attr = 0o644 << 16
                z.writestr(zi, p.read_bytes())
    print(f"已生成词典包 {out} ({out.stat().st_size} bytes)")
    print(json.dumps({"packId": PACK_ID, "version": PACK_VERSION, "newWords": len(selected), "meanings": len(content["wordMeanings"]), "media": len(content["media"]), "keywords": len(content["wordKeywords"]), "sha256": sha256_bytes(out.read_bytes())}, ensure_ascii=False, indent=2))


def run_all(args):
    run_validate(args)
    run_build_catalog(args)
    run_build_pack(args)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("command", choices=["validate", "build-catalog", "build-pack", "all"])
    parser.add_argument("--packs", type=Path, default=None, help="可选：已解压九包目录，用于核对旧词头/义项映射")
    parser.add_argument("--out", type=Path, default=None)
    parser.add_argument("--limit", type=int, default=500)
    parser.add_argument("--new-limit", type=int, default=None)
    parser.add_argument("--no-audio", action="store_true")
    args = parser.parse_args()
    {"validate": run_validate, "build-catalog": run_build_catalog, "build-pack": run_build_pack, "all": run_all}[args.command](args)


if __name__ == "__main__":
    main()
