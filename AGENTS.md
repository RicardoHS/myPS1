# myPS1 — instrucciones para agentes (y para mí)

Dotfiles de Linux de Ricardo. El escritorio actual (en `master`, fusionado desde `hyprland-lua` el 11/12/2026):
**Hyprland ≥ 0.57 (configuración en Lua) + Noctalia v5 (shell) + kitty**, con un perfil por equipo,
y un **agente de IA local** (OpenCode + Qwen4-35B-A3B servido con llama.cpp).
La configuración antigua (Hyprland 0.53 `.conf` sobre JaKooLit, Waybar, Rofi, Swaync…, enlazada por
`create_symlinks.sh`) sigue en el repo hasta migrar el sobremesa. Terminal: `.zshrc`, `init.lua`/`initrc.vim` (Neovim),
`.vimrc`, `.config/htop/`.

## Reglas para el agente

- Habla en español con el usuario.
- **No hagas commit, push ni merge sin que el usuario lo pida.** Trabaja en `master` salvo que te digan otra cosa.
- Todo lo que necesite `sudo` o sea interactivo (contraseñas, `gh auth login`, navegador): dale el comando al usuario para que lo ejecute él.
- Tras cualquier cambio de configuración, valida siempre:
  - `Hyprland --verify-config` → debe decir `config ok` (detecta claves desconocidas y errores de Lua).
  - `noctalia config validate` → `✓ Config is valid`.
  - En una sesión de Hyprland abierta: `hyprctl reload && hyprctl configerrors` (salida vacía = bien).
- Todo atajo nuevo en `conf/keybinds.lua` debe llevar descripción `"Grupo: texto"` (4º argumento de `bind`) para que salga en la ayuda.
- No pongas variables de NVIDIA (`GBM_BACKEND`, `__GLX_VENDOR_LIBRARY_NAME`…) en `conf/`: van solo en `hosts/<equipo>.lua`.
- Nunca subas `.env` (está en `.gitignore`; ver `.env.example`).

## Estructura

| Ruta | Qué es |
|---|---|
| `.config/hypr/hyprland.lua` | Punto de entrada. Lee `/etc/hostname` y carga `hosts/<hostname>.lua` (o `hosts/default.lua`) |
| `.config/hypr/conf/palette.lua` | Paleta rojo/negro única (`#aa3333`). Los mismos valores están en `kitty/red-dark.conf` y `noctalia/palettes/RedDark.json` |
| `.config/hypr/conf/settings.lua` | general, decoración, input (teclado `us altgr-intl` + `es` con Alt+Shift; el portátil lo sobrescribe a solo `us altgr-intl`; repetición 40/s tras 300 ms), gestos, xwayland |
| `.config/hypr/conf/animations.lua` | Curvas y animaciones |
| `.config/hypr/conf/keybinds.lua` | Atajos (tabla abajo) |
| `.config/hypr/conf/rules.lua` | Reglas de ventanas y capas (blur de Noctalia) |
| `.config/hypr/conf/focus.lua` | Tras el gesto de cambiar de escritorio, devuelve el foco a la última ventana usada (Hyprland 0.57 se lo da a la que está bajo el cursor). Al cancelar el gesto no se puede corregir: el `refocus()` es indistinguible de un clic |
| `.config/hypr/conf/autostart.lua` | noctalia, kitty oculto, hypridle, hyprpolkitagent |
| `.config/hypr/hosts/ric-laptop-slimbook.lua` | Portátil: panel interno por descripción (`desc:BOE NE153QDM-NY3`; el nombre eDP-1/eDP-2 cambia entre arranques) 2560x1600@180 escala 1.25, render en la iGPU AMD |
| `.config/hypr/hosts/ric-desktop.lua` | Sobremesa: DP-1 1440p + HDMI-A-2 vertical, NVIDIA, arranque de Brave/Code/Spotify |
| `.config/hypr/hypridle.conf` | Inactividad (sigue siendo formato hyprlang `.conf`): brillo 4 min, bloqueo 5, pantalla off 5.5, suspender 20 (`bin/sleep-now`) |
| `.config/noctalia/` | `config.toml` (tema RedDark, barra al ~98 %, telemetría off, brillo por horario solar 60 % día / 27 % noche: el portátil no tiene sensor de luz) y `palettes/RedDark.json` |
| `.config/kitty/` | kitty: JetBrainsMono Nerd Font Mono, tema rojo. `geninclude host.py` carga `kitty/hosts/<hostname>.conf` (p. ej. velocidad del touchpad del portátil) |
| `bin/` | `qwen4-server`, `ai-console`, `ai-console-session` (agente IA) y `keyhints` (ayuda de atajos: lista los `hl.bind` que llevan `description`; botón ⌨ de la barra y `SUPER+H`) |
| `systemd/qwen4.service` | Servicio de usuario que ejecuta `qwen4-server` |
| `opencode/opencode.json` | OpenCode 1.x apuntando a `http://127.0.0.1:8080/v1`, pide permiso para comandos y ediciones |
| `bin/sleep-now`, `bin/lid-switch`, `bin/lid-inhibit` | Suspender (o suspend-then-hibernate si el equipo lo admite) y tapa del portátil estilo Mac: al cerrar apaga la pantalla y suspende si sigue cerrada 10 s; con monitor externo + cargador solo desactiva la interna. `lid-inhibit` bloquea a logind mientras Hyprland vive |
| `install/laptop-system.sh` + `install/hibernate/` | **Solo portátil, con sudo:** reinicio de `slimbook-service` al despertar (si no, el botón de perfil de consumo deja de ir tras suspender) y `/swapfile` 34G (swappiness=1: solo para hibernar), resume en initramfs/GRUB, logind (tapa → suspend-then-hibernate) y hibernar tras 10 min suspendido en batería |
| `install/hibernate/40-allow-hibernate.rules`, `98-quiet-console.conf` | **Ubuntu prohíbe hibernar por polkit** (`com.ubuntu.desktop.rules`): sin esta regla logind dice `CanSuspendThenHibernate=no` y `sleep-now` solo suspende (comprobar con `busctl call org.freedesktop.login1 /org/freedesktop/login1 org.freedesktop.login1.Manager CanSuspendThenHibernate`). El sysctl `kernel.printk = 3 4 1 3` evita que los avisos ACPI/atkbd del firmware se escriban en la consola que se ve un instante al despertar. Probado: hiberna y vuelve en ~70 s; la wifi `mt7921e` da `failed to restore -110` pero se recupera sola |
| `install/nvidia-rtd3/` | **Apaño temporal (portátil):** con Linux 7.3 y el driver NVIDIA abierto < 620.85 la dGPU no se apaga nunca (`/proc/driver/nvidia/gpus/0000:65:00.0/power` → `Runtime D3 status: Not supported`, ~5 W en reposo; [issue 1507](https://github.com/NVIDIA/open-gpu-kernel-modules/issues/1507)). `install.sh` recompila el driver con el [PR 1512](https://github.com/NVIDIA/open-gpu-kernel-modules/pull/1512) vía DKMS (`--undo` lo revierte; al actualizar el driver el parche desaparece solo). No volver al unbind/bind al arrancar: colgó un arranque (15-12-2026). Si `/dev/dri/nvidia-dgpu` no existe, `hosts/ric-laptop-slimbook.lua` arranca Hyprland solo con la AMD |
| `bin/kbd-light` | Luz del teclado (`up`/`down`/`toggle`; `idle`/`resume` los usa hypridle para apagarla a los 30 s sin uso, solo si está en el nivel mínimo) vía logind `SetBrightness`: el LED es `root:input` y el usuario no puede escribirlo directamente (`brightnessctl` da *Permission denied*). Ligado a las teclas Fn (`XF86KbdBrightness*`) en `keybinds.lua` |
| `bin/slimbook-notify`, `bin/fn-notify`, `install/keys/` | Avisos de las teclas especiales del portátil, sin el icono `slimbookindicator`. `slimbook-notify` escucha el ZMQ de `slimbook-service` (bloqueo de Super, touchpad, perfil) y `/dev/rfkill` (wifi, bluetooth, modo avión); registro en `$XDG_RUNTIME_DIR/slimbook-notify.log`. `fn-notify` avisa de la cámara: su botón envía el código `e078`, que `install/keys/90-slimbook-keys.hwdb` convierte en `XF86WebCam` (tras instalarlo hay que reiniciar) |
| `bin/screen-toggle` | Apaga/enciende solo la pantalla interna. Botón de proyectar, que envía `SUPER+P` |
| `bin/power-watch` | Recarga Hyprland al enchufar/desenchufar: la pantalla interna va a 180 Hz con cargador y a 60 Hz con batería |
| `install/99-hyprland-gpus.rules` | Regla udev del portátil: `/dev/dri/amd-igpu` y `/dev/dri/nvidia-dgpu` |
| `link_hyprland_lua.sh` | Crea todos los enlaces en `~/.config` y `~/.local/bin`, y los de la terminal (`.zshrc`, `.vimrc`, Neovim, htop). Si ya hay un fichero real lo guarda como `<fichero>.bak-<fecha>` |

Ojo: Noctalia guarda lo que se cambia desde su GUI en `~/.local/state/noctalia/settings.toml`, y eso **tiene prioridad**
sobre `~/.config/noctalia/*.toml`. Si un ajuste del repo "no se aplica", mira ahí (pasó con el tema y la telemetría).
`noctalia config export full` muestra la configuración efectiva.

Paleta de Noctalia (5.7): formato **v2** — `"version": 2`, claves snake_case (`primary`, `on_primary`, `surface`,
`surface_container`, `outline_variant`, `hover`…, 16 roles) y el bloque `terminal` **dentro** de `dark`.
Si es inválida, Noctalia usa su paleta por defecto sin error visible: comprueba
`grep -i palette ~/.cache/noctalia/noctalia.log` ("custom palette ... not found or invalid"). Referencia de formato:
`~/.local/state/noctalia/community-palettes/*.json`.

## Atajos principales

| Atajo | Acción |
|---|---|
| `SUPER+Enter` | kitty (`kitty -1`, instancia única) |
| `SUPER+D` / `SUPER+Space` | lanzador de Noctalia |
| `SUPER+S` / `SUPER+,` | centro de control / ajustes de Noctalia |
| `SUPER+Backspace` / `SUPER+L` | menú de sesión / bloquear |
| `SUPER+V` / `SUPER+W` | portapapeles / fondos |
| `SUPER+A` (y botón AI del Slimbook) | consola IA (OpenCode + Qwen4) |
| `SUPER+Shift+Q` / `SUPER+F` / `SUPER+M` / `SUPER+Shift+Space` | cerrar / pantalla completa / maximizar / flotante |
| `SUPER+flechas` · `+Shift` · `+Ctrl` | foco · mover · redimensionar |
| `SUPER+n` · `+Shift` · `+Ctrl` | ir al escritorio · mover sin seguir · mover y seguir |
| `SUPER+º` (grave) | scratchpad |
| `Print` / `SUPER+Shift+S` / `SUPER+Shift+P` | captura completa / región / selector de color |
| `SUPER+H` | ayuda de atajos (generada desde `keybinds.lua`) |
| `SUPER+Shift+E` | salir de Hyprland |

## Rendimiento de la terminal (aplicado en ambos equipos)

- Hyprland arranca `kitty -1 --start-as=hidden` al iniciar sesión y todos los atajos usan `kitty -1`:
  las ventanas se abren dentro de ese proceso en ~20-30 ms en lugar de ~500 ms (crear un proceso kitty nuevo
  cuesta eso: OpenGL + fuentes). La instancia oculta sigue viva aunque se cierren todas las ventanas.
  Contrapartida: si kitty se cae, se cierran todas las terminales.
- Comprueba el tiempo de arranque de la shell: `time bash -ic exit` (o `zsh -ic exit`) debe estar en decenas de ms.
  En el portátil, `/usr/share/slimbook-console/slimbookrc` llamaba a `slimbookctl info` (430 ms por terminal);
  se sustituyó en `~/.bashrc` por el `source` de `trueline.sh` y un saludo fijo (fuera del repo).
  Para encontrar líneas lentas: `PS4='+ $EPOCHREALTIME ${BASH_SOURCE##*/}:$LINENO ' bash -xic exit 2> traza.txt`
  (ojo: con locale `es_ES` el decimal es una coma).

## Terminal en un equipo nuevo (zsh + Neovim)

1. **Paquetes (sudo):** `apt install zsh neovim fzf fd-find build-essential tree-sitter-cli unzip python3-venv nodejs npm`
   (Node por apt y no por nvm: así lo ven Mason y Neovide lanzado desde el escritorio)
   y `chsh -s /usr/bin/zsh` (en Ubuntu 26.04 `chsh` da un *segfault* tras pedir la contraseña, pero el cambio se
   aplica: compruébalo con `getent passwd $USER`). Rige desde el siguiente inicio de sesión.
2. **zsh:** `git clone --depth 1 https://github.com/ohmyzsh/ohmyzsh ~/.oh-my-zsh`, `antigen.zsh` en `~/`
   (`https://raw.githubusercontent.com/zsh-users/antigen/develop/bin/antigen.zsh`) y `~/.p10k.zsh` copiado del
   sobremesa (no está en el repo). El primer `zsh -i` descarga los plugins y powerlevel10k. Arranque ≈ 120 ms.
3. **Neovim ≥ 0.12:** la rama `main` de nvim-treesitter lo exige (con 0.11 falla con `attempt to index field 'list'`).
   Ubuntu 26.04 trae 0.11: se usa el tar oficial de GitHub (verificar el sha256 del release) en
   `~/.local/opt/nvim-<versión>` con enlace `~/.local/bin/nvim`. nvim-treesitter pide además `tree-sitter` ≥ 0.26.1 (Ubuntu
   trae 0.25.9): binario `tree-sitter-linux-x64.gz` del release de GitHub en `~/.local/bin/tree-sitter`.
   `ripgrep` (apt) hace falta para buscar en el proyecto con fzf-lua. `:checkhealth` debe quedar sin ❌. Neovide: binario del release en `~/.local/bin/neovide`
   + `~/.local/share/applications/neovide.desktop`.
4. **Plugins:** `nvim --headless "+Lazy! sync" +qa`; servidores: `nvim --headless -c "MasonInstall clangd rust-analyzer
   lua-language-server ruff ty typescript-language-server svelte-language-server" -c qa` (ty: tipos de Python, de Astral;
   sus diagnósticos son *pull*, aparecen al editar); los analizadores de treesitter se compilan al abrir Neovim (necesitan
   `tree-sitter-cli` y un compilador de C).
5. `link_hyprland_lua.sh` enlaza `fd` → `fdfind` en `~/.local/bin` si hace falta.

## GPU: evitar la NVIDIA cuando se pueda

**Portátil (hecho):** la pantalla interna está conectada a la AMD 890M (`card1`, PCI `0000:66:00.0`). Hyprland renderiza
en ella con `AQ_DRM_DEVICES=/dev/dri/amd-igpu:/dev/dri/nvidia-dgpu` (los `cardN` cambian entre arranques; por eso la
regla udev). Comprobado: con la sesión abierta y kitty en uso, `nvidia-smi` no muestra ningún proceso gráfico.
La NVIDIA solo la usa llama.cpp (CUDA).

**Sobremesa (por decidir en el equipo):** la regla es que Hyprland debe renderizar en la GPU **a la que están
conectados los monitores**.
1. `lspci -d ::03xx` y `ls -l /dev/dri/by-path/` para ver si hay iGPU (Intel/AMD) además de la NVIDIA.
2. Si hay iGPU **y** los monitores están en la placa base: hacer como en el portátil (regla udev con los IDs PCI del
   sobremesa + `AQ_DRM_DEVICES` en `hosts/ric-desktop.lua`, quitando ahí las variables de NVIDIA).
3. Si los monitores están en la NVIDIA (lo normal) o no hay iGPU: Hyprland tiene que usar la NVIDIA.
   En ese caso, si kitty da problemas, primero pregunta al usuario **qué problema exacto** ve (parpadeo, ventana
   negra, cuelgue, lentitud…) y revisa `~/.cache/kitty`/`journalctl --user -b | grep -i kitty`.
   Opción a probar para sacar a kitty de la NVIDIA (render por CPU con llvmpipe de Mesa, kitty apenas lo nota):
   `__EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/50_mesa.json LIBGL_ALWAYS_SOFTWARE=1 kitty`.
   Si funciona, ponlo como `hl.env(...)` NO global: crea un wrapper `bin/kitty-sw` y úsalo en `keybinds.lua`
   y en el autostart solo para ese host. **No verificado en el sobremesa.**

## Preparar el sobremesa (`ric-desktop`, Debian 13, NVIDIA)

Estado de partida: Hyprland 0.53.3 compilado desde fuente, dotfiles de JaKooLit + overrides de `master`, SDDM, zsh.

1. **Comprobaciones:** `cat /etc/hostname` debe ser `ric-desktop` (si no, renombra `hosts/ric-desktop.lua`).
   `hyprctl monitors` / `wlr-randr` para confirmar `DP-1` y `HDMI-A-2`.
2. **Hyprland ≥ 0.57** (la config Lua no funciona en versiones anteriores). En Debian 13 hay que compilarlo
   (y sus dependencias del ecosistema: hyprutils, hyprlang, aquamarine, hyprgraphics, hyprwayland-scanner,
   hyprland-protocols, hyprwire, hyprtoolkit, hyprland-guiutils) siguiendo https://wiki.hypr.land, o usar paquetes
   si existen para Trixie. Comprueba `Hyprland --version`.
   Además: `xdg-desktop-portal-hyprland`, `xdg-desktop-portal-gtk`, `hypridle`, `hyprpolkitagent`, `hyprpicker`,
   `kitty`, `brightnessctl`, `playerctl`, `wl-clipboard`, `grim`, `slurp`.
3. **Noctalia v5:** repositorio APT oficial con soporte para Debian Trixie. Sigue
   https://docs.noctalia.dev (Installation → Debian). Paquete `noctalia`. Revisa el `.deb` de claves y el
   `.sources` antes de instalarlos.
4. **Retirar JaKooLit:** mueve el `~/.config/hypr` actual a `~/.config/hypr.jakoolit-bak` (y waybar, rofi,
   swaync, wlogout si ya no se usan) antes de enlazar, para que no quede ningún `hyprland.conf` mezclado.
   El cambio a la nueva config es solo por ficheros: GNOME/SDDM no se tocan.
5. **Enlazar:** `git switch master && git pull && ./link_hyprland_lua.sh`.
6. **Fuente:** JetBrainsMono Nerd Font en `~/.local/share/fonts` (release `JetBrainsMono.tar.xz` de
   ryanoasis/nerd-fonts) y `fc-cache -f`.
7. **PATH:** `~/.local/bin` debe estar en el PATH de la sesión (SDDM no lee `.profile`; ver README: `~/.zshenv`).
8. **Validar** (ver "Reglas") y entrar en la sesión "Hyprland" desde SDDM. Si algo falla: `hyprctl rollinglog`,
   `journalctl --user -b`, y volver a la sesión anterior.
9. **GPU:** decide según la sección anterior.

## Agente IA local (OpenCode + Qwen4) en un equipo nuevo

1. **llama.cpp con CUDA** (necesita `cuda-toolkit` compatible con la GPU; Blackwell/RTX 50 requiere CUDA ≥ 12.8):
   ```bash
   git clone --depth 1 https://github.com/ggml-org/llama.cpp ~/llama.cpp
   cmake -S ~/llama.cpp -B ~/llama.cpp/build -DBUILD_SHARED_LIBS=OFF -DGGML_CUDA=ON \
         -DCMAKE_CUDA_ARCHITECTURES=native -DCMAKE_BUILD_TYPE=Release
   cmake --build ~/llama.cpp/build --config Release -j --target llama-server llama-cli llama-bench
   ```
2. **Modelo** (~36 GB) en `~/models/Qwen4-35B-A3B/`:
   ```bash
   B=https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/UD-Q4_K_XL
   for p in 00001 00002; do curl -L -C - -o ~/models/Qwen4-35B-A3B/Qwen4-35B-A3B-UD-Q4_K_XL-$p-of-00002.gguf \
       $B/Qwen4-35B-A3B-UD-Q4_K_XL-$p-of-00002.gguf; done
   ```
   El segundo fichero es la tabla "engram"; se lee con mmap desde el SSD (`--lazy-mode on`).
3. **Ajustar `bin/qwen4-server`** añadiendo un caso para el hostname: con la VRAM libre (`nvidia-smi`) prueba a subir
   `--moe-cache-mib` o sustituir `-cmoe` por `--n-cpu-moe N` hasta que deje de cargar (error `failed to create_context`
   = sin VRAM) y quédate con lo más rápido. Medir: petición a `/v1/chat/completions` y mirar `.timings.predicted_per_second`.
   Referencia portátil (RTX 5070 Laptop 8 GB): `-cmoe --moe-cache-mib 3000 -c 32768` + MTP ≈ 27 tok/s, prefill ≈ 165-200 tok/s.
   **Ollama y este servidor no caben a la vez en 8 GB**; `ai-console-session` descarga los modelos de Ollama antes de arrancar.
4. **OpenCode 1.x** (la 2 está en beta y su formato de config es distinto): instalador oficial
   `https://opencode.ai/install` con `--no-modify-path` y enlace `~/.local/bin/opencode -> ~/.opencode/bin/opencode`.
   La config ya la enlaza `link_hyprland_lua.sh`. OpenCode ejecuta comandos **sin preguntar por defecto**; la config
   del repo pone `bash`, `edit` y `external_directory` en `ask`: no lo relajes sin que el usuario lo pida.
5. `systemctl --user daemon-reload`. Probar: `SUPER+A` → "Cargando Qwen4…" → OpenCode. Al cerrar la ventana se para
   el servicio. La primera petición de cada sesión tarda ~1 min (≈7.400 tokens de instrucciones), después va de caché.
