"""Рисует корзину в цвет папок темы: trash.py ПАПКА_С_ТЕМАМИ (из PKGBUILD). Пустая и полная."""
import colorsys, glob, os, re, sys

def shade(c, k):        # k > 0 светлее, k < 0 темнее
    h, l, s = colorsys.rgb_to_hls(*(int(c[i:i + 2], 16) / 255 for i in (1, 3, 5)))
    l = l + (1 - l) * k if k > 0 else l * (1 + k)
    return "#" + "".join(f"{round(v * 255):02x}" for v in colorsys.hls_to_rgb(h, l, s))

PAPER = """<g><path d="M20 21 17.5 9.5 29 6l5 15z" fill="#f4f4f8"/><path d="M29 6l5 15h3L31.500 8.600z" fill="#cfd0dc"/>
<path d="M31 21 35 7.500 47 11l-3 10z" fill="#e3e4ee"/><path d="M36.500 12.500l7 2M35.500 16l7 2" stroke="#a9abbd" stroke-width="1.400" stroke-linecap="round"/></g>"""

def svg(c, full):
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">
<defs><linearGradient id="b" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{shade(c, .22)}"/><stop offset="1" stop-color="{shade(c, -.18)}"/></linearGradient>
<linearGradient id="l" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{shade(c, .48)}"/><stop offset="1" stop-color="{shade(c, .2)}"/></linearGradient></defs>
<ellipse cx="32" cy="59" rx="18" ry="2.500" opacity=".22"/>
{PAPER if full else f'<path d="M25 12V9.500A3.500 3.500 0 0 1 28.500 6h7A3.500 3.500 0 0 1 39 9.500V12" fill="none" stroke="{shade(c, .3)}" stroke-width="3.500" stroke-linecap="round"/>'}
<path d="M13.500 20h37l-2.700 33.200A5.200 5.200 0 0 1 42.600 58H21.400a5.200 5.200 0 0 1-5.200-4.800z" fill="url(#b)"/>
<path d="M13.500 20h37l-.33 4H13.830z" opacity=".16"/>
<g stroke="{shade(c, -.42)}" stroke-width="3" stroke-linecap="round" opacity=".6"><path d="M24.500 30l1.200 20M32 30v20M39.500 30l-1.200 20"/></g>
<rect x="9.500" y="{16 if full else 12}" width="45" height="{6 if full else 9}" rx="{3 if full else 4.5}" fill="url(#l)"/>
<rect x="12" y="{16.6 if full else 12.8}" width="40" height="1.300" rx=".65" fill="#fff" opacity=".35"/>
</svg>
"""

if __name__ == "__main__":
    for f in glob.glob(sys.argv[1] + "/Colloid*/places/scalable/folder.svg"):
        if os.path.islink(os.path.dirname(f)): continue
        c = re.search(r"ColorScheme-Highlight \{\s*color:(#[0-9a-fA-F]{6})", open(f, encoding="utf8").read())[1]
        for name, full in (("user-trash", False), ("user-trash-full", True)):
            p = f"{os.path.dirname(f)}/{name}.svg"
            if os.path.lexists(p): os.unlink(p)
            open(p, "w", encoding="utf8").write(svg(c, full))
