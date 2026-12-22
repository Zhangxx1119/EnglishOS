"""Week 2 draft pipeline. Standard library only. Never opens an application database."""
import argparse
import csv
import json
import re
import sqlite3
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent
DATA = ROOT / 'data'
DOCS = ROOT.parents[1]


def read_json(path):
    return json.loads(path.read_text(encoding='utf-8'))


def read_csv(path):
    with path.open(encoding='utf-8-sig', newline='') as f:
        return list(csv.DictReader(f))


def require(value, message):
    if not value:
        raise ValueError(message)


def norm(text):
    return ' '.join(re.findall('[a-z0-9]+', text.lower()))


def load():
    return (read_json(DATA/'cards.json'), read_csv(DATA/'listening.csv'),
            read_json(DATA/'sessions.json'), read_json(DATA/'transfer.json'))


def build(db, cards, listening, days, tasks):
    """Populate a blank scratch database. All checks run before export."""
    src = read_json(DOCS/'v1.2.0/Vocabulary/vocabulary.v1.json')
    base = read_csv(DOCS/'v1.2.1/Vocabulary/data/baseline.csv')
    lookup = {r['candidateId']:r for r in src if 61 <= r['rank'] <= 110}
    old = {r['meaningId']:r for r in base}
    db.executescript("""
    PRAGMA foreign_keys=ON;
    CREATE TABLE day_plan(day INTEGER PRIMARY KEY,goal TEXT NOT NULL,lesson TEXT NOT NULL);
    CREATE TABLE card(mid TEXT PRIMARY KEY,cid TEXT UNIQUE,day INTEGER REFERENCES day_plan,
      lemma TEXT UNIQUE,source_pack TEXT,payload TEXT NOT NULL);
    CREATE TABLE listen(family TEXT PRIMARY KEY,mid TEXT REFERENCES card,script TEXT UNIQUE,
      correct_zh TEXT,distractor_zh TEXT, CHECK(correct_zh <> distractor_zh));
    CREATE TABLE transfer(family TEXT PRIMARY KEY,source_day INTEGER UNIQUE REFERENCES day_plan,
      payload TEXT NOT NULL);
    CREATE TABLE qa(family TEXT REFERENCES transfer,variant TEXT,input TEXT,expected TEXT,
      PRIMARY KEY(family,variant));
    CREATE TABLE narration(asset TEXT PRIMARY KEY,kind TEXT,script TEXT,restricted INTEGER);
    CREATE TABLE queue(rank INTEGER PRIMARY KEY,cid TEXT UNIQUE,mid TEXT UNIQUE,batch TEXT,
      lemma TEXT,topic TEXT,pack TEXT,status TEXT);
    """)
    def dump(v):
        return json.dumps(v,ensure_ascii=False)
    def add_audio(asset,kind,text,restricted):
        require(text.strip() and text.isascii(),asset)
        db.execute('INSERT INTO narration VALUES(?,?,?,?)',(asset,kind,text,int(restricted)))
    require(len(cards)==50 and len(lookup)==50 and {x['candidateId'] for x in cards}==set(lookup),'batch mismatch')
    require(Counter(x['day'] for x in cards)==Counter({d:10 for d in range(8,13)}),'day distribution')
    require([x['day'] for x in days]==list(range(8,14)),'session order')
    for d in days:
        n=d['day']
        require(len(set(d['focus']))==3 and len(set(d['frames']))==2 and
                all(d[k].strip() for k in ('goal','cue','swap','exit')), f'day {n}')
        require([a[0] for a in d['dialogue']]==list('ABAB'),'dialogue roles')
        db.execute('INSERT INTO day_plan VALUES(?,?,?)',(n,d['goal'],dump(d)))
        for i,(_,line,zh) in enumerate(d['dialogue'],1):
            require(zh.strip(),'translation')
            add_audio(f'w2.dialogue.{n}.{i}','dialogue',line,False)
    expected={}
    for c in cards:
        cid,mid=c['candidateId'],c['meaningId']
        s=lookup[cid]
        require(mid in old and old[mid]['candidateId']==cid and s['legacySenses'][0][0]==mid
                and c['wordId']==s['legacyId'] and c['sourcePack']==s['sourcePack']
                and c['lemma']==s['headword'] and c['pos']==old[mid]['candidatePos'],cid+' binding')
        require(c['reviewStatus']=='draft' and re.fullmatch('/[^/]+/',c['ipaUs']),cid+' status or IPA')
        require(all(c[k].strip() for k in ('enGloss','cn','phrase','phraseZh','example','translation','promptZh','model')),cid)
        kinds={x['kind'] for x in c['forms']}
        req={'动词':{'past','past_participle','third_person','gerund'},'名词':{'plural'}}.get(c['pos'],set())
        require(req<=kinds and len(kinds)==len(c['forms']),cid+' inflections')
        forms={c['lemma']}|{x['form'] for x in c['forms']}
        for k in ('example','phrase','model'):
            require(set(norm(c[k]).split()) & forms,cid+' '+k)
        db.execute('INSERT INTO card VALUES(?,?,?,?,?,?)',(mid,cid,c['day'],c['lemma'],c['sourcePack'],dump(c)))
        add_audio('w2.example.'+mid,'example',c['example'],False)
        for suffix in ('a','b'):
            expected[f'w2.{cid.lower()}.{suffix}']=(mid,c['lemma'])
    for r in listening:
        f=r['family']
        require(f in expected,'unexpected family '+f)
        mid,lemma=expected.pop(f)
        require(mid==r['meaningId'] and lemma in norm(r['script']).split(),f+' wrong target')
        require(r['correctZh'].strip() and r['distractorZh'].strip(),f+' choices')
        db.execute('INSERT INTO listen VALUES(?,?,?,?,?)',(f,mid,r['script'],r['correctZh'],r['distractorZh']))
        add_audio(f,'listening',r['script'],True)
    require(not expected,'missing family '+str(list(expected)[:3]))
    require([r['fromDay'] for r in tasks]==list(range(8,14)),'transfer order')
    for t in tasks:
        f=t['family']
        require(f=='w2.transfer.'+str(t['fromDay']-7) and len(set(t['oral']))>=2
                and t['conflict'] in t['facts'] and t['why'].strip() and t['prompt'].strip()
                and len(t['must'])>=2 and all(t['oral']),f+' rubric')
        db.execute('INSERT INTO transfer VALUES(?,?,?)',(f,t['fromDay'],dump(t)))
        add_audio(f,'transfer',t['audioText'],True)
        variants={'message':'accepted','equivalent':'accepted','reject':'incorrect','incomplete':'pending'}
        require(len({norm(t[k]) for k in variants})==4 and all(t[k].strip() for k in variants),f+' cases')
        for k,state in variants.items():
            db.execute('INSERT INTO qa VALUES(?,?,?,?)',(f,k,t[k],state))
    scripts={norm(x['example']) for x in src[:60]}
    first=DOCS/'v1.2.1/Vocabulary/data'
    scripts.update(norm(x['script']) for x in read_csv(first/'listening.csv'))
    scripts.update(norm(x['audioText']) for x in read_json(first/'transfer.json'))
    scripts.update(norm(v[1]) for d in read_json(first/'sessions.json') for v in d['dialogue'])
    scripts.update(norm(c['model']) for c in cards)
    scripts.update(norm(d['exit']) for d in days)
    for asset,line in db.execute('SELECT asset,script FROM narration'):
        require(norm(line) not in scripts,'duplicate script '+asset)
        scripts.add(norm(line))
    for r in base:
        n=int(r['rank'])
        if n>110:
            db.execute('INSERT INTO queue VALUES(?,?,?,?,?,?,?,?)',
                       (n,r['candidateId'],r['meaningId'],f'M2-{(n-61)//50+1:02}',r['lemma'],
                        next(x['topic'] for x in src if x['candidateId']==r['candidateId']),r['pack'],'todo'))
    counts={k:db.execute('SELECT count(*) FROM '+k).fetchone()[0]
            for k in ('card','day_plan','listen','transfer','qa','narration','queue')}
    require(counts==dict(card=50,day_plan=6,listen=100,transfer=6,qa=24,narration=180,queue=390),counts)
    require(not db.execute('PRAGMA foreign_key_check').fetchall() and
            db.execute('PRAGMA integrity_check').fetchone()==('ok',),'database integrity')
    db.commit()
    return counts


def textbook(cards,days):
    lines=['# 第二周 · 把时间、数字和承诺说准确','',
           '每天可分四次完成。早上 10 分钟听对话，午间 15 分钟练搭配，下午 15 分钟遮住英文回答，晚上 20 分钟复习和写消息。只有 5 分钟时，先听一句，复述一个关键事实，再写一句回复。','',
           '本教材是未配音的编辑稿。可先用 Mac 的英语朗读或请同伴念对话，遮住译文再回答。跟读和看过英文后的重做只算练习。读音中 /ˈ/ 后为重读音节，不必一次记住全部音标。','']
    for d in days:
        day=d['day']
        lines += [f"## D{day} · {d['goal']}",'']
        lines += [f'- **{who}**　{en}　{zh}' for who,en,zh in d['dialogue']]
        lines += ['',d['cue'],'','**重点搭配**　'+' · '.join(d['focus']),'',
                  '**换词练习**　'+'　'.join('`'+s+'`' for s in d['frames']),'']
        cc=[c for c in cards if c['day']==day]
        if cc:
            lines+=['| 词和读音 | 义项与搭配 | 例句 | 遮住英文试着说 |','|---|---|---|---|']
            for c in cc:
                lines.append('| **{lemma}** {ipaUs} | {cn}<br>{phrase} · {phraseZh} | {example}<br>{translation} | {promptZh} |'.format(**c))
            lines+=['']
        else:
            lines+=['**今天不加新词。** 复盘前五天的学习记录，挑出一个错听的数字、一个混淆的角色和一个过度承诺。分别说出原句、你的理解和更准确的表达。再练下面的交接。','']
        lines+=['**换场景**　'+d['swap'],'','<details>','<summary>开口后再看参考表达</summary>','']
        lines+=[f"{i}. {c['model']}" for i,c in enumerate(cc,1)]
        lines+=['','换场景参考　'+d['exit'],'','</details>','']
    lines+=['## D14 · 交接复测','',
            '不加新词。由同伴或接入后的应用依次播放六组你未读过的任务。每组先听，再口头确认，最后写一条短消息。每组五分钟。余下半小时核对遗漏的对象、时间、数量、否定或承诺，并重做最不确定的两组。','',
            '没有新音频时，可请同伴读任务。没有同伴时，把前几天的对话遮住一方，自行补全。记为练习，保留新题待复测。手输文字不能替代口语评分。','',
            '每题记一行。听到的条件 ____　我答应了什么 ____　我没有承诺什么 ____　用过的帮助 ____　下次想听清的词 ____。']
    return '\n'.join(lines)+'\n'


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--out',type=Path,help='new directory only')
    args=parser.parse_args()
    data=load()
    db=sqlite3.connect(':memory:')
    try:
        print(build(db,*data))
        book=textbook(data[0],data[2])
        if args.out:
            args.out.mkdir(parents=True,exist_ok=False)
            target=sqlite3.connect(str(args.out/'editorial.sqlite'))
            try:
                db.backup(target)
            finally:
                target.close()
            (args.out/'Week-2.md').write_text(book,encoding='utf-8')
            for table in ('narration','qa','queue'):
                result=db.execute('SELECT * FROM '+table+' ORDER BY 1,2')
                with (args.out/(table+'.csv')).open('w',encoding='utf-8-sig',newline='') as f:
                    w=csv.writer(f)
                    w.writerow([k[0] for k in result.description])
                    w.writerows(result)
        else:
            require((ROOT/'Week-2.md').read_text(encoding='utf-8')==book,'regenerate Week-2.md')
    finally:
        db.close()


if __name__=='__main__':
    main()
