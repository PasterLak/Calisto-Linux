"""Обои Calisto 3840x2160. Всё рисуется кодом: небо, туман, горы, лес, озеро, сияние. Чужих картинок нет."""
import os, sys
import numpy as np
from concurrent.futures import ProcessPoolExecutor
from PIL import Image, ImageFilter
W, H = 3840, 2160
hx = lambda s: np.array([int(s[i:i+2], 16) for i in (0, 2, 4)], np.float32)

def noise1(rng, n, octaves, rough):
    """Фрактальный шум вдоль линии, от -1 до 1."""
    x = np.arange(n); y = np.zeros(n); amp = 1.0; tot = 0
    for o in octaves:
        k = rng.uniform(-1, 1, o + 3); p = x / n * o; i = p.astype(int); f = p - i
        a, b, c, d = k[i-1], k[i], k[i+1], k[np.minimum(i+2, o+2)]
        y += amp * (b + .5*f*(c-a + f*(2*a-5*b+4*c-d + f*(3*(b-c)+d-a)))); tot += amp; amp *= rough
    return y / tot

def noise2(rng, w, h, cells, rough=.55, octaves=5, stretch=1):
    out = np.zeros((h, w), np.float32); amp = 1; tot = 0
    for o in range(octaves):
        c = cells * 2**o
        g = Image.fromarray(rng.random((max(2, int(c*h/w*stretch))+2, c+2)).astype(np.float32))
        out += amp * np.asarray(g.resize((w, h), Image.BICUBIC)); tot += amp; amp *= rough
    return out / tot

def sky(stops):
    pos = np.array([p for p, _ in stops]); col = np.stack([hx(c) for _, c in stops])
    t = np.linspace(0, 1, H)
    return np.stack([np.interp(t, pos, col[:, i]) for i in range(3)], 1)[:, None, :].repeat(W, 1).astype(np.float32)

def trees(rng, line, size, dens):
    """Кромка леса: ели разной высоты поверх линии склона."""
    y = line.copy()
    x = 0
    while x < W:
        h = size * rng.uniform(.45, 1.15); hw = max(3, int(h * rng.uniform(.17, .25)))
        for dx in range(-hw, hw + 1):
            X = x + dx
            if 0 <= X < W:
                t = 1 - abs(dx) / hw
                y[X] = min(y[X], line[min(max(x, 0), W-1)] - h * t**1.35 + (h * .07) * ((abs(dx) * 7 // max(hw, 1)) % 2) + h * .05)
        x += max(2, int(hw * rng.uniform(.5, 1.6) / dens))
    return y

def paint(job):
    n, out, s = job
    rng = np.random.default_rng(s['seed']); img = sky(s['sky'])
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    glow = hx(s['glow']); hor = int(H * s.get('horizon', .62))
    gx, gy = W * s['sun'][0], H * s['sun'][1]; r = np.hypot(xx - gx, (yy - gy) * 1.15)
    # облака
    c = noise2(rng, W, H, 5, .58, 6, stretch=3.4); c = np.clip((c - .5) * 4.2, 0, 1) * np.clip(1 - np.abs(yy / H - .34) * 2.4, 0, 1)
    img += (c * s.get('clouds', .35))[..., None] * (hx(s['cloud']) - img) * (.45 + .55 * np.exp(-(r / 1500)**2))[..., None]
    # звёзды
    for _ in range(s.get('stars', 900)):
        x, y = rng.integers(3, W - 3), int(rng.beta(1, 2.2) * H * .62) + 2
        v = rng.pareto(2.6) * 34 + 14; v = min(v, 210) * (1 - .75 * c[y, x])
        img[y, x] += v; 
        if v > 95: img[y-1:y+2, x] += v * .3; img[y, x-1:x+2] += v * .3
    if s.get('aurora'):
        for k in range(4):
            base = H * (.40 - .055 * k) + noise1(rng, W, (3, 7, 15), .5) * H * .13
            d = base[None, :] - yy; ray = .55 + .45 * noise1(rng, W, (60, 150, 420), .8)[None, :] * 1.6
            a = np.where(d > 0, np.exp(-d / (H * .13)), np.exp(d / (H * .012))) * np.clip(ray, 0, 1.4)
            a *= np.clip(.62 + noise1(rng, W, (4, 9), .6), 0, 1)[None, :]
            mix = np.clip(d / (H * .24), 0, 1)[..., None]
            img += a[..., None] * .42 * (hx(s['aurora'][0]) * (1 - mix) + hx(s['aurora'][1]) * mix)
    # светило и ореол
    img += (np.exp(-(r / 950)**1.1) * s.get('halo', .5))[..., None] * glow
    if s.get('disc'):
        R = s['disc']; m = np.clip((R - np.hypot(xx - gx, yy - gy)) / 2 + .5, 0, 1)
        tex = .86 + .28 * (noise2(rng, W, H, 26, .6, 4) - .5)
        img = img * (1 - m[..., None]) + (np.minimum(glow * 1.08 + 18, 255) * tex[..., None]) * m[..., None]
    # слои гор и леса
    L = s['layers']; far, near = hx(s['far']), hx(s['near'])
    for i in range(L):
        k = i / (L - 1); forest = k >= s.get('forest', .5)
        base = H * (s['top'] + (s['bottom'] - s['top']) * k**1.1)
        ridge = noise1(rng, W, (3, 6, 13, 27, 55, 110, 230, 500), .5) if not forest else noise1(rng, W, (2, 5, 9, 20), .45)
        line = base - ridge * H * (.17 * (1 - k) + .05)
        if not forest: line -= np.abs(noise1(rng, W, (9, 21, 47, 95, 200), .55)) * H * .05 * (1 - k)
        else: line = trees(rng, line, H * (.022 + .075 * (k - s.get('forest', .5)) * 2), 1.5)
        depth = yy - line[None, :]; m = np.clip(depth + .5, 0, 1)[..., None]
        col = far * (1 - k) + near * k
        light = np.exp(-((xx - gx) / 1500)**2) * (1 - k)**1.4 * .34
        body = np.broadcast_to(col, img.shape) + light[..., None] * glow
        if not forest:
            rock = noise2(rng, W, H, 40, .62, 5, stretch=1.3) - .5; body = body * (1 + rock[..., None] * .30)
        fog = (1 - np.exp(-np.clip(depth, 0, None) / (H * .16))) * (1 - k)**.8 * .62 * (.7 + .6 * (noise2(rng, W, H, 4, .5, 4, stretch=3) - .2))
        body = body * (1 - np.clip(fog, 0, .9)[..., None]) + hx(s['fog']) * np.clip(fog, 0, .9)[..., None]
        img = img * (1 - m) + body * m
        if s.get('lake') and i == L - 1 - s['lake']:   # озеро отражает всё, что нарисовано до него
            top = int(H * s['shore']); hgt = H - top
            src = np.clip(top - (np.arange(hgt) * 1.12).astype(int), 0, H - 1)
            wave = (np.sin(np.arange(hgt) ** .72 * 2.1) * np.linspace(0, 9, hgt) + rng.normal(0, 1, hgt) * np.linspace(0, 3, hgt)).astype(int)
            ref = np.stack([np.roll(img[src[j]], wave[j], 0) for j in range(hgt)])
            ref = np.asarray(Image.fromarray(np.clip(ref, 0, 255).astype(np.uint8)).filter(ImageFilter.BoxBlur(3)), np.float32)
            edge = np.exp(-np.arange(hgt) / 26)[:, None, None]
            img[top:] = ref * np.linspace(.86, .5, hgt)[:, None, None] + edge * hx(s['fog']) * .32
    img *= (1 - .28 * (((xx - W/2) / (W/2))**2 * .6 + ((yy - H/2) / (H/2))**2 * .4))[..., None]
    img += rng.normal(0, 1.6, (H, W, 1)) + rng.uniform(-.5, .5, img.shape)      # зерно убирает полосы на градиентах
    g = img.mean(-1, keepdims=True); img = (g + (img - g) * .55) * .88 + np.float32([4, 4, 7])      # спокойные, приглушённые цвета
    Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)).save(os.path.join(out, f"calisto-{n:02d}.jpg"), quality=93, subsampling=0)

S = [
 dict(seed=5, sky=[(0,'0d0d1c'),(.3,'241f45'),(.52,'6a4378'),(.66,'d98aa0'),(1,'f3b8a0')], glow='ffc9b0', cloud='f2a7bd', clouds=.6, sun=(.63,.55), halo=.42, disc=0, layers=7, top=.60, bottom=.99, far='7d5a8c', near='0e0c18', fog='c98ba6', forest=.55),
 dict(seed=21, sky=[(0,'070a18'),(.4,'14264a'),(.7,'3b6a94'),(1,'7fb2c9')], glow='cfe6ff', cloud='7fa3cf', clouds=.4, sun=(.70,.24), halo=.34, disc=105, layers=6, top=.52, bottom=.985, far='3f6489', near='060a14', fog='7ba6c4', forest=.6, lake=1, shore=.70, stars=1300),
 dict(seed=33, sky=[(0,'050a16'),(.45,'0c2233'),(.75,'16404a'),(1,'2a6a66')], glow='9ff5d8', cloud='2c5f6d', clouds=.2, sun=(.35,.50), halo=.12, layers=6, top=.60, bottom=.985, far='1d4350', near='03070c', fog='3a7f80', forest=.45, aurora=('5cf2b8','8b6cf0'), stars=1700, lake=1, shore=.76),
 dict(seed=48, sky=[(0,'11111b'),(.35,'2a2450'),(.62,'5b4a92'),(1,'b7a3e6')], glow='e3d4ff', cloud='a48be0', clouds=.55, sun=(.30,.27), halo=.40, disc=135, layers=7, top=.58, bottom=.99, far='5f4f93', near='0c0a18', fog='9a86cf', forest=.55),
 dict(seed=57, sky=[(0,'1a1020'),(.35,'4d2340'),(.6,'b0503f'),(.75,'f0a05a'),(1,'ffd9a0')], glow='ffd59a', cloud='ff9a6b', clouds=.65, sun=(.46,.60), halo=.55, disc=0, layers=7, top=.64, bottom=.99, far='8a4a4c', near='120a10', fog='e08e66', forest=.5, stars=350),
 dict(seed=62, sky=[(0,'181825'),(.5,'2b2d42'),(1,'565a78')], glow='cdd6f4', cloud='7f86ad', clouds=.7, sun=(.55,.35), halo=.22, disc=0, layers=7, top=.50, bottom=.985, far='4b4f6d', near='0b0b13', fog='8c92b3', forest=.3, stars=250),
]
if __name__ == '__main__':
    out = sys.argv[1]; os.makedirs(out, exist_ok=True)
    with ProcessPoolExecutor(3) as ex: list(ex.map(paint, [(i, out, s) for i, s in enumerate(S, 1)]))
