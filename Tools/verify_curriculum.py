#!/usr/bin/env python3
"""Content acceptance tests. SQLite uses the checked-in Swift DDL, not a substitute app.
Usage: python3 Tools/verify_curriculum.py [--packs Tools/out] [--report result.json]
"""
import argparse
import array
from collections import Counter, defaultdict
from hashlib import sha256
import json
from pathlib import Path, PurePosixPath
import re
import sqlite3
import struct
import sys
import zipfile

TOOLS = Path(__file__).resolve().parent
ROOT = TOOLS.parent
CORE = ROOT / "Sources/EnglishOSCore"
BASE = ROOT / "App/Resources/StarterPack.eospack"
TOPICS = ("B02", "B03", "B04", "B05", "B06", "B07", "B08", "B15")
KINDS = {"listening": "listening_choice", "reading": "reading_choice",
         "writing": "writing_prompt", "speaking": "speaking_response"}
VALUE_MAP = {
    "courses": ("course", "id stage seq title summary installed kind"),
    "lessons": ("lesson", "id courseId seq title goal objective minutes kind primaryAbility prereq teaching explanation examTip nextHint installed"),
    "knowledgePoints": ("knowledge_point", "id lessonId ability title difficulty kind targetId"),
    "words": ("word", "id lemma pos ipaUs ipaUk audioId freqRank"),
    "wordMeanings": ("word_meaning", "id wordId pos cn enGloss senseOrder isPrimary"),
    "wordForms": ("word_form", "id wordId form formType"),
    "wordKeywords": ("word_keyword", "keyword meaningId weight"),
    "wordPhonetics": ("word_phonetic", "id wordId accent ipa audioId"),
    "sentences": ("sentence", "id text zh lessonId role audioId sourceId"),
    "phrases": ("phrase", "id text cn lessonId wordId"),
    "wordExamples": ("word_example", "id wordId sentenceId meaningId lessonId"),
    "media": ("media_resource", "id kind relPath voice accent durationMs sha256 bytes mime text sentenceId"),
    "sources": ("resource_source", "id title organization url license attribution notes"),
    "questions": ("question", "id lessonId knowledgePointId ability kind difficulty seq sourceFamily variantRole status stem payload rubricVersion"),
    "answerVariants": ("answer_variant", "id questionId text note"),
}
SQL_COLUMNS = {
    "courses": "id stage seq title summary installed kind",
    "lessons": "id course_id seq title goal objective minutes kind primary_ability prereq_json teaching_json explanation exam_tip next_hint installed",
    "knowledgePoints": "id lesson_id ability title difficulty kind target_id",
    "words": "id lemma pos ipa_us ipa_uk audio_media_id freq_rank",
    "wordMeanings": "id word_id pos cn en_gloss sense_order is_primary",
    "wordForms": "id word_id form form_type",
    "wordKeywords": "keyword meaning_id weight",
    "wordPhonetics": "id word_id accent ipa audio_media_id",
    "sentences": "id text zh lesson_id role audio_media_id source_id",
    "phrases": "id text cn lesson_id word_id",
    "wordExamples": "id word_id sentence_id meaning_id lesson_id",
    "media": "id kind rel_path voice accent duration_ms sha256 bytes mime text sentence_id",
    "sources": "id title organization url license attribution notes",
    "questions": "id lesson_id knowledge_point_id ability kind difficulty seq source_family variant_role status stem payload_json rubric_version",
    "answerVariants": "id question_id text note",
}


def require(test, detail):
    if not test:
        raise ValueError(str(detail))


def normalize(text):
    return " ".join(text.lower().replace("’", "'").replace("‘", "'").split())


def answer_ok(q, answer):
    for rule in q["payload"]["points"]:
        found = any(re.search(x, normalize(answer), re.I) for x in rule["anyOf"])
        if rule.get("trap") and found:
            return False
        if not rule.get("trap") and rule["required"] and not found:
            return False
    return True


def check_sound(data, media):
    name = media["id"]
    require(data[:4] == b"FORM" and data[8:12] in (b"AIFF", b"AIFC"), name)
    require(struct.unpack_from(">I", data, 4)[0]+8 == len(data), name)
    cur, pcm, duration, samples = 12, b"", 0, 0
    while cur < len(data):
        tag, size = struct.unpack_from(">4sI", data, cur)
        cur += 8
        require(cur + size <= len(data), name)
        if tag == b"COMM":
            channels, samples, bits, exp, mantissa = struct.unpack_from(">HIHHQ", data, cur)
            require(channels == 1 and bits == 16, name)
            rate = int(mantissa * 2.0 ** (exp-16383-63))
            require(8000 <= rate <= 96000 and samples > 0, name)
            duration = 1000*samples/rate
        if tag == b"SSND":
            start = cur+8+struct.unpack_from(">I", data, cur)[0]
            pcm = data[start:cur+size]
        cur += size+(size % 2)
    require(len(pcm) == samples*2 and abs(duration-media["durationMs"]) < 3, (name, duration))
    values = array.array("h", pcm)
    if sys.byteorder == "little":
        values.byteswap()
    require(any(abs(x) > 128 for x in values), "silent "+name)


def get_pack(path):
    with zipfile.ZipFile(path) as z:
        names = [x.filename for x in z.infolist() if not x.is_dir()]
        require(len(set(names)) == len(names), "Repeated target "+str(path))
        m = json.loads(z.read("pack.json"))
        require(m["formatVersion"] == 1 and m["minClientVersion"] == "1.0.0", path)
        entries = {entry["path"]:entry for entry in m["files"]}
        require(len(entries) == len(m["files"]) and set(names) == set(entries) | {"pack.json"}, path)
        for name, row in entries.items():
            require(not PurePosixPath(name).is_absolute() and not set(name.split("/")) & {"", ".", ".."}, name)
            data = z.read(name)
            require(len(data) == row["bytes"] and sha256(data).hexdigest() == row["sha256"], name)
            require(row["kind"] == ("content" if name == "content.json" else "media"), name)
        c = json.loads(z.read("content.json"))
        require(len(entries) == len(c["media"])+1, path)
        for a in c["media"]:
            check_sound(z.read(a["relPath"]), a)
            a.update({k: entries[a["relPath"]][k] for k in ("sha256","bytes")})
        return m, c, entries["content.json"]["sha256"]


def sql_value(value):
    return json.dumps(value, ensure_ascii=False) if isinstance(value, (list, dict)) else value


def sqlite_test(c, m, digest):
    swift = (CORE / "PackBuilder.swift").read_text(encoding="utf-8")
    ddl = swift.split('private static let schema = """', 1)[1].split('"""', 1)[0]
    db = sqlite3.connect(":memory:")
    pid = m["packId"]
    published = [q for q in c["questions"] if q["status"]=="published" and q["variantRole"]=="check"]
    try:
        db.executescript(ddl)
        with db:
            for k,(table,columns) in VALUE_MAP.items():
                fields = columns.split()
                sql_fields = SQL_COLUMNS[k].split()
                params = ",".join("?" for _ in fields)
                insert = "INSERT OR IGNORE" if k == "wordKeywords" else "INSERT"
                db.executemany(f"{insert} INTO {table} ({','.join(sql_fields)}) VALUES({params})",
                               ([sql_value(r.get(x)) for x in fields] for r in c[k]))
            db.execute("INSERT INTO resource_pack(pack_id, pack_version, format_version, min_client_version, title, summary, license, attribution, released_at, content_version_id) VALUES (?,?,?,?,?,?,?,?,?,?)",
                [m[k] for k in "packId packVersion formatVersion minClientVersion title summary license attribution releasedAt contentVersionId".split()])
            db.execute("INSERT INTO content_version VALUES (?,?,?,?,?)",
                       (m["contentVersionId"],pid,m["packVersion"],digest,m["releasedAt"]))
            list_id = f"list.{pid.lower()}.core"
            db.execute("INSERT INTO word_list VALUES (?,?,?,?)", (list_id, pid+" 核心词",m["attribution"],m["packVersion"]))
            db.executemany("INSERT INTO word_list_item VALUES (?,?,?)",
                           [(list_id,r["id"],i) for i,r in enumerate(c["words"],1)])
            db.execute("INSERT INTO material_family SELECT source_family, lesson_id, knowledge_point_id FROM question")
            db.execute("INSERT INTO rubric SELECT 'rubric.' || id || '.' || rubric_version, id, rubric_version, payload_json FROM question")
            db.execute("CREATE VIRTUAL TABLE sentence_fts USING fts5(text,zh)")
            db.execute("INSERT INTO sentence_fts(rowid,text,zh) SELECT rowid,text,zh FROM sentence WHERE role IN ('teaching','example') AND id NOT GLOB 's.ex.model*'")
        require(db.execute("PRAGMA integrity_check").fetchall()==[("ok",)],pid)
        require(db.execute("SELECT count(*) FROM question WHERE status='published' AND variant_role='check'").fetchone()[0] == len(published), pid)
        require(db.execute("SELECT count(*) FROM word_list_item WHERE list_id=?",(list_id,)).fetchone()[0] == len(c["words"]),pid)
        require(db.execute("SELECT checksum FROM content_version").fetchone()[0] == digest,pid)
        for form in c["wordForms"]:
            require(db.execute("SELECT 1 FROM word_form f JOIN word w ON f.word_id=w.id WHERE lower(f.form)=? AND w.id=?", (form["form"].lower(),form["wordId"])).fetchone(),form)
        for k in c["wordKeywords"]:
            require(db.execute("SELECT 1 FROM word_keyword k JOIN word_meaning m ON m.id=k.meaning_id WHERE k.keyword=? AND m.id=?", (k["keyword"],k["meaningId"])).fetchone(),k)
        # Exercise both SQL search paths on a database with and without the historical FTS rows.
        source = (CORE / "ContentDatabase.swift").read_text(encoding="utf-8")
        queries = re.findall(r'sql: "(SELECT [^"]+ FROM sentence(?:_fts f JOIN sentence s| WHERE role)[^"]*)"', source)
        require(len(queries)==2, "Update dictionary SQL acceptance tests")
        for legacy in [False,True]:
            if legacy:
                db.execute("DELETE FROM sentence_fts")
                db.execute("INSERT INTO sentence_fts(rowid,text,zh) SELECT rowid,text,zh FROM sentence")
            for query in queries:
                for key in ("check","Mia","file","report","ship","work","the","a"):
                    rows = db.execute(query, (('"'+key+'"*' if "MATCH" in query else "%"+key+"%"),)).fetchall()
                    require(all(x[5] in ("teaching","example") and not x[0].startswith("s.ex.model") for x in rows),rows)
                    if pid=="B01" and key=="check":
                        require(rows,"Missing dictionary example")
    finally:
        db.close()


def audit(m,c,digest,seen,lesson_titles):
    pid = m["packId"]
    new = pid != "B01"
    archive = [q for q in c["questions"] if q["status"] == "archived"]
    published = [q for q in c["questions"] if q["status"]=="published" and q["variantRole"]=="check"]
    require(len(archive)+len(published)==len(c["questions"]),pid)
    if pid=="B02":
        require({q["id"] for q in archive} == {"q.b02_01.l1","q.b02_01.l2","q.b02_01.sp"},pid)
    else:
        require(not archive,pid)
    idx = {}
    for key in VALUE_MAP:
        if key == "wordKeywords":
            continue
        rows = c[key]
        idx[key] = {x["id"]:x for x in rows}
        require(len(idx[key]) == len(rows), (pid,key,"duplicate"))
        for x in rows:
            if x.get("installed",True):
                require(x["id"] not in seen[key], (key,x["id"]))
                seen[key].add(x["id"])
    for key,field,target in [
        ("lessons","courseId","courses"),("knowledgePoints","lessonId","lessons"),
        ("wordPhonetics","wordId","words"),("wordPhonetics","audioId","media"),
        ("words","audioId","media"),("wordMeanings","wordId","words"),("phrases","wordId","words"),
        ("wordKeywords","meaningId","wordMeanings"),("sentences","sourceId","sources"),
        ("sentences","audioId","media"),("wordForms","wordId","words"),
        ("wordExamples","wordId","words"),("wordExamples","sentenceId","sentences"),
        ("questions","knowledgePointId","knowledgePoints"),("answerVariants","questionId","questions")]:
        for x in c[key]:
            if x.get(field) is not None:
                require(x[field] in idx[target],(key,field,x))
    for e in c["wordExamples"]:
        require(idx["wordMeanings"][e["meaningId"]]["wordId"] == e["wordId"],e)
        if new:
            require(idx["sentences"][e["sentenceId"]]["role"] in ("teaching","example"),e)
    for w in c["words"]:
        require(w["ipaUs"] and w["audioId"] and any(e["wordId"]==w["id"] for e in c["wordExamples"]),w)
        if new:
            require(any(x["wordId"]==w["id"] for x in c["phrases"]),w)
            require(idx["media"][w["audioId"]]["text"] == w["lemma"],w)
    for a in c["media"]:
        if a.get("sentenceId") is not None:
            s = idx["sentences"][a["sentenceId"]]
            require(s["audioId"] == a["id"] and s["text"] == a["text"],a)
    examples = {normalize(s["text"]) for s in c["sentences"] if s["role"] in ("teaching","example")}
    if new:
        seen["teaching_text"].update(examples)
        require(m["requiredPacks"] == ["B01"] and len(c["lessons"]) == 7, pid)
    for l in c["lessons"]:
        if not l["installed"]:
            continue
        require(lesson_titles[l["id"]] == l["title"] and l["courseId"]==pid, l["id"])
        for t in l["teaching"]:
            require(idx["media"][t["audioId"]]["text"] == t["en"], t)
        qs = [q for q in published if q["lessonId"]==l["id"]]
        require({q["ability"] for q in qs} == set(KINDS),l["id"])
        if new:
            core = l["kind"] != "comprehensive"
            require(len(qs) == (5 if core else 4) and len(l["teaching"]) == (3 if core else 0),l["id"])
    attempts = Counter()
    choices = Counter()
    for q in c["questions"]:
        qid = q["id"]
        p, ability = q["payload"], q["ability"]
        k = idx["knowledgePoints"][q["knowledgePointId"]]
        require(k["lessonId"]==q["lessonId"] and k["ability"]==ability and KINDS[ability]==q["kind"],qid)
        require(q["sourceFamily"] not in seen["families"], qid)
        seen["families"].add(q["sourceFamily"])
        if p.get("audioId"):
            require(idx["media"][p["audioId"]]["text"] == p["audioText"], qid)
        for board in p.get("board") or []:
            require(idx["media"][board["audioId"]]["text"] == board["en"], qid)
        if q["status"] == "archived":
            require(q["variantRole"]=="archive",qid)
            continue
        if new:
            for key in ("audioText", "passageEn", "modelAnswer"):
                if p.get(key):
                    val = normalize(p[key])
                    require(val not in examples and val not in seen["exam_text"], (qid,key,val))
                    seen["exam_text"].add(val)
        if ability in ("listening","reading"):
            opts=[o["text"] for o in p["options"]]
            correct=p["correctIndices"]
            require(len(set(opts))==len(opts)>=2 and len(p["optionFeedback"]) == len(opts),qid)
            require(correct and all(0 <= x < len(opts) for x in correct) and len(set(correct))==len(correct),qid)
            if ability=="listening":
                require(len(correct)==1 and p["audioId"],qid)
                choices[correct[0]] += 1
                if new:
                    require(p["audioZh"]==opts[correct[0]],qid)
            elif new:
                require(len(correct)==2 and all(opts[i] in p["passageZh"] for i in correct),qid)
        else:
            require(any(x["required"] and not x.get("trap") for x in p["points"]),qid)
            samples = set([p["modelAnswer"]] + (p.get("acceptedAnswers") or []))
            for sample in samples:
                require(answer_ok(q,sample),(qid,sample))
                attempts["accepted"] += 1
            require(not answer_ok(q,"Something else entirely."),qid)
            attempts["irrelevant_rejected"] += 1
            if new:
                for rule in p["points"]:
                    if rule.get("trap"):
                        bad = rule["anyOf"][0].replace(r"\b","").replace(r"[\s,.\-]*","-").replace(r"\s+"," ").replace(r"\.",".")
                        require(not answer_ok(q,p["modelAnswer"]+" "+bad),(qid,bad))
                        attempts["contradiction_rejected"] += 1
    if new:
        require(set(choices)=={0,1,2} and max(choices.values()) - min(choices.values()) <= 1, choices)
    sqlite_test(c,m,digest)
    return dict(id=pid, version=m["packVersion"], content_sha256=digest, sqlite="ok",
        counts={k:(len(published) if k=="questions" else len(c[k])) for k in VALUE_MAP}, archived=len(archive), checks=dict(attempts), listening_positions=dict(choices))


def run(folder):
    result = []
    seen = defaultdict(set)
    titles = {}
    orig,baseline,basehash = get_pack(BASE)
    titles = {l["id"]:l["title"] for l in baseline["lessons"]}
    audit(orig,baseline,basehash,defaultdict(set),titles)
    for path in [folder/(t+"-1.1.0.eospack") for t in ("B01", *TOPICS)]:

        m,c,digest = get_pack(path)
        require(m["packId"] == path.name[:3] and m["packVersion"]=="1.1.0",path)
        if m["packId"]=="B01":
            require(c["questions"]==baseline["questions"],"B01 assessment changes")
            seen["teaching_text"].update(normalize(s["text"]) for s in c["sentences"])
            for q in c["questions"]:
                for key in ("audioText","modelAnswer","passageEn"):
                    if q["payload"].get(key):
                        seen["exam_text"].add(normalize(q["payload"][key]))
                seen["exam_text"].update(normalize(x) for x in q["payload"].get("acceptedAnswers",[]))
            for key in ("words","wordMeanings","wordForms","answerVariants","knowledgePoints"):
                require(c[key]==baseline[key],key)
            require(all(s["role"] in ("teaching","example") for s in c["sentences"]),"B01 role")
            require(len({s["id"] for s in c["sentences"] if s["role"]=="example"})==44,"B01 examples")
            require(not any(l["objective"]==q["payload"].get("audioText") for l in c["lessons"] if l["kind"]=="comprehensive" for q in c["questions"]), "B01-X preview")
        item = audit(m,c,digest,seen,titles)
        item["archive_sha256"] = sha256(path.read_bytes()).hexdigest()
        result.append(item)
        print(m["packId"], item["counts"]["questions"], "published,", len(c["media"]), "audio, SQLite ok")
    require(not seen["exam_text"] & seen["teaching_text"], seen["exam_text"] & seen["teaching_text"])
    for k,n in [("courses",9),("lessons",63),("questions",316)]:
        require(len(seen[k])==n, k)
    by_topic = {x["id"]:x for x in result}
    totals = dict(sum((Counter(x["counts"]) for x in result[1:]), Counter()))
    print("New",totals)
    return dict(scope="Python, SQLite and packaged content only", extensions=totals,
                totals=dict(installed_topics=len(seen["courses"]),installed_lessons=len(seen["lessons"]),
                published_questions=sum(x["counts"]["questions"] for x in result),
                archived=sum(x["archived"] for x in result),words=len(seen["words"]),
                media=len(seen["media"])),packs=by_topic)


if __name__ == "__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("--packs",type=Path,default=TOOLS/"out")
    parser.add_argument("--report",type=Path)
    options=parser.parse_args()
    report = run(options.packs)
    if options.report:
        options.report.write_text(json.dumps(report,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
