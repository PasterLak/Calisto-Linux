#!/usr/bin/env python3
"""Переносит новое из обновлённого пакета calisto в настройки пользователя. Зовёт calisto-session до запуска оболочки.

Сравниваются три версии каждого файла: прошлая из пакета (base), файл пользователя (mine) и новая из пакета (new).
Не менял пользователь: файл просто обновляется. Менял: добавляется только то, что изменилось в пакете, а при споре прав пользователь.
Перед записью прежние файлы копируются в ~/.local/state/calisto/backup/."""
import json, os, pathlib, re, shutil, subprocess, sys, tempfile, time

NEW = pathlib.Path(os.environ.get("CALISTO_SKEL", "/usr/share/calisto/skel"))
MISSING = object()


def name(x):        # виджеты в списках бывают строкой и объектом с id
    return x.get("id") if isinstance(x, dict) else x if isinstance(x, (str, int, float)) else None


def merge_list(base, mine, new):
    if mine == base: return new
    if new == base: return mine
    if len(base) == len(mine) == len(new) and all(isinstance(x, dict) and name(x) is None for x in base + mine + new):
        return [merge_json(*x) for x in zip(base, mine, new)]
    keys = [[name(x) for x in l] for l in (base, mine, new)]
    if any(None in k or len(set(k)) != len(k) for k in keys): return mine     # не понять, что с чем сравнивать
    b, m, n = (dict(zip(k, l)) for k, l in zip(keys, (base, mine, new)))
    out = []
    for k in keys[1]:       # порядок и удаления пользователя остаются; удалённое в пакете уходит, если его не трогали
        if k in n: out.append(merge_json(b[k], m[k], n[k]) if k in b else m[k])
        elif k not in b or m[k] != b[k]: out.append(m[k])
    for i, k in enumerate(keys[2]):     # новое встаёт после своего соседа из пакета
        if k in b or k in m: continue
        have = [name(x) for x in out]; before = [x for x in keys[2][:i] if x in have]
        out.insert(have.index(before[-1]) + 1 if before else 0, n[k])
    return out


def merge_json(base, mine, new):
    if mine == base: return new
    if new == base: return mine
    if all(isinstance(x, dict) for x in (base, mine, new)):
        out = {}
        for k in [*mine, *(k for k in new if k not in mine)]:
            b, m, n = (x.get(k, MISSING) for x in (base, mine, new))
            if m is MISSING: v = MISSING if b is not MISSING else n        # удалённое пользователем не возвращаем
            elif n is MISSING: v = MISSING if m == b else m
            elif b is MISSING: v = m
            else: v = merge_json(b, m, n)
            if v is not MISSING: out[k] = v
        return out
    if all(isinstance(x, list) for x in (base, mine, new)): return merge_list(base, mine, new)
    return mine


def ini(text):
    out, sec = {}, ""
    for l in text.splitlines():
        if re.match(r"\s*\[.*\]\s*$", l): sec = l.strip()
        elif "=" in l and not l.lstrip().startswith(("#", ";")): k, v = l.split("=", 1); out[sec, k.strip()] = v.strip()
    return out


def merge_ini(base, mine, new):
    """Программы переписывают такие файлы целиком и в своём порядке, поэтому сравниваем ключи, а не строки."""
    b, m, n = ini(base), ini(mine), ini(new); lines = mine.splitlines()
    todo = {k: v for k, v in n.items() if b.get(k) != v and m.get(k) == b.get(k)}
    drop = {k for k in b if k not in n and m.get(k) == b[k]}
    out, sec, done = [], "", set()
    def rest(s):        # новые ключи раздела дописываем в его конец
        at = len(out)
        while at and not out[at - 1].strip(): at -= 1
        for k in [k for k in todo if k[0] == s and k not in done]: out.insert(at, f"{k[1]}={todo[k]}"); at += 1; done.add(k)
    for l in lines:
        if re.match(r"\s*\[.*\]\s*$", l): rest(sec); sec = l.strip()
        elif "=" in l and not l.lstrip().startswith(("#", ";")):
            k = (sec, l.split("=", 1)[0].strip())
            if k in drop: continue
            if k in todo: l = f"{k[1]}={todo[k]}"; done.add(k)
        out.append(l)
    rest(sec)
    for s in dict.fromkeys(k[0] for k in todo if k not in done): out += ["", s]; rest(s)
    return "\n".join(out) + "\n"


def merge_text(base, mine, new, lua=False):
    with tempfile.TemporaryDirectory() as d:
        f = [pathlib.Path(d, x) for x in "mbn"]
        for p, t in zip(f, (mine, base, new)): p.write_bytes(t.encode())
        r = subprocess.run(["git", "merge-file", "-p", "--ours", *map(str, f)], capture_output=True, cwd=d)
        if r.returncode: return mine
        out = r.stdout.decode("utf8"); f[0].write_text(out, encoding="utf8")
        if lua and subprocess.run(["luac", "-p", str(f[0])], capture_output=True).returncode: return mine       # лучше старый файл, чем сломанный стол
        return out


def merge(path, base, mine, new):
    """Возвращает новое содержимое файла пользователя."""
    if mine == base: return new
    if new == base or mine == new: return mine
    try:
        b, m, n = (x.decode("utf8") for x in (base, mine, new))
        if path.suffix == ".json": return (json.dumps(merge_json(*map(json.loads, (b, m, n))), indent=2, ensure_ascii=False) + "\n").encode()
        if path.suffix in (".conf", ".list", ".ini") and path.parts[:2] != (".config", "kitty") and path.name != "btop.conf": return merge_ini(b, m, n).encode()
        return merge_text(b, m, n, path.suffix == ".lua").encode()
    except ValueError: return mine      # испорченный или двоичный файл не трогаем


def files(d): return {p.relative_to(d) for p in d.rglob("*") if p.is_file()} if d.is_dir() else set()


def main(home=pathlib.Path.home()):
    state = home / ".local/state/calisto"; old = state / "skel"; stamp = NEW.with_name("skel.version").read_text()
    if not old.is_dir():        # пользователь старше пакета: сравнивать не с чем, запоминаем текущее
        state.mkdir(parents=True, exist_ok=True); shutil.copytree(NEW, old); (state / "version").write_text(stamp); return []
    todo = {}
    for f in sorted(files(NEW) | files(old)):
        o, h, n = old / f, home / f, NEW / f
        if h.is_symlink(): continue     # настройки из своего репозитория (dotfiles)
        if not n.exists():
            if h.is_file() and h.read_bytes() == o.read_bytes(): todo[f] = None
        elif not h.exists():
            if not o.exists(): todo[f] = n.read_bytes()      # новый файл; удалённый пользователем не возвращаем
        elif o.exists():        # иначе пользователь сам завёл файл с таким именем, он важнее
            mine = h.read_bytes(); out = merge(f, o.read_bytes(), mine, n.read_bytes())
            if out != mine: todo[f] = out
    save = state / "backup" / time.strftime("%Y%m%d-%H%M%S")
    for f in todo:
        if (home / f).exists(): (save / f).parent.mkdir(parents=True, exist_ok=True); shutil.copy2(home / f, save / f)
    for f, data in todo.items():
        p = home / f
        if data is None: p.unlink(); continue
        p.parent.mkdir(parents=True, exist_ok=True); t = p.with_name(p.name + ".calisto-new"); t.write_bytes(data)
        if p.exists(): shutil.copymode(p, t)
        t.replace(p)
    fresh = state / "skel.new"; shutil.rmtree(fresh, ignore_errors=True); shutil.copytree(NEW, fresh)
    shutil.rmtree(old); fresh.rename(old); (state / "version").write_text(stamp)
    for x in sorted((state / "backup").glob("*"))[:-5]: shutil.rmtree(x)
    return sorted(map(str, todo))


if __name__ == "__main__":
    changed = main()
    if changed:
        print("calisto: updated settings:", *changed, sep="\n  ")
        subprocess.run(["calisto-theme", "--files"]); subprocess.run(["hyprctl", "reload"], stdout=subprocess.DEVNULL)
