#!/usr/bin/env python3
"""把 Docs/v2.0.0/Overview/Knowledge-Map.csv 编译为只读知识地图清单。

用法：
    python3 Tools/build_knowledge_map.py                 # 生成 App/Resources/knowledge_map_v2.json
    python3 Tools/build_knowledge_map.py --check         # 只校验，不写文件

清单是 2.0 学习体系的唯一结构来源：11 个一级模块 / 53 个二级模块 / 233 个三级知识点。
编译期拒绝重复 ID、层级不一致、缺失字段和失效的示范入口引用。
"""
from __future__ import annotations

import argparse
import csv
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "Docs/v2.0.0/Overview/Knowledge-Map.csv"
LESSON = ROOT / "Docs/v2.0.0/Overview/Lesson-U02.json"
OUTPUT = ROOT / "App/Resources/knowledge_map_v2.json"

SCHEMA = "englishos.knowledge-map/2"
VERSION = "2.0.0"
LEVELS = ["L0", "A1", "A2", "B1", "B2", "C1", "C2"]

# CSV 的示范入口列 → 清单里的稳定引用。练习 0–8 对应 U02 九步，9 为静默改写，10–14 为补充练习。
DEMO_KINDS = {
    "dict": ("dictionary", None),
    "scene": ("scene", None),
    "test": ("placement", None),
    "center": ("center", None),
    "ai": ("teacher", None),
    "-": ("outline", None),
}
PRACTICE_RE = re.compile(r"^练习 (\d+)$")


class ManifestError(RuntimeError):
    pass


def parse_demo(raw: str) -> dict:
    raw = raw.strip()
    if raw in DEMO_KINDS:
        kind, index = DEMO_KINDS[raw]
        return {"kind": kind, "index": index, "label": raw}
    match = PRACTICE_RE.match(raw)
    if not match:
        raise ManifestError(f"未知示范入口：{raw!r}")
    index = int(match.group(1))
    if index > 14:
        raise ManifestError(f"示范练习编号超出已实现范围：{index}")
    return {"kind": "practice", "index": index, "label": raw}


def build() -> dict:
    if not SOURCE.exists():
        raise ManifestError(f"缺少知识地图源文件：{SOURCE}")
    with SOURCE.open(encoding="utf-8-sig", newline="") as handle:
        rows = list(csv.DictReader(handle))
    if len(rows) != 233:
        raise ManifestError(f"三级知识点应为 233 行，实际 {len(rows)}")

    modules: list[dict] = []
    module_index: dict[str, dict] = {}
    submodule_index: dict[str, dict] = {}
    topic_ids: set[str] = set()

    for row in rows:
        skill_id = row["技能ID"].strip()
        module_name = row["一级模块"].strip()
        submodule_name = row["二级模块"].strip()
        topic_name = row["三级知识点"].strip()
        level = row["建议起始段"].strip()
        objective = row["观察目标（模块内综合）"].strip()
        demo_raw = row["示范入口（相近练习）"].strip()

        if not all([skill_id, module_name, submodule_name, topic_name, level, objective]):
            raise ManifestError(f"字段缺失：{skill_id}")
        if level not in LEVELS:
            raise ManifestError(f"{skill_id} 起始段非法：{level}")
        if skill_id in topic_ids:
            raise ManifestError(f"重复的技能 ID：{skill_id}")
        topic_ids.add(skill_id)

        parts = skill_id.split(".")
        if len(parts) != 3 or not parts[0].startswith("K"):
            raise ManifestError(f"技能 ID 格式非法：{skill_id}")
        module_id = parts[0]
        submodule_id = f"{parts[0]}.{parts[1]}"

        module = module_index.get(module_id)
        if module is None:
            module = {
                "id": module_id,
                "name": module_name,
                "kind": module_kind(module_name),
                "submodules": [],
            }
            module_index[module_id] = module
            modules.append(module)
        elif module["name"] != module_name:
            raise ManifestError(f"{module_id} 一级模块名称不一致：{module['name']} / {module_name}")

        submodule = submodule_index.get(submodule_id)
        if submodule is None:
            submodule = {
                "id": submodule_id,
                "name": submodule_name,
                "level": level,
                "objective": objective,
                "topics": [],
            }
            submodule_index[submodule_id] = submodule
            module["submodules"].append(submodule)
        else:
            if submodule["name"] != submodule_name:
                raise ManifestError(f"{submodule_id} 二级模块名称不一致")
            if submodule["level"] != level:
                raise ManifestError(f"{submodule_id} 起始段不一致：{submodule['level']} / {level}")
            if submodule["objective"] != objective:
                raise ManifestError(f"{submodule_id} 观察目标不一致")

        submodule["topics"].append(
            {
                "id": skill_id,
                "name": topic_name,
                "level": level,
                "demo": parse_demo(demo_raw),
            }
        )

    if len(modules) != 11:
        raise ManifestError(f"一级模块应为 11 个，实际 {len(modules)}")
    if len(submodule_index) != 53:
        raise ManifestError(f"二级模块应为 53 个，实际 {len(submodule_index)}")
    if len(topic_ids) != 233:
        raise ManifestError(f"三级知识点应为 233 个，实际 {len(topic_ids)}")

    manifest = {
        "schema": SCHEMA,
        "version": VERSION,
        "levels": LEVELS,
        "modules": modules,
    }
    validate_against_lesson(manifest, topic_ids)
    return manifest


def module_kind(name: str) -> str:
    if name == "场景实战":
        return "scenario"
    if name == "综合测评":
        return "assessment"
    if name == "AI 教师":
        return "teacher"
    return "specialty"


def validate_against_lesson(manifest: dict, topic_ids: set[str]) -> None:
    """U02 课次草案引用的知识点必须全部存在，避免课程挂到不存在的节点。"""
    if not LESSON.exists():
        return
    lesson = json.loads(LESSON.read_text(encoding="utf-8"))
    for step in lesson.get("steps", []):
        for topic in step.get("topicsInModule", []):
            if topic not in topic_ids:
                raise ManifestError(f"{step.get('stepKey')} 引用了不存在的知识点 {topic}")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true", help="只校验，不写文件")
    args = parser.parse_args()

    try:
        manifest = build()
    except ManifestError as error:
        print(f"FAIL {error}", file=sys.stderr)
        return 1

    payload = json.dumps(manifest, ensure_ascii=False, separators=(",", ":")) + "\n"
    if args.check:
        if not OUTPUT.exists():
            print(f"FAIL 缺少 {OUTPUT}", file=sys.stderr)
            return 1
        current = OUTPUT.read_text(encoding="utf-8")
        if current != payload:
            print("FAIL 清单与 CSV 不一致，请重新生成", file=sys.stderr)
            return 1
        print("OK 知识地图清单与源文件一致")
        return 0

    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT.write_text(payload, encoding="utf-8")
    topics = sum(len(s["topics"]) for m in manifest["modules"] for s in m["submodules"])
    print(
        f"OK 写入 {OUTPUT.relative_to(ROOT)}："
        f"{len(manifest['modules'])} 模块 / "
        f"{sum(len(m['submodules']) for m in manifest['modules'])} 二级 / {topics} 三级"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
