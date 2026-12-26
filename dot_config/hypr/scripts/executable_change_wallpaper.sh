#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/.config/hypr/wallpapers"
CACHE_DIR="$HOME/.cache/wallust"
THEME_CACHE="$HOME/.cache/hypr-theme"
THEMES_DIR="$HOME/.config/hypr/themes"
SWITCH_SCRIPT="$HOME/.config/hypr/scripts/switch_theme.sh"
GEN_HACKER_SCRIPT="$HOME/.config/hypr/scripts/gen_hacker_wallpaper.py"
mkdir -p "$CACHE_DIR" "$THEME_CACHE"

# Inicializar caché del tema activo si falta
if [[ ! -f "$THEME_CACHE/waybar.css" && -x "$SWITCH_SCRIPT" ]]; then
    "$SWITCH_SCRIPT" --init || true
fi

# Leer tema activo y su metadata
THEME="default"
if [[ -f "$THEME_CACHE/current" ]]; then
    THEME="$(head -n 1 "$THEME_CACHE/current" 2>/dev/null || true)"
    THEME="${THEME//[[:space:]]/}"
    [[ "$THEME" =~ ^[A-Za-z0-9_-]+$ ]] || THEME="default"
fi
WALLUST_MODE="dynamic"
WALLPAPER_SUBDIR=""
if [[ -f "$THEMES_DIR/$THEME/meta.env" ]]; then
    # shellcheck disable=SC1090
    source "$THEMES_DIR/$THEME/meta.env"
fi

# Asegurar que awww-daemon esté corriendo
if ! pgrep -x awww-daemon >/dev/null 2>&1; then
    awww-daemon >/dev/null 2>&1 &
    disown
    sleep 0.5
fi

IMG_EXPR=( \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.gif" -o -iname "*.webp" \) )

find_pics() {
    local depth_args=("$@")
    mapfile -d '' -t PICS < <(
        find "${depth_args[@]}" -type f "${IMG_EXPR[@]}" -print0
    )
}

# Buscar imágenes de forma segura (soporta espacios en nombres)
PICS=()
if [[ -d "$DIR" ]]; then
    if [[ -n "$WALLPAPER_SUBDIR" && -d "$DIR/$WALLPAPER_SUBDIR" ]]; then
        find_pics "$DIR/$WALLPAPER_SUBDIR"
    fi
fi

# Si el tema hacker no tiene wallpapers propios, generar/usar el táctico oscuro/rojo
if [[ ${#PICS[@]} -eq 0 && "$WALLPAPER_SUBDIR" == "hacker" ]]; then
    HACKER_WALL="$THEME_CACHE/hacker_wallpaper.png"
    if [[ ! -f "$HACKER_WALL" && -x "$GEN_HACKER_SCRIPT" ]]; then
        python3 "$GEN_HACKER_SCRIPT" "$HACKER_WALL" || true
    elif [[ ! -f "$HACKER_WALL" && -f "$GEN_HACKER_SCRIPT" ]]; then
        python3 "$GEN_HACKER_SCRIPT" "$HACKER_WALL" || true
    fi
    if [[ -f "$HACKER_WALL" ]]; then
        awww img "$HACKER_WALL" --transition-type wipe --transition-angle 30 --transition-step 90 --transition-duration 0.6 --transition-fps 60 || true
        mkdir -p "$HOME/.cache"
        cp -f "$HACKER_WALL" "$HOME/.cache/current_wallpaper.jpg"
        exit 0
    fi
fi

if [[ ${#PICS[@]} -eq 0 && -d "$DIR" ]]; then
    if [[ -z "$WALLPAPER_SUBDIR" ]]; then
        # Tema sin subcarpeta: priorizar raíz (no mezclar con wallpapers/<otro-tema>/)
        find_pics "$DIR" -maxdepth 1
    fi
    if [[ ${#PICS[@]} -eq 0 ]]; then
        find_pics "$DIR"
    fi
fi

# Si no hay wallpapers, generar paleta fallback para que Waybar no falle
if [[ ${#PICS[@]} -eq 0 ]]; then
    echo "Aviso: no se encontraron wallpapers en $DIR" >&2
    if [[ "$WALLUST_MODE" == "dynamic" && ! -f "$CACHE_DIR/waybar.css" ]]; then
        wallust -s theme Catppuccin-Macchiato >/dev/null 2>&1 || true
    fi
    if [[ -f "$HOME/.config/hypr/scripts/fix_wallust_contrast.py" && -f "$CACHE_DIR/waybar.css" ]]; then
        python3 "$HOME/.config/hypr/scripts/fix_wallust_contrast.py" "$CACHE_DIR/waybar.css" || true
    fi
    pkill -SIGUSR2 waybar 2>/dev/null || true
    exit 0
fi

LAST_WALL_FILE="$THEME_CACHE/last_wallpaper"
LAST_WALL=""
if [[ -f "$LAST_WALL_FILE" ]]; then
    LAST_WALL="$(cat "$LAST_WALL_FILE" 2>/dev/null || true)"
fi

CANDIDATES=()
if [[ ${#PICS[@]} -gt 1 && -n "$LAST_WALL" ]]; then
    for p in "${PICS[@]}"; do
        [[ "$p" != "$LAST_WALL" ]] && CANDIDATES+=("$p")
    done
fi
if [[ ${#CANDIDATES[@]} -eq 0 ]]; then
    CANDIDATES=("${PICS[@]}")
fi

RANDOM_PIC="${CANDIDATES[RANDOM % ${#CANDIDATES[@]}]}"
printf '%s\n' "$RANDOM_PIC" > "$LAST_WALL_FILE"

# 1. Cambiar fondo inmediatamente con awww (transición rápida de 0.8s)
awww img "$RANDOM_PIC" --transition-type random --transition-step 90 --transition-duration 0.8 --transition-fps 60

# 2. Generar paleta dinámica con wallust (solo en temas dinámicos) y recargar Waybar
if [[ "$WALLUST_MODE" == "dynamic" ]]; then
    wallust run -s -q "$RANDOM_PIC" || true
    if [[ -f "$HOME/.config/hypr/scripts/fix_wallust_contrast.py" && -f "$CACHE_DIR/waybar.css" ]]; then
        python3 "$HOME/.config/hypr/scripts/fix_wallust_contrast.py" "$CACHE_DIR/waybar.css" || true
    fi
fi
pkill -SIGUSR2 waybar 2>/dev/null || true

# 3. Actualizar imagen fija para Hyprlock
mkdir -p "$HOME/.cache"
cp -f "$RANDOM_PIC" "$HOME/.cache/current_wallpaper.jpg"
