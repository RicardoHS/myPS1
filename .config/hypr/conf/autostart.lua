hl.on("hyprland.start", function()
    hl.exec_cmd("noctalia")
    -- Kitty oculto en segundo plano: todas las terminales (kitty -1) abren al instante
    hl.exec_cmd("kitty -1 --start-as=hidden")
    hl.exec_cmd("hypridle")
    -- KDE Connect (plugin phone-connect de Noctalia): Hyprland no lee /etc/xdg/autostart. Solo si está instalado
    hl.exec_cmd("sh -c 'command -v kdeconnectd >/dev/null && exec kdeconnectd'")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
end)
