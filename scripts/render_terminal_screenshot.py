"""One-off helper: renders realistic-looking terminal-window PNGs from real
captured command output, for use as article screenshots. Not part of the
deployment pipeline -- an authoring tool, kept here for reproducibility.

Usage:
    python3 scripts/render_terminal_screenshot.py <output.png> <title> <<'EOF'
    $ some command
    real output here
    EOF
"""

import sys

from PIL import Image, ImageDraw, ImageFont

FONT_REGULAR = "/usr/share/fonts/truetype/ubuntu/UbuntuMono-R.ttf"
FONT_BOLD = "/usr/share/fonts/truetype/ubuntu/UbuntuMono-B.ttf"

BG = (30, 30, 32)
FG = (223, 225, 226)
PROMPT_COLOR = (97, 214, 117)
TITLE_BAR = (48, 48, 51)
DOT_COLORS = [(255, 95, 86), (255, 189, 46), (39, 201, 63)]

FONT_SIZE = 20
LINE_HEIGHT = 30
PAD_X = 28
PAD_TOP = 56
PAD_BOTTOM = 28
TITLE_BAR_HEIGHT = 40


def render(lines: list[str], title: str, out_path: str) -> None:
    font = ImageFont.truetype(FONT_REGULAR, FONT_SIZE)
    bold_font = ImageFont.truetype(FONT_BOLD, FONT_SIZE)
    title_font = ImageFont.truetype(FONT_REGULAR, 15)

    char_width = font.getlength("M")
    max_chars = max((len(l) for l in lines), default=40)
    width = int(max_chars * char_width) + PAD_X * 2
    width = max(width, 760)
    height = TITLE_BAR_HEIGHT + PAD_TOP - 20 + len(lines) * LINE_HEIGHT + PAD_BOTTOM

    img = Image.new("RGB", (width, height), BG)
    draw = ImageDraw.Draw(img)

    # Title bar
    draw.rectangle([0, 0, width, TITLE_BAR_HEIGHT], fill=TITLE_BAR)
    for i, color in enumerate(DOT_COLORS):
        cx = 22 + i * 24
        draw.ellipse([cx - 7, 13, cx + 7, 27], fill=color)
    tw = draw.textlength(title, font=title_font)
    draw.text(((width - tw) / 2, 12), title, font=title_font, fill=(190, 190, 192))

    # Body
    y = TITLE_BAR_HEIGHT + PAD_TOP - 20
    for line in lines:
        if line.startswith("$ "):
            draw.text((PAD_X, y), "$ ", font=bold_font, fill=PROMPT_COLOR)
            offset = draw.textlength("$ ", font=bold_font)
            draw.text((PAD_X + offset, y), line[2:], font=bold_font, fill=FG)
        else:
            draw.text((PAD_X, y), line, font=font, fill=FG)
        y += LINE_HEIGHT

    img.save(out_path)
    print(f"Saved {out_path} ({width}x{height})")


if __name__ == "__main__":
    out_path, title = sys.argv[1], sys.argv[2]
    content = sys.stdin.read().rstrip("\n")
    render(content.split("\n"), title, out_path)
