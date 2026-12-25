-- ==============================================================================
-- HYPRLAND CONFIGURATION FILE (MODULAR - LUA / Hyprland 0.57+)
-- ==============================================================================

local function load_module(name)
    package.loaded[name] = nil
    return require(name)
end

load_module("conf.monitors")
local programs = load_module("conf.programs")
load_module("conf.autostart")
load_module("conf.environments")
load_module("conf.appearance")
load_module("conf.input")
load_module("conf.windowrules")
load_module("conf.keybinds")(programs)
