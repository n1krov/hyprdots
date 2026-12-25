# Plan de Acción — Reparación y Mejora de `hyprdots`

Este plan organiza en fases los arreglos detectados en la auditoría inicial del repositorio para recuperar y estabilizar el escritorio Hyprland gestionado con `chezmoi`.

---

## Fase 0 — Base operativa

- [x] Crear `.chezmoiignore` para excluir `README.md`, `GEMINI.md`, `docs/` y `.githooks/` del despliegue en `~/`.
- [x] Crear `GEMINI.md` con contexto del repo, reglas de `chezmoi`, convenciones de Hyprland y flujo de trabajo.
- [x] Implementar bitácora automática `docs/BITACORA.md` mediante `.githooks/post-commit` y `.githooks/update-bitacora.sh` (`core.hooksPath = .githooks`).
- [x] Crear este documento `docs/PLAN_ACCION.md`.

---

## Fase 1 — Diagnóstico del entorno real (`~/.config` y sesión Hyprland)

- [x] Probar renderizado real de `wallust 4.0.0-alpha` con `dot_config/wallust/wallust.toml` y `dot_config/wallust/templates/waybar.css` (detectado `color_space = "lab"` obsoleto en v4; plantilla Jinja2 válida sin `pywal = true`).
- [x] Validar sintaxis JSON de `dot_config/waybar/config.jsonc` y los 10 módulos en `dot_config/waybar/modules/*.jsonc`.
- [x] Verificar dispositivo de brillo (`/sys/class/backlight/intel_backlight` presente) y binarios de Waybar (`btop`, `nm-connection-editor` y `powerprofilesctl` presentes; **`pavucontrol` faltante**).
- [ ] Comparar el estado real de `~/.config` contra el repositorio (`chezmoi diff` / `chezmoi status` en la máquina real fuera del sandbox).
- [ ] Verificar si existe `~/.config/hypr/wallpapers/` y si contiene imágenes válidas.
- [ ] Revisar si Hyprland `0.57.2` reporta errores de configuración (`hyprctl configerrors` o banner rojo al iniciar).

---

## Fase 2 — Arreglos críticos en dotfiles

- [x] Renombrar `dot_config/hypr/scripts/change_wallpaper.sh` a `dot_config/hypr/scripts/executable_change_wallpaper.sh` para que `chezmoi apply` preserve el permiso de ejecución (`+x`).
- [x] Endurecer `executable_change_wallpaper.sh`:
  - Validar que `$DIR` exista y tenga al menos una imagen (fallback con `wallust -s theme Catppuccin-Macchiato` si no hay fondos).
  - Crear `~/.cache/wallust` si no existe.
  - Manejar nombres de archivo con espacios usando `mapfile -d ''` / `find -print0`.
  - Asegurar que `awww-daemon` esté corriendo antes de invocar `awww img`.
- [x] Corregir `dot_config/waybar/style.css` y `dot_config/wallust/templates/waybar.css`:
  - Reemplazar `@subtext0` por `@color7` en `#workspaces button` y definir `@subtext0` en el template por compatibilidad.
  - Garantizar salto de línea final en `style.css`.
- [x] Actualizar `dot_config/wallust/wallust.toml` a sintaxis limpia de `wallust 4.0+` (quitar `color_space = "lab"`, agregar `palette = "salience"`).
- [x] Corregir `dot_config/hypr/hyprlock.conf`:
  - Reemplazar la ruta hardcodeada `/home/liskov/.config/hypr/wallpapers/c15.jpeg` por `~/.cache/current_wallpaper.jpg`.
- [x] Hallazgo extra corregido en `dot_config/hypr/conf/keybinds.conf`:
  - Quitar el flag inválido `--clipboard` de los 3 comandos `hyprshot` (`hyprshot` ya copia al portapapeles por defecto con `-o`).
  - Reemplazar `killall waybar` por `pkill -x waybar` (más portable en Arch).
- [x] **Migración completa de Hyprland `.conf` → `.lua` (Hyprland `0.57.2`):**
  - Detectado que Hyprland `0.57.2` ignora `hyprland.conf` / `conf/*.conf` y carga exclusivamente `hyprland.lua` (por eso el teclado quedaba en `us` y se usaba la config autogenerada).
  - Migrados `dot_config/hypr/hyprland.lua` y los 8 módulos en `dot_config/hypr/conf/*.lua` (incluyendo `kb_layout = "latam"` y `XKB_DEFAULT_LAYOUT=latam`).
  - Eliminados los `.conf` obsoletos de Hyprland (`hypridle.conf` y `hyprlock.conf` se mantienen en `.conf`).
  - Validado con `Hyprland --verify-config -c dot_config/hypr/hyprland.lua` → `config ok`.

---

## Fase 3 — Dependencias y `autostart.conf`

- [x] Mantener `hypridle` y `cliphist` en `dot_config/hypr/conf/autostart.conf` (confirmado por el usuario).
- [x] Coordinar el arranque en `dot_config/hypr/conf/autostart.conf` (`awww-daemon` + `change_wallpaper.sh` + `waybar`) para evitar condiciones de carrera cuando `~/.cache/wallust/waybar.css` aún no existe.
- [ ] Instalar paquetes faltantes en la máquina real:
  ```bash
  sudo pacman -S --needed hypridle cliphist pavucontrol
  ```

---

## Fase 4 — Limpieza, documentación y sincronización Git

- [x] Eliminar restos obsoletos (confirmado por el usuario):
  - `dot_config/swaylock/config` (reemplazado por `hyprlock`).
  - `dot_config/waybar/themes/macchiato.css` (sin uso).
- [x] Sincronizar `README.md` con `dot_config/hypr/conf/keybinds.conf`, agregar `cliphist` y `pavucontrol`, corregir URL del repo y documentar `git config core.hooksPath .githooks`.
- [x] Unificar el repositorio único en `~/programs/hyprdots` como `sourceDir` de `chezmoi` (integrando mejoras de `da6abf7`).
- [ ] Revisar commits pendientes y pushear a `origin/master` cuando el usuario lo indique.

---

## Fase 5 — Verificación integral (pendiente en sesión real)

- [ ] Ejecutar `chezmoi diff` y `chezmoi apply -v`.
- [ ] Ejecutar `~/.config/hypr/scripts/change_wallpaper.sh` y comprobar:
  - Cambio de wallpaper con `awww`.
  - Generación correcta de `~/.cache/wallust/waybar.css`.
  - Recarga de CSS en `waybar` sin errores.
  - Funcionamiento correcto de `hyprlock` con el fondo actualizado.
