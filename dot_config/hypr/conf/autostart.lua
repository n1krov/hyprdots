-- ------------------------------------------------------------------------------
-- AUTOSTART (Ejecución al inicio de Hyprland)
-- ------------------------------------------------------------------------------
hl.on("hyprland.start", function()
    -- Agente de Polkit para contraseñas de admin (GUI)
    hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")

    -- Inicializar tema activo, notificaciones (dunst), wallpaper y waybar
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("sh -c '~/.config/hypr/scripts/switch_theme.sh --init; if [ -f \"$HOME/.cache/hypr-theme/dunstrc\" ]; then dunst -conf \"$HOME/.cache/hypr-theme/dunstrc\" & else dunst & fi; sleep 1; ~/.config/hypr/scripts/change_wallpaper.sh; if ! pgrep -x waybar >/dev/null; then if [ -f \"$HOME/.cache/hypr-theme/waybar-config.jsonc\" ] && [ -f \"$HOME/.cache/hypr-theme/waybar.css\" ]; then waybar -c \"$HOME/.cache/hypr-theme/waybar-config.jsonc\" -s \"$HOME/.cache/hypr-theme/waybar.css\" & else waybar & fi; fi'")

    -- Inactividad y bloqueo (requiere hypridle)
    hl.exec_cmd("sh -c 'command -v hypridle >/dev/null 2>&1 && hypridle'")

    -- Portapapeles (requiere wl-clipboard y cliphist)
    hl.exec_cmd("sh -c 'command -v cliphist >/dev/null 2>&1 && wl-paste --type text --watch cliphist store'")
    hl.exec_cmd("sh -c 'command -v cliphist >/dev/null 2>&1 && wl-paste --type image --watch cliphist store'")
end)
