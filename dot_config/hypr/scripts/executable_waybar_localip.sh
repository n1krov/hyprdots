#!/usr/bin/env bash
# waybar_localip.sh — IP local compacta con click-to-copy para Waybar
set -euo pipefail

find_local_ip() {
    local route iface ip
    route="$(ip -4 route get 1.1.1.1 2>/dev/null || true)"
    iface="$(awk '{for(i=1;i<=NF;i++) if($i=="dev") print $(i+1)}' <<< "$route" | head -n1)"
    ip="$(awk '{for(i=1;i<=NF;i++) if($i=="src") print $(i+1)}' <<< "$route" | head -n1)"

    if [[ -z "$ip" ]]; then
        read -r iface ip < <(ip -4 -o addr show scope global 2>/dev/null | awk '{split($4,a,"/"); print $2, a[1]; exit}') || true
    fi

    if [[ -n "$ip" ]]; then
        echo "${iface:-net} $ip"
        return 0
    fi
    return 1
}

cmd_waybar() {
    local info iface ip tooltip
    if info="$(find_local_ip)"; then
        iface="${info%% *}"
        ip="${info#* }"
        tooltip="Interfaz: $iface"$'\n'"IP local: $ip"$'\n'"Click izq: copiar IP"$'\n'"Click der: NetworkManager"
        if command -v jq >/dev/null 2>&1; then
            jq -nc --arg text "󰩟 $ip" --arg tooltip "$tooltip" \
                '{text: $text, tooltip: $tooltip, class: "connected"}'
        else
            printf '{"text":"󰩟 %s","tooltip":"%s: %s","class":"connected"}\n' "$ip" "$iface" "$ip"
        fi
    else
        tooltip="Sin conexión de red"
        if command -v jq >/dev/null 2>&1; then
            jq -nc --arg text "󰖪 OFFLINE" --arg tooltip "$tooltip" \
                '{text: $text, tooltip: $tooltip, class: "disconnected"}'
        else
            printf '{"text":"󰖪 OFFLINE","tooltip":"%s","class":"disconnected"}\n' "$tooltip"
        fi
    fi
}

cmd_copy() {
    local info iface ip
    if info="$(find_local_ip)"; then
        iface="${info%% *}"
        ip="${info#* }"
        if command -v wl-copy >/dev/null 2>&1; then
            printf '%s' "$ip" | wl-copy
        fi
        if command -v notify-send >/dev/null 2>&1; then
            notify-send -u low "IP local ($iface)" "Copiada: $ip" >/dev/null 2>&1 || true
        fi
    fi
}

case "${1:---waybar}" in
    --copy) cmd_copy ;;
    --waybar|"") cmd_waybar ;;
    *)
        echo "Uso: waybar_localip.sh [--waybar|--copy]" >&2
        exit 1
        ;;
esac
