#!/usr/bin/env python3
"""Genera un wallpaper táctico minimalista (obsidiana + rojo sangre) en PNG."""
import math
import os
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

W, H = 1920, 1080


def make_radial_bg() -> Image.Image:
    lw, lh = 240, 135
    img = Image.new("RGB", (lw, lh))
    px = img.load()
    cx, cy = lw / 2.0, lh / 2.0
    max_d = math.hypot(cx, cy)
    for y in range(lh):
        dy = y - cy
        for x in range(lw):
            t = min(1.0, math.hypot(x - cx, dy) / max_d)
            e = t ** 1.35
            # Centro obsidiana con tinte rojo sutil -> bordes negro carbón
            r = int(20 * (1 - e) + 5 * e)
            g = int(8 * (1 - e) + 5 * e)
            b = int(10 * (1 - e) + 7 * e)
            px[x, y] = (r, g, b)
    return img.resize((W, H), Image.Resampling.BICUBIC).convert("RGBA")


def hex_points(cx: float, cy: float, radius: float, rot_deg: float = 30.0):
    pts = []
    for i in range(6):
        ang = math.radians(rot_deg + i * 60)
        pts.append((cx + radius * math.cos(ang), cy + radius * math.sin(ang)))
    return pts


def generate(out_path: Path) -> None:
    out_path.parent.mkdir(parents=True, exist_ok=True)
    base = make_radial_bg()

    # Grilla táctica ultra-sutil y líneas de escaneo
    grid = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(grid)
    step = 60
    for x in range(0, W, step):
        gd.line([(x, 0), (x, H)], fill=(127, 29, 29, 18), width=1)
    for y in range(0, H, step):
        gd.line([(0, y), (W, y)], fill=(127, 29, 29, 18), width=1)
    # Puntos en intersecciones
    for y in range(0, H, step * 2):
        for x in range(0, W, step * 2):
            gd.rectangle([x - 1, y - 1, x + 1, y + 1], fill=(185, 28, 28, 36))
    # Scanlines casi imperceptibles
    for y in range(0, H, 4):
        gd.line([(0, y), (W, y)], fill=(0, 0, 0, 26), width=1)
    base = Image.alpha_composite(base, grid)

    cx, cy = W // 2, H // 2

    # Brillo rojo contenido detrás del emblema
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gld = ImageDraw.Draw(glow)
    gld.ellipse([cx - 260, cy - 260, cx + 260, cy + 260], fill=(153, 27, 27, 68))
    gld.polygon(hex_points(cx, cy, 200), outline=(220, 38, 38, 120), width=4)
    glow = glow.filter(ImageFilter.GaussianBlur(radius=42))
    base = Image.alpha_composite(base, glow)

    # Emblema geométrico táctico centrado
    hud = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hud)

    # Anillos exteriores finos
    for r, col, w in [
        (360, (127, 29, 29, 75), 1),
        (310, (153, 27, 27, 95), 1),
        (250, (92, 13, 18, 140), 2),
        (115, (185, 28, 28, 150), 1),
        (28, (220, 38, 38, 190), 2),
    ]:
        hd.ellipse([cx - r, cy - r, cx + r, cy + r], outline=col, width=w)

    # Arcos parciales tácticos
    for start, end, r, col, w in [
        (-25, 45, 282, (220, 38, 38, 175), 3),
        (155, 225, 282, (220, 38, 38, 175), 3),
        (70, 110, 336, (185, 28, 28, 130), 2),
        (250, 290, 336, (185, 28, 28, 130), 2),
    ]:
        hd.arc([cx - r, cy - r, cx + r, cy + r], start=start, end=end, fill=col, width=w)

    # Hexágonos concéntricos
    hd.polygon(hex_points(cx, cy, 200), outline=(185, 28, 28, 185), width=2)
    hd.polygon(hex_points(cx, cy, 168), outline=(127, 29, 29, 135), width=1)
    hd.polygon(hex_points(cx, cy, 70, rot_deg=0.0), outline=(220, 38, 38, 165), width=2)

    # Retícula central (eje horizontal y vertical con gap)
    for dx in (-1, 1):
        hd.line([(cx + dx * 44, cy), (cx + dx * 150, cy)], fill=(185, 28, 28, 140), width=1)
        hd.line([(cx + dx * 292, cy), (cx + dx * 410, cy)], fill=(127, 29, 29, 110), width=1)
        hd.line([(cx + dx * 424, cy), (cx + dx * 438, cy)], fill=(220, 38, 38, 190), width=2)
    for dy in (-1, 1):
        hd.line([(cx, cy + dy * 44), (cx, cy + dy * 150)], fill=(185, 28, 28, 140), width=1)
        hd.line([(cx, cy + dy * 292), (cx, cy + dy * 380)], fill=(127, 29, 29, 110), width=1)
    # Punto central carmesí
    hd.ellipse([cx - 5, cy - 5, cx + 5, cy + 5], fill=(220, 38, 38, 235))

    # Ticks radiales sobre el anillo de 310px
    for deg in range(0, 360, 15):
        ang = math.radians(deg)
        inner = 302 if deg % 45 == 0 else 306
        outer = 318 if deg % 45 == 0 else 313
        col = (220, 38, 38, 165) if deg % 90 == 0 else (127, 29, 29, 110)
        hd.line(
            [
                (cx + inner * math.cos(ang), cy + inner * math.sin(ang)),
                (cx + outer * math.cos(ang), cy + outer * math.sin(ang)),
            ],
            fill=col,
            width=2 if deg % 90 == 0 else 1,
        )

    # Escuadras HUD minimalistas en las 4 esquinas
    pad = 54
    arm = 58
    for sx, sy in [(1, 1), (-1, 1), (1, -1), (-1, -1)]:
        x0 = pad if sx == 1 else W - pad
        y0 = pad if sy == 1 else H - pad
        hd.line([(x0, y0), (x0 + sx * arm, y0)], fill=(153, 27, 27, 175), width=2)
        hd.line([(x0, y0), (x0, y0 + sy * arm)], fill=(153, 27, 27, 175), width=2)
        # Acento rojo vivo en la esquina
        hd.line([(x0, y0), (x0 + sx * 16, y0)], fill=(220, 38, 38, 230), width=3)
        hd.line([(x0, y0), (x0, y0 + sy * 16)], fill=(220, 38, 38, 230), width=3)
        # Micro barra decorativa
        mx = x0 + sx * 70
        hd.rectangle(
            [min(mx, mx + sx * 24), y0 - 1, max(mx, mx + sx * 24), y0 + 1],
            fill=(127, 29, 29, 120),
        )

    base = Image.alpha_composite(base, hud).convert("RGB")
    base.save(out_path, format="PNG", optimize=False)


if __name__ == "__main__":
    default_out = Path(os.environ.get("HOME", ".")) / ".cache" / "hypr-theme" / "hacker_wallpaper.png"
    target = Path(sys.argv[1]) if len(sys.argv) > 1 else default_out
    generate(target)
