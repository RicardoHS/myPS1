-- Slimbook Creative: AMD Radeon 890M (iGPU) + RTX 5070 Laptop (dGPU)
-- Renderizar en la AMD (ahorra batería); la NVIDIA solo para lo que la pida.
-- /dev/dri/amd-igpu y /dev/dri/nvidia-dgpu son enlaces creados por la regla udev
-- de install/99-hyprland-gpus.rules (los nombres cardN cambian entre arranques).
hl.env("AQ_DRM_DEVICES", "/dev/dri/amd-igpu:/dev/dri/nvidia-dgpu")

-- Pantalla interna 16" 2560x1600 @180 Hz. Se identifica por el panel: el nombre eDP-1/eDP-2 cambia entre arranques
local INTERNAL = "desc:BOE NE153QDM-NY3"
hl.monitor({ output = INTERNAL, mode = "2560x1600@180", position = "0x0", scale = 1.25 })
-- Cualquier monitor externo: resolución preferida, colocado automáticamente
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

for i = 1, 5 do
    hl.workspace_rule({ workspace = tostring(i), monitor = INTERNAL, persistent = true })
end

-- Teclado: solo US internacional (AltGr) en el portátil; el perfil común trae us,es
hl.config({ input = { kb_layout = "us", kb_variant = "altgr-intl", kb_options = "" } })

-- Touchpad: desplazamiento más suave, al estilo Mac (por defecto 1.0); kitty lo compensa en kitty/hosts/
hl.config({ input = { touchpad = { scroll_factor = 0.4 } } })

-- Tapa (como un MacBook): al cerrar se apaga la pantalla y, si sigue cerrada LID_DELAY s, suspende
-- (con monitor externo + cargador solo apaga la interna). lid-inhibit impide que logind suspenda al
-- instante mientras Hyprland está vivo; si Hyprland muere, logind vuelve a encargarse. Ver bin/lid-switch.
hl.bind("switch:on:Lid Switch",  hl.dsp.exec_cmd("$HOME/.local/bin/lid-switch close"), { locked = true })
hl.bind("switch:off:Lid Switch", hl.dsp.exec_cmd("$HOME/.local/bin/lid-switch open"),  { locked = true })

-- Programas que en GNOME arrancan por XDG autostart (Hyprland no lo ejecuta; se eligen a mano para no
-- arrancar los ajustes de GNOME/Ubuntu): indicador de Slimbook (bandeja + avisos del botón de consumo) y 1Password
hl.on("hyprland.start", function()
    hl.exec_cmd("$HOME/.local/bin/lid-inhibit")
    hl.exec_cmd("slimbookindicator")
    hl.exec_cmd("/opt/1Password/1password --silent")
end)
