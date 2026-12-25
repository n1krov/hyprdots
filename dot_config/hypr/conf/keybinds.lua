-- ------------------------------------------------------------------------------
-- ATAJOS DE TECLADO (Keybinds)
-- SUPER ($mainMod): ventanas, layouts, workspaces y shell
-- ALT: abrir aplicaciones, bloqueo y cambio de wallpaper
-- ------------------------------------------------------------------------------
return function(programs)
    local mainMod = "SUPER"

    -- Aplicaciones generales y gestión de sesión
    hl.bind(mainMod .. " + Return",    hl.dsp.exec_cmd(programs.terminal))
    hl.bind(mainMod .. " + W",         hl.dsp.window.close())
    hl.bind(mainMod .. " + SHIFT + M", hl.dsp.exit())
    hl.bind(mainMod .. " + V",         hl.dsp.window.float({ action = "toggle" }))
    hl.bind(mainMod .. " + R",         hl.dsp.exec_cmd(programs.menu))
    hl.bind(mainMod .. " + P",         hl.dsp.window.pseudo())
    hl.bind(mainMod .. " + T",         hl.dsp.layout("togglesplit"))
    hl.bind(mainMod .. " + F",         hl.dsp.window.fullscreen({ mode = 0 }))

    -- Aplicaciones y bloqueo (ALT)
    hl.bind("ALT + B", hl.dsp.exec_cmd("~/.config/hypr/scripts/change_wallpaper.sh"))
    hl.bind("ALT + E", hl.dsp.exec_cmd(programs.fileManager))
    hl.bind("ALT + F", hl.dsp.exec_cmd(programs.browser))
    hl.bind("ALT + L",         hl.dsp.exec_cmd("sh -c 'if [ -f \"$HOME/.cache/hypr-theme/hyprlock.conf\" ]; then exec hyprlock -c \"$HOME/.cache/hypr-theme/hyprlock.conf\"; else exec hyprlock; fi'"))
    hl.bind("ALT + T",         hl.dsp.exec_cmd("~/.config/hypr/scripts/switch_theme.sh --menu"))
    hl.bind("ALT + SHIFT + T", hl.dsp.exec_cmd("~/.config/hypr/scripts/switch_theme.sh --next"))

    -- Capturas (Hyprshot) y recarga de Waybar
    hl.bind("PRINT",                       hl.dsp.exec_cmd("hyprshot -m output -o ~/Pictures/Screenshots"))
    hl.bind(mainMod .. " + PRINT",         hl.dsp.exec_cmd("hyprshot -m window -o ~/Pictures/Screenshots"))
    hl.bind(mainMod .. " + SHIFT + PRINT", hl.dsp.exec_cmd("hyprshot -m region -o ~/Pictures/Screenshots"))
    hl.bind(mainMod .. " + SHIFT + R",     hl.dsp.exec_cmd("sh -c 'pkill -x waybar; if [ -f \"$HOME/.cache/hypr-theme/waybar-config.jsonc\" ] && [ -f \"$HOME/.cache/hypr-theme/waybar.css\" ]; then nohup waybar -c \"$HOME/.cache/hypr-theme/waybar-config.jsonc\" -s \"$HOME/.cache/hypr-theme/waybar.css\" >/dev/null 2>&1 & else nohup waybar >/dev/null 2>&1 & fi'"))

    -- Controles de hardware (Volumen y Brillo)
    hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
    hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
    hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
    hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
    hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl s +5%"),                            { locked = true, repeating = true })
    hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl s 5%-"),                            { locked = true, repeating = true })

    -- Mover foco entre ventanas (hjkl y flechas)
    hl.bind(mainMod .. " + h",     hl.dsp.focus({ direction = "left" }))
    hl.bind(mainMod .. " + l",     hl.dsp.focus({ direction = "right" }))
    hl.bind(mainMod .. " + k",     hl.dsp.focus({ direction = "up" }))
    hl.bind(mainMod .. " + j",     hl.dsp.focus({ direction = "down" }))
    hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
    hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
    hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
    hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

    -- Redimensionar ventanas (mainMod + SHIFT + hjkl)
    hl.bind(mainMod .. " + SHIFT + h", hl.dsp.window.resize({ x = -20, y = 0 }), { repeating = true })
    hl.bind(mainMod .. " + SHIFT + l", hl.dsp.window.resize({ x = 20,  y = 0 }), { repeating = true })
    hl.bind(mainMod .. " + SHIFT + k", hl.dsp.window.resize({ x = 0,   y = -20 }), { repeating = true })
    hl.bind(mainMod .. " + SHIFT + j", hl.dsp.window.resize({ x = 0,   y = 20 }), { repeating = true })

    -- Intercambiar ventanas (Swap: mainMod + ALT + hjkl)
    hl.bind(mainMod .. " + ALT + h", hl.dsp.window.swap({ direction = "left" }))
    hl.bind(mainMod .. " + ALT + l", hl.dsp.window.swap({ direction = "right" }))
    hl.bind(mainMod .. " + ALT + k", hl.dsp.window.swap({ direction = "up" }))
    hl.bind(mainMod .. " + ALT + j", hl.dsp.window.swap({ direction = "down" }))

    -- Navegar entre workspaces (mainMod + CTRL + h/l o flechas)
    hl.bind(mainMod .. " + CTRL + l",     hl.dsp.focus({ workspace = "e+1" }))
    hl.bind(mainMod .. " + CTRL + h",     hl.dsp.focus({ workspace = "e-1" }))
    hl.bind(mainMod .. " + CTRL + right", hl.dsp.focus({ workspace = "e+1" }))
    hl.bind(mainMod .. " + CTRL + left",  hl.dsp.focus({ workspace = "e-1" }))

    -- Workspaces 1..10 (10 mapea a tecla 0)
    for i = 1, 10 do
        local key = i % 10
        hl.bind(mainMod .. " + " .. key,           hl.dsp.focus({ workspace = i }))
        hl.bind(mainMod .. " + SHIFT + " .. key,   hl.dsp.window.move({ workspace = i }))
    end

    -- Scroll de workspaces con ratón
    hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
    hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

    -- Mover y redimensionar ventanas con ratón
    hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
    hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
end
