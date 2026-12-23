#!/bin/bash
set -euo pipefail
cd "$(dirname "$(realpath "$0")")/../.."
bash Petalinux/scripts/boot-aura-jtag.sh --check
mkdir -p release-assets
files=(Petalinux/README.md Petalinux/scripts/{boot-aura-jtag,install-aura-jtag-access}.sh Petalinux/aura-linux/images/linux/{system.bit,system.dtb,u-boot.elf,linux.bin.ub})
archive=AURA-Linux-JTAG-v1.0.0.tar.gz
tar --dereference -czf "release-assets/$archive" "${files[@]}"
cd release-assets
sha256sum "$archive" >"$archive.sha256"
