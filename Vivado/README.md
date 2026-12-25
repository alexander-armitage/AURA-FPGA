# AURA FPGA Vivado Projects

## Introduction

The Vivado projects were developed to bring up the AURA FPGA system-on-module (SoM) in stages. The LED and DDR3L tests were used to check the hardware before introducing the MicroBlaze processor and booting Linux.

## Project Overview

| Project | Purpose | Expected result |
| --- | --- | --- |
| [LED Blink Test](LED_Blink/) | Check JTAG configuration, the 100 MHz clock and the two user LEDs | IO_1 blinks and IO_2 remains on |
| [DDR3L Test](DDR3L_Test/) | Exercise all 256 MiB of external memory | Calibration completes and the number of verified sweeps increases |
| [Stripped System Design](Stripped_System_Design/) | Recreate the hardware used for the [PetaLinux bring-up](../Petalinux/README.md) | A bitstream and hardware description for the Linux build |
| [System Design](System_Design/) | Develop the full MicroBlaze system, including two Ethernet interfaces | A Vivado project for further hardware development |

The first three projects are available as individual [v1.0.0 downloads](../README.md#releases). The full System Design is under development and is available in the repository.

## Project Structure

Each project has the same directory structure in the repository and in its release ZIP, where available.

| Directory | Contents |
| --- | --- |
| `scripts/` | The project build script and any hardware test scripts |
| `constraints/` | XDC files defining FPGA pins, I/O standards and timing constraints |
| `sources/` | Verilog, block designs and IP configuration files used by the project |
| `build/` | Generated locally by Vivado, including the project file and implementation outputs |

## Building a Project

Use Vivado 2026.1 with Artix-7 device support. All four designs target the XC7A35T-2FTG256C. A board is only required for hardware testing.

1. Clone the repository or extract the complete project ZIP.
2. Open Vivado with no project open. In the Tcl Console, change to the directory containing the project's README. For example, from the repository root run `cd Vivado/LED_Blink`.
3. Run the following command.

```tcl
source scripts/build.tcl
```

Alternatively, run `vivado -mode batch -source scripts/build.tcl` from a Vivado shell in the same project directory. On Windows, use `vivado.bat`.

The script creates the project and runs synthesis and implementation through bitstream generation. To inspect an existing build, open its `.xpr` file. Before rebuilding, close the project and move its existing `build/` directory aside.

## Hardware Testing

Start with the [LED Blink Test](LED_Blink/) on the [SoM](../FPGA_AURA/) and [Development Kit](../FPGA_AURA_Dev_Kit/). Programming the FPGA over JTAG replaces the running design. The DDR3L test also overwrites the contents of external memory.

The [Vivado 2026.1 DDR3L results](results/DDR3L_Test/ddr-2026.1.txt) and [earlier hardware trace](results/DDR3L_Test/hardware-result.txt) are retained separately from the project inputs.
