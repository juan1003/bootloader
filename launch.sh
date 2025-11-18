#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BOOT_SRC="${SCRIPT_DIR}/bootloader.asm"
CIRCLE_SRC="${SCRIPT_DIR}/circle_draw.asm"
BOOT_BIN="${SCRIPT_DIR}/bootloader.bin"
CIRCLE_BIN="${SCRIPT_DIR}/circle_draw.bin"
DISK_IMG="${SCRIPT_DIR}/boot.img"

command -v nasm >/dev/null 2>&1 || { echo "nasm not found"; exit 1; }
command -v qemu-system-i386 >/dev/null 2>&1 || { echo "qemu-system-i386 not found"; exit 1; }

[[ -f "${BOOT_SRC}" && -f "${CIRCLE_SRC}" ]] || { echo "Assembly sources missing"; exit 1; }

nasm -f bin "${BOOT_SRC}" -o "${BOOT_BIN}"
nasm -f bin "${CIRCLE_SRC}" -o "${CIRCLE_BIN}"

[[ $(stat -c%s "${BOOT_BIN}") -le 512 ]] || { echo "Bootloader must be ≤512 bytes"; exit 1; }

dd if=/dev/zero of="${DISK_IMG}" bs=512 count=2880 status=none
dd if="${BOOT_BIN}" of="${DISK_IMG}" conv=notrunc status=none
dd if="${CIRCLE_BIN}" of="${DISK_IMG}" bs=512 seek=1 conv=notrunc status=none

qemu-system-i386 -drive format=raw,file="${DISK_IMG}"