import argparse
from pathlib import Path

from PIL import Image

TRANSPARENT = "FE00FD"


def parse_size(text):
    try:
        w, h = (int(n) for n in text.lower().split("x"))
    except ValueError:
        raise argparse.ArgumentTypeError("size must look like 64x64")
    if w < 1 or h < 1:
        raise argparse.ArgumentTypeError("size must be at least 1x1")
    return w, h


def convert(src, dst, size=None):
    img = Image.open(src).convert("RGBA")
    if size:
        img = img.resize(size, Image.NEAREST)
    w, h = img.size
    pixels = img.load()

    columns = []
    for x in range(w):
        column = []
        for y in range(h):
            r, g, b, a = pixels[x, y]
            column.append(TRANSPARENT if a < 128 else f"{r:02X}{g:02X}{b:02X}")
        columns.append(" ".join(column))

    Path(dst).write_text("\n\n".join(columns) + "\n", newline="\n")
    print(f"{src} -> {dst} ({w}x{h})")


def main():
    parser = argparse.ArgumentParser(description="Convert PNG images to .shmap")
    parser.add_argument("png", nargs="+", help="input PNG file(s)")
    parser.add_argument("-o", "--output", help="output file (single input only)")
    parser.add_argument("--size", type=parse_size, help="resize to WxH, e.g. 64x64")
    args = parser.parse_args()

    if args.output and len(args.png) > 1:
        parser.error("-o only works with one input file")

    for src in args.png:
        convert(src, args.output or Path(src).with_suffix(".shmap"), args.size)


if __name__ == "__main__":
    main()
