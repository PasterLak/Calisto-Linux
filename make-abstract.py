"""Абстрактные обои Calisto (07-12), 3840x2160: складки шёлка и мягкий свет. Всё считается кодом."""
import os, sys
import numpy as np
from concurrent.futures import ProcessPoolExecutor
from PIL import Image, ImageFilter
W, H = 3840, 2160
hx = lambda s: np.array([int(s[i:i+2], 16) for i in (0, 2, 4)], np.float32)
S = {   # фон, цвета лент, наклон, зерно случайности
 7: ("0b0a14", ["5b2a86", "b4518f", "f28f8f", "ffd3a5"], -.28, 3),
 8: ("060b18", ["123a7a", "2b7de0", "6ad1f5", "d8f6ff"], .22, 11),
 9: ("0a0d0c", ["0f4a40", "1fa27c", "8fe3b0", "f0ffd8"], -.18, 19),
 10: ("0d0d10", ["2a2a33", "55555f", "9a9aa6", "ececf2"], .30, 27),
 11: ("120a0c", ["6a1330", "d13b52", "ff8a5c", "ffe0a8"], .16, 35),
 12: ("0c0a18", ["2f2a7a", "6f5be0", "b79cff", "f4d9ff"], -.34, 43),
 19: ("dedbe9", ["a79fd0", "c4bbe4", "e2d5ee", "f7ecf4"], -.34, 43),
 20: ("d9e2ec", ["9fb8d8", "b9d0ea", "d6e6f3", "f3f7fb"], .22, 11),
}
LIGHT = (19, 20)
def paint(job):
    n, out = job; bg, cols, tilt, seed = S[n]; rng = np.random.default_rng(seed); C = np.stack([hx(c) for c in cols])
    y, x = np.mgrid[0:H, 0:W].astype(np.float32); x = x / W; y = (y / H - .5) + tilt * (x - .5)
    img = np.ones((H, W, 3), np.float32) * hx(bg); light = n in LIGHT
    img += (np.exp(-((x - .7) ** 2 * 3 + y ** 2 * 5)) * (.05 if light else .20))[..., None] * C[1]
    for k in range(6):                       # каждая лента: светлая верхняя кромка и мягкий спад вниз
        f1, f2 = rng.uniform(.6, 1.3), rng.uniform(1.6, 2.6); p1, p2, p3 = rng.uniform(0, 6.28, 3)
        c = -.34 + k * .125 + .17 * np.sin(x * 6.28 * f1 + p1) + .05 * np.sin(x * 6.28 * f2 + p2)
        w = .20 + .11 * np.sin(x * 6.28 * f1 * .8 + p3)
        d = (y - c) / w; inside = 1 / (1 + np.exp(-d * w * 900))
        body = inside * np.exp(-np.clip(d, 0, None) * 2.1); sheen = inside * np.exp(-np.clip(d, 0, None) * 16)
        t = np.clip(k / 5 * 2.2 + .7 * np.sin(x * 4.2 + p2) + .4, 0, 2.999); i = t.astype(int); f = (t - i)[..., None]
        col = C[i] * (1 - f) + C[i + 1] * f
        shade = np.exp(-np.clip(-d, 0, None) * 7) * (1 - inside) * (.13 if light else .45)      # тень ленты на то, что под ней
        img *= (1 - shade)[..., None]; a = (body * .86)[..., None]
        lit = .93 + .07 * np.exp(-((x - .55) / .5) ** 2) if light else .50 + .5 * np.exp(-((x - .55) / .5) ** 2); img = img * (1 - a) + col * a * lit[..., None]; img += sheen[..., None] * (14 if light else col * .35 + 18)
    img *= (1 - (.10 if light else .38) * ((x - .5) ** 2 * 2.2 + (np.mgrid[0:H, 0:W][0] / H - .5) ** 2 * 1.6))[..., None]
    img += rng.normal(0, 1.5, (H, W, 1)).astype(np.float32)
    g = img.mean(-1, keepdims=True); img = g + (img - g) * .8 if light else (g + (img - g) * .52) * .86 + np.float32([4, 4, 7])      # спокойные, приглушённые цвета
    Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)).save(os.path.join(out, f"calisto-{n:02d}.jpg"), quality=93, subsampling=0)
if __name__ == "__main__":
    with ProcessPoolExecutor(3) as ex: list(ex.map(paint, [(n, sys.argv[1]) for n in (map(int, sys.argv[2:]) if sys.argv[2:] else S)]))
