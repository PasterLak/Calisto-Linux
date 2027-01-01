import json, subprocess, sys, time
VM = __file__.rsplit("/", 1)[0] + "/vm.py"
SETUP = r'''printf '#!/bin/bash\nexec sudo -u tester env HOME=/home/tester XDG_RUNTIME_DIR=/run/user/1000 WAYLAND_DISPLAY=wayland-1 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus HYPRLAND_INSTANCE_SIGNATURE=$(ls -t /run/user/1000/hypr | head -1) "$@"\n' > /root/u; chmod +x /root/u'''
bad = []


def vm(*a): return subprocess.run(["python3", VM, *map(str, a)], capture_output=True, text=True).stdout
def user(c): return vm("sh", "/root/u " + c)
def ask(what): return json.loads(user(f"hyprctl -j {what}") or "null")
def do(code): user(f"hyprctl dispatch '{code}'")
def key(k, wait=.6): vm("key", k); time.sleep(wait)
def active(): return (ask("activewindow") or {}).get("title")
def win(t): return next((w for w in ask("clients") if w["title"] == t), None)
def overview(): return "calisto-windows" in user("hyprctl layers")


def check(name, ok, got=""):
    print("OK  " if ok else "FAIL", name, "" if ok else got, flush=True)
    if not ok: bad.append(name)


def until(f, limit=4):
    end = time.time() + limit
    while time.time() < end:
        if f(): return True
        time.sleep(.15)
    return bool(f())


def click(x, y):
    vm("move", x / W, y / H); time.sleep(.2); vm("click", x / W, y / H); time.sleep(.5)


def drag(x, y, tx, ty): vm("drag", x / W, y / H, tx / W, ty / H); time.sleep(.8)
def grip(t): w = win(t); return w["at"][0] + 60, w["at"][1] - 18
def on_top(t):
    w = win(t); order = [c["address"] for c in ask("clients")]
    return active() == t and w["address"] == order[-1]


vm("sh", SETUP)
m = ask("monitors")[0]; W, H = m["width"] / m["scale"], m["height"] / m["scale"]
for w in ask("clients"): do(f'hl.dsp.window.close({{ window = "address:{w["address"]}" }})')
do('hl.dsp.focus({ workspace = "1" })'); until(lambda: not ask("clients"))
for t in "AAA", "BBB":
    do(f'hl.dsp.exec_cmd("kitty --title {t} sleep 600")'); check(f"окно {t} открылось", until(lambda: win(t), 8)); time.sleep(.5)
half = W / 2

key("meta_l-left"); b = win("BBB"); check("Super+влево", b["at"][0] < 20 and abs(b["size"][0] - half) < 30, b["at"] + b["size"])
click(W - 120, H - 60) if win("AAA")["at"][0] + win("AAA")["size"][0] > W - 110 else do('hl.dsp.focus({ window = "title:AAA" })'); key("meta_l-f")
check("развёрнутое окно", win("AAA")["fullscreen"] == 1, win("AAA")["fullscreen"])
do('hl.dsp.focus({ window = "title:BBB" })'); time.sleep(.4); click(W - 60, H / 2)
check("щелчок поднимает развёрнутое", on_top("AAA"), active())
key("meta_l-f"); key("meta_l-spc"); key("meta_l-right"); a = win("AAA")
check("Super+вправо у плиточного", a["floating"] and a["at"][0] > half - 20, a["at"] + a["size"])
key("meta_l-m"); check("свернуть", until(lambda: win("AAA")["workspace"]["name"] == "special:minimized"), win("AAA")["workspace"])
do('hl.dsp.focus({ window = "title:AAA" })'); check("вернуть", until(lambda: win("AAA")["workspace"]["name"] == "1"), win("AAA")["workspace"])

x, y = grip("AAA"); drag(x, y, 1, H / 2); a = win("AAA")
check("мышкой к левому краю", a["at"][0] < 20 and abs(a["size"][0] - half) < 30, a["at"] + a["size"])
x, y = grip("AAA"); drag(x, y, W - 1, H - 5); a = win("AAA")
check("мышкой в нижний угол", a["at"][0] > half - 20 and a["size"][1] < H / 2, a["at"] + a["size"])
x, y = grip("AAA"); drag(x, y, half, 1); a = win("AAA")
check("мышкой к верху", a["size"][0] > W - 40 and a["at"][1] > 30, a["at"] + a["size"])
x, y = grip("AAA"); drag(x, y, x + 200, y + 120); a = win("AAA")
check("оторвать: прежний размер", a["size"][0] < W - 40, a["at"] + a["size"])

key("meta_l-o", 1.2); check("обзор открылся", overview()); key("right", .2); key("ret", 1)
check("обзор закрылся", not overview()); first = active()
key("meta_l-o", 1.2); key("right", .2); key("right", .2); key("ret", 1)
check("выбор другого окна", active() != first and on_top(active()), (first, active()))
key("meta_l-o", 1.2); key("esc", .8); check("Esc закрывает обзор", not overview())
key("meta_l-o", 1.2); c = W / 2; drag(W * .3, H * .6, c + 18 + 116 * W / H, 70); time.sleep(.5)
check("обзор: окно на стол 3", sorted(w["workspace"]["name"] for w in ask("clients")) == ["1", "3"], [w["workspace"] for w in ask("clients")])
key("3", 1); check("обзор: клавиша 3", ask("activeworkspace")["name"] == "3" and not overview(), ask("activeworkspace"))
do('hl.dsp.focus({ workspace = "1" })'); e = user("hyprctl configerrors").strip(); check("ошибок в настройках нет", not e, e)
spot = lambda: {w["name"]: w["activeWorkspace"]["name"] for w in ask("monitors")}
M1 = m["name"]; user("hyprctl output create headless TEST-2")
check("второй экран: стол 4", until(lambda: spot() == {M1: "1", "TEST-2": "4"}, 6), spot())
do('hl.dsp.window.move({ workspace = "4", follow = false, window = "title:AAA" })'); time.sleep(.5); user("hyprctl output remove TEST-2")
check("экран отключён: окно вернулось", until(lambda: win("AAA")["workspace"]["id"] <= 3, 6), win("AAA")["workspace"])
time.sleep(.5); user("hyprctl output create headless TEST-2")
check("экран снова подключён", until(lambda: spot() == {M1: "1", "TEST-2": "4"} and win("AAA")["workspace"]["name"] == "4", 6), (spot(), win("AAA")["workspace"]))
user("hyprctl output remove TEST-2")
for t in "AAA", "BBB": do(f'hl.dsp.window.close({{ window = "title:{t}" }})')
print("OK windows" if not bad else f"FAIL {len(bad)}: " + ", ".join(bad)); sys.exit(bool(bad))
