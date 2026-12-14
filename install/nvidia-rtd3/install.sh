#!/bin/bash
# Parchea el driver NVIDIA 620.73.04 para que la gráfica pueda apagarse (RTD3) con Linux 7.3.
# Parche: https://github.com/NVIDIA/open-gpu-kernel-modules/pull/1512 (sin integrar por NVIDIA todavía).
# Sustituye al servicio nvidia-rtd3-rebind, que podía colgar el arranque.
# Uso: sudo install.sh [--undo]. Si se actualiza el driver el parche desaparece solo, sin romper nada.
set -euo pipefail
[ "$(id -u)" = 0 ] || { echo "Ejecuta con sudo"; exit 1; }
V=620.73.04; K=$(uname -r); D=$(cd "$(dirname "$0")" && pwd)
SRC=/usr/src/nvidia-$V; P=linux-7.3-rtd3.patch; CONF=$SRC/dkms.conf

unpatch() { sed -i '/# myPS1-rtd3$/d' "$CONF"; rm -f "$SRC/patches/$P"; }
build() { dkms build --force "nvidia/$V" -k "$K" && dkms install --force "nvidia/$V" -k "$K"; }

# Primero lo urgente: que el servicio antiguo no vuelva a ejecutarse
systemctl disable nvidia-rtd3-rebind.service 2>/dev/null || true
rm -f /etc/systemd/system/nvidia-rtd3-rebind.service /usr/local/sbin/nvidia-rtd3-rebind
systemctl daemon-reload

[ -f "$CONF" ] || { echo "El driver instalado no es $V: no hay nada que parchear"; exit 0; }
unpatch
if [ "${1:-}" = --undo ]; then
    build; update-initramfs -u -k "$K"; echo "Driver original restaurado. Reinicia."; exit 0
fi
case "$K" in 7.3.*) ;; *) echo "El kernel $K no es 7.3: no hace falta"; exit 0 ;; esac

install -m 644 "$D/$P" "$SRC/patches/$P"
# DKMS recorre PATCH[0..n-1]: el índice tiene que ser consecutivo (el paquete usa 0 y 1)
printf '%s\n' "PATCH[2]=\"$P\" # myPS1-rtd3" "PATCH_MATCH[2]='^7\\.3\\.' # myPS1-rtd3" >> "$CONF"
# grep -c y no -q: con pipefail, cortar la tubería antes de tiempo contaría como fallo
patched() { zstd -dcqf "$(modinfo -k "$K" -n nvidia)" | grep -ca userspace_init_fs >/dev/null; }
if ! { build && patched; }; then
    echo "Ha fallado: restauro el driver original"
    unpatch; build; exit 1
fi
update-initramfs -u -k "$K"
echo "Listo. Reinicia y comprueba: grep D3 /proc/driver/nvidia/gpus/*/power"
