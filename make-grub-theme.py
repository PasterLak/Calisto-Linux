"""Тема GRUB Calisto: обои с размытием, стеклянная карточка, скруглённое выделение. Запуск: python make-grub-theme.py"""
import os
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter
OUT = "airootfs/usr/share/calisto/grub"; os.makedirs(OUT, exist_ok=True); W, H = 1920, 1080
bg = Image.open("airootfs/usr/share/backgrounds/calisto/calisto-12.jpg").convert("RGB").resize((W, H), Image.LANCZOS)
box = (int(W * .28), int(H * .34), int(W * .72), int(H * .82))
soft = ImageEnhance.Brightness(bg.filter(ImageFilter.GaussianBlur(26))).enhance(.62); soft = Image.blend(soft, Image.new("RGB", (W, H), "#14141b"), .45)
S = 4; m = Image.new("L", ((box[2] - box[0]) * S, (box[3] - box[1]) * S)); ImageDraw.Draw(m).rounded_rectangle((0, 0, m.width - 1, m.height - 1), 28 * S, fill=255)
m = m.resize((box[2] - box[0], box[3] - box[1]), Image.LANCZOS); mask = Image.new("L", (W, H)); mask.paste(m, box[:2])
bg = Image.composite(soft, bg, mask); d = ImageDraw.Draw(bg, "RGBA"); d.rounded_rectangle(box, 28, outline=(169, 163, 204, 90), width=2)
logo = Image.open("airootfs/usr/share/calisto/logo.png").convert("RGBA").resize((128, 128), Image.LANCZOS); bg.paste(logo, (W // 2 - 64, int(H * .09)), logo)
bg.save(f"{OUT}/background.png", optimize=True)
def slices(name, fill, r=12):      # девять кусков скруглённой плашки, GRUB растягивает середину
    n = r * 2 + 8; im = Image.new("RGBA", (n * S, n * S)); ImageDraw.Draw(im).rounded_rectangle((0, 0, n * S - 1, n * S - 1), r * S, fill=fill); im = im.resize((n, n), Image.LANCZOS)
    c = (0, r, n - r, n)
    for y, v in enumerate(("n", "", "s")):
        for x, h in enumerate(("w", "", "e")): im.crop((c[x], c[y], c[x + 1], c[y + 1])).save(f"{OUT}/{name}_{(v + h) or 'c'}.png")
slices("select", (169, 163, 204, 235)); slices("item", (0, 0, 0, 0))      # прозрачная рамка, чтобы текст не прыгал при выделении
open(f"{OUT}/theme.txt", "w", encoding="utf8", newline="\n").write('''# Пишет make-grub-theme.py
title-text: ""
desktop-image: "background.png"
desktop-image-scale-method: "crop"
desktop-color: "#14141b"
terminal-font: "Calisto Regular 18"
terminal-left: "0"
terminal-top: "0"
terminal-width: "100%"
terminal-height: "100%"
terminal-border: "0"
+ label { left = 0 top = 23% width = 100% height = 50 align = "center" text = "Calisto" font = "Calisto Regular 32" color = "#d6d6e2" }
+ boot_menu {
  left = 30% top = 38% width = 40% height = 34%
  item_font = "Calisto Regular 20" selected_item_font = "Calisto Regular 20"
  item_color = "#d6d6e2" selected_item_color = "#121218"
  item_height = 40 item_padding = 10 item_spacing = 28
  icon_width = 32 icon_height = 32 item_icon_space = 16
  item_pixmap_style = "item_*.png" selected_item_pixmap_style = "select_*.png"
  scrollbar = false
}
+ label { left = 0 top = 75% width = 100% height = 40 align = "center" id = "__timeout__" text = "Starting in %d s" font = "Calisto Regular 18" color = "#b2b2c4" }
''')
