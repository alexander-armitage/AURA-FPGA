# AURA MicroBlaze Linux via JTAG

Use the stripped Artix-7 design with the AURA SOM and carrier. This loads the FPGA and RAM on each boot. Save any running work first. Power loss clears the RAM filesystem. The boot script does not program flash. Both 16 MiB NOR partitions are read-only in Linux. Leave them that way because the generated flash layout overlaps the custom data partition.

## 1. Choose a starting point

* **Prebuilt** – put the PetaLinux archive and SHA256SUMS in an empty directory. Run the commands below there. Stay in that directory for steps 2 and 3.
* **Source checkout** – from the repository root follow step 4 first, then return to step 2. The Yocto build cache and compiled images are excluded from Git.

```bash
grep '  AURA-PetaLinux-v1.0.0.tar.gz$' SHA256SUMS | sha256sum -c -
tar -xzf AURA-PetaLinux-v1.0.0.tar.gz
```

Use a Linux host with AMD PetaLinux 2026.1 including XSDB, mkimage and hardware server support, Python 3, cable drivers and picocom. In the boot terminal set the installation root to match your machine. The prebuilt launcher uses the tools directly.

```bash
export PETALINUX=/home/PetaLinux/2026.1
bash Petalinux/scripts/boot-aura-jtag.sh --check
```

Expect the kernel CRC and RAM range confirmation. This offline check also verifies ELF and device tree signatures and builds a temporary boot script.

## 2. Connect the board

With power off, connect the Numato NLJTPRG002 to J4. Pin 1 is TCK, 3 TDO, 5 TMS, 9 TDI, 2 and 10 ground. Follow connector orientation and the board's power requirements. Use the **3V3 J8** UART beside CAN_RX. There is a second TX_0/RX_0 pair on the 1V8 header.

| J8 | FPGA direction | Tested Numato printed label |
| --- | --- | --- |
| 19 GND | Ground | GND |
| 20 RX_0, R7 | Input | RX |
| 21 TX_0, R6 | Output | TX |

Matching labels worked on this programmer. For other adapters connect the FPGA output to the adapter input and vice versa. Use 3.3 V logic and leave UART power disconnected.

Power up. Confirm the XC7A35T appears in Vivado Hardware Manager, then close Hardware Manager and other JTAG clients. Connect only the intended target. Identify FT2232 channel B (if01) with `ls -l /dev/serial/by-id/`. If serial permissions fail on Ubuntu, run `sudo usermod -aG dialout "$USER"` and log out and back in. For JTAG USB permissions on a desktop host, the optional `bash Petalinux/scripts/install-aura-jtag-access.sh SERIAL` installs a udev rule for your own 0403:6010 device serial. Check the serial with `udevadm info -q property -n /dev/ttyUSB1 | grep ID_SERIAL_SHORT`. Substitute your device path.

## 3. Boot

In terminal one, open the serial console before downloading. Leave local echo off.

```bash
picocom -b 115200 --flow n /dev/ttyUSB1
```

In the boot terminal from step 1 run

```bash
bash Petalinux/scripts/boot-aura-jtag.sh
```

U-Boot can appear before the transfer finishes. Wait several minutes without pressing keys. The launcher pauses MicroBlaze while loading the kernel with embedded initramfs at 0x84000000, DTB at 0x88000000 and script at 0x8f200000. The kernel runs at 0x80000000. The larger bundled image would overlap the default JTAG DTB location.

If autoboot stops at `=>`, wait for the upload to finish and enter this **in picocom at U-Boot**.

```text
bootm 0x84000000 - 0x88000000
```

At the Linux login prompt enter `petalinux` and follow the password prompts. The project requests a password change on first login. The image includes development credentials, including a configured root password of `root`. Keep the board isolated and change credentials before enabling networking.

```sh
uname -a
cat /proc/cpuinfo
free -h
cat /proc/mtd
```

The original board boot showed Linux 6.18.10, MicroBlaze v11.0 at 100 MHz, about 212 MiB usable RAM and partitions reserved and data. Ctrl+A then Ctrl+X exits picocom. For doubled input toggle local echo with Ctrl+A then Ctrl+E. For a blank console recheck J8 and channel B.

## 4. Rebuild from source

Use a fresh checkout on a Linux filesystem, with no spaces in the path. Install Vivado and PetaLinux 2026.1 with their host dependencies. Use an AMD-supported Linux host where possible. The original build used unvalidated Ubuntu 26.04 and host compatibility patches in `Petalinux/aura-linux/project-spec/meta-user`. Allow network access and substantial free disk space. The previous build directory alone occupied 36 GiB.

### FPGA

The checked-in Petalinux/hardware/System.xsa is the original handoff. The PetaLinux archive includes this XSA. To regenerate it, extract the separate Stripped System Design ZIP alongside the Petalinux directory or use a source checkout, then run from the extraction or checkout root with Vivado 2026.1 on PATH.

```bash
(cd Vivado/Stripped_System_Design && vivado -mode batch -source scripts/build.tcl)
```

The script copies the block design and MIG inputs, generates the wrapper and builds under Vivado/Stripped_System_Design/build. Review `build/timing.rpt` before using the matching `build/System.bit` and `build/System.xsa`. The XSA includes the bitstream. Use the regenerated XSA with the configure command below and rebuild Linux. Move an existing build directory aside before rerunning. The full System project is independent.

### Linux

Use a new Bash terminal at the checkout root. Adjust the settings path. Run only one configuration command.

```bash
source /home/PetaLinux/2026.1/settings.sh
# Original handoff
bash Petalinux/scripts/configure-linux.sh
# Alternatively, after building the FPGA
# bash Petalinux/scripts/configure-linux.sh Vivado/Stripped_System_Design/build/System.xsa
(cd Petalinux/aura-linux && petalinux-build)
bash Petalinux/scripts/boot-aura-jtag.sh --check
```

Stop on errors. If BitBake reports that user namespaces are unavailable on Ubuntu, review the optional enable-build-userns.sh helper. It uses sudo to load an AppArmor profile until reboot for the specific PetaLinux Python executable under /home/PetaLinux/2026.1. Only use it with that trusted installation and administrator approval. Run it with Bash and retry the build. The normal workflow needs no settings.sh modifications.

If `Petalinux/aura-linux/images/linux` is missing after a successful build but Yocto deployment files remain, run `bash Petalinux/scripts/collect-images.sh` from the root. It copies real files and refuses to overwrite differing images. Use the roughly 43 MiB linux.bin.ub-initramfs variant. The 11 MiB deployment link called linux.bin.ub lacks the bundled filesystem.

After checking the image, follow steps 2 and 3. Run `bash Petalinux/scripts/package-jtag.sh` to create the JTAG archive and checksum under release-assets. The archive contains the four boot files, this guide and the two host scripts for boot and USB permissions. The complete PetaLinux release also includes the build helpers.
