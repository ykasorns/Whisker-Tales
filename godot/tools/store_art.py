"""Store images from the game's own renders: feature graphic with the logo, screenshots sorted by language."""
import os
from PIL import Image, ImageDraw, ImageFont

S, F = os.environ["S"], "assets/fonts/Mali-Bold.ttf"
COLS = ["#F0634F", "#F7B733", "#2FA6A0", "#F2F0E4", "#B682C9"]


def logo(im, cx, top, size):
    for line, (word, k) in enumerate((("Whisker", 1.0), ("Tales", .87))):
        f = ImageFont.truetype(F, int(size * k))
        w = [f.getlength(c) + 2 for c in word]
        x, y = cx - sum(w) / 2, top + line * size * .84
        for width, dy, col in ((.15, .06, "#3D241755"), (.135, 0, "#4A2F20"), (.055, 0, "#FFF8E8"), (0, 0, None)):
            lay = Image.new("RGBA", im.size)
            d, px = ImageDraw.Draw(lay), x
            for i, c in enumerate(word):
                fill = col or COLS[(i + line * 3) % 5]
                d.text((px, y + dy * size), c, font=f, fill=fill, stroke_width=round(width * size), stroke_fill=fill)
                px += w[i]
            im.alpha_composite(lay)


im = Image.open("store/feature_raw.png").convert("RGBA")
logo(im, 425, 16, 88)
im.convert("RGB").save("store/feature_1024x500.png")
Image.open("icon.png").convert("RGBA").save("store/icon_512.png")
PICK = {"th": ["s_th/0", "u1_th/3", "u2_th/3", "s_th/7", "u3_th/1", "s_th/8", "s_th/9", "s_th/5"],
        "en": ["s_en/0", "u1_en/1", "u2_en/4", "s_en/7", "u3_en/2", "s_en/8", "s_en/9", "s_en/5"]}
for lang, names in PICK.items():
    os.makedirs(f"store/{lang}", exist_ok=True)
    for i, n in enumerate(names, 1):
        Image.open(f"{S}/t_{n}.png").convert("RGB").save(f"store/{lang}/phone_{i}.png")
sheet = Image.new("RGB", (8 * 250, 500 + 2 * 505))
sheet.paste(im.convert("RGB"), (0, 0))
for r, lang in enumerate(PICK):
    for i in range(8):
        sheet.paste(Image.open(f"store/{lang}/phone_{i + 1}.png").resize((246, 492)), (i * 250, 505 + r * 505))
sheet.save(S + "/store.png")
