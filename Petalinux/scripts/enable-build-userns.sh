#!/bin/bash
# This runs in a child shell so it cannot change the caller's shell options.
set -eu
python=/home/PetaLinux/2026.1/sysroots/x86_64-petalinux-linux/usr/bin/python3.12.real
restriction=/proc/sys/kernel/apparmor_restrict_unprivileged_userns
if [[ ! -r $restriction || $(<"$restriction") != 1 ]]; then
    exit 0
fi
if "$python" -I -S -c 'import sys
with open("/proc/self/attr/current") as f:
    sys.exit(f.read().split()[0] != "aura-petalinux-2026-1")'; then
    exit 0
fi
echo "Loading the PetaLinux AppArmor exception until reboot." >&2
/usr/bin/sudo /usr/sbin/apparmor_parser -r <<'PROFILE'
abi <abi/5.0>,
include <tunables/global>
profile aura-petalinux-2026-1 /home/PetaLinux/2026.1/sysroots/x86_64-petalinux-linux/usr/bin/python3.12.real flags=(unconfined) {
  userns,
}
PROFILE
