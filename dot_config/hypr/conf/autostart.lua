-- ------------------------------------------------------------------------------
-- AUTOSTART (Ejecución al inicio de Hyprland)
-- ------------------------------------------------------------------------------
hl.on("hyprland.start", function()
    -- Agente de Polkit para contraseñas de admin (GUI)
    hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")

    -- Demonio de notificaciones
    hl.exec_cmd("dunst")

    -- Fondos de pantalla, paleta inicial (wallust) y barra de estado (waybar)
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("sh -c 'sleep 1 && ~/.config/hypr/scripts/switch_theme.sh --init; ~/.config/hypr/scripts/change_wallpaper.sh; pgrep -x waybar >/dev/null || waybar'")

    -- Inactividad y bloqueo (requiere hypridle)
    hl.exec_cmd("sh -c 'command -v hypridle >/dev/null 2>&1 && hypridle'")

    -- Portapapeles (requiere wl-clipboard y cliphist)
    hl.exec_cmd("sh -c 'command -v cliphist >/dev/null 2>&1 && wl-paste --type text --watch cliphist store'")
    hl.exec_cmd("sh -c 'command -v cliphist >/dev/null 2>&1 && wl-paste --type image --watch cliphist store'")
end)
