#!/usr/bin/env python3
"""Erzeugt das App-Icon für Android, iOS und Web aus einer Zeichnung.

Motiv: ein Holzregal mit Einmachglas, Wasserflasche und Konserve auf
salbeigrünem Grund (Farbwelt aus lib/core/theme.dart). Bewusst flach und
ohne Schrift, damit es auch in 20 px noch erkennbar bleibt.

Aufruf (aus app/):  python3 tool/make_icons.py
Braucht Pillow (pip install Pillow). Die erzeugten PNGs werden eingecheckt,
der Build braucht das Skript also nicht.
"""

from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
S = 2048  # Zeichenfläche; wird für jede Größe herunterskaliert (Glättung).

GREEN_TOP = (98, 132, 96)
GREEN_BOTTOM = (64, 94, 66)
WOOD = (200, 154, 99)
WOOD_DARK = (150, 108, 64)
GLASS = (244, 236, 216)
LID = (200, 85, 61)
FRUIT = (214, 120, 70)
WATER = (142, 197, 232)
WATER_CAP = (60, 110, 160)
CAN = (224, 165, 38)
CAN_BAND = (246, 231, 196)


def background(size):
    img = Image.new("RGB", (size, size))
    d = ImageDraw.Draw(img)
    for y in range(size):
        t = y / (size - 1)
        c = tuple(round(a + (b - a) * t) for a, b in zip(GREEN_TOP, GREEN_BOTTOM))
        d.line([(0, y), (size, y)], fill=c)
    return img


def motif(scale=1.0):
    """Regal samt Inhalt auf transparenter Fläche S×S, mittig.

    scale < 1 verkleinert das Motiv (Sicherheitszone adaptiver Icons)."""
    layer = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)

    def r(v):
        return round(S / 2 + (v - S / 2) * scale)

    def box(x0, y0, x1, y1, fill, radius=0):
        d.rounded_rectangle([r(x0), r(y0), r(x1), r(y1)], radius=round(radius * scale), fill=fill)

    # Seitenwangen und Böden
    box(430, 420, 520, 1660, WOOD_DARK, 30)
    box(1528, 420, 1618, 1660, WOOD_DARK, 30)
    for y in (420, 1010, 1580):
        box(400, y, 1648, y + 90, WOOD, 28)

    # Oberes Fach: Einmachglas, Wasserflasche
    box(600, 640, 960, 1010, GLASS, 70)       # Glas
    box(640, 780, 920, 960, FRUIT, 50)        # Inhalt
    box(580, 560, 980, 660, LID, 36)          # Deckel
    box(1100, 640, 1380, 1010, WATER, 90)     # Flasche
    box(1180, 540, 1300, 650, WATER, 30)      # Hals
    box(1165, 480, 1315, 560, WATER_CAP, 24)  # Verschluss

    # Unteres Fach: zwei Konserven, kleines Glas
    for x in (590, 900):
        box(x, 1250, x + 270, 1580, CAN, 36)
        box(x, 1340, x + 270, 1480, CAN_BAND, 0)
    box(1230, 1290, 1460, 1580, GLASS, 60)
    box(1210, 1220, 1480, 1300, LID, 30)
    return layer


def full_icon(size, scale=1.25):
    img = background(S).convert("RGBA")
    img.alpha_composite(motif(scale))
    return img.convert("RGB").resize((size, size), Image.LANCZOS)


def save(img, rel):
    path = ROOT / rel
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path, optimize=True)


def main():
    # iOS: ohne Transparenz, Apple rundet die Ecken selbst.
    ios = "ios/Runner/Assets.xcassets/AppIcon.appiconset/"
    for name, px in {
        "Icon-App-20x20@1x.png": 20, "Icon-App-20x20@2x.png": 40,
        "Icon-App-20x20@3x.png": 60, "Icon-App-29x29@1x.png": 29,
        "Icon-App-29x29@2x.png": 58, "Icon-App-29x29@3x.png": 87,
        "Icon-App-40x40@1x.png": 40, "Icon-App-40x40@2x.png": 80,
        "Icon-App-40x40@3x.png": 120, "Icon-App-60x60@2x.png": 120,
        "Icon-App-60x60@3x.png": 180, "Icon-App-76x76@1x.png": 76,
        "Icon-App-76x76@2x.png": 152, "Icon-App-83.5x83.5@2x.png": 167,
        "Icon-App-1024x1024@1x.png": 1024,
    }.items():
        save(full_icon(px), ios + name)

    # Android: klassisches Icon (ältere Geräte) und adaptives Vordergrundbild.
    res = "android/app/src/main/res/"
    dens = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}
    for dn, f in dens.items():
        save(full_icon(round(48 * f), scale=1.1), f"{res}mipmap-{dn}/ic_launcher.png")
        # 108 dp Fläche, sichtbar sind die inneren 72 dp (Maske); bei
        # scale 0.95 bleibt das Motiv in der sicheren Zone von 66 dp.
        fg = motif(scale=0.95).resize((round(108 * f),) * 2, Image.LANCZOS)
        save(fg, f"{res}mipmap-{dn}/ic_launcher_foreground.png")

    # Web
    save(full_icon(192), "web/icons/Icon-192.png")
    save(full_icon(512), "web/icons/Icon-512.png")
    save(full_icon(192, scale=0.9), "web/icons/Icon-maskable-192.png")
    save(full_icon(512, scale=0.9), "web/icons/Icon-maskable-512.png")
    save(full_icon(32), "web/favicon.png")

    # Vorschau für die Doku
    save(full_icon(1024), "../art/icon/app-icon-1024.png")


if __name__ == "__main__":
    main()
