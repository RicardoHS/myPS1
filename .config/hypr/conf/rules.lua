-- Aplicaciones a su escritorio
hl.window_rule({ name = "brave",   match = { class = "^(Brave-browser)$" }, workspace = "1 silent" })
hl.window_rule({ name = "vscode",  match = { class = "^(Code)$" },          workspace = "3 silent" })
hl.window_rule({ name = "spotify", match = { class = "^(Spotify)$" },       workspace = "5 silent" })

-- Flotantes
hl.window_rule({ match = { class = "dev.noctalia.Noctalia" }, float = true, size = { 1080, 920 } })
hl.window_rule({ match = { class = "^(pavucontrol|org.pulseaudio.pavucontrol|blueman-manager|nm-connection-editor)$" }, float = true, center = true })
hl.window_rule({ match = { title = "^(Picture-in-Picture|Imagen con imagen)$" }, float = true, pin = true })

-- Consola IA (botón AI): ventana normal en mosaico, sin oscurecer
hl.window_rule({ match = { class = "^(ai-console)$" }, no_dim = true })

-- Ayuda de atajos (bin/keyhints)
hl.window_rule({ match = { class = "^(keyhints)$" }, float = true, center = true, size = { 900, 760 }, no_dim = true })

-- No suspender con vídeo a pantalla completa
hl.window_rule({ match = { fullscreen = true }, idle_inhibit = "fullscreen" })

-- Capas de Noctalia: blur y sin animaciones de Hyprland
hl.layer_rule({
    name = "noctalia",
    match = { namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$" },
    no_anim = true,
    ignore_alpha = 0.5,
    blur = true,
    blur_popups = true,
})
