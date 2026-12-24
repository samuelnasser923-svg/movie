"""Make a labelled contact sheet from snapshot PNGs.

Usage: python sheet.py <snap_dir> <out.png> <cols> <thumb_width> <frame> [<frame> ...]
Frames are snapshot indices (snap_0006.png -> 6).
"""
import sys
from pathlib import Path
from PIL import Image, ImageDraw

snap_dir = Path(sys.argv[1])
out = sys.argv[2]
cols = int(sys.argv[3])
thumb_w = int(sys.argv[4])
frames = [int(x) for x in sys.argv[5:]]

imgs = []
for f in frames:
    p = snap_dir / f"snap_{f:04d}.png"
    if not p.exists():
        continue
    im = Image.open(p).convert("RGB")
    h = round(im.height * thumb_w / im.width)
    imgs.append((f, im.resize((thumb_w, h), Image.LANCZOS)))

if not imgs:
    raise SystemExit("no frames found")

th = imgs[0][1].height
rows = (len(imgs) + cols - 1) // cols
label_h = 22
sheet = Image.new("RGB", (cols * (thumb_w + 6) + 6, rows * (th + label_h + 6) + 6), (30, 30, 30))
d = ImageDraw.Draw(sheet)
for i, (f, im) in enumerate(imgs):
    r, c = divmod(i, cols)
    x = 6 + c * (thumb_w + 6)
    y = 6 + r * (th + label_h + 6)
    sheet.paste(im, (x, y + label_h))
    d.text((x + 4, y + 4), f"frame {f}  ({f / 60:.2f}s)", fill=(255, 210, 80))
sheet.save(out)
print("saved", out, sheet.size)
