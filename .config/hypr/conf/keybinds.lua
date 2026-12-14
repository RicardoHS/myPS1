local mod = "SUPER"
local noctalia = "noctalia msg "
local term = "kitty -1"   -- instancia única: ventanas nuevas casi instantáneas
local bin = "$HOME/.local/bin/"

-- bind(teclas, acción, "Grupo: descripción", flags)
-- La descripción es la que muestra la ayuda de atajos (SUPER+H / botón de la barra → bin/keyhints).
local function bind(keys, action, desc, flags)
    flags = flags or {}
    if desc then flags.description = desc end
    hl.bind(keys, action, flags)
end
local exec = hl.dsp.exec_cmd

-- Aplicaciones
bind(mod .. " + RETURN", exec(term),                                    "Aplicaciones: Terminal (kitty)")
bind(mod .. " + D",      exec(noctalia .. "panel-toggle launcher"),     "Aplicaciones: Lanzador")
bind(mod .. " + SPACE",  exec(noctalia .. "panel-toggle launcher"),     "Aplicaciones: Lanzador")
bind(mod .. " + E",      exec("nautilus"),                              "Aplicaciones: Archivos")
bind(mod .. " + A",      exec(bin .. "ai-console"),                     "Aplicaciones: Consola IA (OpenCode + Qwen4)")
bind("SUPER + SHIFT + XF86TouchpadOff", exec(bin .. "ai-console"),      "Aplicaciones: Consola IA (OpenCode + Qwen4)")
bind(mod .. " + H",      exec(bin .. "keyhints"),                       "Aplicaciones: Esta ayuda de atajos")

-- Shell (Noctalia)
bind(mod .. " + S",         exec(noctalia .. "panel-toggle control-center"), "Escritorio: Centro de control")
bind(mod .. " + V",         exec(noctalia .. "panel-toggle clipboard"),      "Escritorio: Historial del portapapeles")
bind(mod .. " + W",         exec(noctalia .. "panel-toggle wallpaper"),      "Escritorio: Fondos de pantalla")
bind(mod .. " + comma",     exec(noctalia .. "settings-toggle"),             "Escritorio: Ajustes de Noctalia")
bind(mod .. " + BackSpace", exec(noctalia .. "panel-toggle session"),        "Escritorio: Menú de apagado")
bind(mod .. " + L",         exec(noctalia .. "session lock"),                "Escritorio: Bloquear")
bind(mod .. " + N",         exec(noctalia .. "notification-dnd-toggle"),     "Escritorio: No molestar")
bind(mod .. " + SHIFT + C", exec(noctalia .. "caffeine-toggle"),             "Escritorio: Caffeine (no suspender)")
bind(mod .. " + SHIFT + R", exec(noctalia .. "config-reload"),               "Escritorio: Recargar Noctalia")
bind("ALT + TAB",           exec(noctalia .. "window-switcher"),             "Escritorio: Cambiar de ventana")
bind(mod .. " + SHIFT + E", exec("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"),
                                                                             "Escritorio: Salir de Hyprland")

-- Capturas
bind("Print",               exec(noctalia .. "screenshot-fullscreen"), "Capturas: Pantalla completa")
bind(mod .. " + SHIFT + S", exec(noctalia .. "screenshot-region"),     "Capturas: Región")
bind(mod .. " + SHIFT + P", exec("hyprpicker -a"),                     "Capturas: Selector de color (copia al portapapeles)")

-- Ventanas (mismos atajos que la config anterior)
bind(mod .. " + SHIFT + Q",     hl.dsp.window.close(),                                           "Ventanas: Cerrar")
bind(mod .. " + F",             hl.dsp.window.fullscreen({ action = "toggle", mode = "fullscreen" }), "Ventanas: Pantalla completa")
bind(mod .. " + M",             hl.dsp.window.fullscreen({ action = "toggle", mode = "maximized" }),  "Ventanas: Maximizar")
bind(mod .. " + SHIFT + SPACE", hl.dsp.window.float({ action = "toggle" }),                      "Ventanas: Flotante / mosaico")
bind(mod .. " + J",             hl.dsp.layout("togglesplit"),                                    "Ventanas: Cambiar división horizontal/vertical")

-- Foco / mover con flechas (solo la izquierda lleva descripción para no repetir 4 líneas en la ayuda)
local arrows = { left = "←", right = "→", up = "↑", down = "↓" }
for _, d in ipairs({ "left", "right", "up", "down" }) do
    bind(mod .. " + " .. d,         hl.dsp.focus({ direction = d }),       d == "left" and "Ventanas: Mover el foco (flechas)" or nil)
    bind(mod .. " + SHIFT + " .. d, hl.dsp.window.move({ direction = d }), d == "left" and "Ventanas: Mover la ventana (flechas)" or nil)
end
bind(mod .. " + CTRL + left",  hl.dsp.window.resize({ x = -50, y = 0,   relative = true }), "Ventanas: Redimensionar (flechas)", { repeating = true })
bind(mod .. " + CTRL + right", hl.dsp.window.resize({ x = 50,  y = 0,   relative = true }), nil, { repeating = true })
bind(mod .. " + CTRL + up",    hl.dsp.window.resize({ x = 0,   y = -50, relative = true }), nil, { repeating = true })
bind(mod .. " + CTRL + down",  hl.dsp.window.resize({ x = 0,   y = 50,  relative = true }), nil, { repeating = true })

-- Ratón: mover / redimensionar
bind(mod .. " + mouse:272",  hl.dsp.window.drag(),                 "Ventanas: Arrastrar ventana",     { mouse = true })
bind(mod .. " + mouse:273",  hl.dsp.window.resize(),               "Ventanas: Redimensionar con ratón", { mouse = true })
bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }), "Escritorios: Siguiente")
bind(mod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }), "Escritorios: Anterior")

-- Escritorios 1-10:  SUPER+n ir · SUPER+SHIFT+n mover sin seguir · SUPER+CTRL+n mover y seguir
for i = 1, 10 do
    local key = i % 10
    local first = (i == 1)
    bind(mod .. " + " .. key,         hl.dsp.focus({ workspace = i }),                    first and "Escritorios: Ir al escritorio (1…0)" or nil)
    bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i, follow = false }), first and "Escritorios: Mover ventana sin seguirla (1…0)" or nil)
    bind(mod .. " + CTRL + " .. key,  hl.dsp.window.move({ workspace = i }),              first and "Escritorios: Mover ventana y seguirla (1…0)" or nil)
end
bind(mod .. " + TAB",           hl.dsp.focus({ workspace = "previous" }),                 "Escritorios: Volver al anterior")
bind(mod .. " + grave",         hl.dsp.workspace.toggle_special("scratch"),               "Escritorios: Mostrar/ocultar scratchpad")
bind(mod .. " + SHIFT + grave", hl.dsp.window.move({ workspace = "special:scratch" }),    "Escritorios: Mandar ventana al scratchpad")

-- Teclas multimedia / Fn (funcionan también con la pantalla bloqueada)
local fn = function() return { locked = true, repeating = true } end
bind("XF86AudioRaiseVolume",  exec(noctalia .. "volume-up"),       "Multimedia: Volumen + / −", fn())
bind("XF86AudioLowerVolume",  exec(noctalia .. "volume-down"),     nil, fn())
bind("XF86AudioMute",         exec(noctalia .. "volume-mute"),     "Multimedia: Silenciar",            { locked = true })
bind("XF86AudioMicMute",      exec(noctalia .. "mic-mute"),        "Multimedia: Silenciar micrófono",  { locked = true })
bind("XF86MonBrightnessUp",   exec(noctalia .. "brightness-up"),   "Multimedia: Brillo + / −", fn())
bind("XF86MonBrightnessDown", exec(noctalia .. "brightness-down"), nil, fn())
bind("XF86KbdBrightnessUp",   exec(bin .. "kbd-light up"),     "Multimedia: Luz del teclado + / − / encender-apagar", fn())
bind("XF86KbdBrightnessDown", exec(bin .. "kbd-light down"),   nil, fn())
bind("XF86KbdLightOnOff",     exec(bin .. "kbd-light toggle"), nil, { locked = true })
bind(mod .. " + P",            exec(bin .. "screen-toggle"),    "Multimedia: Apagar/encender la pantalla del portátil (botón proyectar)", { locked = true })
bind("XF86WebCam",            exec(bin .. "fn-notify"),        "Multimedia: Aviso del interruptor de la cámara", { locked = true })
bind("XF86AudioPlay",         exec(noctalia .. "media toggle"),    "Multimedia: Reproducir / pausa",   { locked = true })
bind("XF86AudioNext",         exec(noctalia .. "media next"),      "Multimedia: Siguiente",            { locked = true })
bind("XF86AudioPrev",         exec(noctalia .. "media previous"),  "Multimedia: Anterior",             { locked = true })
