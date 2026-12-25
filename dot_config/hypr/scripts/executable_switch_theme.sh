#!/usr/bin/env bash
# switch_theme.sh — motor de temas de hyprdots (Hyprland + Waybar + Wofi)
set -euo pipefail

THEMES_DIR="$HOME/.config/hypr/themes"
CACHE_DIR="$HOME/.cache/hypr-theme"
CURRENT_FILE="$CACHE_DIR/current"
WALLUST_CACHE="$HOME/.cache/wallust"
WALLPAPERS_DIR="$HOME/.config/hypr/wallpapers"
WALLPAPER_SCRIPT="$HOME/.config/hypr/scripts/change_wallpaper.sh"

THEMES=()

usage() {
    cat <<'EOF'
Uso: hypr-theme [opciones] [tema]

  (sin args), -m, --menu   Abre el selector de temas (wofi)
  <tema> [--no-wallpaper]  Aplica el tema indicado (ej: hacker, default)
  -n, --next               Pasa al siguiente tema
  -l, --list               Lista los temas disponibles (* = activo)
  -c, --current            Muestra el ID del tema activo
  --waybar                 Salida JSON para el módulo custom/theme de Waybar
  --init                   Prepara la caché del tema activo (sin recargar nada)
  -h, --help               Muestra esta ayuda
EOF
}

valid_theme() {
    local id="$1"
    [[ "$id" =~ ^[A-Za-z0-9_-]+$ ]] \
        && [[ -f "$THEMES_DIR/$id/hypr.lua" ]] \
        && [[ -f "$THEMES_DIR/$id/waybar.css" ]]
}

discover_themes() {
    local d id
    THEMES=()
    [[ -d "$THEMES_DIR" ]] || return 0
    if valid_theme default; then
        THEMES+=("default")
    fi
    while IFS= read -r -d '' d; do
        id="${d##*/}"
        if [[ "$id" != "default" ]] && valid_theme "$id"; then
            THEMES+=("$id")
        fi
    done < <(find "$THEMES_DIR" -mindepth 1 -maxdepth 1 -type d -print0 | sort -z)
}

current_theme() {
    local name=""
    if [[ -f "$CURRENT_FILE" ]]; then
        name="$(head -n 1 "$CURRENT_FILE" 2>/dev/null || true)"
        name="${name//[[:space:]]/}"
    fi
    if [[ -n "$name" ]] && valid_theme "$name"; then
        echo "$name"
    else
        echo "default"
    fi
}

load_meta() {
    local id="$1"
    THEME_ID="$id"
    THEME_NAME="$id"
    THEME_ICON=""
    THEME_BADGE="$id"
    THEME_DESC=""
    WALLUST_MODE="dynamic"
    WALLPAPER_SUBDIR=""
    if [[ -f "$THEMES_DIR/$id/meta.env" ]]; then
        # shellcheck disable=SC1090
        source "$THEMES_DIR/$id/meta.env"
    fi
}

has_images() {
    local dir="$1"
    [[ -d "$dir" ]] || return 1
    [[ -n "$(find "$dir" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.gif' -o -iname '*.webp' \) -print -quit 2>/dev/null)" ]]
}

# Copia CSS del tema a la caché (archivos regulares, NO symlinks)
sync_cache() {
    local id="$1"
    mkdir -p "$CACHE_DIR"
    cp -f "$THEMES_DIR/$id/waybar.css" "$CACHE_DIR/waybar.css"
    if [[ -f "$THEMES_DIR/$id/wofi.css" ]]; then
        cp -f "$THEMES_DIR/$id/wofi.css" "$CACHE_DIR/wofi.css"
    else
        rm -f "$CACHE_DIR/wofi.css"
    fi
}

ensure_wallust_fallback() {
    if [[ "${WALLUST_MODE:-dynamic}" == "dynamic" && ! -f "$WALLUST_CACHE/waybar.css" ]]; then
        mkdir -p "$WALLUST_CACHE"
        wallust -s theme Catppuccin-Macchiato >/dev/null 2>&1 || true
    fi
}

cmd_init() {
    local id
    id="$(current_theme)"
    load_meta "$id"
    mkdir -p "$CACHE_DIR"
    echo "$id" > "$CURRENT_FILE"
    sync_cache "$id"
    ensure_wallust_fallback
}

apply_theme() {
    local id="$1" no_wall="${2:-0}"

    if ! valid_theme "$id"; then
        echo "Error: tema '$id' no existe o está incompleto (requiere hypr.lua y waybar.css)." >&2
        return 1
    fi

    load_meta "$id"
    mkdir -p "$CACHE_DIR"
    echo "$id" > "$CURRENT_FILE"
    sync_cache "$id"
    ensure_wallust_fallback

    if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]] && command -v hyprctl >/dev/null 2>&1; then
        hyprctl reload >/dev/null 2>&1 || true
    fi

    pkill -SIGUSR2 waybar 2>/dev/null || true
    pkill -RTMIN+8 waybar 2>/dev/null || true

    if [[ "$no_wall" != "1" && -n "$WALLPAPER_SUBDIR" ]] \
        && has_images "$WALLPAPERS_DIR/$WALLPAPER_SUBDIR" \
        && [[ -x "$WALLPAPER_SCRIPT" ]]; then
        "$WALLPAPER_SCRIPT" >/dev/null 2>&1 || true
    fi

    if command -v notify-send >/dev/null 2>&1 && [[ -n "${WAYLAND_DISPLAY:-}" ]]; then
        notify-send "Tema: $THEME_NAME" "$THEME_ICON  $THEME_DESC" >/dev/null 2>&1 || true
    fi

    echo "Tema aplicado: $id"
}

cmd_list() {
    local cur id
    discover_themes
    cur="$(current_theme)"
    for id in "${THEMES[@]}"; do
        if [[ "$id" == "$cur" ]]; then
            echo "* $id"
        else
            echo "  $id"
        fi
    done
}

cmd_next() {
    local no_wall="${1:-0}" cur i next
    discover_themes
    if [[ ${#THEMES[@]} -eq 0 ]]; then
        echo "Error: no hay temas disponibles en $THEMES_DIR" >&2
        return 1
    fi
    cur="$(current_theme)"
    next="${THEMES[0]}"
    for i in "${!THEMES[@]}"; do
        if [[ "${THEMES[$i]}" == "$cur" ]]; then
            next="${THEMES[$(( (i + 1) % ${#THEMES[@]} ))]}"
            break
        fi
    done
    apply_theme "$next" "$no_wall"
}

cmd_waybar() {
    local id tooltip
    id="$(current_theme)"
    load_meta "$id"
    tooltip="$THEME_NAME"$'\n'"$THEME_DESC"$'\n\n'"Click: selector | Click derecho: siguiente"
    if command -v jq >/dev/null 2>&1; then
        jq -nc --arg text "$THEME_BADGE" --arg tooltip "$tooltip" --arg class "$id" \
            '{text: $text, tooltip: $tooltip, class: $class}'
    else
        printf '{"text":"%s","tooltip":"%s","class":"%s"}\n' "$THEME_BADGE" "${THEME_NAME}" "$id"
    fi
}

cmd_menu() {
    local cur id line choice marker
    discover_themes
    cur="$(current_theme)"

    if [[ -z "${WAYLAND_DISPLAY:-}" ]] || ! command -v wofi >/dev/null 2>&1; then
        cmd_list
        echo
        usage
        return 0
    fi

    declare -A MENU_MAP=()
    local entries=""
    for id in "${THEMES[@]}"; do
        load_meta "$id"
        marker="  "
        [[ "$id" == "$cur" ]] && marker="● "
        line="${marker}${THEME_ICON}  ${THEME_NAME} — ${THEME_DESC}"
        MENU_MAP["$line"]="$id"
        entries+="$line"$'\n'
    done

    local wofi_args=(--dmenu --insensitive --prompt "Tema Hyprland" --width 640 --height 260 --cache-file /dev/null)
    if [[ -f "$CACHE_DIR/wofi.css" ]]; then
        wofi_args+=(--style "$CACHE_DIR/wofi.css")
    fi

    choice="$(printf '%s' "$entries" | wofi "${wofi_args[@]}" 2>/dev/null || true)"
    [[ -n "$choice" ]] || return 0

    if [[ -n "${MENU_MAP[$choice]:-}" ]]; then
        apply_theme "${MENU_MAP[$choice]}"
    fi
}

main() {
    local no_wall=0 action="" target="" arg

    for arg in "$@"; do
        case "$arg" in
            --no-wallpaper) no_wall=1 ;;
            -h|--help)      action="help" ;;
            -m|--menu)      action="menu" ;;
            -n|--next)      action="next" ;;
            -l|--list)      action="list" ;;
            -c|--current)   action="current" ;;
            --waybar)       action="waybar" ;;
            --init)         action="init" ;;
            -*)
                echo "Opción desconocida: $arg" >&2
                usage >&2
                return 1
                ;;
            *)
                action="apply"
                target="$arg"
                ;;
        esac
    done

    [[ -n "$action" ]] || action="menu"

    case "$action" in
        help)    usage ;;
        menu)    cmd_menu ;;
        next)    cmd_next "$no_wall" ;;
        list)    cmd_list ;;
        current) current_theme ;;
        waybar)  cmd_waybar ;;
        init)    cmd_init ;;
        apply)   apply_theme "$target" "$no_wall" ;;
    esac
}

main "$@"
