#!/usr/bin/env bash
# waybar_vpn.sh — estado de VPN (tun/wg/tap/tailscale) para Waybar
set -euo pipefail

find_vpn() {
    local iface ip
    for iface in tun0 tun1 wg0 wg1 tap0 tailscale0; do
        if ip link show "$iface" >/dev/null 2>&1; then
            ip="$(ip -4 -o addr show dev "$iface" 2>/dev/null | awk '{print $4}' | cut -d/ -f1 | head -n1 || true)"
            if [[ -n "$ip" ]]; then
                echo "$iface $ip"
                return 0
            fi
        fi
    done
    return 1
}

cmd_waybar() {
    local info iface ip tooltip
    if info="$(find_vpn)"; then
        iface="${info%% *}"
        ip="${info#* }"
        tooltip="VPN ($iface): $ip"$'\n'"Click: copiar IP"
        if command -v jq >/dev/null 2>&1; then
            jq -nc --arg text "󰖂 $ip" --arg tooltip "$tooltip" \
                '{text: $text, tooltip: $tooltip, class: "connected"}'
        else
            printf '{"text":"󰖂 %s","tooltip":"VPN (%s): %s","class":"connected"}\n' "$ip" "$iface" "$ip"
        fi
    else
        tooltip="Sin interfaz VPN activa (tun0/wg0/tap0)"
        if command -v jq >/dev/null 2>&1; then
            jq -nc --arg text "󰦞 NO VPN" --arg tooltip "$tooltip" \
                '{text: $text, tooltip: $tooltip, class: "disconnected"}'
        else
            printf '{"text":"󰦞 NO VPN","tooltip":"%s","class":"disconnected"}\n' "$tooltip"
        fi
    fi
}

cmd_copy() {
    local info iface ip
    if info="$(find_vpn)"; then
        iface="${info%% *}"
        ip="${info#* }"
        if command -v wl-copy >/dev/null 2>&1; then
            printf '%s' "$ip" | wl-copy
        fi
        if command -v notify-send >/dev/null 2>&1; then
            notify-send -u low "VPN ($iface)" "IP copiada: $ip" >/dev/null 2>&1 || true
        fi
    else
        if command -v notify-send >/dev/null 2>&1; then
            notify-send -u low "VPN" "No hay interfaz VPN activa" >/dev/null 2>&1 || true
        fi
    fi
}

case "${1:---waybar}" in
    --copy) cmd_copy ;;
    --waybar|"") cmd_waybar ;;
    *)
        echo "Uso: waybar_vpn.sh [--waybar|--copy]" >&2
        exit 1
        ;;
esac
