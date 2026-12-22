"""Write brand/logo.svg: the LASER TAG wordmark as outlined paths.

The outlines come from fonts/DigitalGalaxy-Regular.ttf, so the logo does not
need the font installed. Run from the site root:

    python3 brand/make-logo.py fonts/DigitalGalaxy-Regular.ttf brand/logo.svg
    python3 brand/make-logo.py fonts/DigitalGalaxy-Regular.ttf brand/logo-reversed.svg 0C0C0C

The optional third argument is the ink colour (hex, no #). The default is
Signal, FFFFFF. Use 0C0C0C (Night) for the reversed logo on a Signal ground.

Requires fonttools (pip install fonttools). Do not edit logo.svg by hand.
"""
import sys

from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont

TEXT = "LASER TAG"
CAP_HEIGHT = 60      # logo units; the height of the capital letters
PAD = 30             # one quarter of the 120-unit logo height, on every side
CHAMFER = 12         # top-right corner cut of the frame
STROKE = 2           # frame outline width
TRACKING_EM = 0.08   # letter-spacing, in em of the font


def build(font_path, out_path, ink):
    font = TTFont(font_path)
    glyphs = font.getGlyphSet()
    cmap = font.getBestCmap()
    advances = font["hmtx"]
    upm = font["head"].unitsPerEm
    scale = CAP_HEIGHT / font["OS/2"].sCapHeight
    tracking = TRACKING_EM * upm * scale

    segments = []
    x = 0.0
    for char in TEXT:
        glyph = cmap[ord(char)]
        if char != " ":
            pen = SVGPathPen(glyphs, ntos=lambda v: f"{v:.2f}".rstrip("0").rstrip(".") or "0")
            glyphs[glyph].draw(TransformPen(pen, (scale, 0, 0, -scale, x, 0)))
            commands = pen.getCommands()
            if commands:
                segments.append(commands)
        x += advances[glyph][0] * scale + tracking
    text_width = x - tracking

    frame_w = text_width + 2 * PAD
    frame_h = CAP_HEIGHT + 2 * PAD
    frame_d = f"M0 0 H{frame_w - CHAMFER:.2f} L{frame_w:.2f} {CHAMFER} V{frame_h} H0 Z"
    margin = STROKE / 2

    svg = (
        f'<svg xmlns="http://www.w3.org/2000/svg" '
        f'viewBox="{-margin:g} {-margin:g} {frame_w + STROKE:.2f} {frame_h + STROKE:g}" '
        f'width="{frame_w + STROKE:.0f}" height="{frame_h + STROKE:.0f}" '
        f'role="img" aria-label="Laser Tag">\n'
        f'  <title>Laser Tag</title>\n'
        f'  <path d="{frame_d}" fill="none" stroke="#{ink}" '
        f'stroke-width="{STROKE}" stroke-linejoin="miter"/>\n'
        f'  <g fill="#{ink}" transform="translate({PAD} {PAD + CAP_HEIGHT})">\n'
        f'    <path d="{" ".join(segments)}"/>\n'
        f'  </g>\n'
        f'</svg>\n'
    )
    with open(out_path, "w", encoding="utf-8") as handle:
        handle.write(svg)


if __name__ == "__main__":
    if len(sys.argv) not in (3, 4):
        sys.exit("usage: make-logo.py FONT.ttf OUT.svg [INK_HEX]")
    build(sys.argv[1], sys.argv[2], sys.argv[3] if len(sys.argv) == 4 else "FFFFFF")
