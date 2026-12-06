"""Original ARC studio backdrop, 256x144; rendered at 5x nearest. Requires Pillow."""
from pathlib import Path
from PIL import Image, ImageDraw
from gen_swipe_card_art import CAPS, width, write
out = Path(__file__).resolve().parents[2] / "assets/art/microgames/stretches"
out.mkdir(parents=True, exist_ok=True)
im = Image.new("RGB", (256, 144), "#d9d3bd")
d = ImageDraw.Draw(im)
d.rectangle((0, 0, 255, 34), fill="#173253")
d.rectangle((8, 40, 247, 109), fill="#809f9e")
for x in (8, 85, 170, 247): d.line((x, 40, x, 109), fill="#ece6d2", width=2)
d.line((10, 42, 245, 42), fill="#f9efce", width=2)
d.rectangle((0, 110, 255, 143), fill="#a28b67")
for y in (116, 128, 140): d.line((0, y, 255, y), fill="#7d6d59")
for x in (38, 146):
 d.rectangle((x, 118, x+70, 137), fill="#1c5865")
 d.rectangle((x+2, 120, x+68, 135), outline="#3b8791")
label = dict(CAPS, **{" ": ["."] * 5})
write(im, (256-width("UC DAVIS ARC", label))//2, 20, "UC DAVIS ARC", (255,207,75), label)
im.save(out / "studio.png")
