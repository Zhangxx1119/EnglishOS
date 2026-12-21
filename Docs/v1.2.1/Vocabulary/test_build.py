"""Run from this directory with python3 -B -m unittest -v test_build."""
import csv
from pathlib import Path
import shutil
import sqlite3
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

import build


class EditorialTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        data = Path(tmp.name) / 'data'
        shutil.copytree(build.DATA, data)
        change = patch.object(build, 'DATA', data)
        change.start()
        self.addCleanup(change.stop)
        self.db = sqlite3.connect(':memory:')
        self.addCleanup(self.db.close)

    def mutate(self, filename, fn):
        target = build.DATA / filename
        with target.open(encoding='utf-8') as f:
            rows = list(csv.reader(f))
        fn(rows)
        with target.open('w', encoding='utf-8', newline='') as f:
            csv.writer(f).writerows(rows)

    def test_scopes(self):
        counts = build.build(self.db)
        self.assertEqual((counts['missingBundledW1'],counts['forms']), (25,122))
        q = self.db.execute
        self.assertEqual(q("SELECT count(*) FROM candidate WHERE batch LIKE 'M2-%'").fetchone()[0],440)
        self.assertEqual(q('SELECT sum(diagnostic*(1-bundled)) FROM baseline').fetchone()[0],5)
        self.assertEqual(q("SELECT count(*) FROM review_queue WHERE state!='draft'").fetchone()[0],0)
        self.assertEqual(q("SELECT mid FROM teaching WHERE lemma='work'").fetchone()[0],'m.work.1')
        self.assertEqual(q("SELECT count(*) FROM backlog WHERE lemma='work'").fetchone()[0],2)
        with self.assertRaises(sqlite3.IntegrityError):
            q("UPDATE review_queue SET state='reviewed' WHERE mid='m.work.1'")

    def test_wrong_sense(self):
        self.mutate('week1.csv', lambda rows: rows[30].__setitem__(2,'m.update.2'))
        with self.assertRaisesRegex(ValueError, 'wrong binding'):
            build.build(self.db)

    def test_incomplete_pair(self):
        self.mutate('listening.csv',lambda rows: rows.pop())
        with self.assertRaisesRegex(ValueError, 'missing listening'):
            build.build(self.db)

    def test_duplicate_audio(self):
        self.mutate('listening.csv', lambda rows: rows[2].__setitem__(2,rows[1][2]))
        with self.assertRaises(sqlite3.IntegrityError):
            build.build(self.db)

    def test_new_directory_only(self):
        target = build.DATA.parent / 'preview'
        cmd = [sys.executable, str(build.ROOT / 'build.py'), '--out', str(target)]
        subprocess.run(cmd, check=True, capture_output=True)
        before = (target/'editorial.sqlite').read_bytes()
        rerun = subprocess.run(cmd, capture_output=True)
        self.assertNotEqual(rerun.returncode,0)
        self.assertIn(b'FileExistsError',rerun.stderr)
        self.assertEqual((target/'editorial.sqlite').read_bytes(),before)


if __name__ == '__main__':
    unittest.main()
