-- Slimbook Creative: AMD Radeon 890M (iGPU) + RTX 5070 Laptop (dGPU)
-- Renderizar en la AMD (ahorra batería); la NVIDIA solo para lo que la pida.
-- /dev/dri/amd-igpu y /dev/dri/nvidia-dgpu son enlaces creados por la regla udev
-- de install/99-hyprland-gpus.rules (los nombres cardN cambian entre arranques).
hl.env("AQ_DRM_DEVICES", "/dev/dri/amd-igpu:/dev/dri/nvidia-dgpu")

-- Pantalla interna 16" 2560x1600 @180 Hz
hl.monitor({ output = "eDP-2", mode = "2560x1600@180", position = "0x0", scale = 1.25 })
-- Cualquier monitor externo: resolución preferida, colocado automáticamente
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

for i = 1, 5 do
    hl.workspace_rule({ workspace = tostring(i), monitor = "eDP-2", persistent = true })
end

-- Teclado: solo US internacional (AltGr) en el portátil; el perfil común trae us,es
hl.config({ input = { kb_layout = "us", kb_variant = "altgr-intl", kb_options = "" } })

-- Touchpad: desplazamiento más suave, al estilo Mac (por defecto 1.0); kitty lo compensa en kitty/hosts/
hl.config({ input = { touchpad = { scroll_factor = 0.4 } } })
