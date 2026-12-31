#!/usr/bin/env python3
"""Виртуальный тачпад для проверки жестов, запускать ВНУТРИ тестовой машины от root.
touchpad.py swipe ПАЛЬЦЕВ left|right|up|down | pinch ПАЛЬЦЕВ in|out | tap ПАЛЬЦЕВ | scroll up|down  (можно несколько через запятую)"""
import fcntl, math, os, struct, sys, time
W = lambda n, size=4: 0x40005500 | size << 16 | n
fd = os.open("/dev/uinput", os.O_WRONLY)
for ev in (1, 3): fcntl.ioctl(fd, W(100), ev)
for k in (0x110, 0x14A, 0x145, 0x14D, 0x14E, 0x14F, 0x148): fcntl.ioctl(fd, W(101), k)
for p in (0, 2): fcntl.ioctl(fd, W(110), p)
for code, top, res in ((0, 4000, 40), (1, 2400, 40), (0x2F, 4, 0), (0x35, 4000, 40), (0x36, 2400, 40), (0x39, 65535, 0)):
    fcntl.ioctl(fd, W(103), code); fcntl.ioctl(fd, W(4, 28), struct.pack("H2x6i", code, 0, 0, top, 0, 0, res))
fcntl.ioctl(fd, W(3, 92), struct.pack("4H80sI", 3, 0x1234, 0x5678, 1, b"Calisto test touchpad", 0)); fcntl.ioctl(fd, 0x5501); time.sleep(1.5)
ids = 0
def ev(t, c, v): os.write(fd, struct.pack("qqHHi", 0, 0, t, c, v))
def frame(pts, first=False):
    global ids
    for s, (x, y) in enumerate(pts):
        ev(3, 0x2F, s)
        if first: ids += 1; ev(3, 0x39, ids)
        ev(3, 0x35, int(x)); ev(3, 0x36, int(y))
    ev(3, 0, int(pts[0][0])); ev(3, 1, int(pts[0][1]))
    if first: ev(1, 0x14A, 1); ev(1, TOOL[len(pts)], 1)
    ev(0, 0, 0)
def up(n):
    for s in range(n): ev(3, 0x2F, s); ev(3, 0x39, -1)
    ev(1, 0x14A, 0); ev(1, TOOL[n], 0); ev(0, 0, 0)
TOOL = {1: 0x145, 2: 0x14D, 3: 0x14E, 4: 0x14F}
def row(n): return [(2000 + (i - (n - 1) / 2) * 500, 1200 + (i % 2) * 120) for i in range(n)]
def move(n, f, steps=30):
    frame([f(p, 0) for p in range(n)], True); time.sleep(.03)
    for i in range(1, steps + 1): frame([f(p, i / steps) for p in range(n)]); time.sleep(.012)
    time.sleep(.03); up(n)
for job in " ".join(sys.argv[1:]).split(","):
    a = job.split()
    if a[0] == "tap": frame(row(int(a[1])), True); time.sleep(.05); up(int(a[1]))
    elif a[0] in ("swipe", "scroll"):
        n = int(a[1]) if a[0] == "swipe" else 2; dx, dy = {"left": (-1, 0), "right": (1, 0), "up": (0, -1), "down": (0, 1)}[a[-1]]; r = row(n)
        move(n, lambda p, k: (r[p][0] + dx * 1100 * k, r[p][1] + dy * 900 * k))
    elif a[0] == "pinch":
        n = int(a[1]); r0, r1 = (1000, 300) if a[2] == "in" else (300, 1000)
        move(n, lambda p, k: (2000 + math.cos(p * 2 * math.pi / n + .6) * (r0 + (r1 - r0) * k), 1200 + math.sin(p * 2 * math.pi / n + .6) * (r0 + (r1 - r0) * k)))
    time.sleep(1.2)
