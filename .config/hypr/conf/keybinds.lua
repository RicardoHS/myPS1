local mod = "SUPER"
local noctalia = "noctalia msg "
local term = "kitty -1"   -- instancia única: ventanas nuevas casi instantáneas

local function bind(keys, action, flags) hl.bind(keys, action, flags) end
local exec = hl.dsp.exec_cmd

-- Aplicaciones
bind(mod .. " + RETURN",        exec(term))
bind(mod .. " + D",             exec(noctalia .. "panel-toggle launcher"))
bind(mod .. " + SPACE",         exec(noctalia .. "panel-toggle launcher"))
bind(mod .. " + E",             exec("nautilus"))
bind(mod .. " + A",             exec("$HOME/.local/bin/ai-console"))
bind("SUPER + SHIFT + XF86TouchpadOff", exec("$HOME/.local/bin/ai-console"))   -- botón AI del Slimbook

-- Shell (Noctalia)
bind(mod .. " + S",             exec(noctalia .. "panel-toggle control-center"))
bind(mod .. " + V",             exec(noctalia .. "panel-toggle clipboard"))
bind(mod .. " + W",             exec(noctalia .. "panel-toggle wallpaper"))
bind(mod .. " + comma",         exec(noctalia .. "settings-toggle"))
bind(mod .. " + BackSpace",     exec(noctalia .. "panel-toggle session"))
bind(mod .. " + L",             exec(noctalia .. "session lock"))
bind(mod .. " + N",             exec(noctalia .. "notification-dnd-toggle"))
bind(mod .. " + SHIFT + C",     exec(noctalia .. "caffeine-toggle"))
bind(mod .. " + SHIFT + R",     exec(noctalia .. "config-reload"))
bind("ALT + TAB",               exec(noctalia .. "window-switcher"))

-- Capturas
bind("Print",                   exec(noctalia .. "screenshot-fullscreen"))
bind(mod .. " + SHIFT + S",     exec(noctalia .. "screenshot-region"))
bind(mod .. " + SHIFT + P",     exec("hyprpicker -a"))

-- Ventanas (mismos atajos que la config anterior)
bind(mod .. " + SHIFT + Q",     hl.dsp.window.close())
bind(mod .. " + F",             hl.dsp.window.fullscreen({ action = "toggle", mode = "fullscreen" }))
bind(mod .. " + M",             hl.dsp.window.fullscreen({ action = "toggle", mode = "maximized" }))
bind(mod .. " + SHIFT + SPACE", hl.dsp.window.float({ action = "toggle" }))
bind(mod .. " + J",             hl.dsp.layout("togglesplit"))

for _, d in ipairs({ "left", "right", "up", "down" }) do
    bind(mod .. " + " .. d,             hl.dsp.focus({ direction = d }))
    bind(mod .. " + SHIFT + " .. d,     hl.dsp.window.move({ direction = d }))
end
bind(mod .. " + CTRL + left",  hl.dsp.window.resize({ x = -50, y = 0,   relative = true }), { repeating = true })
bind(mod .. " + CTRL + right", hl.dsp.window.resize({ x = 50,  y = 0,   relative = true }), { repeating = true })
bind(mod .. " + CTRL + up",    hl.dsp.window.resize({ x = 0,   y = -50, relative = true }), { repeating = true })
bind(mod .. " + CTRL + down",  hl.dsp.window.resize({ x = 0,   y = 50,  relative = true }), { repeating = true })

-- Ratón: mover / redimensionar
bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
bind(mod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Escritorios 1-10:  SUPER+n ir · SUPER+SHIFT+n mover sin seguir · SUPER+CTRL+n mover y seguir
for i = 1, 10 do
    local key = i % 10
    bind(mod .. " + " .. key,            hl.dsp.focus({ workspace = i }))
    bind(mod .. " + SHIFT + " .. key,    hl.dsp.window.move({ workspace = i, follow = false }))
    bind(mod .. " + CTRL + " .. key,     hl.dsp.window.move({ workspace = i }))
end
bind(mod .. " + TAB", hl.dsp.focus({ workspace = "previous" }))

-- Scratchpad
bind(mod .. " + grave",          hl.dsp.workspace.toggle_special("scratch"))
bind(mod .. " + SHIFT + grave",  hl.dsp.window.move({ workspace = "special:scratch" }))

-- Teclas multimedia / Fn (funcionan también con la pantalla bloqueada)
local fn = { locked = true, repeating = true }
bind("XF86AudioRaiseVolume",  exec(noctalia .. "volume-up"),       fn)
bind("XF86AudioLowerVolume",  exec(noctalia .. "volume-down"),     fn)
bind("XF86AudioMute",         exec(noctalia .. "volume-mute"),     { locked = true })
bind("XF86AudioMicMute",      exec(noctalia .. "mic-mute"),        { locked = true })
bind("XF86MonBrightnessUp",   exec(noctalia .. "brightness-up"),   fn)
bind("XF86MonBrightnessDown", exec(noctalia .. "brightness-down"), fn)
bind("XF86AudioPlay",         exec(noctalia .. "media toggle"),    { locked = true })
bind("XF86AudioNext",         exec(noctalia .. "media next"),      { locked = true })
bind("XF86AudioPrev",         exec(noctalia .. "media previous"),  { locked = true })

-- Salir de Hyprland
bind(mod .. " + SHIFT + E", exec("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
