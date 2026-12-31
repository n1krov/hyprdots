#!/usr/bin/env python3
"""Normaliza los colores de ~/.cache/wallust/waybar.css para garantizar contraste WCAG 2.1."""
import colorsys
import os
import re
import sys
from pathlib import Path

BEGIN_MARK = "/* BEGIN WCAG_CONTRAST */"
END_MARK = "/* END WCAG_CONTRAST */"
COLOR_RE = re.compile(r"@define-color\s+([A-Za-z0-9_-]+)\s+#([0-9A-Fa-f]{6})\s*;")


def hex_to_rgb(h: str) -> tuple[int, int, int]:
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16))


def rgb_to_hex(rgb: tuple[int, int, int]) -> str:
    return "#{:02x}{:02x}{:02x}".format(*[max(0, min(255, int(round(c)))) for c in rgb])


def rgb_to_hls(rgb: tuple[int, int, int]) -> tuple[float, float, float]:
    return colorsys.rgb_to_hls(rgb[0] / 255.0, rgb[1] / 255.0, rgb[2] / 255.0)


def hls_to_rgb(h: float, l: float, s: float) -> tuple[int, int, int]:
    r, g, b = colorsys.hls_to_rgb(h % 1.0, max(0.0, min(1.0, l)), max(0.0, min(1.0, s)))
    return (int(round(r * 255)), int(round(g * 255)), int(round(b * 255)))


def _lin(c: float) -> float:
    x = c / 255.0
    return x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4


def rel_luminance(rgb: tuple[int, int, int]) -> float:
    r, g, b = rgb
    return 0.2126 * _lin(r) + 0.7152 * _lin(g) + 0.0722 * _lin(b)


def contrast_ratio(a: tuple[int, int, int], b: tuple[int, int, int]) -> float:
    la, lb = rel_luminance(a), rel_luminance(b)
    hi, lo = max(la, lb), min(la, lb)
    return (hi + 0.05) / (lo + 0.05)


def lift_to_contrast(
    rgb: tuple[int, int, int],
    surface: tuple[int, int, int],
    min_ratio: float,
    min_sat: float = 0.0,
    max_sat: float = 0.90,
) -> tuple[int, int, int]:
    h, l, s = rgb_to_hls(rgb)
    if s > 0.04:
        s = max(min_sat, min(max_sat, s))
    else:
        s = min(s, max_sat)

    candidate = hls_to_rgb(h, l, s)
    if contrast_ratio(candidate, surface) >= min_ratio:
        return candidate

    lo, hi = l, 0.98
    best = hls_to_rgb(h, hi, s)
    for _ in range(20):
        mid = (lo + hi) / 2.0
        c = hls_to_rgb(h, mid, s)
        if contrast_ratio(c, surface) >= min_ratio:
            best = c
            hi = mid
        else:
            lo = mid

    # Si con alta saturación todavía no alcanza, suavizar hacia blanco
    if contrast_ratio(best, surface) < min_ratio:
        s_lo, s_hi = 0.0, s
        for _ in range(16):
            mid_s = (s_lo + s_hi) / 2.0
            c = hls_to_rgb(h, 0.94, mid_s)
            if contrast_ratio(c, surface) >= min_ratio:
                best = c
                s_lo = mid_s
            else:
                s_hi = mid_s
    return best


def pick_best_accent(colors: dict[str, str]) -> tuple[int, int, int]:
    order = ["color4", "color6", "color1", "color5", "color3", "color2", "foreground"]
    best_rgb = None
    best_score = -1.0
    for key in order:
        if key not in colors:
            continue
        rgb = hex_to_rgb(colors[key])
        _, l, s = rgb_to_hls(rgb)
        if s < 0.10:
            continue
        # Favorece colores expresivos (saturación) con luminosidad utilizable
        score = s * (1.0 - abs(l - 0.55) * 0.7)
        if score > best_score:
            best_score = score
            best_rgb = rgb
    return best_rgb if best_rgb is not None else hex_to_rgb("#8aadf4")


def build_surface(colors: dict[str, str], accent_rgb: tuple[int, int, int]) -> tuple[int, int, int]:
    bg_hex = colors.get("background", "#181825")
    bg_rgb = hex_to_rgb(bg_hex)
    h, l, s = rgb_to_hls(bg_rgb)
    if s < 0.08:
        ah, _, a_sat = rgb_to_hls(accent_rgb)
        h = ah
        s = min(0.18, a_sat * 0.35)
    else:
        s = min(0.22, s)
    # Rango [0.09, 0.12]: legible tanto sobre fondo #000000 puro como sobre #ffffff
    l = max(0.09, min(0.12, l if 0.09 <= l <= 0.12 else 0.105))
    return hls_to_rgb(h, l, s)


def best_on_color(bg: tuple[int, int, int]) -> tuple[int, int, int]:
    dark = hex_to_rgb("#0b0b0e")
    light = hex_to_rgb("#f8fafc")
    return dark if contrast_ratio(dark, bg) >= contrast_ratio(light, bg) else light


def write_hyprlock_colors(
    out_path: Path,
    surface: tuple[int, int, int],
    text_main: tuple[int, int, int],
    text_muted: tuple[int, int, int],
    ui_accent: tuple[int, int, int],
    ui_urgent: tuple[int, int, int],
    ui_warn: tuple[int, int, int],
    ui_ok: tuple[int, int, int],
) -> None:
    sr, sg, sb = surface
    tr, tg, tb = text_main
    mr, mg, mb = text_muted
    ar, ag, ab = ui_accent
    ur, ug, ub = ui_urgent
    wr, wg, wb = ui_warn
    okr, okg, okb = ui_ok

    muted_hex = rgb_to_hex(text_muted).lstrip("#")
    urgent_hex = rgb_to_hex(ui_urgent).lstrip("#")
    warn_hex = rgb_to_hex(ui_warn).lstrip("#")

    content = "\n".join([
        "# Autogenerado por fix_wallust_contrast.py (WCAG 2.1) — no editar manualmente",
        f"$hl_bg_solid    = rgba({sr}, {sg}, {sb}, 1.0)",
        f"$hl_glass       = rgba({sr}, {sg}, {sb}, 0.72)",
        f"$hl_glass_input = rgba({sr}, {sg}, {sb}, 0.88)",
        f"$hl_pill        = rgba({sr}, {sg}, {sb}, 0.82)",
        f"$hl_border      = rgba({ar}, {ag}, {ab}, 0.55)",
        f"$hl_accent      = rgba({ar}, {ag}, {ab}, 1.0)",
        f"$hl_text        = rgba({tr}, {tg}, {tb}, 1.0)",
        f"$hl_muted       = rgba({mr}, {mg}, {mb}, 1.0)",
        f"$hl_urgent      = rgba({ur}, {ug}, {ub}, 1.0)",
        f"$hl_warn        = rgba({wr}, {wg}, {wb}, 1.0)",
        f"$hl_ok          = rgba({okr}, {okg}, {okb}, 1.0)",
        f'$hl_placeholder = <span foreground="##{muted_hex}">󰌾  Contraseña...</span>',
        f'$hl_fail_text   = <span foreground="##{urgent_hex}"><i>󰀨  $FAIL ($ATTEMPTS)</i></span>',
        f'$hl_check_text  = <span foreground="##{warn_hex}"><i>󰦖  Verificando...</i></span>',
        "",
    ])
    out_path.write_text(content, encoding="utf-8")


def normalize_file(path: Path) -> None:
    text = path.read_text(encoding="utf-8")
    # Quitar bloque previo si existe para mantener idempotencia
    cleaned = re.sub(
        r"\n?" + re.escape(BEGIN_MARK) + r".*?" + re.escape(END_MARK) + r"\n?",
        "\n",
        text,
        flags=re.DOTALL,
    ).rstrip()

    colors = {m.group(1): f"#{m.group(2)}" for m in COLOR_RE.finditer(cleaned)}
    if not colors:
        return

    raw_accent = pick_best_accent(colors)
    surface = build_surface(colors, raw_accent)

    fg_raw = hex_to_rgb(colors.get("foreground", "#e4e4e7"))
    text_main = lift_to_contrast(fg_raw, surface, min_ratio=12.0, min_sat=0.0, max_sat=0.16)
    text_muted = lift_to_contrast(
        hex_to_rgb(colors.get("color7", colors.get("foreground", "#a1a1aa"))),
        surface,
        min_ratio=6.8,
        min_sat=0.0,
        max_sat=0.18,
    )

    ui_accent = lift_to_contrast(raw_accent, surface, min_ratio=6.5, min_sat=0.45, max_sat=0.88)
    accent_on = best_on_color(ui_accent)

    ui_slots = {}
    for i in range(1, 7):
        key = f"color{i}"
        base = hex_to_rgb(colors.get(key, colors.get("foreground", "#cbd5e1")))
        ui_slots[f"ui_c{i}"] = lift_to_contrast(base, surface, min_ratio=6.2, min_sat=0.38, max_sat=0.88)

    ui_urgent = lift_to_contrast(hex_to_rgb("#f87171"), surface, min_ratio=6.0, min_sat=0.55, max_sat=0.90)
    ui_warn = lift_to_contrast(hex_to_rgb("#fbbf24"), surface, min_ratio=8.0, min_sat=0.55, max_sat=0.92)
    ui_ok = lift_to_contrast(hex_to_rgb("#4ade80"), surface, min_ratio=8.0, min_sat=0.45, max_sat=0.85)

    sr, sg, sb = surface
    ar, ag, ab = ui_accent

    lines = [
        BEGIN_MARK,
        f"@define-color bg_solid     {rgb_to_hex(surface)};",
        f"@define-color bg_rgba      rgba({sr}, {sg}, {sb}, 0.90);",
        f"@define-color text_main    {rgb_to_hex(text_main)};",
        f"@define-color text_muted   {rgb_to_hex(text_muted)};",
        f"@define-color subtext0     {rgb_to_hex(text_muted)};",
        f"@define-color ui_accent    {rgb_to_hex(ui_accent)};",
        f"@define-color accent_on    {rgb_to_hex(accent_on)};",
        f"@define-color accent_rgba  rgba({ar}, {ag}, {ab}, 0.52);",
        f"@define-color accent_hover rgba({ar}, {ag}, {ab}, 0.22);",
    ]
    for i in range(1, 7):
        lines.append(f"@define-color ui_c{i} {rgb_to_hex(ui_slots[f'ui_c{i}'])};")
    lines.extend([
        f"@define-color ui_urgent {rgb_to_hex(ui_urgent)};",
        f"@define-color ui_warn   {rgb_to_hex(ui_warn)};",
        f"@define-color ui_ok     {rgb_to_hex(ui_ok)};",
        END_MARK,
    ])

    new_text = cleaned + "\n\n" + "\n".join(lines) + "\n"
    path.write_text(new_text, encoding="utf-8")
    write_hyprlock_colors(
        path.parent / "hyprlock.conf",
        surface=surface,
        text_main=text_main,
        text_muted=text_muted,
        ui_accent=ui_accent,
        ui_urgent=ui_urgent,
        ui_warn=ui_warn,
        ui_ok=ui_ok,
    )


if __name__ == "__main__":
    default_path = Path(os.environ.get("HOME", ".")) / ".cache" / "wallust" / "waybar.css"
    target = Path(sys.argv[1]) if len(sys.argv) > 1 else default_path
    if target.is_file():
        normalize_file(target)
