-- ------------------------------------------------------------------------------
-- TEMA: hacker (RedTeam // Hacker)
-- Esquinas filosas, bordes rojo sangre real y animaciones secas y rápidas
-- ------------------------------------------------------------------------------
hl.config({
    general = {
        gaps_in     = 3,
        gaps_out    = 6,
        border_size = 2,

        col = {
            active_border   = { colors = { "rgba(dc2626ee)", "rgba(5c0a0aee)", "rgba(b91c1cee)" }, angle = 45 },
            inactive_border = "rgba(261012cc)",
        },

        layout = "dwindle",
    },

    decoration = {
        rounding         = 0,
        active_opacity   = 1.0,
        inactive_opacity = 0.94,

        shadow = {
            enabled        = true,
            range          = 14,
            render_power   = 3,
            color          = "rgba(dc262638)",
            color_inactive = "rgba(000000cc)",
        },

        blur = {
            enabled  = true,
            size     = 2,
            passes   = 1,
            vibrancy = 0.08,
        },
    },

    animations = {
        enabled = true,
    },

    dwindle = {
        preserve_split = true,
    },

    master = {
        new_status = "master",
    },
})

-- Curva y animaciones (rápidas y secas)
hl.curve("hackerSnap", { type = "bezier", points = { { 0.12, 1.0 }, { 0.22, 1.0 } } })

hl.animation({ leaf = "windows",     enabled = true, speed = 3, bezier = "hackerSnap" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 3, bezier = "hackerSnap", style = "popin 90%" })
hl.animation({ leaf = "border",      enabled = true, speed = 5, bezier = "default" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 6, bezier = "default" })
hl.animation({ leaf = "fade",        enabled = true, speed = 3, bezier = "default" })
hl.animation({ leaf = "workspaces",  enabled = true, speed = 3, bezier = "hackerSnap", style = "slide" })

-- Opacidad de terminal para este tema
hl.window_rule({
    name    = "kitty-opacity",
    match   = { class = "^(kitty)$" },
    opacity = "0.95 0.92",
})
