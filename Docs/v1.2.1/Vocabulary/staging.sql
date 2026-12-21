-- Editorial scratch database only. Never run against an EnglishOS application database.
PRAGMA foreign_keys = ON;
CREATE TABLE candidate(
  cid TEXT PRIMARY KEY NOT NULL, rank INTEGER NOT NULL UNIQUE CHECK(rank>0),
  lemma TEXT NOT NULL UNIQUE, domain TEXT NOT NULL, topic TEXT NOT NULL,
  stage INTEGER NOT NULL, gloss TEXT NOT NULL, word_id TEXT UNIQUE,
  legacy INTEGER NOT NULL CHECK(legacy IN (0,1)), batch TEXT NOT NULL
);
CREATE TABLE baseline(
  mid TEXT PRIMARY KEY NOT NULL, cid TEXT NOT NULL REFERENCES candidate,
  gloss TEXT NOT NULL, pack TEXT NOT NULL, bundled INTEGER NOT NULL CHECK(bundled IN(0,1)),
  expanded INTEGER NOT NULL CHECK(expanded IN(0,1)), pos_raw TEXT, pos_fixed TEXT,
  ipa TEXT, forms INTEGER, phrases INTEGER, examples INTEGER,
  diagnostic INTEGER NOT NULL CHECK(diagnostic IN(0,1)), UNIQUE(mid,cid)
);
CREATE TABLE lesson(
  day INTEGER PRIMARY KEY CHECK(day BETWEEN 1 AND 6), goal TEXT NOT NULL,
  focus_json TEXT NOT NULL, frames_json TEXT NOT NULL, cue TEXT NOT NULL,
  swap TEXT NOT NULL, sample TEXT NOT NULL
);
CREATE TABLE dialogue(
  day INTEGER NOT NULL REFERENCES lesson, line INTEGER NOT NULL, speaker TEXT NOT NULL,
  en TEXT NOT NULL, zh TEXT NOT NULL, PRIMARY KEY(day,line)
);
CREATE TABLE card(
  mid TEXT PRIMARY KEY NOT NULL, cid TEXT NOT NULL UNIQUE, day INTEGER NOT NULL REFERENCES lesson,
  pos TEXT NOT NULL, ipa TEXT NOT NULL, phrase TEXT NOT NULL, phrase_zh TEXT NOT NULL,
  example TEXT NOT NULL, translation TEXT NOT NULL, prompt_zh TEXT NOT NULL, model TEXT NOT NULL, en_gloss TEXT NOT NULL,
  FOREIGN KEY(mid,cid) REFERENCES baseline(mid,cid)
);
CREATE TABLE inflection(
  mid TEXT NOT NULL REFERENCES card, kind TEXT NOT NULL, form TEXT NOT NULL,
  PRIMARY KEY(mid,kind)
);
CREATE TABLE listening(
  family TEXT PRIMARY KEY NOT NULL, mid TEXT NOT NULL REFERENCES card,
  script TEXT UNIQUE NOT NULL, correct_zh TEXT NOT NULL, distractor_zh TEXT NOT NULL,
  CHECK(correct_zh<>distractor_zh)
);
CREATE INDEX by_sense ON listening(mid);
CREATE TABLE transfer(
  family TEXT PRIMARY KEY NOT NULL, from_day INTEGER NOT NULL UNIQUE REFERENCES lesson,
  script TEXT UNIQUE NOT NULL, prompt TEXT NOT NULL, must_json TEXT NOT NULL,
  oral_json TEXT NOT NULL, message TEXT NOT NULL, reject TEXT NOT NULL, why TEXT NOT NULL
);
CREATE TABLE review_queue(
  mid TEXT PRIMARY KEY NOT NULL REFERENCES baseline, state TEXT NOT NULL DEFAULT 'draft'
    CHECK(state IN ('draft','rework','reviewed')),
  reviewer TEXT, evidence TEXT, CHECK(state!='reviewed' OR
    (length(trim(coalesce(reviewer,'')))>0 AND length(trim(coalesce(evidence,'')))>0))
);
-- Editorial previews. These tables are never exposed as a runtime search service.
CREATE VIEW teaching AS
 SELECT k.day,c.rank,c.lemma,c.word_id,k.mid,k.pos,k.ipa,b.gloss,k.en_gloss,k.phrase,k.phrase_zh,
        k.example,k.translation FROM card k JOIN candidate c USING(cid) JOIN baseline b USING(mid,cid);
CREATE VIEW backlog AS
 SELECT c.batch,c.rank,c.lemma,b.mid,b.pack,b.bundled,b.expanded,b.diagnostic,
        b.pos_raw,b.pos_fixed,b.ipa,b.forms,b.phrases,b.examples,
        k.mid IS NOT NULL AS has_card,q.state
 FROM candidate c JOIN baseline b USING(cid) LEFT JOIN card k USING(mid,cid)
 JOIN review_queue q ON q.mid=b.mid;
CREATE VIEW narration AS
 SELECT 'teach.'||mid AS asset,'example' AS kind,example AS script FROM card
 UNION ALL SELECT 'dialogue.'||day||'.'||line,'dialogue',en FROM dialogue
 UNION ALL SELECT family,'listening',script FROM listening
 UNION ALL SELECT family,'transfer',script FROM transfer;
