#!/usr/bin/env python3
"""hypr-keys — Visor dinámico de atajos de Hyprland (GTK4 flotante + CLI).

Lee directamente ~/.config/hypr/conf/keybinds.lua para mantenerse siempre
sincronizado con los atajos reales y adapta sus colores al tema activo
(`default` con Wallust Dynamic Glass o `hacker` RedTeam HUD).
"""

from __future__ import annotations

import argparse
import json
import os
import re
import sys
import unicodedata
from dataclasses import asdict, dataclass, field
from pathlib import Path

APP_ID = "dev.hyprdots.hyprkeys"

KEY_LABELS = {
    "return": "Enter",
    "print": "Print",
    "xf86audiomute": "Mute",
    "xf86audiomicmute": "Mic Mute",
    "xf86audioraisevolume": "Vol +",
    "xf86audiolowervolume": "Vol -",
    "xf86monbrightnessup": "Brillo +",
    "xf86monbrightnessdown": "Brillo -",
    "mouse:272": "Click Izq",
    "mouse:273": "Click Der",
    "mouse_down": "Scroll ↓",
    "mouse_up": "Scroll ↑",
    "left": "←",
    "right": "→",
    "up": "↑",
    "down": "↓",
}

DEFAULT_CAT_ICON = "󰌌"
FALLBACK_SECTION_TITLE = "Otros"


@dataclass
class KeyEntry:
    keys: str
    desc: str
    raw: bool = False


@dataclass
class KeySection:
    icon: str
    title: str
    entries: list[KeyEntry] = field(default_factory=list)


def strip_accents(text: str) -> str:
    norm = unicodedata.normalize("NFKD", text)
    return "".join(ch for ch in norm if not unicodedata.combining(ch))


def normalize_search(text: str) -> str:
    return strip_accents(text).lower().strip()


def resolve_keybinds_path(override: str | None) -> Path:
    if override:
        return Path(override).expanduser()
    deployed = Path.home() / ".config" / "hypr" / "conf" / "keybinds.lua"
    if deployed.is_file():
        return deployed
    repo_fallback = Path(__file__).resolve().parents[1] / "conf" / "keybinds.lua"
    if repo_fallback.is_file():
        return repo_fallback
    return deployed


def detect_theme(override: str | None) -> str:
    if override:
        return override
    current = Path.home() / ".cache" / "hypr-theme" / "current"
    if current.is_file():
        name = current.read_text(encoding="utf-8", errors="ignore").strip().split()[:1]
        if name:
            return name[0]
    return "default"


def prettify_key_expr(expr: str, main_mod: str) -> str:
    expr = expr.strip()
    # Resuelve concatenaciones Lua: mainMod .. " + Return" o "ALT + E"
    parts: list[str] = []
    for token in expr.split(".."):
        t = token.strip()
        if t == "mainMod":
            parts.append(main_mod)
        elif (t.startswith('"') and t.endswith('"')) or (t.startswith("'") and t.endswith("'")):
            parts.append(t[1:-1])
        else:
            parts.append(t)
    joined = "".join(parts)
    joined = re.sub(r"\s*\+\s*", " + ", joined).strip()

    # Normaliza etiquetas amigables por token
    tokens = [tok.strip() for tok in joined.split("+") if tok.strip()]
    pretty: list[str] = []
    for tok in tokens:
        mapped = KEY_LABELS.get(tok.lower())
        if mapped:
            pretty.append(mapped)
        elif tok.upper() in {"SUPER", "ALT", "SHIFT", "CTRL", "CONTROL"}:
            pretty.append("CTRL" if tok.upper() == "CONTROL" else tok.upper())
        else:
            pretty.append(tok)
    return " + ".join(pretty)


def fallback_desc_from_bind(rest: str) -> str:
    m = re.search(r'hl\.dsp\.exec_cmd\(\s*(?:"([^"]*)"|([A-Za-z0-9_.]+))', rest)
    if m:
        target = m.group(1) or m.group(2)
        if target.startswith("programs."):
            return f"Abrir {target.split('.', 1)[1]}"
        return f"Ejecutar {target}"
    m = re.search(r"hl\.dsp\.([A-Za-z0-9_.]+)\s*\(", rest)
    if m:
        return f"Acción: {m.group(1)}"
    return "Atajo personalizado"


def split_trailing_lua_comment(line: str) -> tuple[str, str | None]:
    """Separa el código Lua de un comentario final `-- ...` respetando strings."""
    in_quote: str | None = None
    escaped = False
    i = 0
    while i < len(line):
        ch = line[i]
        if in_quote:
            if escaped:
                escaped = False
            elif ch == "\\":
                escaped = True
            elif ch == in_quote:
                in_quote = None
        else:
            if ch in ('"', "'"):
                in_quote = ch
            elif ch == "-" and i + 1 < len(line) and line[i + 1] == "-":
                return line[:i].rstrip(), line[i + 2 :].strip()
        i += 1
    return line.rstrip(), None


def extract_first_lua_arg(text: str) -> tuple[str, str]:
    """Dado el contenido dentro de `hl.bind(...)`, separa el primer argumento."""
    in_quote: str | None = None
    escaped = False
    depth = 0
    for i, ch in enumerate(text):
        if in_quote:
            if escaped:
                escaped = False
            elif ch == "\\":
                escaped = True
            elif ch == in_quote:
                in_quote = None
        else:
            if ch in ('"', "'"):
                in_quote = ch
            elif ch in "({":
                depth += 1
            elif ch in ")}":
                depth -= 1
            elif ch == "," and depth == 0:
                return text[:i].strip(), text[i + 1 :].strip()
    return text.strip(), ""


def parse_pipe_pair(payload: str) -> tuple[str, str]:
    if "|" in payload:
        left, right = payload.split("|", 1)
        return left.strip(), right.strip()
    return payload.strip(), ""


def parse_keybinds(path: Path) -> list[KeySection]:
    if not path.is_file():
        raise FileNotFoundError(f"No se encontró el archivo de atajos: {path}")

    lines = path.read_text(encoding="utf-8").splitlines()
    sections: list[KeySection] = []
    current_section: KeySection | None = None
    in_group = False
    main_mod = "SUPER"

    def ensure_section() -> KeySection:
        nonlocal current_section
        if current_section is None:
            current_section = KeySection(icon=DEFAULT_CAT_ICON, title=FALLBACK_SECTION_TITLE)
            sections.append(current_section)
        return current_section

    for raw_line in lines:
        stripped = raw_line.strip()
        if not stripped:
            continue

        # Detecta local mainMod = "SUPER"
        m_mod = re.match(r'^local\s+mainMod\s*=\s*["\']([^"\']+)["\']', stripped)
        if m_mod:
            main_mod = m_mod.group(1)
            continue

        # Directivas en comentarios
        if stripped.startswith("--"):
            comment = stripped[2:].strip()
            if comment.startswith("@section:"):
                icon, title = parse_pipe_pair(comment[len("@section:") :])
                if not title:
                    title, icon = icon, DEFAULT_CAT_ICON
                current_section = KeySection(icon=icon, title=title)
                sections.append(current_section)
            elif comment.startswith("@group-start:"):
                in_group = True
                keys, desc = parse_pipe_pair(comment[len("@group-start:") :])
                if keys and desc:
                    ensure_section().entries.append(KeyEntry(keys=keys, desc=desc))
            elif comment == "@group-start":
                in_group = True
            elif comment.startswith("@entry:"):
                keys, desc = parse_pipe_pair(comment[len("@entry:") :])
                if keys and desc:
                    ensure_section().entries.append(KeyEntry(keys=keys, desc=desc))
            elif comment == "@group-end":
                in_group = False
            continue

        # Ignora los hl.bind crudos que ya fueron resumidos por un @group-start
        if in_group:
            continue

        code, inline_comment = split_trailing_lua_comment(stripped)
        if not code.startswith("hl.bind("):
            continue

        inner = code[len("hl.bind(") :]
        if inner.endswith(")"):
            inner = inner[:-1]
        key_expr, rest = extract_first_lua_arg(inner)
        keys = prettify_key_expr(key_expr, main_mod)
        desc = inline_comment if inline_comment else fallback_desc_from_bind(rest)
        ensure_section().entries.append(KeyEntry(keys=keys, desc=desc, raw=inline_comment is None))

    return [sec for sec in sections if sec.entries]


def filter_sections(sections: list[KeySection], query: str) -> list[KeySection]:
    q = normalize_search(query)
    if not q:
        return sections
    terms = q.split()
    out: list[KeySection] = []
    for sec in sections:
        sec_title_norm = normalize_search(sec.title)
        matched = []
        for entry in sec.entries:
            haystack = f"{sec_title_norm} {normalize_search(entry.keys)} {normalize_search(entry.desc)}"
            if all(term in haystack for term in terms):
                matched.append(entry)
        if matched:
            out.append(KeySection(icon=sec.icon, title=sec.title, entries=matched))
    return out


def parse_wallust_colors() -> dict[str, str]:
    css_file = Path.home() / ".cache" / "wallust" / "waybar.css"
    colors: dict[str, str] = {}
    if not css_file.is_file():
        return colors
    pat = re.compile(r"@define-color\s+([A-Za-z0-9_-]+)\s+([^;]+);")
    for line in css_file.read_text(encoding="utf-8", errors="ignore").splitlines():
        m = pat.search(line)
        if m:
            colors[m.group(1)] = m.group(2).strip()
    return colors


def hex_to_rgb(color: str, fallback: tuple[int, int, int] = (137, 180, 250)) -> tuple[int, int, int]:
    c = color.strip().lstrip("#")
    if len(c) == 6 and all(ch in "0123456789abcdefABCDEF" for ch in c):
        return int(c[0:2], 16), int(c[2:4], 16), int(c[4:6], 16)
    return fallback


def rgba_str(color: str, alpha: float, fallback: tuple[int, int, int] = (137, 180, 250)) -> str:
    r, g, b = hex_to_rgb(color, fallback)
    return f"rgba({r}, {g}, {b}, {alpha:.2f})"


def load_palette(theme: str) -> dict[str, str]:
    if theme == "hacker":
        return {
            "theme_id": "hacker",
            "theme_label": "RedTeam // Hacker",
            "theme_icon": "󰯄",
            "radius": "0px",
            "kbd_radius": "0px",
            "bg": "#070709",
            "bg_rgba": "rgba(7, 7, 9, 0.96)",
            "card": "#10090b",
            "card_border": "#451215",
            "border": "#dc2626",
            "accent": "#dc2626",
            "accent_bright": "#ef4444",
            "accent_soft": "rgba(220, 38, 38, 0.18)",
            "alt": "#f59e0b",
            "alt_soft": "rgba(245, 158, 11, 0.16)",
            "text": "#e4e4e7",
            "muted": "#94949e",
            "kbd_bg": "#1a0f12",
            "kbd_border": "#7f1d1d",
            "input_bg": "#120b0d",
            "badge_bg": "#c81e1e",
            "badge_fg": "#ffffff",
            "divider": "#261215",
        }

    w = parse_wallust_colors()
    bg_solid = w.get("bg_solid", "#181825")
    text_main = w.get("text_main", "#cdd6f4")
    text_muted = w.get("text_muted", "#a6adc8")
    ui_accent = w.get("ui_accent", "#89b4fa")
    ui_c3 = w.get("ui_c3", "#f9e2af")
    accent_rgba = w.get("accent_rgba", rgba_str(ui_accent, 0.48))
    accent_hover = w.get("accent_hover", rgba_str(ui_accent, 0.18))
    bg_r, bg_g, bg_b = hex_to_rgb(bg_solid, (24, 24, 37))

    return {
        "theme_id": "default",
        "theme_label": "Dynamic Glass",
        "theme_icon": "󰏘",
        "radius": "12px",
        "kbd_radius": "6px",
        "bg": bg_solid,
        "bg_rgba": f"rgba({bg_r}, {bg_g}, {bg_b}, 0.94)",
        "card": "rgba(255, 255, 255, 0.04)",
        "card_border": rgba_str(ui_accent, 0.25),
        "border": accent_rgba,
        "accent": ui_accent,
        "accent_bright": ui_accent,
        "accent_soft": accent_hover,
        "alt": ui_c3,
        "alt_soft": rgba_str(ui_c3, 0.16, (249, 226, 175)),
        "text": text_main,
        "muted": text_muted,
        "kbd_bg": "rgba(255, 255, 255, 0.07)",
        "kbd_border": rgba_str(text_muted, 0.30, (166, 173, 200)),
        "input_bg": "rgba(255, 255, 255, 0.05)",
        "badge_bg": accent_hover,
        "badge_fg": ui_accent,
        "divider": "rgba(255, 255, 255, 0.08)",
    }


def ansi_fg(hex_color: str) -> str:
    r, g, b = hex_to_rgb(hex_color, (205, 214, 244))
    return f"\033[38;2;{r};{g};{b}m"


def render_cli(sections: list[KeySection], palette: dict[str, str], query: str) -> None:
    reset = "\033[0m"
    bold = "\033[1m"
    dim = "\033[2m"
    accent = ansi_fg(palette["accent"])
    alt = ansi_fg(palette["alt"])
    text = ansi_fg(palette["text"])
    muted = ansi_fg(palette["muted"])

    filtered = filter_sections(sections, query)
    total = sum(len(s.entries) for s in filtered)

    title = f"{bold}{accent}󰌌  Atajos de Hyprland{reset}  {muted}[{palette['theme_icon']} {palette['theme_label']}]{reset}"
    if query:
        title += f"  {alt}filtro: \"{query}\" ({total}){reset}"
    print(title)
    print(f"{muted}{'─' * 68}{reset}")

    if not filtered:
        print(f"{muted}  Sin resultados para \"{query}\".{reset}")
        return

    max_key_len = max((len(e.keys) for s in filtered for e in s.entries), default=20)
    col_width = min(max(max_key_len, 22), 34)

    for sec in filtered:
        print(f"\n{bold}{accent}{sec.icon}  {sec.title}{reset} {dim}{muted}({len(sec.entries)}){reset}")
        for entry in sec.entries:
            pad = max(col_width - len(entry.keys), 1)
            key_str = entry.keys
            key_colored = (
                key_str.replace("SUPER", f"{bold}{accent}SUPER{reset}{bold}{text}")
                .replace("ALT", f"{bold}{alt}ALT{reset}{bold}{text}")
            )
            print(f"  {bold}{text}{key_colored}{reset}{' ' * pad}  {text}{entry.desc}{reset}")

    print(f"\n{muted}{'─' * 68}{reset}")
    print(f"{muted}󰆍  Tips: SUPER + A (ventana visual) · hypr-keys --cli <filtro> · hypr-theme · hypr-target <ip>{reset}")


def build_gtk_css(p: dict[str, str]) -> str:
    return f"""
window.hyprkeys-window {{
    background-color: {p['bg_rgba']};
    color: {p['text']};
    font-family: "Hack Nerd Font Propo", "Inter", sans-serif;
    border: 1px solid {p['border']};
    border-radius: {p['radius']};
}}

.hk-root {{
    padding: 18px 20px 14px 20px;
}}

.hk-title {{
    font-size: 18px;
    font-weight: bold;
    color: {p['text']};
}}

.hk-title-icon {{
    font-size: 20px;
    color: {p['accent_bright']};
}}

.hk-badge {{
    background-color: {p['badge_bg']};
    color: {p['badge_fg']};
    border: 1px solid {p['card_border']};
    border-radius: {p['kbd_radius']};
    padding: 3px 10px;
    font-size: 11px;
    font-weight: bold;
}}

.hk-esc-hint {{
    color: {p['muted']};
    font-size: 11px;
    padding: 2px 6px;
}}

button.hk-close {{
    background-color: transparent;
    color: {p['muted']};
    border: 1px solid transparent;
    border-radius: {p['kbd_radius']};
    padding: 4px 8px;
    font-size: 14px;
    min-width: 0;
    min-height: 0;
}}

button.hk-close:hover {{
    background-color: {p['accent_soft']};
    color: {p['accent_bright']};
    border-color: {p['card_border']};
}}

entry.hk-search {{
    background-color: {p['input_bg']};
    color: {p['text']};
    border: 1px solid {p['card_border']};
    border-radius: {p['radius']};
    padding: 8px 12px;
    font-size: 13px;
    box-shadow: none;
    outline: none;
}}

entry.hk-search:focus-within {{
    border-color: {p['accent']};
}}

entry.hk-search text {{
    color: {p['text']};
}}

scrolledwindow.hk-scroll {{
    background-color: transparent;
    border: none;
}}

.hk-card {{
    background-color: {p['card']};
    border: 1px solid {p['card_border']};
    border-radius: {p['radius']};
    padding: 12px 14px;
}}

.hk-card-header {{
    padding-bottom: 8px;
    margin-bottom: 6px;
    border-bottom: 1px solid {p['divider']};
}}

.hk-card-icon {{
    color: {p['accent_bright']};
    font-size: 14px;
}}

.hk-card-title {{
    color: {p['text']};
    font-size: 13px;
    font-weight: bold;
}}

.hk-card-count {{
    color: {p['muted']};
    font-size: 11px;
    background-color: {p['kbd_bg']};
    border-radius: {p['kbd_radius']};
    padding: 1px 6px;
}}

.hk-row {{
    padding: 3px 0px;
}}

.hk-desc {{
    color: {p['muted']};
    font-size: 12px;
}}

.kbd {{
    font-size: 11px;
    font-weight: bold;
    border-radius: {p['kbd_radius']};
    padding: 2px 7px;
    border-width: 1px;
    border-style: solid;
}}

.kbd-super {{
    background-color: {p['accent_soft']};
    color: {p['accent_bright']};
    border-color: {p['accent']};
}}

.kbd-alt {{
    background-color: {p['alt_soft']};
    color: {p['alt']};
    border-color: {p['alt']};
}}

.kbd-mod {{
    background-color: {p['kbd_bg']};
    color: {p['text']};
    border-color: {p['kbd_border']};
}}

.kbd-key {{
    background-color: {p['kbd_bg']};
    color: {p['text']};
    border-color: {p['kbd_border']};
}}

.kbd-sep {{
    color: {p['muted']};
    font-size: 11px;
    padding: 0px 2px;
}}

.hk-empty {{
    color: {p['muted']};
    font-size: 14px;
    padding: 40px 20px;
}}

.hk-footer {{
    border-top: 1px solid {p['divider']};
    padding-top: 10px;
}}

.hk-footer-text {{
    color: {p['muted']};
    font-size: 11px;
}}
"""


def run_gui(sections: list[KeySection], palette: dict[str, str], initial_query: str) -> int:
    import gi

    gi.require_version("Gtk", "4.0")
    gi.require_version("Gdk", "4.0")
    from gi.repository import Gdk, Gio, Gtk, Pango

    def make_kbd_box(keys_text: str) -> Gtk.Box:
        box = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=2)
        box.set_valign(Gtk.Align.CENTER)
        parts = re.split(r"(\s+\+\s+|\s+·\s+)", keys_text)
        for part in parts:
            tok = part.strip()
            if not tok:
                continue
            if tok in {"+", "·"}:
                sep = Gtk.Label(label=tok)
                sep.add_css_class("kbd-sep")
                box.append(sep)
                continue
            lbl = Gtk.Label(label=tok)
            lbl.add_css_class("kbd")
            upper = tok.upper()
            if upper == "SUPER":
                lbl.add_css_class("kbd-super")
            elif upper == "ALT":
                lbl.add_css_class("kbd-alt")
            elif upper in {"SHIFT", "CTRL"}:
                lbl.add_css_class("kbd-mod")
            else:
                lbl.add_css_class("kbd-key")
            box.append(lbl)
        return box

    def make_card(sec: KeySection) -> Gtk.Box:
        card = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=4)
        card.add_css_class("hk-card")

        header = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=8)
        header.add_css_class("hk-card-header")

        icon_lbl = Gtk.Label(label=sec.icon)
        icon_lbl.add_css_class("hk-card-icon")
        header.append(icon_lbl)

        title_lbl = Gtk.Label(label=sec.title, xalign=0.0)
        title_lbl.set_hexpand(True)
        title_lbl.add_css_class("hk-card-title")
        header.append(title_lbl)

        count_lbl = Gtk.Label(label=str(len(sec.entries)))
        count_lbl.add_css_class("hk-card-count")
        header.append(count_lbl)

        card.append(header)

        for entry in sec.entries:
            row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
            row.add_css_class("hk-row")
            row.append(make_kbd_box(entry.keys))

            desc_lbl = Gtk.Label(label=entry.desc, xalign=1.0)
            desc_lbl.set_hexpand(True)
            desc_lbl.set_ellipsize(Pango.EllipsizeMode.END)
            desc_lbl.set_tooltip_text(entry.desc)
            desc_lbl.add_css_class("hk-desc")
            row.append(desc_lbl)
            card.append(row)

        return card

    def clear_box(box: Gtk.Box) -> None:
        child = box.get_first_child()
        while child is not None:
            nxt = child.get_next_sibling()
            box.remove(child)
            child = nxt

    class HyprKeysApp(Gtk.Application):
        def __init__(self) -> None:
            super().__init__(application_id=APP_ID, flags=Gio.ApplicationFlags.FLAGS_NONE)
            self.win: Gtk.ApplicationWindow | None = None

        def do_activate(self) -> None:
            # Si ya está abierta y se presiona SUPER + A de nuevo, la cerramos (toggle)
            if self.win is not None:
                self.win.close()
                return

            css_provider = Gtk.CssProvider()
            css_provider.load_from_data(build_gtk_css(palette).encode("utf-8"))
            display = Gdk.Display.get_default()
            if display is not None:
                Gtk.StyleContext.add_provider_for_display(
                    display, css_provider, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION
                )

            win = Gtk.ApplicationWindow(application=self)
            win.set_title("Atajos de Hyprland")
            win.set_decorated(False)
            win.set_default_size(980, 680)
            win.add_css_class("hyprkeys-window")
            win.connect("close-request", self._on_close)
            self.win = win

            # Capturar Esc incluso cuando SearchEntry tiene foco
            key_ctrl = Gtk.EventControllerKey()
            key_ctrl.set_propagation_phase(Gtk.PropagationPhase.CAPTURE)
            key_ctrl.connect("key-pressed", self._on_key_pressed)
            win.add_controller(key_ctrl)

            root = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=12)
            root.add_css_class("hk-root")
            win.set_child(root)

            # Header
            header = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
            title_icon = Gtk.Label(label="󰌌")
            title_icon.add_css_class("hk-title-icon")
            header.append(title_icon)

            title_lbl = Gtk.Label(label="Atajos de Hyprland", xalign=0.0)
            title_lbl.add_css_class("hk-title")
            header.append(title_lbl)

            badge = Gtk.Label(label=f"{palette['theme_icon']}  {palette['theme_label']}")
            badge.add_css_class("hk-badge")
            header.append(badge)

            spacer = Gtk.Box()
            spacer.set_hexpand(True)
            header.append(spacer)

            esc_hint = Gtk.Label(label="Esc para cerrar")
            esc_hint.add_css_class("hk-esc-hint")
            header.append(esc_hint)

            close_btn = Gtk.Button(label="󰅖")
            close_btn.add_css_class("hk-close")
            close_btn.connect("clicked", lambda *_: win.close())
            header.append(close_btn)
            root.append(header)

            # Buscador
            search = Gtk.SearchEntry()
            search.set_placeholder_text(
                "Buscar atajo, tecla o acción... (ej: captura, tema, swap, brillo)"
            )
            search.add_css_class("hk-search")
            root.append(search)

            # Contenido scrollable en 2 columnas balanceadas
            scroll = Gtk.ScrolledWindow()
            scroll.set_policy(Gtk.PolicyType.NEVER, Gtk.PolicyType.AUTOMATIC)
            scroll.set_vexpand(True)
            scroll.add_css_class("hk-scroll")

            content_wrap = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=12)
            cols = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=14)
            cols.set_homogeneous(True)
            left_col = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=12)
            right_col = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=12)
            cols.append(left_col)
            cols.append(right_col)

            empty_lbl = Gtk.Label(label="󰍉  No se encontraron atajos para esa búsqueda.")
            empty_lbl.add_css_class("hk-empty")
            empty_lbl.set_visible(False)

            content_wrap.append(cols)
            content_wrap.append(empty_lbl)
            scroll.set_child(content_wrap)
            root.append(scroll)

            # Footer
            footer = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=8)
            footer.add_css_class("hk-footer")
            footer_left = Gtk.Label(
                label="󰆍  CLI: hypr-keys --cli  ·  hypr-theme  ·  hypr-target <ip>",
                xalign=0.0,
            )
            footer_left.set_hexpand(True)
            footer_left.add_css_class("hk-footer-text")
            footer.append(footer_left)

            footer_right = Gtk.Label(label="SUPER + A para alternar")
            footer_right.add_css_class("hk-footer-text")
            footer.append(footer_right)
            root.append(footer)

            def populate(query: str) -> None:
                clear_box(left_col)
                clear_box(right_col)
                filtered = filter_sections(sections, query)
                if not filtered:
                    cols.set_visible(False)
                    empty_lbl.set_visible(True)
                    return
                cols.set_visible(True)
                empty_lbl.set_visible(False)
                left_weight = 0
                right_weight = 0
                for sec in filtered:
                    weight = len(sec.entries) + 2
                    card = make_card(sec)
                    if left_weight <= right_weight:
                        left_col.append(card)
                        left_weight += weight
                    else:
                        right_col.append(card)
                        right_weight += weight

            search.connect("search-changed", lambda entry: populate(entry.get_text()))
            if initial_query:
                search.set_text(initial_query)
            else:
                populate("")

            win.present()
            search.grab_focus()

        def _on_key_pressed(self, _ctrl: Gtk.EventControllerKey, keyval: int, _keycode: int, _state: Gdk.ModifierType) -> bool:
            if keyval == Gdk.KEY_Escape and self.win is not None:
                self.win.close()
                return True
            return False

        def _on_close(self, _win: Gtk.Window) -> bool:
            self.win = None
            return False

    app = HyprKeysApp()
    return int(app.run([]))


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        prog="hypr-keys",
        description="Visor dinámico de atajos de Hyprland (GTK4 flotante + CLI).",
    )
    parser.add_argument("-c", "--cli", action="store_true", help="Mostrar los atajos en la terminal")
    parser.add_argument("--json", action="store_true", help="Salida JSON de los atajos parseados")
    parser.add_argument("--file", help="Ruta alternativa a keybinds.lua")
    parser.add_argument("--theme", choices=["default", "hacker"], help="Forzar tema visual")
    parser.add_argument("query", nargs="*", help="Filtro opcional de búsqueda")
    args = parser.parse_args(argv)

    query = " ".join(args.query).strip()
    keybinds_path = resolve_keybinds_path(args.file)
    theme = detect_theme(args.theme)
    palette = load_palette(theme)

    try:
        sections = parse_keybinds(keybinds_path)
    except FileNotFoundError as exc:
        print(f"Error: {exc}", file=sys.stderr)
        return 1

    if args.json:
        filtered = filter_sections(sections, query)
        print(json.dumps([asdict(s) for s in filtered], ensure_ascii=False, indent=2))
        return 0

    has_display = bool(os.environ.get("WAYLAND_DISPLAY") or os.environ.get("DISPLAY"))
    if args.cli or not has_display:
        render_cli(sections, palette, query)
        return 0

    return run_gui(sections, palette, query)


if __name__ == "__main__":
    raise SystemExit(main())
