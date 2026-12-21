"""Validate the pinned editorial batch. Only --out writes files in a NEW folder."""
import argparse
import csv
import json
from collections import Counter
from pathlib import Path
import re
import sqlite3

ROOT = Path(__file__).resolve().parent
DATA = ROOT / 'data'
SOURCE = ROOT.parent.parent / 'v1.2.0/Vocabulary/vocabulary.v1.json'


def check(ok, detail):
    if not ok:
        raise ValueError(detail)


def read_csv(name, blanks=()):
    with (DATA / name).open(encoding='utf-8-sig', newline='') as f:
        for number, row in enumerate(csv.DictReader(f), 2):
            check(None not in row and all(v is not None and (v.strip() or k in blanks)
                                           for k, v in row.items()), f'{name}:{number} empty column')
            yield row


def packed(obj):
    return json.dumps(obj, ensure_ascii=False)


def group(rank):
    if rank <= 60:
        return 'M1'
    if rank <= 500:
        return f'M2-{(rank-61)//50+1:02}'
    for end in (1000, 2000, 3000, 5000):
        if rank <= end:
            return f'M3-{end}'
    raise ValueError(rank)


def build(db):
    db.executescript((ROOT / 'staging.sql').read_text(encoding='utf-8'))
    catalog = json.loads(SOURCE.read_text(encoding='utf-8'))
    src = {c['candidateId']: c for c in catalog}
    first, expected = {}, {}
    for c in catalog:
        cid, n, legacy = c['candidateId'], c['rank'], c['legacyId']
        wid = legacy or ('w.' + cid.lower() if n <= 500 else None)
        db.execute('INSERT INTO candidate VALUES(?,?,?,?,?,?,?,?,?,?)',
                   (cid, n, c['headword'], c['domain'], c['topic'], c['stage'],
                    c['gloss'], wid, int(bool(legacy)), group(n)))
        if n <= 500:
            senses = c['legacySenses'] or [('m.' + cid.lower() + '.1', c['gloss'], '')]
            first[cid] = senses[0][0]
            for mid, zh, pos in senses:
                check(mid not in expected, mid)
                expected[mid] = (cid, zh, pos)
    for b in read_csv('baseline.csv', ('rawPos', 'candidatePos', 'ipa')):
        mid, cid = b['meaningId'], b['candidateId']
        c = src[cid]
        check(expected.pop(mid) == (cid, b['gloss'], b['rawPos']), mid + ' sense changed')
        check((int(b['rank']), b['lemma'], b['pack']) ==
              (c['rank'], c['headword'], c['sourcePack'] or 'VOCAB-CORE'), mid)
        db.execute('INSERT INTO baseline VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?)',
                   (mid, cid, b['gloss'], b['pack'], b['bundledAudio'], b['expandedAudio'],
                    b['rawPos'], b['candidatePos'], b['ipa'], b['forms'], b['phrases'],
                    b['examples'], b['diagnostic']))
    check(not expected, 'missing baseline records')
    db.execute('INSERT INTO review_queue(mid) SELECT mid FROM baseline')
    for d in json.loads((DATA / 'sessions.json').read_text(encoding='utf-8')):
        day = d['day']
        check(len(set(d['focus'])) == 3 and len(set(d['frames'])) == 2
              and len(d['dialogue']) == 4, day)
        db.execute('INSERT INTO lesson VALUES(?,?,?,?,?,?,?)',
                   (day, d['goal'], packed(d['focus']), packed(d['frames']), d['cue'], d['swap'], d['exit']))
        for i, (speaker, en, zh) in enumerate(d['dialogue'], 1):
            check(speaker in ('A','B') and en.strip() and zh.strip(), day)
            db.execute('INSERT INTO dialogue VALUES(?,?,?,?,?)', (day, i, speaker, en, zh))
    cards = {}
    for k in read_csv('week1.csv', ('forms',)):
        cid, mid, day = k['candidateId'], k['meaningId'], int(k['day'])
        c = src[cid]
        check(c['headword'] == k['lemma'] and mid == first[cid]
              and day == (c['rank'] - 1)//10 + 1, mid + ' wrong binding')
        check(c['example'] and c['translation'] and re.fullmatch('/[^/]+/', k['ipaUS']), mid)
        cards[mid] = (cid, k['lemma'])
        db.execute('INSERT INTO card VALUES(?,?,?,?,?,?,?,?,?,?,?,?)',
                   (mid, cid, day, k['pos'], k['ipaUS'], k['phrase'], k['phraseZh'],
                    c['example'], c['translation'], k['promptZh'], k['model'], k['enGloss']))
        kinds = {'动词': ['third_person','past','past_participle','gerund'],
                 '名词': [] if k['lemma']=='progress' else ['plural']}.get(k['pos'], [])
        forms = k['forms'].split()
        check(len(kinds) == len(forms), mid + ' forms')
        for kind, form in zip(kinds, forms):
            db.execute('INSERT INTO inflection VALUES(?,?,?)', (mid, kind, form))
        check(set(re.findall(r"[a-z]+", k['model'].lower())) & {k['lemma'], *forms}, mid + ' model')
    keys = {'w1.'+cid.lower()+'.'+side: mid for mid,(cid,_) in cards.items() for side in 'ab'}
    for r in read_csv('listening.csv'):
        mid, family = r['meaningId'], r['family']
        check(keys.pop(family) == mid and cards[mid][1] in re.findall('[a-z]+',r['script'].lower()), family)
        db.execute('INSERT INTO listening VALUES(?,?,?,?,?)',
                   (family, mid, r['script'], r['correctZh'], r['distractorZh']))
    check(not keys, f'missing listening {keys}')
    for t in json.loads((DATA / 'transfer.json').read_text(encoding='utf-8')):
        check(t['family'] == 'w1.transfer.' + str(t['fromDay']) and len(t['must']) >= 2
              and len(set(t['oral'])) >= 2 and t['reject'] not in t['oral']
              and all(str(v).strip() for v in t.values()), t['family'])
        db.execute('INSERT INTO transfer VALUES(?,?,?,?,?,?,?,?,?)',
                   (t['family'],t['fromDay'],t['audioText'],t['prompt'],packed(t['must']),
                    packed(t['oral']),t['message'],t['reject'],t['why']))
    counts = {}
    for name, n in dict(candidate=5000,baseline=502,review_queue=502,lesson=6,dialogue=24,
                        card=60,teaching=60,listening=120,transfer=6,narration=210,backlog=502).items():
        counts[name] = db.execute('SELECT count(*) FROM '+name).fetchone()[0]
        check(counts[name] == n, f'{name}: {counts[name]} expected {n}')
    check(db.execute('SELECT count(DISTINCT asset) FROM narration').fetchone()[0]==210, 'asset collision')
    seen = Counter(re.sub(r'[^a-z0-9]','',s.lower()) for s, in db.execute(
        'SELECT script FROM narration UNION ALL SELECT model FROM card UNION ALL SELECT sample FROM lesson'))
    check(max(seen.values()) == 1, 'repeated scripts '+str([s for s in seen if seen[s]>1]))
    check(not db.execute('PRAGMA foreign_key_check').fetchall()
          and db.execute('PRAGMA integrity_check').fetchone()==('ok',), 'SQLite consistency')
    db.commit()
    counts['missingGloss'] = db.execute("SELECT count(*) FROM candidate WHERE trim(gloss)=''").fetchone()[0]
    counts['missingBundledW1'] = db.execute('SELECT count(*) FROM backlog WHERE has_card AND NOT bundled').fetchone()[0]
    counts['forms'] = db.execute('SELECT count(*) FROM inflection').fetchone()[0]
    return counts


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--out', type=Path, help='new directory only')
    out = parser.parse_args().out
    db = sqlite3.connect(':memory:')
    try:
        print(packed(build(db)))
        if out:
            out.mkdir(parents=True, exist_ok=False)
            dest = sqlite3.connect(str(out / 'editorial.sqlite'))
            try:
                db.backup(dest)
            finally:
                dest.close()
            for name in ['teaching', 'backlog', 'narration']:
                query = db.execute('SELECT * FROM '+name+' ORDER BY 1,2,3')
                with (out / (name+'.csv')).open('w',encoding='utf-8-sig',newline='') as f:
                    writer = csv.writer(f)
                    writer.writerow([x[0] for x in query.description])
                    writer.writerows(query)
    finally:
        db.close()


if __name__ == '__main__':
    main()
