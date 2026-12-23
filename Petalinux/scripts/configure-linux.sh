#!/bin/bash
# Run in a fresh release checkout after sourcing PetaLinux 2026.1.
set -euo pipefail
root=$(realpath "$(dirname "$0")/../..")
xsa=$(realpath "${1:-$root/AURA-HW/System.xsa}")
[[ -s "$xsa" ]] || exit 1
command -v petalinux-config >/dev/null || { echo "Source PetaLinux 2026.1 settings.sh first" >&2; exit 1; }
cd "$root/aura-linux"
petalinux-config --get-hw-description="$xsa" --silentconfig
