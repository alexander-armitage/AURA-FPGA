<div align="center">

# AURA-FPGA

This repository is the design of an Artix-7 FPGA based System on Module (SOM) for educational purposes.

This project is sponsored by **PCBWay**.

<img src="./.github/aura_fpga_final.png" width=500px>

</div>

## AURA v1.0.0 Release
AURA runs Linux on a 100 MHz MicroBlaze in an Artix-7 XC7A35T. The SOM has 256 MiB DDR3L and 32 MiB SPI NOR. This release uses JTAG for loading and a 115200 baud UART for login. No Ethernet or SD card is required.

**[Start here to boot Linux or rebuild it](Petalinux/README.md)**. The JTAG package uses the stripped design. Power loss clears the RAM filesystem. Linux flash boot, writable persistent storage and SSH over PPP are outside this release.

| Project | Contents |
| --- | --- |
| [SOM](FPGA_AURA/) and [carrier](FPGA_AURA_Dev_Kit/) | KiCad hardware |
| [Stripped design](Vivado/Stripped_System_Design/scripts/Build.tcl) | Vivado 2026.1 build for Linux |
| [PetaLinux](Petalinux/aura-linux/project-spec/) | Kernel, U-Boot, root filesystem and host patches |
| [DDR3L validation](Vivado/DDR3L_Test/ddr-2026.1.txt) | Independent FPGA memory sweep and measured results |
| [Other Vivado projects](Vivado/README.md) | Includes the full System design, separate from the Linux build |

The DDR sweep replaces the FPGA design and overwrites all external memory. Save any Linux work first.

## Release downloads

Extract the complete archive to a short path such as `C:\AURA`. Both ZIP and tar.gz packages can be used on Linux.

| Download | Contents |
| --- | --- |
| `AURA-Hardware-v1.0.0.zip` | KiCad projects for both boards and schematic PDF |
| `AURA-Vivado-v1.0.0.zip` | Full and stripped FPGA designs. Follow `Vivado/README.md` with Vivado 2026.1 on Windows or Linux. |
| `AURA-DDR3L-v1.0.0.zip` | DDR bench, MIG configuration, prebuilt bitstream, probes, timing report and recorded test. See `Vivado/DDR3L_Test/README.md`. |
| `AURA-Stripped-v1.0.0.tar.gz` | Linux build sources, stripped design and original XSA for PetaLinux on Linux |
| `AURA-Linux-JTAG-v1.0.0.tar.gz` | Prebuilt Linux and JTAG loader for a Linux host |

Hardware and DDR3L also come in tar.gz format. Windows users can compare `Get-FileHash .\AURA-Vivado-v1.0.0.zip` in PowerShell with the matching entry in `SHA256SUMS`.

## Local release packaging

On Linux, commit the release sources, build the DDR bench and prepare the Linux images as linked above. Run from the repository root.

```bash
bash Petalinux/scripts/package-release.sh
(cd release-assets && sha256sum -c SHA256SUMS)
```

Upload only the listed archives, `SOURCE_COMMIT`, `SHA256SUMS` and the JTAG archive's `.sha256` file. Keep `release-assets/local/` private. Source archives come from HEAD. Boot and DDR binaries come from local outputs, so record their provenance and repeat board validation when replacing them.
