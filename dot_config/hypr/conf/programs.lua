-- ------------------------------------------------------------------------------
-- PROGRAMAS POR DEFECTO
-- ------------------------------------------------------------------------------
return {
    terminal    = "kitty",
    fileManager = "dolphin",
    menu        = "sh -c 'if [ -f \"$HOME/.cache/hypr-theme/wofi.css\" ]; then exec wofi --show drun --style \"$HOME/.cache/hypr-theme/wofi.css\"; else exec wofi --show drun; fi'",
    browser     = "firefox",
}
