local c = require("conf.palette")

hl.config({
    general = {
        gaps_in = 3,
        gaps_out = 6,
        border_size = 2,
        layout = "dwindle",
        resize_on_border = true,
        col = {
            active_border = { colors = { "rgb(" .. c.red .. ")", "rgb(" .. c.red_bright .. ")" }, angle = 45 },
            inactive_border = "rgb(" .. c.surface .. ")",
        },
    },

    decoration = {
        rounding = 6,
        rounding_power = 2,
        dim_inactive = true,
        dim_strength = 0.2,
        shadow = { enabled = true, range = 6, render_power = 3, color = 0xee000000 },
        blur = { enabled = true, size = 3, passes = 2, vibrancy = 0.1696 },
    },

    input = {
        kb_layout = "us,es",
        kb_variant = "altgr-intl,",
        kb_options = "grp:alt_shift_toggle",
        follow_mouse = 2,
        repeat_rate = 40,     -- pulsaciones/s al mantener una tecla (por defecto 25)
        repeat_delay = 300,   -- ms antes de empezar a repetir (por defecto 600)
        touchpad = {
            natural_scroll = false,   -- dos dedos hacia abajo = el contenido baja (no "natural")
            tap_to_click = true,
            disable_while_typing = true,
        },
    },

    gestures = {
        workspace_swipe_cancel_ratio = 0.3,
    workspace_swipe_invert = false,   -- deslizar a la izquierda = escritorio de la izquierda
    },

    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
    },

    xwayland = {
        force_zero_scaling = true,   -- apps X11 nítidas con escalado fraccionado
    },

    ecosystem = {
        no_update_news = true,
        no_donation_nag = true,
    },
})

-- Gestos: 3 dedos en horizontal = cambiar de escritorio
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- Entorno común
-- ~/.local/bin en el PATH de todo lo que lanza Hyprland (GDM/SDDM no leen ~/.profile)
hl.env("PATH", os.getenv("HOME") .. "/.local/bin:" .. (os.getenv("PATH") or "/usr/local/bin:/usr/bin:/bin"))
hl.env("XCURSOR_SIZE", "24")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
