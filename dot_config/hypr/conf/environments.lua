-- ------------------------------------------------------------------------------
-- VARIABLES DE ENTORNO (ENV)
-- ------------------------------------------------------------------------------
-- Identidad de sesión Wayland / Hyprland
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")

-- Tema del cursor
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- Forzar Wayland en aplicaciones
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("GDK_BACKEND", "wayland,x11")
hl.env("SDL_VIDEODRIVER", "wayland")
hl.env("CLUTTER_BACKEND", "wayland")

-- Layout de teclado por defecto para XKB / Wayland
hl.env("XKB_DEFAULT_LAYOUT", "latam")
