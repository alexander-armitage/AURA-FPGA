#!/bin/bash
set -euo pipefail
cd "$(dirname "$(realpath "$0")")/../../aura-linux"
machine=microblaze-generic-7a35t
src=build/tmp/deploy/images/$machine
dest=images/linux
mkdir -p "$dest"
for f in System.bit u-boot.elf system.dtb linux.bin.ub-initramfs-$machine.bin; do
    [[ -s "$src/$f" ]] || { echo "Missing $src/$f" >&2; exit 1; }
done
copy_image() {
    if [[ -e "$dest/$2" || -L "$dest/$2" ]]; then
        cmp "$src/$1" "$dest/$2" || { echo "Back up and move $dest/$2 before replacing it" >&2; exit 1; }
    else
        cp -L "$src/$1" "$dest/$2"
    fi
}
copy_image System.bit system.bit
copy_image u-boot.elf u-boot.elf
copy_image system.dtb system.dtb
copy_image linux.bin.ub-initramfs-$machine.bin linux.bin.ub
