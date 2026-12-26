-- ------------------------------------------------------------------------------
-- ATAJOS DE TECLADO (Keybinds)
-- SUPER ($mainMod): ventanas, layouts, workspaces, shell y ayuda
-- ALT: abrir aplicaciones, bloqueo, temas y cambio de wallpaper
--
-- Los comentarios @section / @group-start / @group-end / @entry y los
-- comentarios al final de línea son leídos por ~/.config/hypr/scripts/keybinds_help.py
-- ------------------------------------------------------------------------------
return function(programs)
    local mainMod = "SUPER"

    -- @section: 󰀻 | Aplicaciones y Sesión
    hl.bind(mainMod .. " + Return",    hl.dsp.exec_cmd(programs.terminal)) -- Abrir terminal (Kitty)
    hl.bind(mainMod .. " + R",         hl.dsp.exec_cmd(programs.menu)) -- Lanzador de aplicaciones (Wofi)
    hl.bind("ALT + E",                 hl.dsp.exec_cmd(programs.fileManager)) -- Explorador de archivos (Dolphin)
    hl.bind("ALT + F",                 hl.dsp.exec_cmd(programs.browser)) -- Navegador web (Firefox)
    hl.bind(mainMod .. " + A",         hl.dsp.exec_cmd("~/.config/hypr/scripts/keybinds_help.py")) -- Ver esta guía de atajos (hypr-keys)
    hl.bind("ALT + L",                 hl.dsp.exec_cmd("sh -c 'if [ -f \"$HOME/.cache/hypr-theme/hyprlock.conf\" ]; then exec hyprlock -c \"$HOME/.cache/hypr-theme/hyprlock.conf\"; else exec hyprlock; fi'")) -- Bloquear pantalla (Hyprlock)
    hl.bind(mainMod .. " + SHIFT + M", hl.dsp.exit()) -- Salir de Hyprland

    -- @section: 󰏘 | Temas, Fondo y Barra
    hl.bind("ALT + T",                 hl.dsp.exec_cmd("~/.config/hypr/scripts/switch_theme.sh --menu")) -- Selector de temas (Wofi)
    hl.bind("ALT + SHIFT + T",         hl.dsp.exec_cmd("~/.config/hypr/scripts/switch_theme.sh --next")) -- Cambiar al siguiente tema
    hl.bind("ALT + B",                 hl.dsp.exec_cmd("~/.config/hypr/scripts/change_wallpaper.sh")) -- Cambiar fondo y colores (Wallust)
    hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("sh -c 'pkill -x waybar; if [ -f \"$HOME/.cache/hypr-theme/waybar-config.jsonc\" ] && [ -f \"$HOME/.cache/hypr-theme/waybar.css\" ]; then nohup waybar -c \"$HOME/.cache/hypr-theme/waybar-config.jsonc\" -s \"$HOME/.cache/hypr-theme/waybar.css\" >/dev/null 2>&1 & else nohup waybar >/dev/null 2>&1 & fi'")) -- Recargar Waybar

    -- @section: 󰖯 | Ventanas y Layouts
    hl.bind(mainMod .. " + W", hl.dsp.window.close()) -- Cerrar ventana activa
    hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = 0 })) -- Pantalla completa
    hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" })) -- Alternar ventana flotante
    hl.bind(mainMod .. " + P", hl.dsp.window.pseudo()) -- Alternar pseudo-tiling
    hl.bind(mainMod .. " + T", hl.dsp.layout("togglesplit")) -- Cambiar orientación del split

    -- Mover foco entre ventanas (hjkl y flechas)
    -- @group-start: SUPER + h/j/k/l · Flechas | Mover foco entre ventanas
    hl.bind(mainMod .. " + h",     hl.dsp.focus({ direction = "left" }))
    hl.bind(mainMod .. " + l",     hl.dsp.focus({ direction = "right" }))
    hl.bind(mainMod .. " + k",     hl.dsp.focus({ direction = "up" }))
    hl.bind(mainMod .. " + j",     hl.dsp.focus({ direction = "down" }))
    hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
    hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
    hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
    hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))
    -- @group-end

    -- Redimensionar ventanas (mainMod + SHIFT + hjkl)
    -- @group-start: SUPER + SHIFT + h/j/k/l | Redimensionar ventana activa
    hl.bind(mainMod .. " + SHIFT + h", hl.dsp.window.resize({ x = -20, y = 0 }), { repeating = true })
    hl.bind(mainMod .. " + SHIFT + l", hl.dsp.window.resize({ x = 20,  y = 0 }), { repeating = true })
    hl.bind(mainMod .. " + SHIFT + k", hl.dsp.window.resize({ x = 0,   y = -20 }), { repeating = true })
    hl.bind(mainMod .. " + SHIFT + j", hl.dsp.window.resize({ x = 0,   y = 20 }), { repeating = true })
    -- @group-end

    -- Intercambiar ventanas (Swap: mainMod + ALT + hjkl)
    -- @group-start: SUPER + ALT + h/j/k/l | Intercambiar posición (Swap)
    hl.bind(mainMod .. " + ALT + h", hl.dsp.window.swap({ direction = "left" }))
    hl.bind(mainMod .. " + ALT + l", hl.dsp.window.swap({ direction = "right" }))
    hl.bind(mainMod .. " + ALT + k", hl.dsp.window.swap({ direction = "up" }))
    hl.bind(mainMod .. " + ALT + j", hl.dsp.window.swap({ direction = "down" }))
    -- @group-end

    -- @section: 󰕰 | Workspaces
    -- Navegar entre workspaces (mainMod + CTRL + h/l o flechas)
    -- @group-start: SUPER + CTRL + h/l · Flechas | Ir al workspace anterior / siguiente
    hl.bind(mainMod .. " + CTRL + l",     hl.dsp.focus({ workspace = "e+1" }))
    hl.bind(mainMod .. " + CTRL + h",     hl.dsp.focus({ workspace = "e-1" }))
    hl.bind(mainMod .. " + CTRL + right", hl.dsp.focus({ workspace = "e+1" }))
    hl.bind(mainMod .. " + CTRL + left",  hl.dsp.focus({ workspace = "e-1" }))
    -- @group-end

    -- Workspaces 1..10 (10 mapea a tecla 0)
    -- @group-start
    -- @entry: SUPER + 1..0 | Cambiar al workspace 1..10
    -- @entry: SUPER + SHIFT + 1..0 | Mover ventana al workspace 1..10
    for i = 1, 10 do
        local key = i % 10
        hl.bind(mainMod .. " + " .. key,           hl.dsp.focus({ workspace = i }))
        hl.bind(mainMod .. " + SHIFT + " .. key,   hl.dsp.window.move({ workspace = i }))
    end
    -- @group-end

    -- @section: 󰄀 | Capturas (Hyprshot)
    hl.bind("PRINT",                       hl.dsp.exec_cmd("hyprshot -m output -o ~/Pictures/Screenshots")) -- Captura de pantalla completa
    hl.bind(mainMod .. " + PRINT",         hl.dsp.exec_cmd("hyprshot -m window -o ~/Pictures/Screenshots")) -- Captura de ventana activa
    -- @group-start: ALT + S · SUPER + SHIFT + Print | Captura de región seleccionada
    hl.bind("ALT + S",                     hl.dsp.exec_cmd("hyprshot -m region -o ~/Pictures/Screenshots"))
    hl.bind(mainMod .. " + SHIFT + PRINT", hl.dsp.exec_cmd("hyprshot -m region -o ~/Pictures/Screenshots"))
    -- @group-end

    -- @section: 󰕾 | Audio y Brillo
    -- @group-start: Vol + / Vol - | Subir / bajar volumen (5%)
    hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
    hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
    -- @group-end
    hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true }) -- Silenciar audio
    hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true }) -- Silenciar micrófono
    -- @group-start: Brillo + / Brillo - | Subir / bajar brillo (5%)
    hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl s +5%"),                            { locked = true, repeating = true })
    hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl s 5%-"),                            { locked = true, repeating = true })
    -- @group-end

    -- @section: 󰍽 | Ratón
    -- Scroll de workspaces con ratón
    -- @group-start: SUPER + Scroll | Cambiar de workspace con la rueda
    hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
    hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))
    -- @group-end

    -- Mover y redimensionar ventanas con ratón
    hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true }) -- Arrastrar / mover ventana
    hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true }) -- Redimensionar ventana
end
