#!/bin/bash
# Boots the newest ISO in a virtual machine.  Usage: ./test.sh [--uefi]
# Needs: sudo apt install qemu-system-x86 qemu-system-gui qemu-utils ovmf
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

ISO=$(find out -maxdepth 1 -name '*.iso' -printf '%T@ %p\n' 2>/dev/null | sort -rn | head -n1 | cut -d' ' -f2-)
[[ -n $ISO ]] || { echo "No ISO in out/. Run sudo ./build.sh first." >&2; exit 1; }
[[ -f out/test-disk.qcow2 ]] || qemu-img create -f qcow2 out/test-disk.qcow2 25G

ARGS=(-m 4096 -smp 2 -vga virtio -cdrom "$ISO" -boot menu=on
      -drive file=out/test-disk.qcow2,format=qcow2)
if [[ -w /dev/kvm ]]; then
    ARGS+=(-enable-kvm -cpu host)
else
    echo "No access to /dev/kvm, so this will be slow." >&2
fi
if [[ ${1:-} == --uefi ]]; then ARGS+=(-bios /usr/share/ovmf/OVMF.fd); fi
exec qemu-system-x86_64 "${ARGS[@]}"
