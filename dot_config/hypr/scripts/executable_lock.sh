#!/usr/bin/env bash
# lock.sh — lanzador unificado de Hyprlock respetando el tema activo
set -euo pipefail

CACHE_DIR="$HOME/.cache/hypr-theme"
WALLUST_HL="$HOME/.cache/wallust/hyprlock.conf"
SWITCH_SCRIPT="$HOME/.config/hypr/scripts/switch_theme.sh"

THEME="default"
if [[ -f "$CACHE_DIR/current" ]]; then
    THEME="$(head -n 1 "$CACHE_DIR/current" 2>/dev/null || true)"
    THEME="${THEME//[[:space:]]/}"
fi

if [[ ! -f "$CACHE_DIR/hyprlock.conf" ]] || { [[ "$THEME" == "default" ]] && [[ ! -f "$WALLUST_HL" ]]; }; then
    if [[ -x "$SWITCH_SCRIPT" ]]; then
        "$SWITCH_SCRIPT" --init || true
    fi
fi

if [[ -f "$CACHE_DIR/hyprlock.conf" ]]; then
    exec hyprlock -c "$CACHE_DIR/hyprlock.conf" "$@"
else
    exec hyprlock "$@"
fi
