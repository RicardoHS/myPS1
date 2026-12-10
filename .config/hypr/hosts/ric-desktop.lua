-- Sobremesa: DP-1 1440p principal + HDMI-A-2 1080p en vertical a la izquierda
-- NVIDIA como única GPU
hl.env("GBM_BACKEND", "nvidia-drm")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.config({ cursor = { no_hardware_cursors = 1 } })

hl.monitor({ output = "DP-1",     mode = "2560x1440@60", position = "1080x0", scale = 1 })
hl.monitor({ output = "HDMI-A-2", mode = "1920x1080@60", position = "0x0",    scale = 1, transform = 3 })
hl.monitor({ output = "",         mode = "preferred",    position = "auto",   scale = 1 })

for i = 1, 6 do
    hl.workspace_rule({ workspace = tostring(i), monitor = "DP-1", persistent = true, default = (i == 1) })
end
for i = 7, 10 do
    hl.workspace_rule({ workspace = tostring(i), monitor = "HDMI-A-2", persistent = true, default = (i == 7) })
end

hl.on("hyprland.start", function()
    hl.exec_cmd("brave-browser")
    hl.exec_cmd("code")
    hl.exec_cmd("spotify")
end)
