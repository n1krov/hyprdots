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
    name    = "kitty-opacity",
    match   = { class = "^(kitty)$" },
    opacity = "0.85 0.85",
})
