-- ============================================================
--  Hyprland 0.57+ (Lua) · myPS1 · rojo/negro
--  Estructura:
--    conf/palette.lua     colores compartidos
--    conf/settings.lua    opciones generales, input, decoración
--    conf/animations.lua  curvas y animaciones
--    conf/keybinds.lua    atajos
--    conf/rules.lua       reglas de ventanas y capas
--    conf/autostart.lua   programas al arrancar
--    hosts/<hostname>.lua monitores, GPU y extras por equipo
-- ============================================================

local function hostname()
    local f = io.open("/etc/hostname", "r")
    if not f then return "default" end
    local name = f:read("*l") or "default"
    f:close()
    return (name:gsub("%s+", ""))
end

HOST = hostname()

require("conf.settings")
require("conf.animations")
require("conf.keybinds")
require("conf.rules")
require("conf.focus")
require("conf.autostart")

-- Configuración específica del equipo (si no existe, usa hosts/default.lua)
local confdir = (os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")) .. "/hypr"
local f = io.open(confdir .. "/hosts/" .. HOST .. ".lua", "r")
if f then
    f:close()
    require("hosts." .. HOST)
else
    require("hosts.default")
end
