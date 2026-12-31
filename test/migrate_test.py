#!/usr/bin/env python3
"""Проверка переноса настроек. python test/migrate_test.py (нужны git и luac, без luac проверка Lua пропускается)."""
import importlib.util, json, os, pathlib, shutil, tempfile
here = pathlib.Path(__file__).resolve().parent.parent
tmp = pathlib.Path(tempfile.mkdtemp()); os.environ["CALISTO_SKEL"] = str(tmp / "pkg/skel")
s = importlib.util.spec_from_file_location("migrate", here / "airootfs/usr/local/lib/calisto/migrate.py"); m = importlib.util.module_from_spec(s); s.loader.exec_module(m)
P = pathlib.Path
try:
    # списки виджетов: порядок пользователя, его удаление и своё добавление остаются, новое встаёт рядом с соседом
    b = {"w": [{"id": "a", "x": 1}, "b", "c"], "k": 1, "gone": 1, "bar": [{"in": 6, "l": ["a", "b"]}]}
    u = {"w": ["c", {"id": "a", "x": 1}, "mine"], "k": 5, "gone": 1, "own": 1, "bar": [{"in": 11, "l": ["a", "b"]}]}
    n = {"w": [{"id": "a", "x": 2}, "new", "b", "c"], "k": 2, "add": 1, "bar": [{"in": 6, "l": ["a", "z", "b"]}]}
    r = m.merge_json(b, u, n)
    assert r == {"w": ["c", {"id": "a", "x": 2}, "new", "mine"], "k": 5, "own": 1, "add": 1, "bar": [{"in": 11, "l": ["a", "z", "b"]}]}, r
    # ini: программа переставила строки и дописала свои
    r = m.merge_ini("[A]\nx=1\ny=1\nz=1\n[B]\nq=1\n", "[B]\nq=1\nown=3\n\n[A]\nz=1\ny=7\nx=1\n", "[A]\nx=2\ny=2\nn=1\n[B]\nq=1\nw=1\n[C]\nc=1\n")
    assert m.ini(r) == {("[B]", "q"): "1", ("[B]", "own"): "3", ("[B]", "w"): "1", ("[A]", "y"): "7", ("[A]", "x"): "2", ("[A]", "n"): "1", ("[C]", "c"): "1"}, r
    # текст: обе правки остаются, в споре прав пользователь
    t = "".join(f"-- {i}\n" for i in range(12)); r = m.merge_text(t, t.replace("-- 1\n", "-- me\n"), t.replace("-- 1\n", "-- pkg\n").replace("-- 9\n", "-- new\n"))
    assert "-- me\n" in r and "-- new\n" in r and "pkg" not in r and "<<<" not in r
    if shutil.which("luac"): assert m.merge_text("a=1\n\n\n\nb=1\n", "a=2\n\n\n\nb=1\n", "a=1\n\n\n\nb=(\n", True) == "a=2\n\n\n\nb=1\n"
    # весь путь на настоящих настройках
    skel, home = tmp / "pkg/skel", tmp / "home"; shutil.copytree(here / "airootfs/etc/skel", skel); (tmp / "pkg/skel.version").write_text("1\n")
    shutil.copytree(skel, home); assert m.main(home) == [] and (home / ".local/state/calisto/skel").is_dir()
    d = P(".config/dms/settings.json"); lua = P(".config/hypr/user.lua"); binds = P(".config/hypr/dms/binds.lua"); gone = P(".config/cava/config")
    j = json.loads((home / d).read_text("utf8")); j["barConfigs"][0]["innerPadding"] = 16; j["barConfigs"][0]["rightWidgets"].remove("calistoFlag"); (home / d).write_text(json.dumps(j), "utf8")
    (home / lua).write_text("-- my\n", "utf8"); (home / gone).unlink()
    j = json.loads((skel / d).read_text("utf8")); j["barConfigs"][0]["rightWidgets"].insert(3, "calistoNew"); j["brandNew"] = True; (skel / d).write_text(json.dumps(j), "utf8")
    (skel / binds).write_text((skel / binds).read_text("utf8") + "-- v2\n", "utf8"); (skel / ".config/new.txt").write_text("n"); (skel / ".config/taken.txt").write_text("n"); (home / ".config/taken.txt").write_text("me"); (skel / gone).write_text("changed"); (tmp / "pkg/skel.version").write_text("2\n")
    c = {P(x).as_posix() for x in m.main(home)}
    assert c == {d.as_posix(), binds.as_posix(), ".config/new.txt"}, c
    j = json.loads((home / d).read_text("utf8")); w = j["barConfigs"][0]["rightWidgets"]
    assert j["brandNew"] and j["barConfigs"][0]["innerPadding"] == 16 and "calistoFlag" not in w and w.index("calistoNew") == 3, w
    assert (home / lua).read_text("utf8") == "-- my\n" and (home / ".config/taken.txt").read_text() == "me" and not (home / gone).exists() and (home / binds).read_text("utf8").endswith("-- v2\n")
    assert len(list((home / ".local/state/calisto/backup").rglob("settings.json"))) == 1 and m.main(home) == []
    print("OK migrate")
finally: shutil.rmtree(tmp, ignore_errors=True)
