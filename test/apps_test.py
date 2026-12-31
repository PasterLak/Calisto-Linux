#!/usr/bin/env python3
"""Порядок и папки меню программ: python3 test/apps_test.py"""
import pathlib, random, sys, tempfile, unittest
sys.path.insert(0, str(pathlib.Path(__file__).parent.parent / "airootfs/usr/local/lib/calisto")); sys.dont_write_bytecode = True
from applayout import Layout

class T(unittest.TestCase):
    def setUp(self):
        self.d = tempfile.TemporaryDirectory(); self.p = pathlib.Path(self.d.name) / "x/apps.json"
        self.l = Layout(self.p, ["a", "b"]); self.l.sync(["a", "b", "c", "d"])
    def tearDown(self): self.d.cleanup()
    def test_order_survives_restart_and_new_apps_go_last(self):
        self.l.move("d", "a"); self.l.save(); l = Layout(self.p, ["a", "b"])
        self.assertFalse(l.sync(["a", "b", "c", "d"])); l.sync(["0new", "a", "c", "d"]); self.assertEqual(l.order, ["d", "a", "b", "c", "0new"])
    def test_move_after(self): self.l.move("a", "c", True); self.assertEqual(self.l.order, ["b", "c", "a", "d"])
    def test_folder(self):
        f = self.l.into("c", "a", "N"); self.assertEqual((self.l.order, self.l.folders[f]["apps"]), ([f, "b", "d"], ["a", "c"]))
        self.assertEqual(self.l.into("d", f, "N"), f); self.l.move("d", "a"); self.assertEqual(self.l.folders[f]["apps"], ["d", "a", "c"])
        self.assertIsNone(self.l.into(f, "b", "N")); self.assertFalse(self.l.move(f, "a"))
        self.l.out("a"); self.assertEqual(self.l.order, [f, "a", "b"]); self.l.save(); self.assertEqual(Layout(self.p).folders, self.l.folders)
        self.l.out("c"); self.l.out("d"); self.assertEqual((self.l.folders, self.l.order), ({}, ["d", "c", "a", "b"]))
    def test_old_file(self):
        self.p.parent.mkdir(); self.p.write_text('{"order": ["b", "a"], "hidden": ["a"], "shown": []}'); l = Layout(self.p); self.assertEqual((l.order, l.off, l.folders), (["b", "a"], {"a"}, {}))
    def test_random_moves_lose_nothing(self):
        r = random.Random(1); ids = [f"p{i}" for i in range(12)]; l = Layout(self.p); l.sync(ids)
        for _ in range(3000):
            i, t = r.choice(ids + list(l.folders)), r.choice(ids + list(l.folders)); op = r.randrange(5)
            if op == 0: l.move(i, t, r.random() < .5)
            elif op == 1: l.into(i, t, "N")
            elif op == 2: l.out(i)
            elif op == 3 and i in ids: l.new_folder("N", i)
            elif op == 4 and i in l.folders: l.dissolve(i)
            al = [x for x in l.order if x not in l.folders] + [x for f in l.folders.values() for x in f["apps"]]
            self.assertEqual(sorted(al), sorted(ids)); self.assertEqual(sorted(x for x in l.order if x in l.folders), sorted(l.folders))

unittest.main()
