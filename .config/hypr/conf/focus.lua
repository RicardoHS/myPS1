-- Foco al cambiar de escritorio con el gesto del touchpad.
-- Hyprland 0.57 termina el gesto con un refocus() que da el foco a la ventana bajo el cursor
-- (UnifiedWorkspaceSwipeGesture.cpp), ignorando follow_mouse. Con el teclado no pasa.
-- "workspace.active" se emite antes de ese refocus, con el foco aún en la última ventana usada del
-- escritorio: se apunta y, si el gesto lo ha cambiado, se le devuelve justo después.
hl.on("workspace.active", function(ws)
    local target = ws and ws.last_window
    if not target then return end
    local addr, wsid = target.address, ws.id
    hl.timer(function()
        local active = hl.get_active_window()
        local cur = hl.get_active_workspace()
        if not cur or cur.id ~= wsid then return end          -- ya se cambió a otro escritorio
        if active and active.address == addr then return end   -- el foco ya es el correcto
        local w = hl.get_window("address:" .. addr)
        if w and w.workspace and w.workspace.id == wsid then
            hl.dispatch(hl.dsp.focus({ window = "address:" .. addr }))
        end
    end, { timeout = 1, type = "oneshot" })
end)
