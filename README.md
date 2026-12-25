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
- `ALT + E`: Explorador de archivos (Dolphin)
- `ALT + F`: Navegador (Firefox)
- `ALT + L`: Bloquear pantalla (Hyprlock)
- `ALT + B`: Cambiar wallpaper (dinámico con Wallust + `awww`)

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
- `SUPER + SHIFT + PRINT`: Captura de región

### Hardware
- `XF86AudioRaiseVolume` / `XF86AudioLowerVolume` / `XF86AudioMute`: Volumen (`wpctl`)
- `XF86AudioMicMute`: Silenciar micrófono (`wpctl`)
- `XF86MonBrightnessUp` / `XF86MonBrightnessDown`: Brillo (`brightnessctl`)

---

## 🎨 Características del Rice
- **Glassmorphism:** Waybar con efecto de cristal esmerilado y desenfoque real.
- **Dynamic Colors:** Los colores de la barra y acentos cambian según el wallpaper usando Wallust (`4.0+`).
- **Modularidad:** Configuraciones divididas en `~/.config/hypr/conf/` para fácil mantenimiento.
