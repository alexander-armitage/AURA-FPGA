<div align="center">

# AURA-FPGA

**An Artix-7 FPGA based system-on-module (SoM) for educational purposes.**

<img src="./.github/aura_fpga_final.png" width=500px>

<br>

**Sponsored by**

<img src="./.github/PCBWay.png" width=250px>

</div>

## Contents

- [Introduction](#introduction)
- [Hardware Overview](#hardware-overview)
  - [AURA FPGA](#aura-fpga-1)
  - [AURA FPGA Dev Kit](#aura-fpga-dev-kit)
  - [External Hardware](#external-hardware)
  - [Status](#status)
- [Vivado (HDL) Overview](#vivado-hdl-overview)
  - [LED Blink](#led-blink)
  - [DDR3 Test](#ddr3-test)
  - [System Design](#system-design)
- [PetaLinux Overview](#petalinux-overview)
- [Future Work](#future-work)
- [Releases](#releases)
  - [AURA v1.0.0 Release (PetaLinux Bring-Up)](#aura-v100-release-petalinux-bring-up)

## Introduction

This project is intended to serve as a platform upon which people can build FPGA based logic designs, design carrier boards for a range of applications, and learn about digital systems. While designed to be able to be used in robotics applications - particularly optimal control - this project serves primarily as an educational tool.

The intention for this project was for me to teach myself about FPGA based PCB design, HDL design, IP-Block based design, and SoM design.

The SoM is designed to be a modular piece of hardware which can be reused on several projects using 2 mezzanine connectors to connect to a carrier board with a range of peripheral devices.

## Hardware Overview

In order to challenge myself, this board was intended to be as multi-purpose as possible and as educational as possible. The requirements were:
- Be able to program, flash, and debug FPGA HDL both over JTAG and to store programs in non-volatile storage
- Fit within the same form-factor as the other boards within the [AURA Framework](https://github.com/alexander-armitage/AURA-Hardware)
- Be able to interface with 100Mbps Ethernet
- Have DDR3 to be able to be used for control/OS applications
- Be able to boot into Linux on a [MicroBlaze](https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/microblaze.html) processor and be able to use SSH to connect to the FPGA

### AURA FPGA

This SoM is a reusable piece of hardware designed primarily for robotics applications, optimal control, and education.

<div align="center">

<img src="./.github/aura_fpga_routing_square_transparent.png" width=500px>

</div>

Specifications:
- Artix 7 AMD FPGA - [XC7A35T-2FTG256C](https://www.digikey.co.uk/en/products/detail/amd/XC7A35T-2FTG256C/5039502?srsltid=AY6E9623RKCBMnYNVO2iLbFNMROoTRaMtq608zlLiB0yduUNcHf8xr2S)
- 2Gbit DDR3L RAM @ 800MT/s
- LVCMOS33 100MHz clock
- Quad Buck with 3V3@2A, 1V8@2A, 1V35@4A, 1V0@4A
- 32MB SPI NOR flash storage
- 2x Mezzanine connectors (120 pins total)
- 8x Status LEDs

For more infomation see [here](./FPGA_AURA/).

### AURA FPGA Dev Kit

In order to be able to brign up the SoM, a minimalist development kit was designed. This development kit broke out all of the available I/O from the mezzanine connector to header pins, a reset button, or SMA connectors for the reference clock input. The development kit requires a 5V power rail input from a barrel jack connector.

For more infomation see [here](./FPGA_AURA_Dev_Kit/).

### External Hardware

- [NLJTPRG002: JTAG Programmer for Numato Lab AMD FPGA Boards](https://numato.com/product/nljtprg002)
- [100BASE-T Ethernet Expansion Module](https://numato.com/product/100base-t-ethernet-expansion-module)

### Status

The hardware in [Release v1.0.0](https://github.com/alexander-armitage/AURA-FPGA/releases/tag/v1.0.0) has been validated in a laboratory environment with functional DDR3L, non-volatile storage, stable power, and successfully ran Linux on a MicroBlaze soft core.

For more information on this go to [here](#releases).


## Vivado (HDL) Overview

All of the digitals designs for this project are being made and tested in [Vivado 2026.1](https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/vivado.html), including the block designs for petalinux, and [future work](#future-work).

### LED Blink

The [LED Blink](./Vivado/LED_Blink/) project is an initial bring-up test to ensure the FPGA is programmable over JTAG, and can also be used to validate the non-volatile flash storage.

This script turns the LED labelled IO_1 on and off at a frequency of 1Hz, and leaves the LED labelled IO_2 on permenantly.

### DDR3 Test

The [DDR3L Test](./Vivado/DDR3L_Test/) project is an AI generated test script which was used to validate the DDR3L performance on the FPGA during initial bring up. The purpose of this script was to ensure the DDR3L on the PCB was functional prior to attempting a linux boot on a soft core processor.

According to the lab testing results, the DDR acheived a reading and writing speed of 1.36GBps (corresponding to 85% bus efficiency).

### System Design

The [System Design](./Vivado/System_Design/) was the bloack diagram which the hardware was designed to operate. The goal of the project was to bring-up a full linux system on a soft core within an FPGA including Ethernet, SD Card storage, QSPI flash storage, communications protocols, and more.

For the initial bring up a simpler design, not relying on 3rd party hardware (e.g. Ethernet), called [Stripped System Design](./Vivado/Stripped_System_Design/) was used. The block diagram from Vivado for this can be seen below.

<div align="center">

<img src="./.github/block_diagram.png" width="100%">

</div>
<br>

This block diagram is the system which ran AMD's legacy [petalinux](https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/embedded-software/petalinux-sdk.html), and successfully booted into Linux. It features a Microblaze soft core, a singular GPIO (LED labelled IO_1), and a memory controller.

## Petalinux Overview

The objective of the initial Linux bring-up was to verify that the SoM could boot Linux on a MicroBlaze soft core implemented in the Artix-7 FPGA. The Stripped System Design allowed this test to be performed using only the SoM, development kit and JTAG programmer.

The [PetaLinux 2026.1 project](./Petalinux/aura-linux/project-spec/) was configured using the hardware description exported from Vivado as a [Xilinx Support Archive (XSA)](./Petalinux/hardware/System.xsa). During testing, Linux 6.18.10 booted successfully on the 100 MHz MicroBlaze processor. A successful login via the UART console at 115200 baud confirmed access to the Linux shell.

The [boot script](./Petalinux/scripts/boot-aura-jtag.sh) configures the FPGA and loads Linux into DDR3L over JTAG without modifying the QSPI flash. The root filesystem resides in RAM, so changes to its contents are lost when power is removed.

For more information on how to boot the prebuilt image or build Linux from source, see the [PetaLinux README](./Petalinux/README.md).

## Future Work

Next steps will be focused on moving away from AMD's legacy [petalinux](https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/embedded-software/petalinux-sdk.html), and towards their [Embedded Design Framework](https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/embedded-software/embedded-development-framework.html) to explore Yocto, custom AXI IP Block design, and to then add CI/CD to this repository.

## Releases

### AURA v1.0.0 Release (Petalinux Bring-Up)

Each project is available as a separate download. To boot Linux on the AURA SoM, only the PetaLinux archive is required. The Stripped System Design is included as a separate project for those wishing to modify the FPGA hardware design.

| Project | Download | Contents |
| --- | --- | --- |
| [SoM Hardware](FPGA_AURA/) | `AURA-SoM-Hardware-v1.0.0.zip` | KiCad project, schematic PDF, component libraries and Gerber files |
| [Development Kit Hardware](FPGA_AURA_Dev_Kit/) | `AURA-Development-Kit-Hardware-v1.0.0.zip` | KiCad project, schematic PDF, component libraries and Gerber files |
| [LED Blink Test](Vivado/LED_Blink/) | `AURA-LED-Blink-Test-v1.0.0.zip` | Verilog, constraints and Vivado build script |
| [DDR3L Test](Vivado/DDR3L_Test/) | `AURA-DDR3L-Test-v1.0.0.zip` | Memory test, simulation testbench, MIG configuration, constraints and build and test scripts |
| [Stripped System Design](Vivado/Stripped_System_Design/) | `AURA-Stripped-System-Design-v1.0.0.zip` | MicroBlaze block design, IP configuration, constraints and Vivado build script |
| [PetaLinux](Petalinux/README.md) | `AURA-PetaLinux-v1.0.0.tar.gz` | PetaLinux project sources, original XSA, prebuilt Linux image, matching FPGA bitstream, device tree, U-Boot and JTAG boot scripts |

Verify the selected download against `SHA256SUMS` before extracting it. For the Vivado projects, extract the complete ZIP to a short path such as `C:\AURA` and open Vivado 2026.1. In the Tcl Console, change to the project directory containing `scripts/`, `constraints/` and `sources/`, then run `source scripts/build.tcl`. The script generates the project and bitstream under `build/`.

**[Boot Linux or rebuild it from source](Petalinux/README.md)** on a Linux host. This release loads Linux over JTAG and provides a UART console at 115200 baud. No Ethernet or SD card is required. Power loss clears the RAM filesystem. Linux booting from flash, writable persistent storage and SSH over PPP are outside this release.
