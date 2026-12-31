#!/usr/bin/env bash
# hyprlock_status.sh — telemetría y etiquetas dinámicas para Hyprlock (default y hacker)
set -euo pipefail

TARGET_FILE="$HOME/.cache/hypr-theme/target"

escape_pango() {
    local s="$1"
    s="${s//&/&amp;}"
    s="${s//</&lt;}"
    s="${s//>/&gt;}"
    printf '%s' "$s"
}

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

read_battery() {
    local bat="" cap="" status="" icon="󰁹" idx=9
    local icons=("󰁺" "󰁻" "󰁼" "󰁽" "󰁾" "󰁿" "󰂀" "󰂁" "󰂂" "󰁹")
    for bat in /sys/class/power_supply/BAT*; do
        [[ -d "$bat" ]] || continue
        [[ -r "$bat/capacity" ]] || continue
        cap="$(<"$bat/capacity")"
        [[ -r "$bat/status" ]] && status="$(<"$bat/status")"
        if [[ "$status" == "Charging" ]]; then
            icon="󰂄"
        elif [[ "$status" == "Full" || "$status" == "Not charging" ]]; then
            icon="󰚥"
        else
            idx=$(( cap / 10 ))
            (( idx < 0 )) && idx=0
            (( idx > 9 )) && idx=9
            icon="${icons[$idx]}"
        fi
        printf '%s %s%%' "$icon" "$cap"
        return 0
    done
    return 1
}

is_capslock_on() {
    local led val
    for led in /sys/class/leds/*capslock*/brightness; do
        [[ -r "$led" ]] || continue
        val="$(<"$led")"
        if [[ "$val" == "1" ]]; then
            return 0
        fi
    done
    return 1
}

date_es() {
    local out
    if locale -a 2>/dev/null | grep -qi '^es_AR\.utf-\?8$'; then
        out="$(LC_TIME=es_AR.UTF-8 date +"%A, %d de %B")"
    else
        out="$(date +"%A, %d %B")"
    fi
    # Capitalizar primera letra
    printf '%s%s\n' "$(printf '%s' "${out:0:1}" | tr '[:lower:]' '[:upper:]')" "${out:1}"
}

date_hacker() {
    local d day
    d="$(date +"%Y-%m-%d")"
    if locale -a 2>/dev/null | grep -qi '^es_AR\.utf-\?8$'; then
        day="$(LC_TIME=es_AR.UTF-8 date +"%A" | tr '[:lower:]' '[:upper:]')"
    else
        day="$(date +"%A" | tr '[:lower:]' '[:upper:]')"
    fi
    printf '%s  //  %s\n' "$d" "$day"
}

greeting() {
    local h msg user
    h="$(date +"%H")"
    h=$((10#$h))
    if (( h >= 5 && h <= 11 )); then
        msg="Buenos días"
    elif (( h >= 12 && h <= 19 )); then
        msg="Buenas tardes"
    else
        msg="Buenas noches"
    fi
    user="${USER:-$(id -un)}"
    printf '󰀄  %s, %s\n' "$msg" "$user"
}

default_top() {
    local net bat
    if find_local_ip >/dev/null 2>&1; then
        net="󰖩 Online"
    else
        net="󰖪 Sin red"
    fi
    if bat="$(read_battery)"; then
        printf '%s  ·  %s\n' "$net" "$bat"
    else
        printf '%s\n' "$net"
    fi
}

hacker_ops() {
    local vpn_info iface vpn_markup target target_markup
    if vpn_info="$(find_vpn)"; then
        iface="${vpn_info%% *}"
        vpn_markup="<span foreground=\"#22c55e\">󰖂 $(escape_pango "$iface")</span>"
    else
        vpn_markup="<span foreground=\"#94949e\">󰦞 NO VPN</span>"
    fi

    target=""
    if [[ -r "$TARGET_FILE" ]]; then
        target="$(head -n 1 "$TARGET_FILE" 2>/dev/null | sed 's/^[[:space:]]*//;s/[[:space:]]*$//' || true)"
    fi
    if [[ -n "$target" ]]; then
        if (( ${#target} > 24 )); then
            target="${target:0:23}…"
        fi
        target_markup="<span foreground=\"#ef4444\">󰓾 $(escape_pango "$target")</span>"
    else
        target_markup="<span foreground=\"#94949e\">󰓾 STANDBY</span>"
    fi

    printf '%s<span foreground="#7f1d1d">  │  </span>%s\n' "$vpn_markup" "$target_markup"
}

hacker_sys() {
    local info ip net bat
    if info="$(find_local_ip)"; then
        ip="${info#* }"
        net="󰩟 $ip"
    else
        net="󰖪 OFFLINE"
    fi
    if bat="$(read_battery)"; then
        printf '%s  │  %s\n' "$net" "$bat"
    else
        printf '%s\n' "$net"
    fi
}

hacker_user() {
    local user host
    user="$(escape_pango "${USER:-$(id -un)}")"
    host="$(escape_pango "$(hostname -s 2>/dev/null || uname -n)")"
    printf '<span foreground="#dc2626"><b>❯</b></span> <span foreground="#e4e4e7"><b>%s</b></span><span foreground="#94949e">@%s</span>  <span foreground="#7f1d1d">//</span>  <span foreground="#94949e">AUTH_PAM</span>\n' "$user" "$host"
}

hacker_footer() {
    local kver up_s hours mins
    kver="$(uname -r | cut -d- -f1)"
    up_s=0
    if [[ -r /proc/uptime ]]; then
        read -r up_s _ < /proc/uptime
        up_s="${up_s%%.*}"
    fi
    hours=$(( up_s / 3600 ))
    mins=$(( (up_s % 3600) / 60 ))
    printf 'KERNEL %s  //  UP %dh %dm\n' "$kver" "$hours" "$mins"
}

case "${1:-}" in
    --date-es)          date_es ;;
    --greeting)         greeting ;;
    --default-top)      default_top ;;
    --capslock)         is_capslock_on && printf '󰪛  MAYÚS ACTIVADO\n' || true ;;
    --capslock-hacker)  is_capslock_on && printf '[ ! ] CAPS_LOCK ACTIVE\n' || true ;;
    --date-hacker)      date_hacker ;;
    --hacker-ops)       hacker_ops ;;
    --hacker-sys)       hacker_sys ;;
    --hacker-user)      hacker_user ;;
    --hacker-footer)    hacker_footer ;;
    *)
        echo "Uso: hyprlock_status.sh [--date-es|--greeting|--default-top|--capslock|--capslock-hacker|--date-hacker|--hacker-ops|--hacker-sys|--hacker-user|--hacker-footer]" >&2
        exit 1
        ;;
esac
