#!/usr/bin/env python3
"""Generates the Solaire Glass Plasma style (SVG frames) and the light colour
scheme. Output goes into profile/airootfs. Re-run after changing colours.
    python3 tools/make-theme-assets.py
"""
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent / "profile" / "airootfs" / "usr" / "share"
THEME = ROOT / "plasma" / "desktoptheme" / "solaire-glass"

FRAME_PARTS = ["topleft", "top", "topright", "left", "center", "right", "bottomleft", "bottom", "bottomright"]


def frame(prefix, R, fill, border, highlight, margins, ox, oy, mask=False):
    """Return SVG groups for one 9-slice frame, laid out on a 3x3 grid of R-sized cells."""
    out = []
    p = f"{prefix}-" if prefix else ""
    if mask:
        p = f"{p}mask-" if prefix else "mask-"
        fill, border, highlight = "#000000", None, None
    for i, part in enumerate(FRAME_PARTS):
        cx, cy = ox + (i % 3) * R, oy + (i // 3) * R
        x0, y0, x1, y1 = cx, cy, cx + R, cy + R
        shapes = [f'<rect x="{x0}" y="{y0}" width="{R}" height="{R}" fill="#000" opacity="0"/>']
        if part == "topleft":
            shapes.append(f'<path d="M{x0},{y1} A{R},{R} 0 0 1 {x1},{y0} L{x1},{y1} Z" fill="{fill}"/>')
            if border:
                shapes.append(f'<path d="M{x0+0.5},{y1} A{R-0.5},{R-0.5} 0 0 1 {x1},{y0+0.5}" fill="none" stroke="{highlight}" stroke-width="1"/>')
        elif part == "topright":
            shapes.append(f'<path d="M{x0},{y0} A{R},{R} 0 0 1 {x1},{y1} L{x0},{y1} Z" fill="{fill}"/>')
            if border:
                shapes.append(f'<path d="M{x0},{y0+0.5} A{R-0.5},{R-0.5} 0 0 1 {x1-0.5},{y1}" fill="none" stroke="{highlight}" stroke-width="1"/>')
        elif part == "bottomleft":
            shapes.append(f'<path d="M{x1},{y1} A{R},{R} 0 0 1 {x0},{y0} L{x1},{y0} Z" fill="{fill}"/>')
            if border:
                shapes.append(f'<path d="M{x1},{y1-0.5} A{R-0.5},{R-0.5} 0 0 1 {x0+0.5},{y0}" fill="none" stroke="{border}" stroke-width="1"/>')
        elif part == "bottomright":
            shapes.append(f'<path d="M{x1},{y0} A{R},{R} 0 0 1 {x0},{y1} L{x0},{y0} Z" fill="{fill}"/>')
            if border:
                shapes.append(f'<path d="M{x1-0.5},{y0} A{R-0.5},{R-0.5} 0 0 1 {x0},{y1-0.5}" fill="none" stroke="{border}" stroke-width="1"/>')
        else:
            shapes.append(f'<rect x="{x0}" y="{y0}" width="{R}" height="{R}" fill="{fill}"/>')
            if border:
                edge = {"top": (x0, y0 + 0.5, x1, y0 + 0.5, highlight), "bottom": (x0, y1 - 0.5, x1, y1 - 0.5, border),
                        "left": (x0 + 0.5, y0, x0 + 0.5, y1, border), "right": (x1 - 0.5, y0, x1 - 0.5, y1, border)}.get(part)
                if edge:
                    shapes.append(f'<line x1="{edge[0]}" y1="{edge[1]}" x2="{edge[2]}" y2="{edge[3]}" stroke="{edge[4]}" stroke-width="1"/>')
        out.append(f'<g id="{p}{part}">' + "".join(shapes) + "</g>")
    if not mask:
        hx = ox + 3 * R + 10
        for j, (name, v) in enumerate(margins.items()):
            w, h = (v, 2) if name in ("left", "right") else (2, v)
            out.append(f'<rect id="{prefix + "-" if prefix else ""}hint-{name}-margin" x="{hx + j * 30}" y="{oy}" width="{w}" height="{h}" fill="#000" opacity="0"/>')
    return out


def _qt_safe(text):
    """Qt's SVG renderer doesn't understand rgba(); use hex + *-opacity instead."""
    import re
    def rep(m):
        attr, r, g, b, a = m.group(1), *map(int, m.group(2, 3, 4)), m.group(5)
        return f'{attr}="#{r:02x}{g:02x}{b:02x}" {attr}-opacity="{a}"'
    return re.sub(r'(fill|stroke)="rgba\((\d+),(\d+),(\d+),([0-9.]+)\)"', rep, text)


def svg(groups, w, h):
    return _qt_safe(f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">\n'
            + "\n".join(groups) + "\n</svg>\n")


def build_file(path, prefixes, R, fill, border, highlight, margins):
    groups, y = [], 0
    for pre in prefixes:
        groups += frame(pre, R, fill, border, highlight, margins, 0, y)
        groups += frame(pre, R, fill, border, highlight, margins, 3 * R + 160, y, mask=True)
        y += 3 * R + 10
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(svg(groups, 6 * R + 200, y))


GLASS = dict(fill="rgba(26,18,36,0.58)", border="rgba(255,220,180,0.30)", highlight="rgba(255,255,255,0.38)")
GLASS_PANEL = dict(fill="rgba(22,14,36,0.42)", border="rgba(255,214,170,0.18)", highlight="rgba(255,255,255,0.22)")

for sub in ("", "translucent/"):
    build_file(THEME / sub / "dialogs/background.svg", [""], 16, **GLASS, margins=dict(top=10, bottom=10, left=10, right=10))
    build_file(THEME / sub / "widgets/tooltip.svg", [""], 12, **GLASS, margins=dict(top=8, bottom=8, left=10, right=10))
    build_file(THEME / sub / "widgets/background.svg", [""], 22, **GLASS, margins=dict(top=12, bottom=12, left=12, right=12))
    build_file(THEME / sub / "widgets/panel-background.svg", ["", "north", "south", "east", "west"], 18, **GLASS_PANEL,
               margins=dict(top=4, bottom=4, left=8, right=8))

(THEME / "metadata.json").write_text("""{
    "KPackageStructure": "Plasma/Theme",
    "KPlugin": {
        "Authors": [ { "Name": "SolaireOS" } ],
        "Description": "Frosted, warm-tinted glass panels and popups",
        "Id": "solaire-glass",
        "License": "GPL-2.0-or-later",
        "Name": "Solaire Glass",
        "Version": "1.0"
    },
    "X-Plasma-API": "5.0"
}
""")

# ---- colour schemes ----
dark = (ROOT / "color-schemes" / "SolaireDark.colors").read_text()
(THEME / "colors").write_text(dark)

swap = {
    "BackgroundNormal=24,19,31": "BackgroundNormal=247,242,238",
    "BackgroundAlternate=31,24,40": "BackgroundAlternate=239,231,224",
    "BackgroundNormal=20,16,25": "BackgroundNormal=255,255,255",
    "BackgroundAlternate=26,20,34": "BackgroundAlternate=247,242,238",
    "BackgroundNormal=31,24,40": "BackgroundNormal=239,231,224",
    "BackgroundAlternate=42,33,54": "BackgroundAlternate=230,220,212",
    "ForegroundNormal=244,238,248": "ForegroundNormal=31,21,48",
    "ForegroundInactive=185,173,198": "ForegroundInactive=94,78,108",
    "ForegroundActive=255,138,77": "ForegroundActive=194,85,28",
    "DecorationFocus=255,138,77": "DecorationFocus=194,85,28",
    "DecorationHover=255,138,77": "DecorationHover=194,85,28",
    "ForegroundLink=255,157,102": "ForegroundLink=168,67,26",
    "ForegroundPositive=127,212,143": "ForegroundPositive=47,106,18",
    "activeBackground=24,19,31": "activeBackground=247,242,238",
    "activeForeground=244,238,248": "activeForeground=31,21,48",
    "inactiveBackground=20,16,25": "inactiveBackground=239,231,224",
    "inactiveForeground=185,173,198": "inactiveForeground=94,78,108",
}
light = dark.replace("ColorScheme=SolaireDark", "ColorScheme=SolaireLight").replace("Name=Solaire Dark", "Name=Solaire Light")
for a, b in swap.items():
    light = light.replace(a, b)
# Selection stays amber; its text stays dark on amber (good contrast)
light = light.replace("[Colors:Selection]\nBackgroundAlternate=232,118,47\nBackgroundNormal=255,138,77",
                      "[Colors:Selection]\nBackgroundAlternate=168,67,26\nBackgroundNormal=194,85,28")
light = light.replace("ForegroundNormal=26,16,40\nForegroundPositive=20,80,30", "ForegroundNormal=255,255,255\nForegroundPositive=20,80,30")
(ROOT / "color-schemes" / "SolaireLight.colors").write_text(light)
print("theme assets written to", THEME)
