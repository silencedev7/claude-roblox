"""Lays out concept images side by side, labelled A, B, C..., into one sheet for the owner to pick from.

    python concept_sheet.py OUT.png IMG1 IMG2 [IMG3 ...] [--title "Shop button"] [--cols 3] [--cell 512]
           [--circle] [--small 150]

--circle  also shows each option cropped to a circle (game pass, product and badge icons).
--small   also shows each option at this size in pixels (how a game icon looks in a grid).
Needs Pillow. Self-check: python concept_sheet.py --test
"""

import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

BG = (24, 26, 32)
TEXT = (235, 238, 244)


def font(size):
    for name in ("arialbd.ttf", "arial.ttf", "DejaVuSans-Bold.ttf"):
        try:
            return ImageFont.truetype(name, size)
        except OSError:
            continue
    return ImageFont.load_default()


def fit(img, cell):
    img = img.convert("RGBA")
    img.thumbnail((cell, cell), Image.LANCZOS)
    box = Image.new("RGBA", (cell, cell), BG + (255,))
    box.paste(img, ((cell - img.width) // 2, (cell - img.height) // 2), img)
    return box


def circle(img):
    mask = Image.new("L", img.size, 0)
    ImageDraw.Draw(mask).ellipse((0, 0, img.width - 1, img.height - 1), fill=255)
    out = Image.new("RGBA", img.size, BG + (255,))
    out.paste(img, (0, 0), mask)
    return out


def sheet(paths, title="", cols=3, cell=512, show_circle=False, small=0):
    images = [Image.open(p) for p in paths]
    rows = (len(images) + cols - 1) // cols
    extra = 0
    if show_circle:
        extra += cell // 2 + 10
    if small:
        extra += small + 10
    pad, label_h, title_h = 24, 56, 70 if title else 0
    width = pad + cols * (cell + pad)
    height = title_h + pad + rows * (label_h + cell + extra + pad)
    out = Image.new("RGBA", (width, height), BG + (255,))
    draw = ImageDraw.Draw(out)
    if title:
        draw.text((pad, 18), title, fill=TEXT, font=font(36))
    for i, img in enumerate(images):
        x = pad + (i % cols) * (cell + pad)
        y = title_h + pad + (i // cols) * (label_h + cell + extra + pad)
        draw.text((x, y), chr(ord("A") + i), fill=TEXT, font=font(44))
        big = fit(img, cell)
        out.paste(big, (x, y + label_h))
        below = y + label_h + cell + 10
        if show_circle:
            c = circle(fit(img, cell // 2))
            out.paste(c, (x, below))
            below += cell // 2 + 10
        if small:
            out.paste(fit(img, small), (x, below))
    return out.convert("RGB")


def main(argv):
    if argv[:1] == ["--test"]:
        import tempfile

        tmp = Path(tempfile.mkdtemp())
        files = []
        for i, colour in enumerate([(220, 60, 60), (60, 200, 90), (60, 110, 230), (240, 200, 40)]):
            p = tmp / f"{i}.png"
            Image.new("RGB", (1920 if i == 0 else 512, 1080 if i == 0 else 512), colour).save(p)
            files.append(p)
        out = sheet(files, title="Test", cols=2, cell=256, show_circle=True, small=150)
        assert out.size[0] == 24 + 2 * (256 + 24), out.size
        assert out.getpixel((24 + 128, 70 + 24 + 56 + 128))[0] > 200, "option A is drawn in its cell"
        print("concept_sheet: all checks passed")
        return 0
    args, opts = [], {"--title": "", "--cols": "3", "--cell": "512", "--small": "0"}
    flags = set()
    it = iter(argv)
    for a in it:
        if a in opts:
            opts[a] = next(it)
        elif a == "--circle":
            flags.add(a)
        else:
            args.append(a)
    if len(args) < 2:
        print(__doc__)
        return 1
    out, paths = args[0], args[1:]
    if len(paths) > 26:
        print("At most 26 options.")
        return 1
    sheet(paths, opts["--title"], int(opts["--cols"]), int(opts["--cell"]), "--circle" in flags, int(opts["--small"])).save(out)
    print(f"wrote {out} with {len(paths)} options")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
