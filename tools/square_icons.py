"""Puts TDF's document-shaped icons on a full square, because Lomiri and the OpenStore round icons themselves.
Reads the original icons from git (HEAD~ or the commit given) so running it twice doesn't nest them.
Usage: python3 -I tools/square_icons.py [source-commit]
"""
import re, subprocess, sys, os
SRC = sys.argv[1] if len(sys.argv) > 1 else "f72452d"
NAMES = ["base", "calc", "draw", "impress", "main", "math", "startcenter", "writer"]
SCALE = 0.72
off = (32 - 32 * SCALE) / 2
for n in NAMES:
    svg = subprocess.run(["git", "show", f"{SRC}:icons/{n}.svg"], capture_output=True, text=True, encoding="utf-8", check=True).stdout
    inner = re.search(r"<svg[^>]*>(.*)</svg>", svg, re.S).group(1)
    inner = re.sub(r'id="([^"]+)"', lambda m: f'id="{n}-{m.group(1)}"', inner)
    inner = re.sub(r"url\(#([^)]+)\)", lambda m: f"url(#{n}-{m.group(1)})", inner)
    inner = re.sub(r'xlink:href="#([^"]+)"', lambda m: f'xlink:href="#{n}-{m.group(1)}"', inner)
    out = f'''<?xml version="1.0" encoding="UTF-8"?>
<!-- The Document Foundation's {n} icon (MPL-2.0 / CC-BY-SA), centred on a square: Lomiri rounds the corners. -->
<svg width="256" height="256" version="1.1" viewBox="0 0 32 32" xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink">
<defs><linearGradient id="sq-bg" x1="0" y1="0" x2="0" y2="32" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#ffffff"/><stop offset="1" stop-color="#e6eaef"/></linearGradient></defs>
<rect width="32" height="32" fill="url(#sq-bg)"/>
<path d="M0 0H32L0 32Z" fill="#ffffff" fill-opacity=".35"/>
<g transform="translate({off:.2f} {off + 0.4:.2f}) scale({SCALE})" opacity=".18"><path d="M3 4a4 4 0 0 1 4-4h13l9 9v19a4 4 0 0 1-4 4H7a4 4 0 0 1-4-4z" fill="#0b1f33" transform="translate(0 .8)"/></g>
<g transform="translate({off:.2f} {off:.2f}) scale({SCALE})">{inner}</g>
</svg>
'''
    open(os.path.join("icons", f"{n}.svg"), "w", encoding="utf-8", newline="\n").write(out)
    print("wrote", n)
