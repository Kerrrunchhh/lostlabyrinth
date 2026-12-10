#!/usr/bin/env python3
"""App icons for the web version (manifest.webmanifest, apple-touch-icon) from the original's icon pb/laby.ico.

The 33x32 pixel picture is enlarged without smoothing (whole multiples, crisp pixels) and centred on the dark
background of the game's windows. "maskable" icons keep the picture inside the inner 80 % circle that Android may
cut out. Run from the repo root:  python3 web/tools/make_icons.py
"""
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "pb" / "laby.ico"
OUT = ROOT / "web" / "icons"
BACKGROUND = (20, 16, 10, 255)          # rgba(20, 16, 10) like #lobby in style.css

# file name, size, share of the side the picture may fill
ICONS = [
    ("icon-192.png", 192, 0.9),
    ("icon-512.png", 512, 0.9),
    ("icon-maskable-512.png", 512, 0.7),
    ("apple-touch-icon.png", 180, 0.8),  # iOS rounds the corners itself
]


def make(size: int, share: float) -> Image.Image:
    pic = Image.open(SRC).convert("RGBA")
    scale = max(1, int(size * share) // max(pic.size))
    pic = pic.resize((pic.width * scale, pic.height * scale), Image.NEAREST)
    icon = Image.new("RGBA", (size, size), BACKGROUND)
    icon.alpha_composite(pic, ((size - pic.width) // 2, (size - pic.height) // 2))
    return icon.convert("RGB")


def main() -> None:
    OUT.mkdir(exist_ok=True)
    for name, size, share in ICONS:
        make(size, share).save(OUT / name, optimize=True)
        print(OUT / name)


if __name__ == "__main__":
    main()
