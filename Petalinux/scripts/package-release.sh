#!/bin/bash
# Run on Linux after collecting Linux images.
set -euo pipefail
cd "$(dirname "$(realpath "$0")")/../.."
version=v1.0.0
out=$PWD/release-assets/$version
mkdir -p "$out"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
led=Vivado/LED_Blink
ddr=Vivado/DDR3L_Test
system=Vivado/Stripped_System_Design
images=Petalinux/aura-linux/images/linux

# Require the board and Linux sources to match the packaged hardware and boot files.
git diff --quiet HEAD -- FPGA_AURA FPGA_AURA_Dev_Kit Petalinux LICENSE \
    ':!**/README.md' ':!Petalinux/scripts/package-release.sh' || {
    echo "Commit changes to design and Linux sources before packaging." >&2
    exit 1
}
git ls-files -z FPGA_AURA FPGA_AURA_Dev_Kit Petalinux LICENSE \
    ':!Petalinux/scripts/package-release.sh' |
    tar --null -T - -cf - | tar -xf - -C "$work"

for board in FPGA_AURA FPGA_AURA_Dev_Kit; do
    cp "$board/README.md" "$work/$board/"
done

# KiCad can write local preferences beside the input schematic.
mkdir "$work/pdf"
cp FPGA_AURA_Dev_Kit/FPGA_AURA_Dev_Kit.kicad_sch "$work/pdf/"
kicad-cli sch export pdf -o "$work/FPGA_AURA_Dev_Kit/Schematic.pdf" \
    "$work/pdf/FPGA_AURA_Dev_Kit.kicad_sch"
# Keep the project layout identical in Git and in the source ZIPs.
for dir in "$led" "$ddr" "$system"; do
    test -s "$dir/scripts/build.tcl"
    # During a local preview the index can still contain renamed paths.
    git ls-files -z --cached --others --exclude-standard -- "$dir"/{README.md,scripts,constraints,sources} |
        while IFS= read -r -d '' file; do
            if [[ -f "$file" ]]; then printf '%s\0' "$file"; fi
        done | tar --null -T - -cf - | tar -xf - -C "$work"
done
mkdir -p "$work/$images"
cp -L "$images/"{system.bit,system.dtb,u-boot.elf,linux.bin.ub} "$work/$images/"
cd "$work"
unzip -p Petalinux/hardware/System.xsa '*.bit' | cmp - "$images/system.bit"
bash Petalinux/scripts/boot-aura-jtag.sh --check
for pair in SoM-Hardware:FPGA_AURA Development-Kit-Hardware:FPGA_AURA_Dev_Kit \
    LED-Blink-Test:$led DDR3L-Test:$ddr Stripped-System-Design:$system; do
    zip -qr "AURA-${pair%:*}-$version.zip" LICENSE "${pair#*:}"
done
tar -czf "AURA-PetaLinux-$version.tar.gz" LICENSE Petalinux
sha256sum AURA-* > SHA256SUMS
cp AURA-* SHA256SUMS "$out/"
cd "$out"
sha256sum -c SHA256SUMS
