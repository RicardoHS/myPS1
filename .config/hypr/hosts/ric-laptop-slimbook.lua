-- Slimbook Creative: AMD Radeon 890M (iGPU) + RTX 5070 Laptop (dGPU)
-- Renderizar en la AMD (ahorra batería); la NVIDIA solo para lo que la pida.
-- /dev/dri/amd-igpu y /dev/dri/nvidia-dgpu son enlaces creados por la regla udev
-- de install/99-hyprland-gpus.rules (los nombres cardN cambian entre arranques).
-- La NVIDIA solo si su enlace existe: si el driver no la tiene (p. ej. falla install/nvidia-rtd3), Hyprland arranca con la AMD
local function exists(path) local h = io.popen("test -e " .. path .. " && echo y"); local r = h:read("*l"); h:close(); return r == "y" end
hl.env("AQ_DRM_DEVICES", exists("/dev/dri/nvidia-dgpu") and "/dev/dri/amd-igpu:/dev/dri/nvidia-dgpu" or "/dev/dri/amd-igpu")

-- Pantalla interna 16" 2560x1600 @180 Hz. Se identifica por el panel: el nombre eDP-1/eDP-2 cambia entre arranques
local INTERNAL = "desc:BOE NE153QDM-NY3"
-- Con batería 60 Hz (todo se redibuja 3 veces menos); con cargador 180. bin/power-watch recarga Hyprland al cambiar
local function on_ac()
    local h = io.open("/sys/class/power_supply/AC0/online"); if not h then return true end
    local v = h:read("*l"); h:close(); return v ~= "0"
end
hl.monitor({ output = INTERNAL, mode = on_ac() and "2560x1600@180" or "2560x1600@60", position = "0x0", scale = 1.25 })
-- Cualquier monitor externo: resolución preferida, colocado automáticamente
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

for i = 1, 5 do
    hl.workspace_rule({ workspace = tostring(i), monitor = INTERNAL, persistent = true })
end

-- Teclado: solo US internacional (AltGr) en el portátil; el perfil común trae us,es
hl.config({ input = { kb_layout = "us", kb_variant = "altgr-intl", kb_options = "" } })

-- Touchpad: desplazamiento más suave, al estilo Mac (por defecto 1.0); kitty lo compensa en kitty/hosts/
hl.config({ input = { touchpad = { scroll_factor = 0.4, disable_while_typing = false } } })

-- Tapa (como un MacBook): al cerrar se apaga la pantalla y, si sigue cerrada LID_DELAY s, suspende
-- (con monitor externo + cargador solo apaga la interna). lid-inhibit impide que logind suspenda al
-- instante mientras Hyprland está vivo; si Hyprland muere, logind vuelve a encargarse. Ver bin/lid-switch.
hl.bind("switch:on:Lid Switch",  hl.dsp.exec_cmd("$HOME/.local/bin/lid-switch close"), { locked = true })
hl.bind("switch:off:Lid Switch", hl.dsp.exec_cmd("$HOME/.local/bin/lid-switch open"),  { locked = true })

-- Programas que en GNOME arrancan por XDG autostart (Hyprland no lo ejecuta; se eligen a mano).
-- El indicador de Slimbook no: el perfil de consumo ya se ve en la barra de Noctalia.
hl.on("hyprland.start", function()
    hl.exec_cmd("$HOME/.local/bin/lid-inhibit")
    hl.exec_cmd("$HOME/.local/bin/power-watch")
    hl.exec_cmd("$HOME/.local/bin/slimbook-notify")  -- avisos: Super, touchpad, perfil, wifi/avión
    hl.exec_cmd("/opt/1Password/1password --silent")
end)
