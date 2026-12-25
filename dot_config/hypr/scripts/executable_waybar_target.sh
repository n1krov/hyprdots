#!/usr/bin/env bash
# waybar_target.sh — objetivo pentest (IP [nombre]) para Waybar y CLI hypr-target
set -euo pipefail

STATE_DIR="$HOME/.cache/hypr-theme"
TARGET_FILE="$STATE_DIR/target"
WOFI_STYLE="$STATE_DIR/wofi.css"

read_target() {
    if [[ -f "$TARGET_FILE" ]]; then
        head -n 1 "$TARGET_FILE" 2>/dev/null | sed 's/^[[:space:]]*//;s/[[:space:]]*$//'
    fi
}

signal_waybar() {
    pkill -RTMIN+9 waybar 2>/dev/null || true
}

notify() {
    if command -v notify-send >/dev/null 2>&1 && [[ -n "${WAYLAND_DISPLAY:-}" ]]; then
        notify-send -u low "$1" "$2" >/dev/null 2>&1 || true
    fi
}

cmd_waybar() {
    local target tooltip
    target="$(read_target || true)"
    if [[ -n "$target" ]]; then
        tooltip="Objetivo: $target"$'\n'"Click izq: copiar IP"$'\n'"Click der: cambiar / limpiar"
        if command -v jq >/dev/null 2>&1; then
            jq -nc --arg text "󰓾 $target" --arg tooltip "$tooltip" \
                '{text: $text, tooltip: $tooltip, class: "active"}'
        else
            printf '{"text":"󰓾 %s","tooltip":"Objetivo: %s","class":"active"}\n' "$target" "$target"
        fi
    else
        tooltip="Sin objetivo configurado"$'\n'"Click: definir IP objetivo (o usar hypr-target <ip>)"
        if command -v jq >/dev/null 2>&1; then
            jq -nc --arg text "󰓾 NO TARGET" --arg tooltip "$tooltip" \
                '{text: $text, tooltip: $tooltip, class: "empty"}'
        else
            printf '{"text":"󰓾 NO TARGET","tooltip":"%s","class":"empty"}\n' "$tooltip"
        fi
    fi
}

cmd_set() {
    local val="$*"
    val="$(printf '%s' "$val" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
    if [[ -z "$val" ]]; then
        cmd_clear
        return 0
    fi
    mkdir -p "$STATE_DIR"
    printf '%s\n' "$val" > "$TARGET_FILE"
    signal_waybar
    notify "Objetivo fijado" "$val"
    echo "Objetivo: $val"
}

cmd_clear() {
    rm -f "$TARGET_FILE"
    signal_waybar
    notify "Objetivo" "Limpiado"
    echo "Objetivo limpiado"
}

cmd_copy() {
    local target ip
    target="$(read_target || true)"
    if [[ -z "$target" ]]; then
        cmd_prompt
        return 0
    fi
    ip="${target%% *}"
    if command -v wl-copy >/dev/null 2>&1; then
        printf '%s' "$ip" | wl-copy
    fi
    notify "Objetivo copiado" "$ip"
}

cmd_prompt() {
    if [[ -z "${WAYLAND_DISPLAY:-}" ]] || ! command -v wofi >/dev/null 2>&1; then
        echo "Uso: hypr-target <ip> [nombre] | clear" >&2
        return 1
    fi
    local args=(--dmenu --prompt "Target IP [nombre] (vacío limpia)" --width 480 --height 120 --lines 1 --cache-file /dev/null)
    if [[ -f "$WOFI_STYLE" ]]; then
        args+=(--style "$WOFI_STYLE")
    fi
    local out
    # Exit code != 0 significa cancelado (Esc): no modificar el target actual
    if out="$(printf '' | wofi "${args[@]}" 2>/dev/null)"; then
        out="$(printf '%s' "$out" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
        if [[ -z "$out" || "$out" == "clear" || "$out" == "-" ]]; then
            cmd_clear
        else
            cmd_set "$out"
        fi
    fi
}

case "${1:---waybar}" in
    --waybar) cmd_waybar ;;
    --copy)   cmd_copy ;;
    --prompt) cmd_prompt ;;
    --clear|clear|-) cmd_clear ;;
    --set)
        shift
        cmd_set "$*"
        ;;
    -h|--help)
        echo "Uso: hypr-target <ip> [nombre] | clear | --prompt | --copy | --waybar"
        ;;
    *)
        cmd_set "$*"
        ;;
esac
