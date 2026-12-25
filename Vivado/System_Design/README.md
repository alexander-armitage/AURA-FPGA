# System Design

## Introduction

The full System Design was developed to establish the hardware requirements for a MicroBlaze-based Linux system on the AURA FPGA. It informed the selection of the memory interface, clock frequencies and signals brought out to the development kit.

## Design Overview

The [block design Tcl](sources/System.tcl) recreates the MicroBlaze processor, local memory, DDR3L controller and AXI peripherals. These include GPIO, UART, SPI, a timer and two AXI Ethernet Lite controllers. The script also generates the configuration file for the Memory Interface Generator (MIG).

The [Vivado block design](sources/System.bd) is provided for reference. The [build script](scripts/build.tcl) uses the Tcl description to recreate the design and applies the [board constraints](constraints/System.xdc).

## Building the Project

Use Vivado 2026.1 with Artix-7 support. The exported block design checks the Vivado version. From `Vivado/System_Design` in the Tcl Console, with no project open, run the following command.

```tcl
source scripts/build.tcl
```

The script validates the block design and generates the HDL wrapper before synthesis and implementation. Move any previous `build/` directory aside before rebuilding.

| Output | Location |
| --- | --- |
| Vivado project | `build/System_Design/System_Design.xpr` |
| Implemented bitstream | `build/System_Design/System_Design.runs/impl_1/System_wrapper.bit` |

## Development Status

The full system remains under development. The two Ethernet interfaces require external PHY hardware. Ethernet operation and Linux boot from SD card have yet to be validated as part of this design.

For the Linux system demonstrated in v1.0.0, use the [Stripped System Design](../Stripped_System_Design/) and the [PetaLinux instructions](../../Petalinux/README.md).
