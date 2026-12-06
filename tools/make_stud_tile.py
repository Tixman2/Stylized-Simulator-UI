#!/usr/bin/env python3
"""Original seamless stud overlay: transparent PNG, white/black only, laid over a colored gradient."""
from PIL import Image, ImageDraw
import numpy as np
T = 128            # tile = 2 x 2 studs
P = T // 2         # stud pitch
S = 42             # stud side
def tile():
    im = Image.new("RGBA", (T, T), (0, 0, 0, 0))
    a = np.zeros((T, T, 4), float)
    # diagonal stripes, period T/2 along x so the tile is seamless
    yy, xx = np.mgrid[0:T, 0:T]
    band = ((xx + yy) % (T // 2)) < (T // 5)
    a[band] = [255, 255, 255, 40]
    img = Image.fromarray(a.astype("uint8"), "RGBA")
    d = ImageDraw.Draw(img)
    for i in range(2):
        for j in range(2):
            x0 = i * P + (P - S) // 2; y0 = j * P + (P - S) // 2
            x1, y1 = x0 + S, y0 + S
            flip = (i + j) % 2
            d.rounded_rectangle([x0 + 3, y0 + 3, x1 + 3, y1 + 3], 7, fill=(0, 0, 0, 40))       # drop shadow
            d.rounded_rectangle([x0, y0, x1, y1], 7, fill=(0, 0, 0, 22))                       # hollow
            w = 5
            light, dark = (255, 255, 255, 150), (0, 0, 0, 70)
            a1, a2 = (light, dark) if flip else (dark, light)
            d.line([(x0 + 4, y1 - 2), (x0 + 2, y0 + 4), (x0 + 4, y0 + 2), (x1 - 2, y0 + 2)], fill=a1, width=w, joint="curve")
            d.line([(x1 - 2, y0 + 6), (x1 - 2, y1 - 2), (x0 + 6, y1 - 2)], fill=a2, width=w, joint="curve")
    return img
t = tile(); t.save("stud_tile.png")
def panel(w, h, top, bottom, name):
    base = Image.new("RGBA", (w, h))
    d = ImageDraw.Draw(base)
    for y in range(h):
        k = y / h; d.line([(0, y), (w, y)], fill=tuple(int(top[c] + (bottom[c] - top[c]) * k) for c in range(3)) + (255,))
    small = t.resize((34, 34), Image.LANCZOS)
    for x in range(0, w, 34):
        for y in range(0, h, 34):
            base.alpha_composite(small, (x, y))
    ImageDraw.Draw(base).rectangle([0, 0, w - 1, h - 1], outline=(10, 8, 20, 255), width=3)
    return base
demo = Image.new("RGBA", (900, 330), (40, 60, 90, 255))
demo.alpha_composite(panel(300, 200, (62, 255, 20), (172, 255, 18), "g"), (20, 20))
demo.alpha_composite(panel(260, 120, (212, 0, 237), (121, 0, 233), "p"), (340, 20))
demo.alpha_composite(panel(500, 40, (41, 250, 246), (20, 136, 236), "c"), (340, 170))
demo.alpha_composite(panel(120, 120, (248, 243, 32), (231, 100, 16), "o"), (620, 20))
sq = Image.open("/home/claude/refs_zip/Squares_GREEN.png").convert("RGBA").resize((120, 120), Image.LANCZOS)
demo.alpha_composite(sq, (760, 20))
ImageDraw.Draw(demo).text((760, 150), "pack (ref)", fill="white")
ImageDraw.Draw(demo).text((620, 150), "mine", fill="white")
demo.convert("RGB").save("demo.png")
