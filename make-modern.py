"""Современные обои Calisto (13-18), 3840x2160: жидкий градиент, рифлёное стекло, край планеты, линии рельефа."""
import os, sys
import numpy as np
from concurrent.futures import ProcessPoolExecutor
from PIL import Image
W, H = 3840, 2160
hx = lambda s: np.array([int(s[i:i+2], 16) for i in (0, 2, 4)], np.float32)
def ramp(t, cols):
    C = np.stack([hx(c) for c in cols]); t = np.clip(t, 0, 1) * (len(cols) - 1); i = np.minimum(t.astype(int), len(cols) - 2); f = (t - i)[..., None]; f = f * f * (3 - 2 * f)
    return C[i] * (1 - f) + C[i + 1] * f
def smooth(rng, cells, x, y):        # гладкий шум с выборкой в любых точках (0..1 по обеим осям)
    g = rng.random((cells + 4, int(cells * 1.8) + 4)).astype(np.float32); X = np.clip(x, 0, 1) * (g.shape[1] - 4) + 1; Y = np.clip(y, 0, 1) * (g.shape[0] - 4) + 1
    i, j = X.astype(int), Y.astype(int); u, v = X - i, Y - j; u = u**3 * (u * (u * 6 - 15) + 10); v = v**3 * (v * (v * 6 - 15) + 10)
    return (g[j, i] * (1 - u) + g[j, i + 1] * u) * (1 - v) + (g[j + 1, i] * (1 - u) + g[j + 1, i + 1] * u) * v
def liquid(seed, cols, warp=.35, ribs=0):       # сумма длинных волн с искривлением: без пятен и сетки
    rng = np.random.default_rng(seed); y, x = np.mgrid[0:H, 0:W].astype(np.float32); x = x / H; y = y / H; shade = 0
    if ribs: p = (x * ribs) % 1; x = x + (p - .5) * .16; shade = .16 * np.sin(p * np.pi) - .20 * p ** 6 + .16 * np.exp(-(p / .07) ** 2) - .06
    ang = rng.uniform(.5, 1.0)
    for k in range(4):
        q = ang + k * 1.9; f = 1.5 + k * .75; ph = rng.uniform(0, 6.28, 2)
        x, y = x + warp / (k + 1.6) * np.sin(f * (y * np.cos(q) + x * np.sin(q)) * 1.7 + ph[0]), y + warp / (k + 1.6) * np.cos(f * (x * np.cos(q) - y * np.sin(q)) * 1.7 + ph[1])
    t = .5 + .5 * np.sin(1.9 * (x * np.cos(ang) + y * np.sin(ang)) + rng.uniform(0, 6.28)); t = t * .8 + .2 * (.5 + .5 * np.sin(3.1 * y + ph[0]))
    t = ((t - t.min()) / (t.max() - t.min())) ** 1.35; img = ramp(t, cols)
    return img * (1 + shade)[..., None] if ribs else img
def planet(cols, cx=.5, cy=1.62, r=1.12):
    rng = np.random.default_rng(8); y, x = np.mgrid[0:H, 0:W].astype(np.float32); x = x / H; y = y / H; d = np.hypot(x - cx * W / H, y - cy) - r
    img = np.ones((H, W, 3), np.float32) * hx(cols[0]); side = np.exp(-((x - cx * W / H) / .75) ** 2)
    for w, k, c in ((.30, .45, 1), (.10, .75, 2), (.022, 1.1, 3)): img += (np.exp(-np.clip(d, 0, None) / w) * k * side)[..., None] * hx(cols[c])
    ins = np.clip(-d * H, 0, 1)[..., None]; body = np.exp(np.clip(d, None, 0) / .035)[..., None] * side[..., None] * hx(cols[3]) * .75 + np.exp(np.clip(d, None, 0) / .2)[..., None] * side[..., None] * hx(cols[1]) * .35 + hx(cols[0]) * .5
    for _ in range(900):
        i, j = rng.integers(2, W - 2), rng.integers(2, int(H * .75)); 
        if d[j, i] > .02: img[j, i] += min(200, rng.pareto(2.3) * 30 + 12)
    return img * (1 - ins) + body * ins
def contour(seed, cols):
    rng = np.random.default_rng(seed); y, x = np.mgrid[0:H, 0:W].astype(np.float32); x /= W; y /= H
    h = smooth(rng, 3, x, y) * .7 + smooth(rng, 6, x, y) * .3; v = h * 34; gy, gx = np.gradient(v); g = np.hypot(gx, gy) + 1e-4
    e = np.abs((v + .5) % 1 - .5) / g; line = np.clip(1.9 - e, 0, 1); glow = np.exp(-e / 9)
    t = (h - h.min()) / (h.max() - h.min()); c = ramp(t, cols[1:]); return hx(cols[0]) + c * .10 * t[..., None] + c * (line * .62 + glow * .16)[..., None] * (.25 + .9 * t)[..., None]
JOBS = {
 13: lambda: liquid(4, ["0b0b1a", "3a1d6e", "a13d9c", "ff7f8a", "ffd0a0"]),
 14: lambda: liquid(21, ["06121c", "0d3b66", "1f8a9e", "7be0c3", "f3fbd8"]),
 15: lambda: liquid(9, ["0c0b18", "2b2370", "6c4fd8", "e07ac8", "ffc3a0"], .3, 26),
 16: lambda: planet(["05060d", "3a3fd0", "7d7bff", "f2dcff"]),
 17: lambda: contour(12, ["0f0f18", "5b6ee0", "b48cff", "ff9ecb"]),
 18: lambda: liquid(33, ["08100f", "0c4a45", "1fae8c", "b5f0a5", "fff2b8"], .3, 22),
}
def paint(job):
    n, out = job; img = JOBS[n](); img = img + np.random.default_rng(n).normal(0, 1.5, (H, W, 1)).astype(np.float32)
    g = img.mean(-1, keepdims=True); img = (g + (img - g) * .52) * .86 + np.float32([4, 4, 7])      # спокойные, приглушённые цвета
    Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)).save(os.path.join(out, f"calisto-{n:02d}.jpg"), quality=93, subsampling=0)
if __name__ == "__main__":
    with ProcessPoolExecutor(2) as ex: list(ex.map(paint, [(n, sys.argv[1]) for n in (map(int, sys.argv[2:]) if sys.argv[2:] else JOBS)]))
