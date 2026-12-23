"""Check the Stage Learning design assets with Python 3.9+; no DB access."""
from pathlib import Path
import csv
import json
import re
from collections import Counter

HERE = Path(__file__).resolve().parent
DOCS = HERE.parents[1]
PRD = HERE / 'EnglishOS-StageLearning-PRD-v2.1.md'


def require(ok, reason):
    if not ok:
        raise ValueError(reason)


def rows(path):
    with path.open(encoding='utf-8-sig', newline='') as f:
        return list(csv.DictReader(f))


def check():
    skills = {r['技能ID'] for r in rows(DOCS / 'v2.0.0/Overview/Knowledge-Map.csv')}
    route = json.loads((HERE / 'Roadmap.json').read_text(encoding='utf-8'))
    require(route['status'] == 'editorial-preview' and route['formalEvidence'] is False,
            'Teaching examples are not formal evidence')
    stages = route['stages']
    require([s['id'] for s in stages] == [f'S{i:02}' for i in range(1, 11)], 'Stage order')
    require([len(s['gates']) for s in stages] == [3, 2, 2, 6, 7, 5, 2, 1, 2, 2], 'Stage sizes')
    gates = [g for s in stages for g in s['gates']]
    last = None
    prd = PRD.read_text(encoding='utf-8')
    require(len(re.findall(r'^\| G\d{2} \|', prd, re.M)) == 32, 'PRD table length')
    for i, g in enumerate(gates, 1):
        gid = f'G{i:02}'
        require(g['id'] == gid and g['previous'] == last, gid + ' sequence')
        last = gid
        require(g['relatedSkillIds'] and set(g['relatedSkillIds']) <= skills, gid + ' references')
        require(g['focus'] == {29: 'reading', 30: 'listening', 31: 'speaking',
                               32: 'workplace'}.get(i, 'foundation'), gid + ' focus')
        q = g['demo']
        require(all([g['topics'], g['title'], g['rule'], g['example']['en'], g['example']['zh'],
                     g['application'], q['prompt'], q['explanation']]), gid + ' incomplete')
        require(q['id'] == gid + '.demo.01' and q['correct'] in q['options']
                and len(set(q['options'].values())) == 2, gid + ' choice')
        require((q['type'] == 'audioChoice' and q.get('audioScript') and q.get('requiresAudio'))
                if i == 30 else (q['type'] == 'choice' and not q.get('requiresAudio')), gid + ' media')
        row = '| ' + ' | '.join([gid, g['title'], '、'.join(g['topics']), g['application']]) + ' |'
        require(row in prd, gid + ' differs from PRD')
    require(gates[3]['wordSet'] == 'Starter-300.csv', 'Starter list reference')
    vocab = rows(DOCS / 'v1.2.3/Vocabulary/EnglishOS-5000.csv')
    require(len(vocab) == 5000, 'Unexpected source size')
    source = {r['candidateId']: r for r in vocab}
    starter = rows(HERE / 'Starter-300.csv')
    require(len(starter) == 300, 'Expected 300 words')
    for field in ['candidateId', 'wordId', 'meaningId', 'headword']:
        require(len({r[field].strip().casefold() for r in starter}) == 300, 'Duplicate ' + field)
    for n, r in enumerate(starter):
        require(r['batchId'] == f'F{n // 20 + 1:02}' and int(r['position']) == n % 20 + 1,
                'Bad batch order')
        ref = source[r['candidateId']]
        require(all(ref[k] == r[k] for k in ('wordId', 'meaningId', 'headword', 'packId')),
                'Source mismatch ' + r['candidateId'])
    counts = Counter(r['packId'] for r in starter)
    built_in = sum(counts[k] for k in ['B01', 'VOCAB-CORE', 'VOCAB-PLUS'])
    require(built_in == 226, 'Review coverage and update test criteria')
    tests = (HERE / 'Test-Report.md').read_text(encoding='utf-8')
    require(re.findall(r'^\| SL-A(\d\d) \|', tests, re.M) == [f'{i:02}' for i in range(1, 17)],
            'Acceptance IDs')
    for p in list(HERE.glob('*.md')) + [DOCS / 'README.md']:
        for target in re.findall(r'\]\(([^)]+)\)', p.read_text(encoding='utf-8')):
            if target.startswith('https://') or (p.parent == DOCS and not target.startswith('v2.1.0/')):
                continue
            require((p.parent / target.split('#')[0]).is_file(), 'Broken link ' + target)
    print('PASS: 10 stages, 32 preview gates, linked skills, 300 words (226 + 74), 16 checks, links')


if __name__ == '__main__':
    check()
