"""Macht aus den PNGs von build_rezepte.py die Bilder der App.

python rezepte_zu_webp.py <ordner mit png>
Schreibt app/assets/recipes/<id>.webp (800 × 600). Farbe und Kontrast werden
leicht angehoben, weil AgX die Speisen etwas blass zeichnet.
"""

import glob
import os
import sys

from PIL import Image, ImageEnhance

ZIEL = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "app", "assets", "recipes")
os.makedirs(ZIEL, exist_ok=True)
for quelle in sorted(glob.glob(os.path.join(sys.argv[1], "*.png"))):
    bild = Image.open(quelle).convert("RGB")
    bild = ImageEnhance.Brightness(bild).enhance(1.06)
    bild = ImageEnhance.Color(bild).enhance(1.28)
    bild = ImageEnhance.Contrast(bild).enhance(1.08)
    name = os.path.splitext(os.path.basename(quelle))[0]
    ziel = os.path.join(ZIEL, name + ".webp")
    bild.save(ziel, quality=76, method=6)
    print(name, os.path.getsize(ziel) // 1024, "KB")
