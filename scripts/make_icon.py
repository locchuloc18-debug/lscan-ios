#!/usr/bin/env python3
"""Sinh icon LSCAN (xanh lá #1FA855) + asset catalog cho Xcode."""
import json
import os
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, "LSCAN", "Assets.xcassets")
ICONSET = os.path.join(ASSETS, "AppIcon.appiconset")
ACCENT = os.path.join(ASSETS, "AccentColor.colorset")

SIZE = 1024
GREEN = (31, 168, 85)          # #1FA855
GREEN_TOP = (38, 190, 102)
GREEN_BOTTOM = (20, 138, 68)
WHITE = (255, 255, 255)
FOLD = (206, 240, 220)


def write_json(path, data):
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=2, ensure_ascii=False)
        f.write("\n")


def make_icon():
    top = Image.new("RGB", (SIZE, SIZE), GREEN_TOP)
    bottom = Image.new("RGB", (SIZE, SIZE), GREEN_BOTTOM)
    mask = Image.linear_gradient("L").resize((SIZE, SIZE))
    img = Image.composite(bottom, top, mask)
    d = ImageDraw.Draw(img)

    # Tờ giấy trắng bo góc + nếp gấp góc trên phải
    x0, y0, x1, y1 = 330, 220, 694, 804
    d.rounded_rectangle([x0, y0, x1, y1], radius=34, fill=WHITE)
    fold = 96
    d.polygon(
        [(x1 - fold, y0), (x1, y0 + fold), (x1 - fold, y0 + fold)],
        fill=FOLD,
    )

    # Các dòng chữ trên tờ giấy
    for i, w in enumerate([250, 210, 250, 160]):
        ly = y0 + 150 + i * 66
        d.rounded_rectangle([x0 + 54, ly, x0 + 54 + w, ly + 24], radius=12, fill=GREEN)

    # 4 góc khung quét
    arm = 132
    t = 26
    m = 150
    r = t // 2
    for cx, cy, sx, sy in [
        (m, m, 1, 1),
        (SIZE - m, m, -1, 1),
        (m, SIZE - m, 1, -1),
        (SIZE - m, SIZE - m, -1, -1),
    ]:
        d.rounded_rectangle(
            [min(cx, cx + sx * arm), cy - r, max(cx, cx + sx * arm), cy + r],
            radius=r,
            fill=WHITE,
        )
        d.rounded_rectangle(
            [cx - r, min(cy, cy + sy * arm), cx + r, max(cy, cy + sy * arm)],
            radius=r,
            fill=WHITE,
        )

    os.makedirs(ICONSET, exist_ok=True)
    img.save(os.path.join(ICONSET, "icon-1024.png"), "PNG")
    write_json(os.path.join(ICONSET, "Contents.json"), {
        "images": [
            {
                "filename": "icon-1024.png",
                "idiom": "universal",
                "platform": "ios",
                "size": "1024x1024",
            }
        ],
        "info": {"author": "xcode", "version": 1},
    })


def make_catalog():
    os.makedirs(ACCENT, exist_ok=True)
    write_json(os.path.join(ASSETS, "Contents.json"), {
        "info": {"author": "xcode", "version": 1},
    })
    write_json(os.path.join(ACCENT, "Contents.json"), {
        "colors": [
            {
                "color": {
                    "color-space": "srgb",
                    "components": {
                        "alpha": "1.000",
                        "blue": "0x55",
                        "green": "0xA8",
                        "red": "0x1F",
                    },
                },
                "idiom": "universal",
            }
        ],
        "info": {"author": "xcode", "version": 1},
    })


if __name__ == "__main__":
    make_catalog()
    make_icon()
    print("wrote", ICONSET)
