#!/usr/bin/env python3
"""EnglishOS v1.2.3 5,000 词资源接入入口。

从 Docs/v1.2.3/Vocabulary/prepare.py 解压出的交付目录（ENGLISHOS_5000_DIR）校验并同步：
  packs/VOCAB-CORE-1.2.3.eospack -> App/Resources/VocabularyCore.eospack
  packs/VOCAB-PLUS-1.2.3.eospack -> App/Resources/VocabularyPlus.eospack
  data/vocabulary_catalog.json    -> App/Resources/vocabulary_catalog.json

不修改 Docs/v1.2.0/Vocabulary/vocabulary.v1.json，不运行旧版 2,000 简义构建逻辑。
用法：
  ENGLISHOS_5000_DIR=/path/to/EnglishOS-5000-Qoder python3 Tools/sync_vocabulary_5000.py
  python3 Tools/sync_vocabulary_5000.py --check
"""
import argparse
import hashlib
import json
import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RESOURCES = ROOT / "App/Resources"
FROZEN_V1 = ROOT / "Docs/v1.2.0/Vocabulary/vocabulary.v1.json"

EXPECTED_FROZEN_SHA = "3a56d2c37412ffcd442aa3e8523f36603f0f7d9a065e699a1a707875c5ea026f"
EXPECTED = {
    "core": "6b83abe175654eee01a895b08854c45b6be6a0a1232079ee09bd8cf2405fdccf",
    "plus": "912d81c90b4f09f35eec0ef47ba796ef6469294f2ee6a22a5444af170fb7623f",
    "catalog": "0a5e335cf52a44b8359e0397471844be2ba65dfedb04daf14403e4b0b210738e",
}


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def extract_dir() -> Path:
    env = os.environ.get("ENGLISHOS_5000_DIR", "").strip()
    if env:
        return Path(env)
    result = subprocess.run(
        [sys.executable, "-B", str(ROOT / "Docs/v1.2.3/Vocabulary/prepare.py")],
        cwd=str(ROOT), capture_output=True, text=True,
    )
    if result.returncode != 0:
        raise SystemExit(result.stderr or result.stdout)
    return Path(result.stdout.strip())


def sources(base: Path) -> dict:
    return {
        "core": base / "packs/VOCAB-CORE-1.2.3.eospack",
        "plus": base / "packs/VOCAB-PLUS-1.2.3.eospack",
        "catalog": base / "data/vocabulary_catalog.json",
    }


def targets() -> dict:
    return {
        "core": RESOURCES / "VocabularyCore.eospack",
        "plus": RESOURCES / "VocabularyPlus.eospack",
        "catalog": RESOURCES / "vocabulary_catalog.json",
    }


def verify_sources(base: Path) -> dict:
    files = sources(base)
    for key, path in files.items():
        if not path.is_file():
            raise SystemExit(f"缺少交付文件：{path}")
        actual = sha256(path)
        if actual != EXPECTED[key]:
            raise SystemExit(f"{path.name} SHA-256 不匹配：期望 {EXPECTED[key]}，实际 {actual}")
    frozen = sha256(FROZEN_V1)
    if frozen != EXPECTED_FROZEN_SHA:
        raise SystemExit(f"冻结基线被改动：{FROZEN_V1} ({frozen})")
    rows = json.loads(files["catalog"].read_text(encoding="utf-8"))
    gloss = sum(1 for r in rows if (str(r.get("gloss") or "").strip() or r.get("legacySenses")))
    examples = sum(1 for r in rows if str(r.get("example") or "").strip() and str(r.get("translation") or "").strip())
    collocations = sum(len(r.get("collocations") or []) for r in rows)
    stats = {
        "candidates": len(rows), "gloss": gloss, "examples": examples, "collocations": collocations,
        "domains": len({r.get("domain") for r in rows}),
        "stages": sorted({int(r.get("stage") or 0) for r in rows}),
        "newWords": sum(1 for r in rows if not r.get("legacyId")),
        "legacyWords": sum(1 for r in rows if r.get("legacyId")),
    }
    if (stats["candidates"], stats["gloss"], stats["examples"], stats["collocations"]) != (5000, 5000, 805, 971):
        raise SystemExit(f"交付清单计数异常：{stats}")
    return stats


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true", help="只校验 App/Resources 与交付件一致，不写入")
    parser.add_argument("--dir", type=Path, default=None, help="已解压的 EnglishOS-5000-Qoder 目录")
    args = parser.parse_args()
    base = args.dir or extract_dir()
    stats = verify_sources(base)
    src, dst = sources(base), targets()
    if args.check:
        for key in src:
            if not dst[key].is_file() or sha256(dst[key]) != EXPECTED[key]:
                raise SystemExit(f"App 资源与 v1.2.3 交付件不一致：{dst[key]}")
        print("v1.2.3 App/Resources 与交付件一致")
        print(json.dumps(stats, ensure_ascii=False, indent=2))
        return
    RESOURCES.mkdir(parents=True, exist_ok=True)
    for key in ("catalog", "core", "plus"):
        tmp = dst[key].with_suffix(dst[key].suffix + ".tmp")
        tmp.write_bytes(src[key].read_bytes())
        os.replace(tmp, dst[key])
        print(f"已同步 {dst[key].relative_to(ROOT)} ({dst[key].stat().st_size} bytes, sha256 {EXPECTED[key][:12]}…)")
    print(json.dumps(stats, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
