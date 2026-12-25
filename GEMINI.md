# GEMINI.md — Contexto del Repositorio (`hyprdots`)

## Propósito y rol del asistente

Este repositorio contiene los dotfiles de un escritorio **Arch Linux + Hyprland** modular, gestionado con **chezmoi** (`github.com/n1krov/hyprdots.git`, rama `master`).

Componentes principales:
- **Compositor:** Hyprland (configuración modular)
- **Barra de estado:** Waybar
- **Colores dinámicos:** Wallust
- **Fondo de pantalla:** `awww` / `awww-daemon`
- **Bloqueo e inactividad:** Hyprlock, Hypridle
- **Utilidades:** Dunst, Wofi, Kitty, Dolphin, Hyprshot

El asistente se limita a **gestionar, mantener, diagnosticar y mejorar este repositorio** y ayudar al usuario a ajustar su escritorio Hyprland.

## Reglas críticas de Chezmoi

- Los archivos que se despliegan en `~/.config/` viven bajo `dot_config/`.
- La fuente oficial del repositorio vive en `~/programs/hyprdots` (configurado vía `sourceDir` en `~/.config/chezmoi/chezmoi.toml`, remoto SSH `git@github.com:n1krov/hyprdots`).
- Todo script ejecutable **DEBE** llevar el prefijo `executable_` (por ejemplo, `executable_change_wallpaper.sh`), porque chezmoi no preserva el bit `+x` sin ese prefijo.
- Mantener `README.md`, `GEMINI.md`, `docs/`, `docs/**`, `.githooks/` y `.githooks/**` en `.chezmoiignore` para evitar que chezmoi los despliegue en `~/`.
- **Nunca hardcodear rutas con nombres de usuario** (ej. `/home/<usuario>/...`). Usar `~`, `$HOME` o templates `.tmpl` de chezmoi cuando la herramienta destino no expanda `~`.
- No commitear wallpapers ni archivos pesados (ya ignorados en `.gitignore`).

## Convenciones del escritorio Hyprland

- **Hyprland `0.57+` usa configuración exclusivamente en Lua** (`dot_config/hypr/hyprland.lua`). Los archivos `hypridle.conf` y `hyprlock.conf` siguen usando `.conf`.
- La configuración está dividida de forma modular en `dot_config/hypr/conf/`:
  - `monitors.lua`, `programs.lua`, `autostart.lua`, `environments.lua`, `appearance.lua`, `input.lua`, `windowrules.lua`, `keybinds.lua`.
- Esquema de atajos de teclado:
  - `mainMod` (`SUPER`) para gestión de ventanas, layouts, workspaces y shell.
  - `ALT` para abrir aplicaciones, bloquear pantalla (`hyprlock`) y cambiar wallpaper (`change_wallpaper.sh`).
  - Mantener `README.md` sincronizado con `dot_config/hypr/conf/keybinds.lua`.
- Validar compatibilidad contra las versiones instaladas en Arch Linux:
  - `Hyprland 0.57+` (`XDG_RUNTIME_DIR=/tmp/... Hyprland --verify-config -c dot_config/hypr/hyprland.lua`)
  - `Waybar 0.16+`
  - `Wallust 4.0+`

## Documentación y Bitácora (`docs/`)

- `docs/BITACORA.md` se **sobreescribe automáticamente en cada commit** mediante `.githooks/post-commit` (`core.hooksPath = .githooks`).
  - **No editar `docs/BITACORA.md` manualmente.**
  - En un clon nuevo, reactivar el hook con:
    ```bash
    git config core.hooksPath .githooks
    ```
- Los planes de acción, auditorías y diagnósticos viven en `docs/` (comenzando por `docs/PLAN_ACCION.md`).

## Flujo de trabajo esperado

1. Al iniciar una sesión, leer `docs/BITACORA.md` y `docs/PLAN_ACCION.md` para ubicarse rápidamente.
2. Antes de commitear, validar los cambios según corresponda:
   - `chezmoi managed` (confirmar que no se filtren archivos del repo a `~/`).
   - `bash -n` para scripts de shell.
   - Revisión de sintaxis Lua (`Hyprland --verify-config`), JSONC / CSS / TOML / `.conf`.
3. Realizar commits atómicos con mensajes claros y descriptivos (preferentemente en español o con prefijos tipo `fix:`, `feat:`, `docs:`).
4. No hacer `git push` salvo que el usuario lo pida explícitamente.

## Canario de contexto

- Terminar **todas** las respuestas al usuario con el emoji de un pollo (`🐔`) en la última línea. Sirve como señal ("canario") de que este `GEMINI.md` sigue activo en el contexto y no hace falta abrir una conversación nueva.
