-- ------------------------------------------------------------------------------
-- MONITORES
-- ------------------------------------------------------------------------------
-- Monitor externo a la izquierda (origen 0x0 para evitar coordenadas negativas)
hl.monitor({
    output   = "HDMI-A-1",
    mode     = "preferred",
    position = "0x0",
    scale    = "auto",
})

-- Pantalla de la laptop a la derecha del monitor externo (o 0x0 si está sola)
hl.monitor({
    output   = "eDP-1",
    mode     = "preferred",
    position = "auto-right",
    scale    = "auto",
})

-- Fallback para cualquier otro monitor conectado
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})
