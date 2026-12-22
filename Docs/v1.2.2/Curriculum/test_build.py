import sqlite3
import unittest
from pathlib import Path
from tempfile import TemporaryDirectory
import subprocess
import sys

import build


class CurriculumTests(unittest.TestCase):
    def setUp(self):
        self.data=build.load()
        self.db=sqlite3.connect(':memory:')
        self.addCleanup(self.db.close)

    def test_content(self):
        counts=build.build(self.db,*self.data)
        self.assertEqual(counts['card'],50)
        self.assertEqual(build.textbook(self.data[0],self.data[2]),(build.ROOT/'Week-2.md').read_text(encoding='utf-8'))
        query=self.db.execute
        self.assertEqual(query('SELECT sum(restricted) FROM narration').fetchone()[0],106)
        self.assertEqual(query('SELECT count(*) FROM queue JOIN card USING(mid)').fetchone()[0],0)
        self.assertEqual(query('SELECT count(*) FROM queue WHERE rank BETWEEN 111 AND 160').fetchone()[0],50)
        self.assertEqual(query("SELECT count(*) FROM qa WHERE expected='incorrect'").fetchone()[0],6)

    def test_wrong_meaning(self):
        self.data[0][0]['meaningId']='m.work.2'
        with self.assertRaisesRegex(ValueError,'binding'):
            build.build(self.db,*self.data)

    def test_missing_family(self):
        self.data[1].pop()
        with self.assertRaisesRegex(ValueError,'missing family'):
            build.build(self.db,*self.data)

    def test_check_must_not_reuse_example(self):
        self.data[1][0]['script']=self.data[0][0]['example']
        with self.assertRaisesRegex(ValueError,'duplicate script'):
            build.build(self.db,*self.data)

    def test_missing_fact(self):
        del self.data[3][0]['facts']['pickupTime']
        with self.assertRaisesRegex(ValueError,'rubric'):
            build.build(self.db,*self.data)

    def test_reject_cannot_be_accepted(self):
        self.data[3][0]['reject']=self.data[3][0]['message']
        with self.assertRaisesRegex(ValueError,'cases'):
            build.build(self.db,*self.data)

    def test_no_overwrite(self):
        with TemporaryDirectory() as folder:
            out=Path(folder)/'editor'
            cmd=[sys.executable,str(build.ROOT/'build.py'),'--out',str(out)]
            subprocess.run(cmd,check=True,capture_output=True)
            before=(out/'editorial.sqlite').read_bytes()
            rerun=subprocess.run(cmd,capture_output=True)
            self.assertIn(b'FileExistsError',rerun.stderr)
            self.assertEqual((out/'editorial.sqlite').read_bytes(),before)


if __name__=='__main__':
    unittest.main()
