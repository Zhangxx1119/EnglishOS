"""Python 3.9+. Accepts Swift source only, never opens a database file."""
from pathlib import Path
import sqlite3,re,sys
here=Path(__file__).parent
src=Path(sys.argv[1]) if len(sys.argv)>1 else Path('Sources/EnglishOSCore/UserDatabase.swift')
if src.suffix!='.swift':raise ValueError('pass UserDatabase.swift source only')
raw=src.read_text().split('m.registerMigration("v1_initial")',1)[1]
raw=raw.split('m.registerMigration("v4_week1_and_attempt_drafts")',1)
assert len(raw)==2
migrations=re.findall(r'try db.execute\(sql: """(.*?)"""',raw[0],re.S)
assert len(migrations)==3,'Baseline changed. Review migrations first.'
v4=raw[1].split('"""')
migrations.extend(re.findall(r'try db.execute\(sql: "(.*?)"\)',v4[0]))
migrations.append(v4[1])
def conn():
 c=sqlite3.connect(':memory:',isolation_level=None)
 c.execute('PRAGMA foreign_keys=ON')
 return c
c=conn()
for m in migrations:c.executescript(m)
c.execute("INSERT INTO favorite(kind,ref_id,title,created_at) VALUES ('word','confirm','confirm',1)")
c.execute("INSERT INTO note(ref_kind,ref_id,body,created_at,updated_at) VALUES ('word','confirm','demo',1,1)")
def snapshot(c):
 tables=[t[0] for t in c.execute("select name from sqlite_master where type='table' and name not like 'eos2_%'")]
 return {t:c.execute('SELECT * FROM "'+t+'"').fetchall() for t in tables}
old=snapshot(c)
backup=conn()
c.backup(backup)
sql=(here/'proposal.sql').read_text()
c.executescript('BEGIN;'+sql)
c.rollback()
assert not c.execute("select name from sqlite_master where name like 'eos2_%'").fetchall()
assert snapshot(c)==old
c.executescript('BEGIN;'+sql+'COMMIT;')
assert snapshot(c)==old
def blocked(sql):
 try:c.execute(sql)
 except sqlite3.IntegrityError:return
 raise AssertionError('expected constraint failure')
c.execute("INSERT INTO eos2_plan VALUES ('p','2026-12-22',1,60,0,'active','r1',1)")
blocked("INSERT INTO eos2_plan VALUES ('q','2026-12-22',2,5,1,'active','r1',1)")
c.execute("INSERT INTO eos2_step(step_id,plan_id,position,objective_id,ability,source_kind,source_id,source_version,family,variant_group,expected_seconds,status,updated_at) VALUES ('s','p',0,'o','listening','lesson','demo','1','family','group',60,'ready',1)")
blocked("UPDATE eos2_step SET status='done'")
blocked("UPDATE eos2_step SET plan_id='notfound'")
c.execute('BEGIN')
ins="INSERT INTO eos2_attempt_link VALUES ('core','att1','o','family','1',1)"
c.execute(ins)
blocked(ins)
c.rollback()
assert c.execute('SELECT COUNT(*) FROM eos2_attempt_link').fetchone()[0]==0
c.execute(ins)
c.execute("UPDATE eos2_step SET status='done',attempt_ns='core',attempt_id='att1'")
assert c.execute('PRAGMA integrity_check').fetchone()[0]=='ok'
assert not c.execute('PRAGMA foreign_key_check').fetchall()
assert snapshot(c)==old
restored=conn()
backup.backup(restored)
assert snapshot(restored)==old
assert not restored.execute("select name from sqlite_master where name like 'eos2_%'").fetchall()
print('PASS v1-v4 DDL, simulated data, rollback, extension, uniqueness, FK, integrity, restore. Legacy tables including SQLite internal:',len(old))
