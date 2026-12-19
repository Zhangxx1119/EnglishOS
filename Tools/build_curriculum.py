#!/usr/bin/env python3
"""Build offline EnglishOS topic packs from editable original lesson material.

python3 Tools/build_curriculum.py [B02 B03 ...] [--voice say|flite] [--out Tools/out]
The binary starter provides curriculum IDs, titles and ordering only.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess
import sys
import tempfile
import zipfile

from pack_builder import PackBuilder

TOOLS = Path(__file__).resolve().parent
SRC = TOOLS / "Curriculum"
STARTER = TOOLS.parent / "App/Resources/StarterPack.eospack"
VERSION = "1.1.0"
KINDS = {"listening": "listening_choice", "reading": "reading_choice",
         "speaking": "speaking_response", "writing": "writing_prompt"}
POS = dict(n="名词", u="不可数名词", v="动词", adj="形容词", adv="副词",
           prep="介词", pron="代词", conj="连词", det="限定词")
GROUP = re.compile(r"\[([^\[\]]+)\]")


def check(test, message):
    if not test:
        raise ValueError(message)


def spoken(text):
    # Letter names for synthetic voices. Preserve the written form in content.json.
    names = dict(zip("ABCDEFGHIJKLMNOPQRSTUVWXYZ",
                     "ay bee see dee ee eff gee aitch eye jay kay ell em en oh pee cue ar ess tee you vee double-you ex why zee".split()))
    def letters(match):
        return ", ".join(names[x] for x in match[0] if x in names)
    text = re.sub(r"\b[A-Z](?:-[A-Z])+\b", letters, text)
    text = re.sub(r"\b(?:PDF|API|QA|ID|URL|CSV|CPU|UI|DB)\b", letters, text)
    text = re.sub(r"\b[BPDTV]\b", letters, text)
    return text


def aiff_ms(path):
    data = path.read_bytes()
    check(data[:4] == b"FORM" and data[8:12] in (b"AIFF", b"AIFC"), path)
    offset, frames, size, rate = 12, 0, 0, 0
    while offset + 8 <= len(data):
        tag, n = struct.unpack_from(">4sI", data, offset)
        offset += 8
        if tag == b"COMM":
            _, frames, _, exponent, mantissa = struct.unpack_from(">HIHHQ", data, offset)
            rate = round(mantissa * 2.0 ** (exponent - 16383 - 63))
        if tag == b"SSND":
            size = len(data[offset+8:offset+n])
        offset += n + n % 2
    check(rate >= 8000 and frames > 0 and size > 0, "Empty audio " + str(path))
    return round(frames * 1000 / rate)


class TopicBuilder(PackBuilder):
    def __init__(self, course, backend, tmp):
        self.backend = backend
        self.voices = ("Samantha", "Samantha") if backend == "say" else ("slt", "rms")
        self.source = "src.englishos." + course["id"].lower() + ".core"
        label = "macOS say / Samantha" if backend == "say" else "CMU Flite / SLT & RMS"
        pid = course["id"]
        super().__init__(pid, VERSION, pid + " " + course["title"],
                         course["summary"] + "。含听说读写检查和离线合成音频。",
                         "为 EnglishOS 编写的学习材料。合成音频供个人学习与测试。",
                         "EnglishOS 课程扩展 · " + label, "2026-12-19",
                         f"cv.{pid}.core.{VERSION}.{backend}", required_packs=["B01"],
                         out_dir=tmp / pid)
        self.content["sources"].append(dict(id=self.source, title=self.title,
            organization="EnglishOS", url="", license=self.license_text,
            attribution=self.attribution, notes="按项目课纲新编，AI 辅助编写，未经人工逐条审听。"))
        self.content["courses"].append(dict(course, installed=True))

    def audio(self, media_id, filename, text, voice=None, rate=158,
              kind="audio_sentence", sentence_id=None, accent=None):
        check(media_id not in self.media_ids, "Duplicate media " + media_id)
        rel = "audio/" + filename + ".aiff"
        check(rel not in self.files, "Duplicate filename " + rel)
        voice = voice if voice in self.voices else self.voices[0]
        path = self.out / rel
        line = spoken(text)
        if self.backend == "say":
            subprocess.run(["say", "-v", voice, "-r", str(min(rate, 158)), "-o", str(path), line], check=True)
        else:
            (self.out / "speech.txt").write_text(line, encoding="utf-8")
            subprocess.run(["ffmpeg", "-nostdin", "-v", "error", "-f", "lavfi", "-i",
                f"flite=textfile=speech.txt:voice={voice}", "-af", "atempo=0.94",
                "-ar", "16000", "-ac", "1", "-c:a", "pcm_s16be", rel], cwd=self.out, check=True)
        self.content["media"].append(dict(id=media_id, kind=kind, relPath=rel,
            voice=voice, accent="en-US", durationMs=aiff_ms(path), mime="audio/aiff",
            text=text, sentenceId=sentence_id))
        self.media_ids.add(media_id)
        self._register_file(rel, "media")
        return media_id

    def export(self, dest):
        super().write()
        dest.mkdir(exist_ok=True, parents=True)
        path = dest / f"{self.pack_id}-{self.version}.eospack"
        with tempfile.TemporaryDirectory(dir=dest) as work:
            temp = Path(work) / path.name
            with zipfile.ZipFile(temp, "w", zipfile.ZIP_DEFLATED) as archive:
                for name in ["pack.json", *sorted(self.files)]:
                    item = zipfile.ZipInfo(name, (2026, 12, 19, 0, 0, 0))
                    item.external_attr = 0o100644 << 16
                    archive.writestr(item, (self.out / name).read_bytes(), compress_type=zipfile.ZIP_DEFLATED)
            os.replace(temp, path)
        return path


def word_forms(w, pos, specified):
    values = specified.split() if specified else []
    if not values and pos == "n":
        values = [w + ("es" if w.endswith(("s", "sh", "ch", "x")) else "s")]
        if w.endswith("y") and w[-2] not in "aeiou":
            values = [w[:-1]+"ies"]
    if not values and pos == "v":
        past = w + ("d" if w.endswith("e") else "ed")
        values = [w + ("es" if w.endswith(("s", "sh", "ch", "x")) else "s"), past, past, w.removesuffix("e")+"ing"]
    types = dict(n=["plural"], v=["third_person", "past", "past_participle", "gerund"],
                 adj=["comparative", "superlative"]).get(pos, [])
    check(not values or len(values) == len(types), f"Forms for {w}")
    rows = list(zip(values, types))
    if w == "cancel":
        rows.extend([("cancelled", "past"), ("cancelled", "past_participle"), ("cancelling", "gerund")])
    if w == "spell":
        rows.extend([("spelt", "past"), ("spelt", "past_participle")])
    return rows


def vocabulary(b):
    section = None
    for raw in (SRC / "lexicon.txt").read_text(encoding="utf-8").splitlines():
        if not raw.strip():
            continue
        if "|" not in raw:
            section = raw.strip()
            continue
        if section != b.pack_id:
            continue
        w, pos, ipa, cn, en, phrase, pcn, *extra = raw.split("|")
        forms = word_forms(w, pos, extra[0] if extra else "")
        keys = [w] + [form for form, _ in forms]
        examples = [s["id"] for s in b.content["sentences"]
                    if any(re.search(r"\b"+re.escape(k)+r"\b", s["text"], re.I) for k in keys)]
        if len(extra) > 1:
            sample, translation = extra[1:]
            sid = f"s.{b.pack_id}.ex.{w}"
            b.sentence(sid, sample, translation, source_id=b.source, voice=b.voices[0])
            examples.insert(0, sid)
        check(examples, f"{b.pack_id}: missing an example for {w}")
        b.word(w, w, POS[pos], "/"+ipa+"/",
               [dict(cn=cn, en=en, keywords=cn.split("，"))],
               forms=forms, phrases=[(phrase, pcn)], examples=examples[:2], voice=b.voices[0])
    check(len(b.content["words"]) >= 12, b.pack_id + " is missing vocabulary")


def matcher(value):
    # Swift NSRegularExpression and Python both support this limited subset.
    if re.fullmatch(r"[A-Z](?:-[A-Z])+", value):
        return r"\b" + r"[\s,.\-]*".join(value.split("-")) + r"\b"
    if value in ("@", "."):
        return re.escape(value)
    escaped = re.escape(value).replace(r"\ ", r"\s+")
    return r"\b" + escaped + r"\b"


def response(task, template, zh, *trap):
    groups = GROUP.findall(template)
    check(groups and len(trap) <= 1, template)
    answer = GROUP.sub(lambda m:m[1].split("/")[0], template)
    variant = GROUP.sub(lambda m:m[1].split("/")[-1], template)
    if "at/@" in template:
        variant = variant.replace(" @ ", "@").replace(" . ", ".").lower()
    rules = []
    for i, raw in enumerate(groups):
        terms = raw.split("/")
        rules.append(dict(id=f"p{i+1}", label=terms[0], required=True,
                          anyOf=[matcher(x) for x in terms], kind="fact",
                          hintZh=f"核对这部分表达「{terms[0]}」。目标是{zh}"))
    if not re.search(r"\b(no|not|never|without|cannot)\b|n't\b", answer, re.I):
        bad = ["not", "never", "cannot", "can't", "don't", "won't", "isn't", "didn't", "aren't"]
    else:
        bad = []
    if trap:
        bad = trap[0].split("/") + bad
    if bad:
        bad = list(dict.fromkeys(bad))
        rules.append(dict(id="conflict", label="信息与任务冲突", required=False, trap=True,
                          anyOf=[matcher(x) for x in bad], kind="fact",
                          hintZh=f"请核对否定、数量和对象。目标是{zh}"))
    start = " ".join(answer.split()[:1]) + "…"
    return dict(promptZh=task, modelAnswer=answer, acceptedAnswers=[variant] if variant != answer else [],
                points=rules, sentenceStart=start, hints=[task, zh, start],
                explanationZh=zh, successZh="已表达出本题要求的关键信息。")


def make_lesson(b, lesson, lines, reviews):
    lid = lesson["id"]
    comprehensive = lesson["kind"] == "comprehensive"
    rows = [s.strip().split("|") for s in lines.splitlines()]
    check(len(rows) == (5 if comprehensive else 8), lid)
    ident, note = rows[0]
    check(lid == ident, f"Expected {lid}, found {ident}")
    teaching = []
    for i, (en, zh) in enumerate(rows[1:-4]):
        sid = f"s.{lid}.t{i+1}"
        voice = b.voices[i % 2]
        aid = b.sentence(sid, en, zh, lid, "teaching", voice=voice, source_id=b.source)
        teaching.append(dict(id=f"teach.{lid}.{i+1}", en=en, zh=zh, voice=voice, audioId=aid))
    b.content["lessons"].append(dict(lesson, installed=True, teaching=teaching,
        objective=lesson["goal"], explanation=note, examTip=note,
        nextHint="先听一遍，抓住动作、对象和限定信息。"))
    key = lid.lower().replace("-", "_")
    for ability, label in zip(KINDS, ["听辨", "阅读", "口头回应", "写消息"]):
        b.content["knowledgePoints"].append(dict(id=f"kp.{key}.{ability}", lessonId=lid,
            ability=ability, title=label+" · "+lesson["title"], difficulty="basic", kind="intent"))
    def question(ability, suffix, stem, p, seq=1):
        qid = f"q.{key}.core.{suffix}"
        b.content["questions"].append(dict(id=qid, lessonId=lid, knowledgePointId=f"kp.{key}.{ability}",
            ability=ability, kind=KINDS[ability], difficulty="basic", seq=seq, sourceFamily="fam."+qid,
            variantRole="check", status="published", stem=stem, payload=p, rubricVersion="r1"))
        for j, answer in enumerate(p.get("acceptedAnswers", [])):
            b.content["answerVariants"].append(dict(id=f"av.{qid}.{j+1}", questionId=qid, text=answer, note="另一种表达"))
    def sound(label, text, voice):
        # No sentence rows for exam inputs or answer boards, even for unpatched 1.0 clients.
        return b.audio(f"a.{key}.core.{label}", key+"_"+label, text, voice)
    def choices(values, count, kind):
        # Fixed, balanced answer positions for clients that display pack order unchanged.
        # Balance in each topic. Keep the distractors in a separate, stable order.
        salt = int(hashlib.sha256((b.pack_id+kind[:1]).encode()).hexdigest()[:8], 16)
        offset = [0, 2, 1, 2, 0, 1, 0][lesson["seq"] - 1]
        slot = (offset + salt + (kind == "l2")) % 3
        pivot = 0 if count == 1 else 2
        order = sorted([i for i in range(3) if i != pivot],
                       key=lambda i: hashlib.sha256(f"{lid}-{kind}-{i}".encode()).digest())
        order.insert(slot, pivot)
        correct = [i for i, idx in enumerate(order) if idx < count]
        note = "、".join(values[:count])
        return dict(options=[dict(text=values[x]) for x in order], correctIndices=correct,
                    optionFeedback=[("请再核对「"+values[x]+"」" if x < count else "这项与原意不符，请核对「"+note+"」。") for x in order])
    listen, speak, read, write = rows[-4:]
    audio_en, audio_zh, no1, no2 = listen
    question("listening", "l1", "哪一项符合你听到的内容？",
        dict(promptZh="先听一次，选出最符合原意的一项。", audioText=audio_en, audioZh=audio_zh,
             audioId=sound("l1", audio_en, b.voices[1]), voice=b.voices[1],
             explanationZh=audio_zh+"。"+note, successZh="听对了。"+audio_zh+"。",
             **choices([audio_zh, no1, no2], 1, "l")))
    if not comprehensive:
        sentence, correct, other1, other2 = reviews[lid]
        question("listening", "l2", "换个场景再听一次",
            dict(promptZh="听一条新消息，选择与内容一致的说法。", audioText=sentence,
                 audioZh=correct, audioId=sound("l2", sentence, b.voices[0]), voice=b.voices[0],
                 explanationZh=correct+"。"+note, successZh="这次的新信息是「"+correct+"」。",
                 **choices([correct, other1, other2], 1, "l2")), seq=2)
    p = response(*speak[2:])
    p.update(audioId=sound("sp", speak[0], b.voices[0]), audioText=speak[0], audioZh=speak[1], voice=b.voices[0],
             board=[dict(en=p["modelAnswer"], zh=speak[4], audioId=sound("board", p["modelAnswer"], b.voices[1]))])
    question("speaking", "sp", "口头回应 · "+lesson["title"], p)
    passage, yes1, yes2, no = read
    gloss = yes1+"。"+yes2+"。"
    question("reading", "rd", "哪些说法符合这条消息？", dict(promptZh="读完短消息，选出所有正确项。",
        passageEn=passage, passageZh=gloss, explanationZh=gloss, successZh="两处信息都找到了。",
        **choices([yes1, yes2, no], 2, "r")))
    question("writing", "wr", "写消息 · "+lesson["title"], dict(taskZh=write[0], **response(*write)))


def archive_demo(b):
    """Retain historic qids for unfinished B02 demo attempts, outside formal checks."""
    from build_b02_demo_pack import build as demo

    class DemoRows:
        def __init__(self):
            self.content = {key: [] for key in b.content if key != "catalogVersion"}

        def sentence(self, sid, text, zh, lesson_id, role, **kwargs):
            if role not in ("check_audio", "board"):
                return None
            return b.audio("a."+sid, "archive_"+sid.replace(".", "_"), text, voice=b.voices[0])

        def word(self, *args, **kwargs):
            # The full B02 owns spell and name, including inflections and audio.
            return None

        def write(self, path):
            return self.content

    old = demo(None, builder=DemoRows())
    b.content["sources"].extend(old["sources"])
    for question in old["questions"]:
        question.update(variantRole="archive",status="archived")
        b.content["questions"].append(question)
    b.content["answerVariants"].extend(old["answerVariants"])


def build(pid, starter, backend, dest):
    course = next(c for c in starter["courses"] if c["id"] == pid)
    lessons = [x for x in starter["lessons"] if x["courseId"] == pid]
    sections = (SRC/(pid+".txt")).read_text(encoding="utf-8").strip().split("\n\n")
    check(len(lessons) == len(sections) == 7, pid)
    with tempfile.TemporaryDirectory(prefix="englishos-build-") as tmp:
        b = TopicBuilder(course, backend, Path(tmp))
        reviews = {}
        for row in (SRC / "review.txt").read_text(encoding="utf-8").splitlines():
            lid, *fields = row.split("|")
            check(lid not in reviews and len(fields) == 4, "Review " + lid)
            reviews[lid] = fields
        for lesson, lines in zip(lessons, sections):
            make_lesson(b, lesson, lines, reviews)
        vocabulary(b)
        if pid == "B02":
            archive_demo(b)
        print(b.export(dest), len(b.content["media"]), "audio", flush=True)


if __name__ == "__main__":
    cli = argparse.ArgumentParser()
    cli.add_argument("ids", nargs="*")
    cli.add_argument("--out", type=Path, default=TOOLS / "out")
    cli.add_argument("--voice", choices=["flite", "say"], default="say" if sys.platform == "darwin" else "flite")
    args = cli.parse_args()
    check(shutil.which("ffmpeg" if args.voice == "flite" else "say"), "Install the selected speech tool first")
    with zipfile.ZipFile(STARTER) as z:
        starter = json.loads(z.read("content.json"))
    known = sorted(p.stem for p in SRC.glob("B[0-9][0-9].txt"))
    for pid in args.ids or known:
        check(pid in known, "Unknown topic " + pid)
        build(pid, starter, args.voice, args.out)
