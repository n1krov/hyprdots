#!/bin/bash

# Directorio de fondos
DIR="$HOME/.config/hypr/wallpapers/"

# Seleccionar una imagen al azar
PICS=($(find "$DIR" -type f \( -name "*.jpg" -o -name "*.jpeg" -o -name "*.png" -o -name "*.gif" -o -name "*.webp" \)))
RANDOM_PIC="${PICS[ $RANDOM % ${#PICS[@]} ]}"

# 1. Generar paleta con wallust (ignora errores si una imagen falla al parsear)
wallust run "$RANDOM_PIC" || true

# 2. Cambiar fondo con awww
awww img "$RANDOM_PIC" --transition-type random --transition-step 90 --transition-fps 60

# 3. Refrescar Waybar (SIGUSR2 recarga CSS sin reiniciar el proceso)
pkill -SIGUSR2 waybar || true

# 4. Actualizar Hyprlock (copiando el fondo a una ruta fija en ~/.cache)
mkdir -p ~/.cache
cp "$RANDOM_PIC" ~/.cache/current_wallpaper.jpg

