"""Find letter holes that show the background through outlined text in a screen capture.

A hole is a patch of pixels that is neither the text's fill colour, nor its outline colour, nor a blend of the
two (anti-aliasing), and that is boxed in by text: it cannot be reached from the edge of the box without crossing
text. That is the centre of an "o", "a", "d", "p", "e", "8" or "@" whose outline is too thin to close it.

    python text_holes.py capture.png --box 420,315,1320,390 [--box ...] [--ink 121826] [--fill FFFFFF]
                         [--tol 30] [--min 3] [--mark marked.png]

--box     x0,y0,x1,y1 around one text label (repeatable). Give a little background margin on every side.
--ink     the outline colour (hex). --fill: the text colour (hex).
--tol     how far (0-441, RGB distance) a pixel may sit from the ink-fill line and still count as text.
--min     the smallest hole, in pixels, that is reported (a hole of 1 pixel is noise from JPEG).
--mark    writes a copy with a red box round every hole found.

Prints one line per hole and exits 1 if any are found, 0 if none. Works on PNG; JPEG works with --min 4 or more.
"""

import argparse
import sys
from collections import deque

from PIL import Image, ImageDraw


def hex_rgb(text):
    text = text.lstrip("#")
    return tuple(int(text[i : i + 2], 16) for i in (0, 2, 4))


def distance_to_segment(p, a, b):
    ab = [b[i] - a[i] for i in range(3)]
    ap = [p[i] - a[i] for i in range(3)]
    length = sum(c * c for c in ab) or 1
    t = max(0.0, min(1.0, sum(ap[i] * ab[i] for i in range(3)) / length))
    closest = [a[i] + ab[i] * t for i in range(3)]
    return sum((p[i] - closest[i]) ** 2 for i in range(3)) ** 0.5


def holes_in_box(image, box, ink, fill, tol, minimum):
    x0, y0, x1, y1 = box
    w, h = x1 - x0, y1 - y0
    px = image.load()
    # True where the pixel is background-like (not text, not anti-aliased text).
    other = [[distance_to_segment(px[x0 + x, y0 + y][:3], ink, fill) > tol for x in range(w)] for y in range(h)]
    reached = [[False] * w for _ in range(h)]
    queue = deque()
    for x in range(w):
        for y in (0, h - 1):
            if other[y][x] and not reached[y][x]:
                reached[y][x] = True
                queue.append((x, y))
    for y in range(h):
        for x in (0, w - 1):
            if other[y][x] and not reached[y][x]:
                reached[y][x] = True
                queue.append((x, y))

    def spread(q, seen):
        size = 0
        xs, ys = [], []
        while q:
            x, y = q.popleft()
            size += 1
            xs.append(x)
            ys.append(y)
            for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if 0 <= nx < w and 0 <= ny < h and other[ny][nx] and not seen[ny][nx]:
                    seen[ny][nx] = True
                    q.append((nx, ny))
        return size, xs, ys

    spread(queue, reached)
    found = []
    for y in range(h):
        for x in range(w):
            if other[y][x] and not reached[y][x]:
                reached[y][x] = True
                size, xs, ys = spread(deque([(x, y)]), reached)
                if size >= minimum:
                    found.append((x0 + min(xs), y0 + min(ys), x0 + max(xs), y0 + max(ys), size))
    return found


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("image")
    parser.add_argument("--box", action="append", required=True)
    parser.add_argument("--ink", default="121826")
    parser.add_argument("--fill", default="FFFFFF")
    parser.add_argument("--tol", type=float, default=30)
    parser.add_argument("--min", type=int, default=3)
    parser.add_argument("--mark")
    args = parser.parse_args()

    image = Image.open(args.image).convert("RGB")
    ink, fill = hex_rgb(args.ink), hex_rgb(args.fill)
    holes = []
    for spec in args.box:
        box = tuple(int(v) for v in spec.split(","))
        for hole in holes_in_box(image, box, ink, fill, args.tol, args.min):
            holes.append((spec, hole))
            print(f"hole in box {spec}: x {hole[0]}-{hole[2]}, y {hole[1]}-{hole[3]}, {hole[4]} px")
    if args.mark:
        marked = image.copy()
        draw = ImageDraw.Draw(marked)
        for _, (a, b, c, d, _size) in holes:
            draw.rectangle((a - 2, b - 2, c + 2, d + 2), outline=(255, 0, 0), width=2)
        marked.save(args.mark)
    print(f"{len(holes)} hole(s) in {len(args.box)} box(es)")
    sys.exit(1 if holes else 0)


if __name__ == "__main__":
    main()
