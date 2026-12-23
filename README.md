<div align="center">

# AURA-FPGA

This repository is a project currently under development to make an Artix-7 FPGA based System on Module (SOM).

<img src="./.github/aura_fpga_final.png" width=500px>

</div>

## AURA v1.0.0 release candidate

AURA runs Linux on a 100 MHz MicroBlaze in an Artix-7 XC7A35T. The SOM has 256 MiB DDR3L and 32 MiB SPI NOR. This release uses JTAG for loading and a 115200 baud UART for login. No Ethernet or SD card is required.

**[Start here to boot Linux or rebuild it](Petalinux/README.md)**. The JTAG package uses the stripped design. Power loss clears the RAM filesystem. Linux flash boot, writable persistent storage and SSH over PPP are outside this release.

| Project | Contents |
| --- | --- |
| [SOM](FPGA_AURA/) and [carrier](FPGA_AURA_Dev_Kit/) | KiCad hardware |
| [Stripped design](Vivado/Stripped_System_Design/build.tcl) | Vivado 2026.1 build for Linux |
| [PetaLinux](Petalinux/aura-linux/project-spec/) | Kernel, U-Boot, root filesystem and host patches |
| [DDR3L validation](Petalinux/DDR-results.md) | Independent FPGA memory sweep and measured results |
| [Other Vivado projects](Vivado/README.md) | Includes the full System design, separate from the Linux build |

The DDR sweep replaces the FPGA design and overwrites all external memory. Save any Linux work first.

## Local release packaging

From a clean release commit, build the DDR test and prepare the Linux images as linked above. Run `bash Petalinux/scripts/package-release.sh`. The ignored release-assets directory receives hardware sources, stripped Linux build sources with the original XSA, the JTAG boot bundle, the prebuilt DDR test and results, a source commit ID and checksums. Source archives come from HEAD. Boot and DDR binaries come from local outputs, so record their provenance and repeat board validation when replacing them. Use the full checkout to regenerate the DDR test. To verify the complete set run `sha256sum -c SHA256SUMS` inside release-assets.
