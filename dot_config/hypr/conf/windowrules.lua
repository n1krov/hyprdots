-- ------------------------------------------------------------------------------
-- REGLAS DE VENTANAS (Window Rules)
-- ------------------------------------------------------------------------------
hl.window_rule({
    name  = "float-pavucontrol",
    match = { class = "^(pavucontrol)$" },
    float = true,
})

hl.window_rule({
    name  = "float-polkit-kde",
    match = { class = "^(polkit-kde-authentication-agent-1)$" },
    float = true,
})

hl.window_rule({
    name   = "float-hypr-keys",
    match  = { class = "^(dev\\.hyprdots\\.hyprkeys)$" },
    float  = true,
    center = true,
    size   = "980 680",
})

hl.window_rule({
    name           = "suppress-maximize-events",
    match          = { class = ".*" },
    suppress_event = "maximize",
})
