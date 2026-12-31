#!/usr/bin/env python3
import pathlib, subprocess

OUT = pathlib.Path(__file__).resolve().parent.parent / "airootfs/usr/share/calisto/avatars"
DARK = "#1b1b27"


def c(x, y, r, fill, extra=""):
    return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{fill}" {extra}/>'


def e(x, y, rx, ry, fill, extra=""):
    return f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="{fill}" {extra}/>'


def p(d, fill="none", extra=""):
    return f'<path d="{d}" fill="{fill}" {extra}/>'


def rect(x, y, w, h, r, fill, extra=""):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{fill}" {extra}/>'


def line(d, color, w=6):
    return p(d, "none", f'stroke="{color}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"')


def eyes(y, dx, r=8, color=DARK):
    return "".join(c(128 + s * dx, y, r, color) + c(128 + s * dx + r * .35, y - r * .35, r * .32, "#fff") for s in (-1, 1))


def stars(*points):
    return "".join(c(x, y, r, "#fff", 'opacity=".85"') for x, y, r in points)


ART = {
    "01-mountains": ("#8f8ac6", "#3b3a63", c(172, 84, 24, "#f3e3c3") + p("M20 214 L96 104 L150 182 L174 150 L236 214 V256 H20Z", "#2a2947") + p("M96 104 L72 139 L90 132 L100 144 L112 128Z", "#f1effb") + p("M0 226 Q70 190 140 218 T256 212 V256 H0Z", "#1d1c33")),
    "02-moon": ("#41508f", "#171a33", p("M150 60 A72 72 0 1 0 198 158 A58 58 0 0 1 150 60Z", "#f4e6b8") + stars((186, 76, 5), (212, 116, 3.5), (60, 70, 4), (48, 176, 3.5), (196, 206, 4))),
    "03-planet": ("#5a4a93", "#1d1838", stars((52, 62, 4), (206, 56, 5), (216, 196, 3.5), (44, 188, 4)) + c(128, 128, 52, "#e6a07c") + p("M80 108 Q128 124 176 106 L180 126 Q128 144 76 126Z", "#f2c19c") + p("M70 150 Q24 178 40 188 Q66 202 150 156 Q226 112 216 88 Q208 74 172 92", "none", 'stroke="#f6e3cf" stroke-width="9" stroke-linecap="round"')),
    "04-sunset": ("#f0a27a", "#a24d7b", c(128, 124, 46, "#ffe3a8") + p("M0 152 Q32 136 64 152 T128 152 T192 152 T256 152 V256 H0Z", "#7c3a73") + p("M0 184 Q32 168 64 184 T128 184 T192 184 T256 184 V256 H0Z", "#5a2a60") + p("M0 216 Q32 200 64 216 T128 216 T192 216 T256 216 V256 H0Z", "#3f1e4b")),
    "05-cat": ("#7fb5ad", "#2f5f68", p("M66 68 L104 92 H152 L190 68 V146 Q190 200 128 200 Q66 200 66 146Z", "#30303f") + p("M76 86 L98 100 L78 116Z M180 86 L158 100 L178 116Z", "#e9a5a5") + c(100, 140, 14, "#d8e88a") + c(156, 140, 14, "#d8e88a") + e(100, 140, 4, 12, DARK) + e(156, 140, 4, 12, DARK) + p("M120 160 H136 L128 169Z", "#e9a5a5") + line("M128 169 V174 Q120 182 112 176 M128 174 Q136 182 144 176", "#e9e6f2", 4) + line("M52 154 L84 158 M52 172 L84 168 M204 154 L172 158 M204 172 L172 168", "#8d8ba3", 3)),
    "06-fox": ("#8fa9d8", "#3c4a7c", p("M56 62 L106 92 H150 L200 62 L194 138 L128 208 L62 138Z", "#e8864a") + p("M68 78 L94 95 L72 116Z M188 78 L162 95 L184 116Z", "#3a2a35") + p("M62 138 Q100 134 128 176 Q156 134 194 138 L128 208Z", "#fbf1e6") + eyes(136, 32) + e(128, 200, 11, 9, DARK)),
    "07-bear": ("#d9b78a", "#8b5e4b", c(76, 84, 25, "#6b4636") + c(180, 84, 25, "#6b4636") + c(76, 84, 13, "#c99a7a") + c(180, 84, 13, "#c99a7a") + c(128, 138, 68, "#7c5341") + e(128, 164, 32, 26, "#dcb596") + eyes(126, 28) + e(128, 152, 12, 9, DARK) + line("M128 160 V168 Q118 178 110 171 M128 168 Q138 178 146 171", DARK, 4)),
    "08-panda": ("#a3cfa0", "#417a5c", c(74, 82, 26, DARK) + c(182, 82, 26, DARK) + c(128, 138, 70, "#f6f4f0") + e(99, 132, 19, 24, DARK, 'transform="rotate(24 99 132)"') + e(157, 132, 19, 24, DARK, 'transform="rotate(-24 157 132)"') + c(102, 130, 7, "#fff") + c(154, 130, 7, "#fff") + e(128, 160, 11, 8, DARK) + line("M128 168 Q120 180 110 174 M128 168 Q136 180 146 174", DARK, 4)),
    "09-owl": ("#7d78b5", "#33305c", p("M64 66 L98 82 H158 L192 66 V150 Q192 210 128 210 Q64 210 64 150Z", "#8a6650") + e(128, 178, 40, 34, "#d8b792") + c(98, 122, 32, "#f7ecd9") + c(158, 122, 32, "#f7ecd9") + c(98, 122, 16, "#f0b04f") + c(158, 122, 16, "#f0b04f") + c(98, 122, 9, DARK) + c(158, 122, 9, DARK) + p("M116 138 H140 L128 160Z", "#eb8f45") + line("M112 180 l8 7 l8 -7 l8 7 l8 -7", "#a67f61", 4)),
    "10-penguin": ("#a9d3e6", "#4a83ad", e(128, 146, 62, 74, "#2b3145") + e(128, 164, 42, 54, "#f7f7fb") + c(108, 120, 22, "#f7f7fb") + c(148, 120, 22, "#f7f7fb") + eyes(120, 18, 7) + p("M112 134 H144 L128 152Z", "#f2a541") + p("M66 140 Q40 170 56 190 Q72 176 72 156Z M190 140 Q216 170 200 190 Q184 176 184 156Z", "#2b3145")),
    "11-rocket": ("#5d7fc4", "#27305f", stars((56, 70, 4), (204, 78, 5), (62, 190, 4), (212, 182, 3.5)) + '<g transform="rotate(38 128 128)">' + p("M128 44 Q166 84 160 160 H96 Q90 84 128 44Z", "#f4f3fa") + p("M128 44 Q146 62 154 88 H102 Q110 62 128 44Z", "#e0607a") + c(128, 114, 17, "#4b6cb0") + c(128, 114, 10, "#a9d3f0") + p("M96 126 L70 172 L98 160Z M160 126 L186 172 L158 160Z", "#e0607a") + p("M108 164 H148 Q144 194 128 216 Q112 194 108 164Z", "#f5b04c") + p("M118 164 H138 Q136 184 128 196 Q120 184 118 164Z", "#fde9a9") + "</g>"),
    "12-leaf": ("#8ecb9b", "#2f6f5e", p("M196 58 Q82 54 66 128 Q56 176 92 196 Q184 198 196 58Z", "#e4f4c9") + line("M172 84 Q112 124 72 214 M126 134 V102 M126 134 L162 136 M100 168 V136 M100 168 L138 172", "#4f9272", 7)),
    "13-coffee": ("#cfa384", "#6d4438", line("M104 84 Q94 70 104 58 T104 34 M134 84 Q124 70 134 58 T134 34", "#f8e9da", 7) + line("M174 120 H188 Q208 120 208 142 T188 164 H170", "#f8f1ea", 12) + p("M62 102 H176 V160 Q176 202 136 202 H102 Q62 202 62 160Z", "#f8f1ea") + e(119, 104, 57, 12, "#5b3327") + p("M119 178 L98 156 Q92 144 104 140 Q114 138 119 148 Q124 138 134 140 Q146 144 140 156Z", "#dc6f72")),
    "14-ghost": ("#b79ad6", "#554081", p("M66 134 Q66 58 128 58 Q190 58 190 134 V206 L169 188 L149 206 L128 188 L107 206 L87 188 L66 206Z", "#f8f6fd") + e(106, 126, 10, 14, DARK) + e(150, 126, 10, 14, DARK) + e(128, 156, 9, 11, DARK) + e(86, 148, 10, 6, "#f0b6c4") + e(170, 148, 10, 6, "#f0b6c4")),
    "15-robot": ("#78c1c4", "#2c5a75", line("M128 76 V50", "#e8eef4", 7) + c(128, 46, 11, "#f2a65a") + rect(44, 118, 22, 46, 10, "#a9bccb") + rect(190, 118, 22, 46, 10, "#a9bccb") + rect(62, 76, 132, 122, 30, "#e8eef4") + rect(78, 98, 100, 54, 24, "#22304a") + c(106, 125, 11, "#7ff0dc") + c(150, 125, 11, "#7ff0dc") + line("M104 174 H152", "#8da2b5", 8)),
    "16-gamepad": ("#e08fa8", "#74406f", p("M84 86 H172 Q210 86 220 142 Q230 196 202 198 Q186 198 166 170 H90 Q70 198 54 198 Q26 196 36 142 Q46 86 84 86Z", "#f5f1fa") + rect(74, 118, 40, 13, 5, "#4c3a5e") + rect(87.5, 104.5, 13, 40, 5, "#4c3a5e") + c(162, 108, 8.5, "#6cc08b") + c(180, 125, 8.5, "#e06c75") + c(144, 125, 8.5, "#5f9de0") + c(162, 142, 8.5, "#efbf5a")),
}

OUT.mkdir(parents=True, exist_ok=True)
for name, (top, bottom, art) in ART.items():
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256"><defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="{top}"/><stop offset="1" stop-color="{bottom}"/></linearGradient></defs><rect width="256" height="256" fill="url(#g)"/><g transform="translate(12.8 12.8) scale(.9)">{art}</g></svg>'
    if name in ("01-mountains", "04-sunset"): svg = svg.replace('transform="translate(12.8 12.8) scale(.9)"', "")
    subprocess.run(["rsvg-convert", "-w", "256", "-o", str(OUT / f"{name}.png")], input=svg.encode(), check=True)
print("OK", len(ART), "avatars")
