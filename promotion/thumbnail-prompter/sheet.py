"""One row of images at the size players see them (150 px wide), candidates first.

python sheet.py <out.png> <image or folder>...
"""
import glob
import os
import sys

from PIL import Image

WIDTH = 150
GAP = 8


def main(out, sources):
    files = []
    for s in sources:
        files += sorted(glob.glob(os.path.join(s, "*.png")) + glob.glob(os.path.join(s, "*.jpg"))) if os.path.isdir(s) else [s]
    assert files, "no images given"
    tiles = []
    for f in files:
        im = Image.open(f).convert("RGB")
        tiles.append(im.resize((WIDTH, round(im.height * WIDTH / im.width)), Image.LANCZOS))
    sheet = Image.new("RGB", (len(tiles) * (WIDTH + GAP) + GAP, max(t.height for t in tiles) + 2 * GAP), "white")
    for i, t in enumerate(tiles):
        sheet.paste(t, (GAP + i * (WIDTH + GAP), GAP))
    sheet.save(out)
    print(out, len(tiles), "images")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2:])
