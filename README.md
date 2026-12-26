# Hyprland Desktop (Dynamic Rice)

Este repositorio contiene los archivos de configuración (dotfiles) para un entorno de escritorio en **Hyprland** altamente dinámico y estético, gestionado con **chezmoi**. Utiliza **Wallust** para generar paletas de colores que reaccionan automáticamente al fondo de pantalla.

## 📦 Instalación

Sigue estos pasos para replicar el entorno en una instalación limpia de **Arch Linux**.

### 1. Instalar Dependencias (Pacman)
Ejecuta el siguiente comando para instalar el núcleo del sistema y las utilidades esenciales:

```bash
sudo pacman -S --needed \
    hyprland waybar hyprlock hypridle \
    pipewire wireplumber pipewire-audio pipewire-alsa pipewire-pulse \
    network-manager-applet polkit-kde-agent brightnessctl pavucontrol \
    dunst dolphin kitty btop wofi \
    wl-clipboard cliphist grim slurp hyprshot \
    chezmoi jq unzip ttf-hack-nerd
```

### 2. Instalar Herramientas de Estética (AUR)
Usa un helper como `yay` o `paru` para instalar las herramientas de personalización dinámica:

```bash
yay -S --needed wallust-git awww-git ttf-inter
```

---

## 🚀 Configuración con Chezmoi

1. **Inicializar y aplicar:**
   ```bash
   chezmoi init https://github.com/n1krov/hyprdots.git
   chezmoi apply -v
   ```

2. **Activar hooks de bitácora automática (opcional, para desarrollo del repo):**
   ```bash
   cd ~/.local/share/chezmoi
   git config core.hooksPath .githooks
   ```

3. **Inicializar el Rice:**
   Ejecuta el script de wallpaper por primera vez para generar la paleta de colores inicial (si no hay wallpapers en `~/.config/hypr/wallpapers`, usará una paleta fallback para que Waybar arranque igual):
   ```bash
   ~/.config/hypr/scripts/change_wallpaper.sh
   ```

---

## ⌨️ Atajos de Teclado Principales

Esquema general: `SUPER` para gestión de ventanas, layouts, workspaces y shell; `ALT` para abrir aplicaciones, bloqueo y wallpaper.

### Aplicaciones y Sistema
- `SUPER + RETURN`: Terminal (Kitty)
- `SUPER + W`: Cerrar ventana activa
- `SUPER + SHIFT + M`: Salir de Hyprland
- `SUPER + R`: Lanzador de aplicaciones (Wofi)
- `SUPER + SHIFT + R`: Recargar Waybar (aplica cambios de CSS)
- `SUPER + A`: Visor de atajos de teclado (`hypr-keys`)
- `ALT + E`: Explorador de archivos (Dolphin)
- `ALT + F`: Navegador (Firefox)
- `ALT + L`: Bloquear pantalla (Hyprlock)
- `ALT + B`: Cambiar wallpaper (dinámico con Wallust + `awww`)
- `ALT + T`: Selector de temas (Wofi)
- `ALT + SHIFT + T`: Pasar al siguiente tema

### Gestión de Ventanas y Workspaces
- `SUPER + hjkl` o `SUPER + flechas`: Cambiar el foco
- `SUPER + SHIFT + hjkl`: Redimensionar ventana activa
- `SUPER + ALT + hjkl`: Intercambiar posición de ventanas (Swap)
- `SUPER + CTRL + h/l` o `SUPER + CTRL + izquierda/derecha`: Navegar entre workspaces
- `SUPER + 1..0`: Cambiar al workspace 1..10
- `SUPER + SHIFT + 1..0`: Mover ventana activa al workspace 1..10
- `SUPER + scroll`: Cambiar entre workspaces con el ratón
- `SUPER + click izq/der`: Mover / redimensionar ventana con el ratón
- `SUPER + F`: Pantalla completa
- `SUPER + V`: Alternar modo flotante
- `SUPER + P`: Alternar pseudo-tiling
- `SUPER + T`: Alternar división de split (`togglesplit`)

### Capturas (Hyprshot)
Se guardan en `~/Pictures/Screenshots` y se copian al portapapeles.
- `PRINT`: Captura de pantalla completa
- `SUPER + PRINT`: Captura de ventana activa
- `ALT + S` o `SUPER + SHIFT + PRINT`: Captura de región

### Hardware
- `XF86AudioRaiseVolume` / `XF86AudioLowerVolume` / `XF86AudioMute`: Volumen (`wpctl`)
- `XF86AudioMicMute`: Silenciar micrófono (`wpctl`)
- `XF86MonBrightnessUp` / `XF86MonBrightnessDown`: Brillo (`brightnessctl`)

---

## 🎭 Sistema de Temas

Los temas viven en `~/.config/hypr/themes/<tema>/` (`hypr.lua`, `waybar.css`, `waybar-config.jsonc`, `wofi.css`, `kitty.conf`, `dunstrc`, `hyprlock.conf`, `meta.env`) y cambian **todo el escritorio en vivo** (Hyprland, Waybar y su layout, Wofi, Kitty, Dunst, Hyprlock y wallpaper).

| Tema | Estilo |
|------|--------|
| `default` | Dynamic Glass: barra flotante con píldoras redondeadas, colores dinámicos de Wallust |
| `hacker` | RedTeam: barra full-width plana en obsidiana y rojo sangre, workspaces `01..05`, módulos **VPN / Target / IP local**, Kitty/Dunst/Hyprlock coordinados y wallpaper táctico oscuro |

```bash
hypr-theme               # abre el selector (Wofi)
hypr-theme hacker        # aplica el tema hacker
hypr-theme default       # vuelve al tema por defecto
hypr-theme --next        # siguiente tema
hypr-theme --list        # lista los temas (* = activo)

hypr-target 10.10.11.42 box   # fija la IP/nombre del objetivo en Waybar
hypr-target clear             # limpia el objetivo

hypr-keys                     # abre el visor visual de atajos (GTK4, o SUPER + A)
hypr-keys --cli [filtro]      # muestra los atajos con colores en la terminal
```

También se puede cambiar con `ALT + T` / `ALT + SHIFT + T` o desde el botón de tema a la izquierda de la Waybar (click = selector, click derecho = siguiente). En el modo `hacker`, click en **VPN** o **IP local** copia la IP al portapapeles; click izq en **Target** copia la IP y click der abre el input rápido.

Opcional: poner fondos dedicados del modo hacker en `~/.config/hypr/wallpapers/hacker/`. Si esa carpeta está vacía o no existe, se genera automáticamente un wallpaper táctico oscuro/rojo en `~/.cache/hypr-theme/hacker_wallpaper.png`. Para crear un tema nuevo basta con agregar otra carpeta en `themes/` con `hypr.lua` y `waybar.css`.

---

## 🎨 Características del Rice
- **Glassmorphism:** Waybar con efecto de cristal esmerilado y desenfoque real.
- **Dynamic Colors:** Los colores de la barra y acentos cambian según el wallpaper usando Wallust (`4.0+`).
- **Modularidad:** Configuraciones divididas en `~/.config/hypr/conf/` para fácil mantenimiento.
