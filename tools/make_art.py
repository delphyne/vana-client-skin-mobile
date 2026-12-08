#!/usr/bin/env python3
"""Draws the skin's sprites into art/: flat plates, pills and lines in the skin's colours.

    python3 -I tools/make_art.py

The standard library only: the shapes are rounded rectangles rasterised with a signed distance (so their edges are
smooth) and written as PNGs with zlib. Each sprite is drawn at twice the size the client lays it out at (its logical
size, `ui.skin.list().sprites` in the client), and the nine-slice insets the mod gives with it are in SLICES.
Run it again after changing a colour here; the PNGs are committed, so the mod needs no build step.
"""
import os
import struct
import zlib

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "art")
PX = 2  # pixels per logical pixel


def rgba(hex_, a=255):
    hex_ = hex_.lstrip("#")
    return (int(hex_[0:2], 16), int(hex_[2:4], 16), int(hex_[4:6], 16), a)


# The board's colours (README: the look).
CHARCOAL = "#0a1118"
SURFACE = "#14212c"
BRONZE = "#b88b49"
GOLD = "#e4c077"
FOCUS = "#79b8ec"
EDGE = "#5a6772"
SELECTED = "#2a5a86"
HP, MP, TP = "#e94c5b", "#419ee6", "#dba13b"
CAST, EXPERIENCE, RECAST = "#a57ce8", "#c86ed2", "#9aa6b0"
GOOD, BAD = "#5fc27a", "#e94c5b"


def png(path, w, h, px):
    raw = b"".join(b"\x00" + bytes(v for p in px[y * w:(y + 1) * w] for v in p) for y in range(h))

    def chunk(kind, data):
        body = kind + data
        return struct.pack(">I", len(data)) + body + struct.pack(">I", zlib.crc32(body) & 0xFFFFFFFF)

    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0))
                + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


def over(dst, src, cover=1.0):
    """`src` over `dst` (both straight RGBA), `cover` of a pixel."""
    sa = src[3] / 255 * cover
    da = dst[3] / 255
    a = sa + da * (1 - sa)
    if a <= 0:
        return (0, 0, 0, 0)
    return tuple(round((src[i] * sa + dst[i] * da * (1 - sa)) / a) for i in range(3)) + (round(a * 255),)


def inside(x, y, w, h, r):
    """How far (x, y) is inside a w x h rectangle with corners of radius r (negative outside), in pixels."""
    qx, qy = abs(x - w / 2) - (w / 2 - r), abs(y - h / 2) - (h / 2 - r)
    return -(((max(qx, 0) ** 2 + max(qy, 0) ** 2) ** 0.5) + min(max(qx, qy), 0) - r)


def plate(w, h, radius, fill=None, line=None, width=1, under=None, under_width=2):
    """A rounded rectangle of w x h logical pixels: `fill`, a `line` of `width` inside its edge, and `under`, a rule
    along its bottom edge (a tab's mark). Colours are RGBA tuples; None leaves the part out."""
    pw, ph, r, lw = w * PX, h * PX, radius * PX, width * PX
    px = []
    for y in range(ph):
        for x in range(pw):
            d = inside(x + 0.5, y + 0.5, pw, ph, r)
            cover = min(max(d + 0.5, 0), 1)
            c = (0, 0, 0, 0)
            if cover > 0:
                if fill:
                    c = over(c, fill, cover)
                if line:
                    c = over(c, line, cover * min(max(lw + 0.5 - d, 0), 1))
            if under and y >= ph - under_width * PX:
                c = over(c, under)
            px.append(c)
    return pw, ph, px


def save(name, sprite):
    path = os.path.join(OUT, name + ".png")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    png(path, *sprite)


def main():
    # Bars: a dark pill for the track, the kind's colour for what is filled. 192 x 24 logical, as the pack's.
    for kind, colour in [("hp", HP), ("mp", MP), ("tp", TP), ("cast", CAST), ("experience", EXPERIENCE),
                         ("recast", RECAST)]:
        save(f"gauges/{kind}_empty", plate(192, 24, 12, fill=rgba("#05090d", 240), line=rgba(EDGE, 150), width=1.5))
        save(f"gauges/{kind}_full", plate(192, 24, 12, fill=rgba(colour)))
    # Buttons: 160 x 40 logical, corners of 4.
    for state, fill, line in [
        ("normal", rgba(CHARCOAL), rgba(EDGE)),
        ("hover", rgba(SURFACE), rgba(BRONZE)),
        ("pressed", rgba(SELECTED, 200), rgba(FOCUS)),
        ("selected", rgba(SELECTED), rgba(FOCUS)),
        ("disabled", rgba(CHARCOAL, 150), rgba(EDGE, 110)),
        ("danger", rgba(CHARCOAL), rgba(BAD)),
        ("confirm", rgba(CHARCOAL), rgba(GOOD)),
    ]:
        save(f"controls/button_{state}", plate(160, 40, 4, fill=fill, line=line))
    # Text fields: 256 x 36 logical.
    for state, line in [("normal", rgba(EDGE)), ("focused", rgba(FOCUS)), ("invalid", rgba(BAD))]:
        save(f"controls/input_{state}", plate(256, 36, 4, fill=rgba(CHARCOAL), line=line))
    # Check boxes: 24 x 24 logical; on is the selected fill with a lighter middle.
    save("controls/checkbox_off", plate(24, 24, 4, fill=rgba(CHARCOAL), line=rgba(EDGE)))
    w, h, px = plate(24, 24, 4, fill=rgba(SELECTED), line=rgba(FOCUS))
    _, _, dot = plate(24, 24, 4)
    for y in range(h):
        for x in range(w):
            if inside(x + 0.5, y + 0.5, w, h, 4 * PX) > 7 * PX:
                px[y * w + x] = over(px[y * w + x], rgba("#ffffff", 235))
    save("controls/checkbox_on", (w, h, px))
    print("art written to", os.path.normpath(OUT))


if __name__ == "__main__":
    main()
