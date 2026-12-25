-- ------------------------------------------------------------------------------
-- ASPECTO: cargador dinámico de temas
-- Lee ~/.cache/hypr-theme/current y carga themes/<nombre>/hypr.lua
-- (cae a "default" si el tema no existe, es inválido o falla)
-- Cambiar de tema: ~/.config/hypr/scripts/switch_theme.sh (o `hypr-theme`)
-- ------------------------------------------------------------------------------
local function read_current_theme()
    local home = os.getenv("HOME")
    if not home then
        return "default"
    end

    local f = io.open(home .. "/.cache/hypr-theme/current", "r")
    if not f then
        return "default"
    end

    local name = f:read("*l")
    f:close()

    if type(name) ~= "string" then
        return "default"
    end

    name = name:gsub("^%s+", ""):gsub("%s+$", "")
    if name == "" or not name:match("^[%w_%-]+$") then
        return "default"
    end

    return name
end

local function load_theme(name)
    local module_name = "themes." .. name .. ".hypr"
    package.loaded[module_name] = nil
    return pcall(require, module_name)
end

local theme = read_current_theme()
local ok = load_theme(theme)

if not ok and theme ~= "default" then
    load_theme("default")
end
