# Stripped System Design

## Introduction

The Stripped System Design was developed to boot Linux on the AURA FPGA using only the SoM, development kit and JTAG programmer. Removing the Ethernet and SD card interfaces allowed the processor, memory and serial console to be tested independently of external peripherals.

## Design Overview

The [block design](sources/sources_1/bd/System/System.bd) contains a 100 MHz MicroBlaze processor, local memory, a DDR3L memory controller and an AXI interconnect. A timer and interrupt controller support Linux. The UART provides the serial console and the GPIO drives IO_1.

The [board constraints](constraints/Stripped_System.xdc) assign UART_0 to the 3.3 V interface on J8. The AXI Quad SPI controller accesses the onboard flash in single-bit mode. The initial Linux image is loaded over JTAG.

## Building the Project

From `Vivado/Stripped_System_Design` in the Vivado 2026.1 Tcl Console, with no project open, run the [build script](scripts/build.tcl).

```tcl
source scripts/build.tcl
```

The script copies the block design and IP into `build/` before generating the HDL wrapper. Move any previous `build/` directory aside before rebuilding.

| Output | Purpose |
| --- | --- |
| `build/project/stripped.xpr` | Inspect the generated project and block design |
| `build/timing.rpt` | Check timing after implementation |
| `build/System.bit` | Configure the Artix-7 FPGA |
| `build/System.xsa` | Supply the hardware description and matching bitstream to PetaLinux |

## Linux Bring-Up

The v1.0.0 PetaLinux archive contains the original XSA and matching boot files. To reproduce that boot, follow the instructions in `Petalinux/README.md`. The serial console operates at 115200 baud.

After modifying the hardware design, check the timing report and rebuild PetaLinux using the newly generated `System.xsa`. Keep the resulting software and bitstream together.
