"""Порядок и папки меню программ. Без окон, чтобы проверять тестом (test/apps_test.py)."""
import json, os

class Layout:
    """order: программы и папки верхнего уровня; folders: {"folder:1": {"name", "apps"}}. Программа лежит ровно в одном месте."""
    def __init__(self, path, first=()):
        self.path = path
        try: d = json.loads(path.read_text(encoding="utf8"))
        except (OSError, ValueError): d = {}
        self.order = list(d.get("order", first)); self.folders = d.get("folders", {}); self.off = set(d.get("hidden", [])); self.on = set(d.get("shown", []))

    def save(self):
        self.path.parent.mkdir(parents=True, exist_ok=True); tmp = self.path.with_suffix(".tmp")
        tmp.write_text(json.dumps({"order": self.order, "folders": self.folders, "hidden": sorted(self.off), "shown": sorted(self.on)}, indent=1, ensure_ascii=False), encoding="utf8"); os.replace(tmp, self.path)

    def place(self, i):
        """Список, где лежит программа или папка."""
        return next((l for l in [self.order] + [f["apps"] for f in self.folders.values()] if i in l), None)

    def sync(self, ids):
        """Новые программы встают в конец. Удалённые остаются на месте: после обновления или возврата порядок тот же."""
        new = [i for i in ids if self.place(i) is None]; self.order += new
        return bool(new)

    def move(self, i, target, after=False):
        """Ставит i рядом с target, в том числе в другую папку. Папка в папку не кладётся."""
        dst = self.place(target)
        if i == target or dst is None or (i in self.folders and dst is not self.order): return False
        self.place(i).remove(i); dst.insert(dst.index(target) + after, i); self.tidy(); return True

    def into(self, i, target, name):
        """Кладёт программу i на target: в папку или вместе с программой в новую папку. Возвращает папку."""
        if i == target or i in self.folders: return None
        if target not in self.folders:
            if self.place(target) is not self.order: return None
            target = self.new_folder(name, target)
        self.place(i).remove(i); self.folders[target]["apps"].append(i); self.tidy(target); return target

    def new_folder(self, name, i):
        """Новая папка на месте программы i."""
        n = 1
        while (f := f"folder:{n}") in self.folders: n += 1
        self.folders[f] = {"name": name, "apps": [i]}; src = next(l for l in [self.order] + [x["apps"] for k, x in self.folders.items() if k != f] if i in l)
        if src is self.order: src[src.index(i)] = f
        else: src.remove(i); self.order.append(f)
        self.tidy(f); return f

    def out(self, i):
        """Достаёт программу из папки, она встаёт сразу за папкой."""
        f = next((k for k, x in self.folders.items() if i in x["apps"]), None)
        if not f: return False
        self.folders[f]["apps"].remove(i); self.order.insert(self.order.index(f) + 1, i); self.tidy(); return True

    def dissolve(self, f):
        n = self.order.index(f); self.order[n:n + 1] = self.folders.pop(f)["apps"]

    def tidy(self, keep=None):      # пустые папки исчезают сами
        for f in [k for k, x in self.folders.items() if not x["apps"] and k != keep]: del self.folders[f]; self.order.remove(f)
