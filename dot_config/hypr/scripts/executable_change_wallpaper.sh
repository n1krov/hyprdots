#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/.config/hypr/wallpapers"
CACHE_DIR="$HOME/.cache/wallust"
mkdir -p "$CACHE_DIR"

# Asegurar que awww-daemon esté corriendo
if ! pgrep -x awww-daemon >/dev/null 2>&1; then
    awww-daemon >/dev/null 2>&1 &
    disown
    sleep 0.5
fi

# Buscar imágenes de forma segura (soporta espacios en nombres)
PICS=()
if [[ -d "$DIR" ]]; then
    mapfile -d '' -t PICS < <(
        find "$DIR" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.gif" -o -iname "*.webp" \) -print0
    )
fi

# Si no hay wallpapers, generar paleta fallback para que Waybar no falle
if [[ ${#PICS[@]} -eq 0 ]]; then
    echo "Aviso: no se encontraron wallpapers en $DIR" >&2
    if [[ ! -f "$CACHE_DIR/waybar.css" ]]; then
        wallust -s theme Catppuccin-Macchiato >/dev/null 2>&1 || true
    fi
    pkill -SIGUSR2 waybar 2>/dev/null || true
    exit 0
fi

RANDOM_PIC="${PICS[RANDOM % ${#PICS[@]}]}"

# 1. Generar paleta dinámica con wallust (ignora errores si una imagen falla al parsear)
wallust run "$RANDOM_PIC" || true

# 2. Cambiar fondo con awww
awww img "$RANDOM_PIC" --transition-type random --transition-step 90 --transition-fps 60

# 3. Refrescar Waybar (SIGUSR2 recarga CSS sin reiniciar el proceso)
pkill -SIGUSR2 waybar 2>/dev/null || true

# 4. Actualizar imagen fija para Hyprlock
mkdir -p "$HOME/.cache"
cp -f "$RANDOM_PIC" "$HOME/.cache/current_wallpaper.jpg"
