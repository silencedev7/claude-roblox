"""Measure the enclosed holes of each character, for the hole table in roblox-ui-first-pass section 3a.

Render each character white on magenta (230,40,200), left and top aligned, capture the screen, then:
  python measure_holes.py capture.jpg <viewport width> "<ch>,<x>,<y>;..." <text size in viewport px>
x and y are each label's top-left in viewport px. Prints one table line per character with holes:
{ centre x from the character start, centre y from the line top, half width, half height } as shares of the size.
"""
from collections import deque
from PIL import Image

img = Image.open(sys.argv[1]).convert("RGB")
scale = img.size[0] / float(sys.argv[2])  # capture px per viewport px
cells = sys.argv[3]
text = float(sys.argv[4]); size = text * scale
px = img.load()
lines = []
for cell in cells.split(";"):
    ch, x, y = cell.rsplit(",", 2)
    x0, y0 = int(int(x) * scale) - int(0.06 * text * scale), int(int(y) * scale) - 2
    w, h = min(int(1.25 * text * scale), img.size[0] - x0), min(int(1.0 * text * scale), img.size[1] - y0)
    # white-ish = glyph (antialias counts as glyph above 50% blend)
    glyph = [[sum((a - b) ** 2 for a, b in zip(px[x0 + i, y0 + j], (230, 40, 200))) > 3600 for i in range(w)] for j in range(h)]
    seen = [[False] * w for _ in range(h)]
    q = deque()
    for i in range(w):
        for j in (0, h - 1):
            q.append((i, j))
    for j in range(h):
        for i in (0, w - 1):
            q.append((i, j))
    def fill(q):
        pts = []
        while q:
            i, j = q.popleft()
            if not (0 <= i < w and 0 <= j < h) or seen[j][i] or glyph[j][i]:
                continue
            seen[j][i] = True
            pts.append((i, j))
            q.extend(((i + 1, j), (i - 1, j), (i, j + 1), (i, j - 1)))
        return pts
    fill(q)
    holes = []
    for j in range(h):
        for i in range(w):
            if not glyph[j][i] and not seen[j][i]:
                pts = fill(deque([(i, j)]))
                if len(pts) >= 4:
                    xs = [p[0] for p in pts]
                    ys = [p[1] for p in pts]
                    # centre and half-size, in text-size units from the label origin
                    cx = ((min(xs) + max(xs)) / 2 + x0 - int(x) * scale) / size
                    cy = ((min(ys) + max(ys)) / 2 + y0 - int(y) * scale) / size
                    hw = (max(xs) - min(xs) + 1) / 2 / size
                    hh = (max(ys) - min(ys) + 1) / 2 / size
                    holes.append("{%.3f, %.3f, %.3f, %.3f}" % (cx, cy, hw, hh))
    if holes:
        lines.append('\t["%s"] = { %s },' % (ch.replace('"', '\\"'), ", ".join(holes)))
print("\n".join(lines))
