-- ------------------------------------------------------------------------------
-- TEMA: hacker (RedTeam // Hacker)
-- Esquinas filosas, bordes rojo carmesí/neón y animaciones secas y rápidas
-- ------------------------------------------------------------------------------
hl.config({
    general = {
        gaps_in     = 2,
        gaps_out    = 4,
        border_size = 2,

        col = {
            active_border   = { colors = { "rgba(ff003cff)", "rgba(8a001eff)", "rgba(ff2a55ff)" }, angle = 45 },
            inactive_border = "rgba(3a0d16cc)",
        },

        layout = "dwindle",
    },

    decoration = {
        rounding         = 0,
        active_opacity   = 1.0,
        inactive_opacity = 0.94,

        shadow = {
            enabled        = true,
            range          = 10,
            render_power   = 3,
            color          = "rgba(ff003c55)",
            color_inactive = "rgba(000000aa)",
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
