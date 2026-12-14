#!/usr/bin/env bash
# Ajustes de sistema del portátil Slimbook (ext4 + GRUB + initramfs-tools, Secure Boot desactivado).
# Uso: sudo ./laptop-system.sh
# 1) Hibernación:
# Crea /swapfile (por defecto 34G, > RAM), configura resume en initramfs y GRUB, logind (tapa),
# systemd-sleep (suspender y a los 10 min hibernar) y swappiness=1. Idempotente.
set -euo pipefail
[ "$(id -u)" = 0 ] || { echo "Ejecútalo con sudo" >&2; exit 1; }
D="$(cd "$(dirname "$0")" && pwd)/hibernate"
SWAP=/swapfile
SIZE=${SIZE:-34G}

if [ ! -f "$SWAP" ]; then
    echo "· Creando $SWAP ($SIZE)…"
    fallocate -l "$SIZE" "$SWAP"
    chmod 600 "$SWAP"
    mkswap "$SWAP" >/dev/null
fi
grep -qE "^$SWAP\s" /etc/fstab || echo "$SWAP none swap defaults 0 0" >> /etc/fstab
swapon --show=NAME --noheadings | grep -qx "$SWAP" || swapon "$SWAP"

install -m 644 "$D/99-swappiness.conf" /etc/sysctl.d/99-swappiness.conf
sysctl -q -p /etc/sysctl.d/99-swappiness.conf
install -m 644 "$D/98-quiet-console.conf" /etc/sysctl.d/98-quiet-console.conf
# NVIDIA: con Linux 7.3 y driver < 620.85 no se apaga nunca (~5 W). Apaño temporal, ver el script
install -m 755 "$D/../nvidia-rtd3/nvidia-rtd3-rebind" /usr/local/sbin/nvidia-rtd3-rebind
install -m 644 "$D/../nvidia-rtd3/nvidia-rtd3-rebind.service" /etc/systemd/system/nvidia-rtd3-rebind.service
systemctl daemon-reload && systemctl enable nvidia-rtd3-rebind.service
# Botón de privacidad de la cámara (código e078 desconocido para el kernel) -> KEY_CAMERA
install -m 644 "$D/../keys/90-slimbook-keys.hwdb" /etc/udev/hwdb.d/90-slimbook-keys.hwdb
systemd-hwdb update && udevadm trigger --sysname-match="event*"
install -d -m 755 /etc/polkit-1/rules.d
install -m 644 "$D/40-allow-hibernate.rules" /etc/polkit-1/rules.d/40-allow-hibernate.rules  # Ubuntu la bloquea por polkit
sysctl -q -p /etc/sysctl.d/98-quiet-console.conf

UUID=$(findmnt -no UUID -T "$SWAP")
OFFSET=$(filefrag -v "$SWAP" | awk '$1=="0:" { sub(/\.\.$/, "", $4); print $4; exit }')
[ -n "$UUID" ] && [ -n "$OFFSET" ] || { echo "No pude calcular UUID/offset" >&2; exit 1; }
echo "· resume=UUID=$UUID resume_offset=$OFFSET"

echo "RESUME=UUID=$UUID RESUME_OFFSET=$OFFSET" > /etc/initramfs-tools/conf.d/resume
mkdir -p /etc/default/grub.d
echo "GRUB_CMDLINE_LINUX_DEFAULT=\"\$GRUB_CMDLINE_LINUX_DEFAULT resume=UUID=$UUID resume_offset=$OFFSET\"" \
    > /etc/default/grub.d/zz-hibernate.cfg

mkdir -p /etc/systemd/logind.conf.d /etc/systemd/sleep.conf.d
install -m 644 "$D/logind-lid.conf"       /etc/systemd/logind.conf.d/lid.conf
install -m 644 "$D/sleep-hibernate.conf"  /etc/systemd/sleep.conf.d/hibernate.conf

# 2) Botón de perfil de consumo: reiniciar slimbook-service al despertar
install -m 644 "$D/slimbook-service-resume.service" /etc/systemd/system/slimbook-service-resume.service
systemctl daemon-reload
systemctl enable slimbook-service-resume.service
systemctl restart slimbook-service.service

# NVIDIA: guarda la VRAM también en suspend-then-hibernate (los de suspend/hibernate ya vienen activos)
systemctl enable nvidia-suspend-then-hibernate.service 2>/dev/null || true

echo "· Regenerando initramfs y GRUB…"
update-initramfs -u -k all
update-grub
systemctl kill -s HUP systemd-logind   # recarga la config de logind sin cerrar la sesión

echo "Hecho. Reinicia y prueba con todo guardado: systemctl hibernate"
