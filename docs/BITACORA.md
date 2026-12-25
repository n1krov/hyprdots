# Bitácora del Repositorio

> **Archivo autogenerado:** se sobreescribe automáticamente en cada commit mediante `.githooks/post-commit`.
> No editar manualmente. En clones nuevos activar con: `git config core.hooksPath .githooks`.

## Estado actual

- **Última actualización:** 2026-12-25 17:05:52 -03
- **Rama:** `master`
- **Sincronización:** `origin/master` (adelante: 2, atrás: 0)

## Último commit (`HEAD`)

- **Fecha:** 2026-12-25 17:05:52 -0300
- **Autor:** n1krov <lautarorobales31@gmail.com>
- **Asunto:** feat: rediseñar tema hacker con HUD pentest, Kitty/Dunst/Hyprlock y wallpaper táctico

**Archivos tocados:**

- `M` `README.md`
- `M` `dot_config/hypr/conf/autostart.lua`
- `M` `dot_config/hypr/conf/keybinds.lua`
- `M` `dot_config/hypr/conf/windowrules.lua`
- `M` `dot_config/hypr/scripts/executable_change_wallpaper.sh`
- `A` `dot_config/hypr/scripts/executable_gen_hacker_wallpaper.py`
- `M` `dot_config/hypr/scripts/executable_switch_theme.sh`
- `A` `dot_config/hypr/scripts/executable_waybar_localip.sh`
- `A` `dot_config/hypr/scripts/executable_waybar_target.sh`
- `A` `dot_config/hypr/scripts/executable_waybar_vpn.sh`
- `A` `dot_config/hypr/themes/default/dunstrc`
- `M` `dot_config/hypr/themes/default/hypr.lua`
- `A` `dot_config/hypr/themes/default/hyprlock.conf`
- `A` `dot_config/hypr/themes/default/kitty.conf`
- `A` `dot_config/hypr/themes/default/waybar-config.jsonc`
- `A` `dot_config/hypr/themes/hacker/dunstrc`
- `M` `dot_config/hypr/themes/hacker/hypr.lua`
- `A` `dot_config/hypr/themes/hacker/hyprlock.conf`
- `A` `dot_config/hypr/themes/hacker/kitty.conf`
- `M` `dot_config/hypr/themes/hacker/meta.env`
- `A` `dot_config/hypr/themes/hacker/waybar-config.jsonc`
- `M` `dot_config/hypr/themes/hacker/waybar.css`
- `M` `dot_config/hypr/themes/hacker/wofi.css`
- `A` `dot_config/kitty/kitty.conf`
- `A` `dot_config/waybar/modules/localip.jsonc`
- `A` `dot_config/waybar/modules/target.jsonc`
- `A` `dot_config/waybar/modules/vpn.jsonc`
- `A` `dot_local/bin/executable_hypr-target`

## Historial reciente (anteriores a `HEAD`)

- `8d716b4` (2026-12-25) — feat: agregar sistema modular de temas (default y hacker) con selector wofi, CLI hypr-theme y Waybar
- `21ce9cd` (2026-12-25) — feat: migrar Hyprland a Lua (0.57+), corregir wallust v4, waybar, hyprlock y limpiar obsoletos
- `3121a41` (2026-12-25) — docs: agregar GEMINI.md, plan de accion, README actualizado y bitacora automatica
- `da6abf7` (2026-08-30) — actualizacion de configs en hyprdots
- `760943d` (2026-05-14) — add wallust para colores dinamicos en la waybar
- `c232c76` (2026-05-13) — porqueria de actualizacion de hyprland y sus parametros cagada
- `6c80441` (2026-05-13) — mg
- `4149a34` (2026-05-13) — mejora waybar ++ | keybinds para switch de ventanas
- `c71deba` (2026-05-07) — agregado hyprlock en readme
- `c2d4503` (2026-05-07) — hyprlock> keybind
- `49dc48b` (2026-05-06) — mejora: hyprlock en vez de swaylock por bugs
- `a170e9f` (2026-05-05) — mejora waybar
- `aca090a` (2026-05-05) — modif readme
- `688f592` (2026-05-05) — fc:3

## Documentos en `docs/`

- `docs/BITACORA.md`
- `docs/PLAN_ACCION.md`

## Inventario actual en `dot_config/`

- `dot_config/hypr/conf/appearance.lua`
- `dot_config/hypr/conf/autostart.lua`
- `dot_config/hypr/conf/environments.lua`
- `dot_config/hypr/conf/input.lua`
- `dot_config/hypr/conf/keybinds.lua`
- `dot_config/hypr/conf/monitors.lua`
- `dot_config/hypr/conf/programs.lua`
- `dot_config/hypr/conf/windowrules.lua`
- `dot_config/hypr/hypridle.conf`
- `dot_config/hypr/hyprland.lua`
- `dot_config/hypr/hyprlock.conf`
- `dot_config/hypr/scripts/executable_change_wallpaper.sh`
- `dot_config/hypr/scripts/executable_gen_hacker_wallpaper.py`
- `dot_config/hypr/scripts/executable_switch_theme.sh`
- `dot_config/hypr/scripts/executable_waybar_localip.sh`
- `dot_config/hypr/scripts/executable_waybar_target.sh`
- `dot_config/hypr/scripts/executable_waybar_vpn.sh`
- `dot_config/hypr/themes/default/dunstrc`
- `dot_config/hypr/themes/default/hyprlock.conf`
- `dot_config/hypr/themes/default/hypr.lua`
- `dot_config/hypr/themes/default/kitty.conf`
- `dot_config/hypr/themes/default/meta.env`
- `dot_config/hypr/themes/default/waybar-config.jsonc`
- `dot_config/hypr/themes/default/waybar.css`
- `dot_config/hypr/themes/default/wofi.css`
- `dot_config/hypr/themes/hacker/dunstrc`
- `dot_config/hypr/themes/hacker/hyprlock.conf`
- `dot_config/hypr/themes/hacker/hypr.lua`
- `dot_config/hypr/themes/hacker/kitty.conf`
- `dot_config/hypr/themes/hacker/meta.env`
- `dot_config/hypr/themes/hacker/waybar-config.jsonc`
- `dot_config/hypr/themes/hacker/waybar.css`
- `dot_config/hypr/themes/hacker/wofi.css`
- `dot_config/kitty/kitty.conf`
- `dot_config/wallust/templates/waybar.css`
- `dot_config/wallust/wallust.toml`
- `dot_config/waybar/config.jsonc`
- `dot_config/waybar/modules/backlight.jsonc`
- `dot_config/waybar/modules/battery.jsonc`
- `dot_config/waybar/modules/clock.jsonc`
- `dot_config/waybar/modules/cpu.jsonc`
- `dot_config/waybar/modules/localip.jsonc`
- `dot_config/waybar/modules/memory.jsonc`
- `dot_config/waybar/modules/network.jsonc`
- `dot_config/waybar/modules/power.jsonc`
- `dot_config/waybar/modules/pulseaudio.jsonc`
- `dot_config/waybar/modules/target.jsonc`
- `dot_config/waybar/modules/theme.jsonc`
- `dot_config/waybar/modules/tray.jsonc`
- `dot_config/waybar/modules/vpn.jsonc`
- `dot_config/waybar/modules/workspaces.jsonc`
- `dot_config/waybar/style.css`
