"""Generates the watch face graphic resources from the open fonts in tools/fonts.

Outputs (in resources/):
  fonts/time.fnt + time.png        time digits (Saira Condensed Bold) as a BMFont bitmap font
  drawables/ic_*.png               chip icons (Noto Emoji, subset to the five glyphs used)
  drawables/bg_topo.png            contour line background
  drawables/bg_circuit.png         circuit trace background
  drawables/launcher_icon.png      launcher icon

Usage:  python tools/generate_assets.py          (requires Pillow)
"""
from pathlib import Path
import math
import random
import re

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
FONTS_DIR = Path(__file__).resolve().parent / "fonts"   # OFL fonts, licenses next to them
SCREEN = 454                      # Fenix 8 47 mm AMOLED

# Time: the width of the widest possible time ("04:44") takes up TIME_WIDTH of the diameter;
# then the digits are stretched vertically by a factor of TIME_STRETCH.
TIME_WIDTH = 0.90
TIME_STRETCH = 1.11
TIME_WIDEST = "04:44"
TIME_CHARS = "0123456789:"

# Icons: (file, character, RGB color, margin when cropping to the content; None = no cropping)
ICON_SIZE = 24
ICONS = [
    ("ic_heart", "\u2665", (255, 59, 92), None),
    ("ic_steps", "\U0001F463", (100, 210, 255), None),
    ("ic_fire", "\U0001F525", (255, 140, 0), None),
    ("ic_thermo", "\U0001F321", (255, 105, 97), 1),
    ("ic_bolt", "\u26A1", (255, 255, 255), 0),
]

# Topographic background: pure black with faint lines (on AMOLED, black draws no power).
TOPO_SEED = 4
TOPO_LINE = (235, 130, 50)
TOPO_WAVELENGTH = 38.0
TOPO_LEVELS = [i * 0.55 for i in range(-8, 9)]

# Circuit background: thin cyan traces ending in a pad, on pure black.
CIRCUIT_SEED = 7
CIRCUIT_LINE = (20, 120, 150)
CIRCUIT_PAD = (60, 200, 235)
CIRCUIT_GRID = 12            # traces start and turn on this grid
CIRCUIT_TRACES = 70


def time_font(size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(str(FONTS_DIR / "SairaCondensed-Bold.ttf"), size)


def generate_time_font() -> None:
    size = 100
    while time_font(size + 1).getlength(TIME_WIDEST) <= TIME_WIDTH * SCREEN:
        size += 1
    font = time_font(size)
    top = font.getbbox("0", anchor="ls")[1]          # top of the digits relative to the baseline
    height = -top + font.getbbox("0", anchor="ls")[3]

    pad, x, glyphs = 2, 0, []
    for ch in TIME_CHARS:
        box = font.getbbox(ch, anchor="ls")
        glyphs.append((ch, x, box))
        x += box[2] - box[0] + pad
    sheet = Image.new("RGBA", (x, height + 4), (0, 0, 0, 0))
    draw = ImageDraw.Draw(sheet)
    lines = []
    for ch, gx, box in glyphs:
        draw.text((gx - box[0], -top), ch, font=font, fill=(255, 255, 255, 255), anchor="ls")
        w, h, y = box[2] - box[0], box[3] - box[1], box[1] - top
        lines.append(f"char id={ord(ch)} x={gx} y={y} width={w} height={h} xoffset={box[0]} "
                     f"yoffset={y} xadvance={round(font.getlength(ch))} page=0 chnl=15")

    # Vertical stretch: the image and the vertical coordinates of each glyph are scaled.
    sheet = sheet.resize((sheet.width, round(sheet.height * TIME_STRETCH)), Image.LANCZOS)
    stretch = lambda m: f"{m.group(1)}={round(int(m.group(2)) * TIME_STRETCH)}"
    lines = [re.sub(r"\b(y|height|yoffset)=(-?\d+)", stretch, line) for line in lines]
    height = round(height * TIME_STRETCH)

    # Connect IQ reads a glyph's coverage from its color, not only its alpha: white edges with low alpha come
    # out solid and jagged. Premultiplied glyphs (gray edges) keep the antialiasing.
    alpha = sheet.getchannel("A")
    sheet = Image.merge("RGBA", (alpha, alpha, alpha, alpha))

    out = ROOT / "resources" / "fonts"
    sheet.save(out / "time.png")
    (out / "time.fnt").write_text(
        f'info face="Time" size={size} bold=1 italic=0 charset="" unicode=1 stretchH=100 smooth=1 aa=1 '
        f"padding=0,0,0,0 spacing={pad},0\n"
        f"common lineHeight={height} base={height} scaleW={sheet.width} scaleH={sheet.height} pages=1 packed=0\n"
        'page id=0 file="time.png"\n'
        f"chars count={len(TIME_CHARS)}\n" + "\n".join(lines) + "\n",
        encoding="utf-8", newline="\n")
    print(f"time font: size {size}, digit height {height}px")


def generate_icons() -> None:
    font = ImageFont.truetype(str(FONTS_DIR / "NotoEmoji-WabiSubset.ttf"), ICON_SIZE)
    for name, ch, color, margin in ICONS:
        box = font.getbbox(ch)
        icon = Image.new("RGBA", (box[2] - box[0] + 2, box[3] - box[1] + 2), (0, 0, 0, 0))
        ImageDraw.Draw(icon).text((1 - box[0], 1 - box[1]), ch, font=font, fill=color + (255,))
        if margin is not None:
            left, top, right, bottom = icon.getchannel("A").getbbox()
            icon = icon.crop((left - margin, top - margin, right + margin, bottom + margin))
        icon.save(ROOT / "resources" / "drawables" / f"{name}.png")
        print(f"{name}: {icon.size}")


def generate_topo_background() -> None:
    random.seed(TOPO_SEED)
    sources = [(random.uniform(0, SCREEN), random.uniform(0, SCREEN), random.uniform(0.6, 1.4)) for _ in range(5)]
    height_at = lambda x, y: sum(w * math.sin(math.hypot(x - a, y - b) / TOPO_WAVELENGTH) for a, b, w in sources)
    field = [[height_at(x, y) for x in range(SCREEN)] for y in range(SCREEN)]

    image = Image.new("RGB", (SCREEN, SCREEN), (0, 0, 0))
    pixels = image.load()
    for y in range(1, SCREEN):
        for x in range(1, SCREEN):
            here = field[y][x]
            for level in TOPO_LEVELS:   # there is a line where the field crosses a level relative to its neighbor
                if (field[y][x - 1] - level) * (here - level) < 0 or (field[y - 1][x] - level) * (here - level) < 0:
                    pixels[x, y] = TOPO_LINE
                    break
    image.save(ROOT / "resources" / "drawables" / "bg_topo.png", optimize=True)
    print("bg_topo.png")


def generate_circuit_background() -> None:
    random.seed(CIRCUIT_SEED)
    image = Image.new("RGB", (SCREEN, SCREEN), (0, 0, 0))
    draw = ImageDraw.Draw(image)
    for _ in range(CIRCUIT_TRACES):
        x = random.randrange(0, SCREEN, CIRCUIT_GRID)
        y = random.randrange(0, SCREEN, CIRCUIT_GRID)
        for _ in range(random.randint(2, 4)):   # straight segments: horizontal, vertical or at 45°
            dx, dy = random.choice([(1, 0), (0, 1), (1, 1), (-1, 1)])
            length = random.randrange(CIRCUIT_GRID, 5 * CIRCUIT_GRID, CIRCUIT_GRID)
            nx, ny = x + dx * length, y + dy * length
            draw.line([(x, y), (nx, ny)], fill=CIRCUIT_LINE, width=1)
            x, y = nx, ny
        draw.ellipse([x - 2.5, y - 2.5, x + 2.5, y + 2.5], outline=CIRCUIT_PAD)
    image.save(ROOT / "resources" / "drawables" / "bg_circuit.png", optimize=True)
    print("bg_circuit.png")


def generate_launcher_icon(size: int = 65) -> None:
    scale = 4
    big = size * scale
    image = Image.new("RGB", (big, big), (0, 0, 0))
    draw = ImageDraw.Draw(image)
    pen = 6 * scale
    draw.arc([pen, pen, big - pen, big - pen], -90, 160, fill=(255, 140, 0), width=pen)
    draw.text((big / 2, big / 2), "W", font=time_font(int(big * 0.5)), fill=(255, 255, 255), anchor="mm")
    image.resize((size, size), Image.LANCZOS).save(ROOT / "resources" / "drawables" / "launcher_icon.png")
    print("launcher_icon.png")


if __name__ == "__main__":
    generate_time_font()
    generate_icons()
    generate_topo_background()
    generate_circuit_background()
    generate_launcher_icon()
