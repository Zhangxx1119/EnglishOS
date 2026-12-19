#!/usr/bin/env python3
"""EnglishOS 课包构建工具：生成内容清单、合成示范音频并打包为 .eospack。"""
import hashlib
import json
import re
import shutil
import subprocess
from pathlib import Path

VOICE_ACCENTS = {
    "Samantha": "en-US",
    "Daniel": "en-GB",
    "Karen": "en-AU",
    "Moira": "en-IE",
    "Tessa": "en-ZA",
}
DEFAULT_RATE = 170


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


class PackBuilder:
    def __init__(self, pack_id, version, title, summary, license_text, attribution,
                 released_at, content_version_id, catalog_version="1.0",
                 min_client="1.0.0", required_packs=None, out_dir="/tmp/englishos-pack"):
        self.pack_id = pack_id
        self.version = version
        self.title = title
        self.summary = summary
        self.license_text = license_text
        self.attribution = attribution
        self.released_at = released_at
        self.content_version_id = content_version_id
        self.catalog_version = catalog_version
        self.min_client = min_client
        self.required_packs = required_packs or []
        self.out = Path(out_dir)
        if self.out.exists():
            shutil.rmtree(self.out)
        (self.out / "audio").mkdir(parents=True, exist_ok=True)
        self.files = {}
        self.media_ids = set()
        self.sentence_ids = set()
        self.content = {
            "catalogVersion": catalog_version,
            "courses": [],
            "lessons": [],
            "knowledgePoints": [],
            "words": [],
            "wordMeanings": [],
            "wordForms": [],
            "wordPhonetics": [],
            "wordKeywords": [],
            "phrases": [],
            "sentences": [],
            "wordExamples": [],
            "questions": [],
            "media": [],
            "sources": [],
            "answerVariants": [],
        }

    # ---------- low level ----------

    def _register_file(self, rel_path: str, kind: str):
        p = self.out / rel_path
        data = p.read_bytes()
        self.files[rel_path] = {
            "path": rel_path,
            "sha256": hashlib.sha256(data).hexdigest(),
            "bytes": len(data),
            "kind": kind,
        }

    def _duration_ms(self, path: Path) -> int:
        try:
            out = subprocess.run(["afinfo", str(path)], capture_output=True, text=True, check=True).stdout
            m = re.search(r"estimated duration:\s*([0-9.]+)\s*sec", out)
            if m:
                return int(float(m.group(1)) * 1000)
        except Exception:
            pass
        return 1500

    def audio(self, media_id: str, filename: str, text: str, voice="Samantha", rate=DEFAULT_RATE,
              kind="audio_sentence", sentence_id=None, accent=None):
        if media_id in self.media_ids:
            raise ValueError(f"duplicate media id {media_id}")
        rel = f"audio/{filename}.aiff"
        dest = self.out / rel
        subprocess.run(["say", "-v", voice, "-r", str(rate), "-o", str(dest), text], check=True)
        dur = self._duration_ms(dest)
        self.content["media"].append({
            "id": media_id,
            "kind": kind,
            "relPath": rel,
            "voice": voice,
            "accent": accent or VOICE_ACCENTS.get(voice, "en-US"),
            "durationMs": dur,
            "mime": "audio/aiff",
            "text": text,
            "sentenceId": sentence_id,
        })
        self.media_ids.add(media_id)
        self._register_file(rel, "media")
        return media_id

    # ---------- content helpers ----------

    def sentence(self, sid: str, text: str, zh: str, lesson_id=None, role="example",
                 voice="Samantha", audio=True, rate=DEFAULT_RATE, source_id="src.englishos.b01",
                 media_overrides=None):
        if sid in self.sentence_ids:
            raise ValueError(f"duplicate sentence {sid}")
        self.sentence_ids.add(sid)
        audio_id = None
        if audio:
            audio_id = f"a.{sid}"
            self.audio(audio_id, f"s_{sid.replace('.', '_')}", text, voice=voice, rate=rate,
                       kind="audio_sentence", sentence_id=sid, accent=(media_overrides or {}).get("accent"))
        self.content["sentences"].append({
            "id": sid, "text": text, "zh": zh, "lessonId": lesson_id, "role": role,
            "audioId": audio_id, "sourceId": source_id,
        })
        return audio_id

    def word(self, wid: str, lemma: str, pos: str, ipa_us: str, meanings, forms=None, keywords=None,
             phrases=None, examples=None, ipa_uk=None, voice="Samantha", rate=150):
        audio_id = f"a.word.{wid}"
        self.audio(audio_id, f"w_{wid}", lemma, voice=voice, rate=rate, kind="audio_word")
        self.content["words"].append({
            "id": wid, "lemma": lemma, "pos": pos, "ipaUs": ipa_us, "ipaUk": ipa_uk,
            "audioId": audio_id, "freqRank": None,
        })
        self.content["wordPhonetics"].append({
            "id": f"ph.{wid}.us", "wordId": wid, "accent": "us", "ipa": ipa_us, "audioId": audio_id,
        })
        primary_meaning_id = None
        for idx, m in enumerate(meanings):
            mid = f"m.{wid}.{idx + 1}"
            if idx == 0:
                primary_meaning_id = mid
            self.content["wordMeanings"].append({
                "id": mid, "wordId": wid, "pos": m.get("pos", pos),
                "cn": m["cn"], "enGloss": m.get("en", ""), "senseOrder": idx + 1,
                "isPrimary": idx == 0,
            })
            for kw in m.get("keywords", []):
                self.content["wordKeywords"].append({"keyword": kw, "meaningId": mid, "weight": m.get("weight", 3 if idx == 0 else 1)})
        for idx, kw in enumerate(keywords or []):
            self.content["wordKeywords"].append({"keyword": kw, "meaningId": primary_meaning_id, "weight": 2})
        for form, ftype in (forms or []):
            self.content["wordForms"].append({
                "id": f"f.{wid}.{form}.{ftype}", "wordId": wid, "form": form, "formType": ftype,
            })
        for idx, (text, cn) in enumerate(phrases or []):
            self.content["phrases"].append({
                "id": f"phr.{wid}.{idx + 1}", "text": text, "cn": cn,
                "lessonId": None, "wordId": wid,
            })
        for idx, sid in enumerate(examples or []):
            self.content["wordExamples"].append({
                "id": f"wex.{wid}.{idx + 1}", "wordId": wid, "sentenceId": sid,
                "meaningId": primary_meaning_id, "lessonId": None,
            })
        return primary_meaning_id

    def phrase(self, pid: str, text: str, cn: str, word_id=None, lesson_id=None):
        self.content["phrases"].append({
            "id": pid, "text": text, "cn": cn, "lessonId": lesson_id, "wordId": word_id,
        })

    # ---------- finalize ----------

    def write(self, zip_path=None) -> Path:
        content_path = self.out / "content.json"
        content_path.write_text(json.dumps(self.content, ensure_ascii=False, indent=1), encoding="utf-8")
        self._register_file("content.json", "content")
        manifest = {
            "packId": self.pack_id,
            "packVersion": self.version,
            "formatVersion": 1,
            "minClientVersion": self.min_client,
            "title": self.title,
            "summary": self.summary,
            "license": self.license_text,
            "attribution": self.attribution,
            "releasedAt": self.released_at,
            "requiredPacks": self.required_packs,
            "contentVersionId": self.content_version_id,
            "files": sorted(self.files.values(), key=lambda f: f["path"]),
        }
        (self.out / "pack.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=1), encoding="utf-8")
        if zip_path:
            zip_path = Path(zip_path)
            zip_path.parent.mkdir(parents=True, exist_ok=True)
            if zip_path.exists():
                zip_path.unlink()
            subprocess.run(["ditto", "-c", "-k", "--norsrc", str(self.out), str(zip_path)], check=True)
            return zip_path
        return self.out
