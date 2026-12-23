#!/bin/bash
# Grant the active local desktop user USB access to AURA's FT2232.
# Leave FTDI serial interfaces available for the UART.
set -euo pipefail
serial=${1:?Supply the serial from USB device 0403:6010}
[[ $serial =~ ^[a-zA-Z0-9_-]+$ ]] || exit 2
rule=/etc/udev/rules.d/70-aura-jtag.rules
tmp=$(mktemp -d)
trap 'unlink "$tmp/70-aura-jtag.rules"; rmdir "$tmp"' EXIT
cat >"$tmp/70-aura-jtag.rules" <<RULE
SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTR{idVendor}=="0403", ATTR{idProduct}=="6010", ATTR{serial}=="$serial", TAG+="uaccess"
RULE
udevadm verify "$tmp/70-aura-jtag.rules"
if [[ -e $rule ]] && ! cmp -s "$rule" "$tmp/70-aura-jtag.rules"; then
    echo "Existing $rule differs. Leaving it untouched." >&2
    exit 1
fi
sudo install -m 0644 "$tmp/70-aura-jtag.rules" "$rule"
sudo udevadm control --reload-rules
sudo udevadm trigger --action=change --settle --subsystem-match=usb --attr-match=idVendor=0403 --attr-match=idProduct=6010 --attr-match=serial=$serial
