#!/bin/bash
# Run from Bash after sourcing PetaLinux. --check only prepares the files.
set -euo pipefail
cd "$(dirname "$(realpath "$0")")/../../aura-linux"
tools=${PETALINUX:-/home/PetaLinux/2026.1}
mkimage="$tools/sysroots/x86_64-petalinux-linux/usr/bin/mkimage"
xsdb="$tools/components/xsct/bin/xsdb"
work=$(mktemp -d)
trap 'rm -f "$work/boot.cmd" "$work/boot.scr" "$work/boot.tcl"; rmdir "$work"' EXIT
python3 -I - <<'PY'
from pathlib import Path
import struct, zlib
p = Path('images/linux')
for name in ('system.bit','u-boot.elf','system.dtb','linux.bin.ub'):
    assert (p/name).stat().st_size > 0, name
assert (p/"system.dtb").read_bytes()[:4] == bytes.fromhex("d00dfeed")
assert (p/"u-boot.elf").read_bytes()[:4] == b"\x7fELF"
a = (p/'linux.bin.ub').read_bytes()
magic, hcrc, _, size, load, entry, crc = struct.unpack_from('>7I', a)
assert magic == 0x27051956 and load == entry == 0x80000000 and a[31] == 0
assert zlib.crc32(a[:4]+bytes(4)+a[8:64]) == hcrc
assert size == len(a)-64 and zlib.crc32(a[64:]) == crc
assert load+size < 0x84000000 and 0x84000000+len(a) < 0x88000000
assert 0x88000000+(p/'system.dtb').stat().st_size < 0x8f200000
print("Kernel CRC and RAM ranges verified.")
PY
cat >"$work/boot.cmd" <<'CMD'
echo AURA JTAG boot
setenv bootargs console=ttyUL0,115200
bootm 0x84000000 - 0x88000000
CMD
"$mkimage" -A microblaze -O linux -T script -C none -n 'AURA JTAG' -d "$work/boot.cmd" "$work/boot.scr"
cat >"$work/boot.tcl" <<'TCL'
connect
for {set i 0} {$i < 20} {incr i} {
    if {[ta] ne ""} break
    after 50
}
fpga images/linux/system.bit
after 2000
targets -set -nocase -filter {name =~ "microblaze*#0"}
if {[string first "Stopped" [state]] != 0} {stop}
dow images/linux/u-boot.elf
con
after 1000
stop
dow -data images/linux/linux.bin.ub 0x84000000
dow -data images/linux/system.dtb 0x88000000
dow -data $::env(AURA_BOOT_SCRIPT) 0x8f200000
con
puts "If stopped at the U-Boot prompt, enter: bootm 0x84000000 - 0x88000000"
exit
TCL
if [[ ${1:-} == --check ]]; then
    "$mkimage" -l "$work/boot.scr"
    exit
fi
[[ $# == 0 ]] || exit 2
AURA_BOOT_SCRIPT="$work/boot.scr" "$xsdb" "$work/boot.tcl"
