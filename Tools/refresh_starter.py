#!/usr/bin/env python3
"""Optional B01 dictionary update. Keeps question IDs, options and rubrics unchanged.
Read the original built-in archive without altering App/Resources or any user database.
"""
import argparse
import json
import sys
import tempfile
import zipfile
from pathlib import Path
from build_curriculum import SRC, STARTER, TOOLS, TopicBuilder, check


def refresh(backend, output):
    with zipfile.ZipFile(STARTER) as original, tempfile.TemporaryDirectory(prefix="englishos-b01-") as tmp:
        m = json.loads(original.read("pack.json"))
        check((m["packId"],m["packVersion"]) == ("B01","1.0.0"), "Use the original B01 1.0.0 base")
        data = json.loads(original.read("content.json"))
        b = TopicBuilder(next(c for c in data["courses"] if c["id"] == "B01"), backend, Path(tmp))
        b.required_packs = []
        b.title = "B01 第一次回应 · 词卡修订版"
        b.summary = "保留原有题目和选项编号。补充独立词典例句、短语与示范音频。"
        b.license_text = m["license"] + " 新增合成音频仅供个人学习测试。"
        b.attribution = m["attribution"] + " · " + b.attribution
        data["sources"].extend(b.content["sources"])
        b.content = data
        for lesson in data["lessons"]:
            if lesson["id"] == "B01-X":
                lesson.update(objective="听清新任务，再向同事确认细节并写消息跟进。", prereq=[])
        # Legacy clients index every sentence. Keep assessment audio in media only.
        data["sentences"] = []
        keep = {w["audioId"] for w in data["words"]}
        for q in data["questions"]:
            keep.add(q["payload"].get("audioId"))
            keep.update(x.get("audioId") for x in q["payload"].get("board",[]))
        data["media"] = [a for a in data["media"] if a["id"] in keep]
        for a in data["media"]:
            a["sentenceId"] = None
            rel = a["relPath"]
            check(Path(rel).parts[0] == "audio" and len(Path(rel).parts)==2,rel)
            (b.out/rel).write_bytes(original.read(rel))
            b._register_file(rel, "media")
            b.media_ids.add(a["id"])
        lesson_map = {l["id"]:l for l in data["lessons"] if l["installed"]}
        for block in (SRC/"starter_teaching.txt").read_text(encoding="utf-8").strip().split("\n\n"):
            title, *rows = block.splitlines()
            lid, explanation, tip = title.split("|")
            check(len(rows)==3, lid)
            lesson = lesson_map[lid]
            lesson.update(teaching=[], objective=lesson["goal"], examTip=tip,
                          explanation=explanation, nextHint="先听整句，再确定任务里的关键信息。")
            for i, line in enumerate(rows,1):
                en, zh, note = line.split("|")
                sid = f"s.{lid}.v11.t{i}"
                voice = b.voices[i % 2]
                aid = b.sentence(sid, en, zh, lid, "teaching", voice=voice, source_id=b.source)
                lesson["teaching"].append(dict(id=f"teach.{lid}.v11.{i}", en=en, zh=zh, note=note,
                                               audioId=aid, voice=voice))
        word_lesson = {}
        for lesson in lesson_map.values():
            for wid in lesson["prereq"]:
                word_lesson.setdefault(wid,lesson["id"])
        data["wordExamples"] = []
        present = {x["text"].lower() for x in data["phrases"]}
        words = set()
        for row in (SRC/"starter_examples.txt").read_text(encoding="utf-8").splitlines():
            wid, phrase, cn, text, translation = row.split("|")
            check(wid not in words and wid in text.lower(),wid)
            words.add(wid)
            sid = "s.dict.b01."+wid
            b.sentence(sid, text, translation, lesson_id=word_lesson.get(wid), role="example", source_id=b.source, voice=b.voices[0])
            data["wordExamples"].append(dict(id="wex.dict.b01."+wid, wordId=wid,
                sentenceId=sid, meaningId="m."+wid+".1", lessonId=None))
            if phrase.lower() not in present:
                data["phrases"].append(dict(id="phr.dict.b01."+wid, text=phrase, cn=cn, wordId=wid, lessonId=None))
                present.add(phrase.lower())
        check(words == {w["id"] for w in data["words"]}, "Incomplete B01 word coverage")
        print(b.export(output), len(data["media"]), "audio")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--voice", choices=["flite", "say"], default="say" if sys.platform=="darwin" else "flite")
    parser.add_argument("--out", type=Path, default=TOOLS/"out")
    args = parser.parse_args()
    refresh(args.voice, args.out)
