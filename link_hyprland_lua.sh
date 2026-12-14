#!/bin/sh
# Enlaza la config de Hyprland (Lua, 0.57+) + Noctalia + kitty + agente IA (OpenCode/Qwen4) + terminal (zsh, Neovim, htop)
set -e
cd "$(dirname "$0")"
R=$PWD

# Solo (re)crea el enlace si no apunta ya al sitio correcto: Hyprland recarga al cambiar
# los ficheros y vería el hueco momentáneo de "ln -sf" como un error de configuración.
link() { [ "$(readlink "$2")" = "$1" ] || ln -sfn "$1" "$2"; }
# Igual, pero si ya hay un fichero real (no enlace) lo guarda antes como <fichero>.bak-<fecha>
link_keep() { [ -e "$2" ] && [ ! -L "$2" ] && mv "$2" "$2.bak-$(date +%Y%m%d-%H%M%S)"; link "$1" "$2"; }

mkdir -p ~/.config/hypr ~/.config/noctalia ~/.config/kitty
link "$R/.config/hypr/hyprland.lua"   ~/.config/hypr/hyprland.lua
link "$R/.config/hypr/conf"           ~/.config/hypr/conf
link "$R/.config/hypr/hosts"          ~/.config/hypr/hosts
link "$R/.config/hypr/hypridle.conf"  ~/.config/hypr/hypridle.conf

link "$R/.config/noctalia/config.toml" ~/.config/noctalia/config.toml
link "$R/.config/noctalia/palettes"    ~/.config/noctalia/palettes

link "$R/.config/kitty/kitty.conf"    ~/.config/kitty/kitty.conf
link "$R/.config/kitty/red-dark.conf" ~/.config/kitty/red-dark.conf
link "$R/.config/kitty/host.py"       ~/.config/kitty/host.py
link "$R/.config/kitty/hosts"         ~/.config/kitty/hosts

link "$R/wallpaper.jpg" ~/wallpaper.jpg

# Agente IA local (OpenCode + Qwen4 con llama.cpp)
mkdir -p ~/.local/bin ~/.config/systemd/user ~/.config/opencode
for f in qwen4-server ai-console ai-console-session keyhints sleep-now lid-switch lid-inhibit power-watch kbd-light screen-toggle fn-notify slimbook-notify; do
    link "$R/bin/$f" ~/.local/bin/$f
done
link "$R/systemd/qwen4.service"  ~/.config/systemd/user/qwen4.service
link "$R/opencode/opencode.json" ~/.config/opencode/opencode.json

# Terminal: zsh (oh-my-zsh + antigen + powerlevel10k), Neovim/Neovide, vim, htop
mkdir -p ~/.config/nvim ~/.config/htop
link_keep "$R/.zshrc"               ~/.zshrc
link_keep "$R/.vimrc"               ~/.vimrc
link_keep "$R/init.lua"             ~/.config/nvim/init.lua
link_keep "$R/initrc.vim"           ~/.config/nvim/initrc.vim
link_keep "$R/.config/htop/htoprc"  ~/.config/htop/htoprc
[ -f "$R/.env" ] && link_keep "$R/.env" ~/.zshenv          # variables privadas (no está en Git)
# Debian/Ubuntu instalan fd como "fdfind"
command -v fd >/dev/null 2>&1 || { command -v fdfind >/dev/null 2>&1 && link "$(command -v fdfind)" ~/.local/bin/fd; } || true

systemctl --user daemon-reload 2>/dev/null || true
echo "Enlaces creados. Host detectado: $(cat /etc/hostname)"
[ -f "$R/.config/hypr/hosts/$(cat /etc/hostname).lua" ] || echo "Aviso: no hay hosts/$(cat /etc/hostname).lua, se usará hosts/default.lua"
