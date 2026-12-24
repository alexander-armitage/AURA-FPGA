<div align="center">

# AURA-FPGA

**An Artix-7 FPGA based system-on-module (SoM) for educational purposes.**

<img src="./.github/aura_fpga_final.png" width=500px>

<br>

**Sponsored by**

<img src="./.github/PCBWay.png" width=250px>

</div>

## Introduction

This project is intended to serve as a platform upon which people can build FPGA based logic designs, design carrier boards for a range of applications, and learn about digital systems. While designed to be able to be used in robotics applications - particularly optimal control - this project serves primarily as an educational tool.

The intention for this project was for me to teach myself about FPGA based PCB design, HDL design, IP-Block based design, and SoM design.

The SoM is designed to be a modular piece of hardware which can be reused on several projects using 2 mezzanine connectors to connect to a carrier board with a range of peripheral devices.

## Hardware Overview

In order to challenge myself, this board was intended to be as multi-purpose as possible and as educational as possible. The requirements were:
- Be able to program, flash, and debug FPGA HDL both over JTAG and to store programs in non-volatile storage
- Fit within the same form-factor as the other boards within the [AURA Framework]()
- Be able to interface with 100Mbps Ethernet
- Have DDR3 to be able to be used for control/OS applications
- Be able to boot into Linux on a [MicroBlaze]() processor and be able to use SSH to connect to the FPGA

### AURA FPGA

This SoM is a reusable piece of hardware designed primarily for robotics applications, optimal control, and education.

<div align="center">

<img src="./.github/aura_fpga_routing_square_transparent.png" width=500px>

</div>

Specifications:
- Artix 7 AMD FPGA - [XC7A35T-FTG256C]()
- 2Gbit DDR3L RAM @ 800MT/s
- LVDS 100MHz clock
- Quad Buck with 3V3@2A, 1V8@2A, 1V35@4A, 1V0@4A
- 32MB SPI NOR flash storage
- 2x Mezzanine connectors (120 pins total)
- 8x Status LEDs

For more infomation see [here](./FPGA_AURA/).
### AURA FPGA Dev Kit

In order to be able to brign up the SoM, a minimalist development kit was designed. This development kit broke out all of the available I/O from the mezzanine connector to header pins, a reset button, or SMA connectors for the reference clock input. The development kit requires a 5V power rail input from a barrel jack connector.

For more infomation see [here](./FPGA_AURA_Dev_Kit/).

### Status

The hardware in [Release v1.0.0]() has been validated in a laboratory environment with functional DDR3L, non-volatile storage, stable power, and successfully ran Linux on a MicroBlaze soft core.

For more information on this release go to [here]().


## Vivado (HDL) Overview

### LED Blink
### DDR3 Test

### System Design
<div align="center">

<img src="./.github/block_diagram.png" width="100%">

</div>

## Petalinux Overview

## Future Work

Next steps will be focused on moving away from AMD's legacy [petalinux](), and towards their [Embedded Design Framework]() to explore Yocto, custom AXI IP Block design, and to then add CI/CD to this repository.

## Releases

A small description about how to use each of the latest releases, the purpose of the release, and the contents of the release will be provided here.

### AURA v1.0.0 Release (Petalinux Bring-Up)
To validate the hardware, AURA runs Linux on a 100 MHz MicroBlaze in an Artix-7 XC7A35T. The SOM has 256 MiB DDR3L and 32 MiB SPI NOR flash. This release uses JTAG for loading Linux, and a 115200 baud UART. No Ethernet or SD card is required.

**[Start here to boot Linux or rebuild it](Petalinux/README.md)**. The JTAG package uses the stripped design. Power loss clears the RAM filesystem. Linux booting from flash, writable persistent storage, and SSH over PPP are outside this release.

| Project | Contents |
| --- | --- |
| [AURA FPGA](FPGA_AURA/) | KiCad project of the actual SoM|
| [AURA FPGA Dev Kit](FPGA_AURA_Dev_Kit/) | KiCad project of the development kit used to bring-up the SoM |
| [Vivado](Vivado/README.md) | All of the vivado projects designed for this hardware including the full system design, stripped system design, and the DDR3L test|
| [PetaLinux](Petalinux/aura-linux/project-spec/) | Kernel, U-Boot, root filesystem and host patches |

> **NOTE** The stripped system design is the initial Vivado 2026.1 build for Linux bring-up without the additional features from the full system design.

Extract the complete archive to a short path such as `C:\AURA`. Both ZIP and tar.gz packages can be used on Linux.

| Download | Contents |
| --- | --- |
| `AURA-Hardware-v1.0.0.zip` | KiCad projects for both boards and schematic PDF |
| `AURA-Vivado-v1.0.0.zip` | Full and stripped FPGA designs. Follow `Vivado/README.md` with Vivado 2026.1 on Windows or Linux. |
| `AURA-DDR3L-v1.0.0.zip` | DDR bench, MIG configuration, prebuilt bitstream, probes, timing report and recorded test. See `Vivado/DDR3L_Test/README.md`. |
| `AURA-Stripped-v1.0.0.tar.gz` | Linux build sources, stripped design and original XSA for PetaLinux on Linux |
| `AURA-Linux-JTAG-v1.0.0.tar.gz` | Prebuilt Linux and JTAG loader for a Linux host |

Hardware and DDR3L also come in tar.gz format. Windows users can compare `Get-FileHash .\AURA-Vivado-v1.0.0.zip` in PowerShell with the matching entry in `SHA256SUMS`.
