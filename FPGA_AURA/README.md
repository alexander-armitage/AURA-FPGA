# AURA FPGA System-on-Module

## Introduction

The AURA FPGA is an Artix-7 system-on-module (SoM) designed for digital systems education and robotics applications. The FPGA, external memory, configuration flash and power supplies are contained on the module. Two mezzanine connectors allow the same design to be used with different carrier boards.

The AURA FPGA Development Kit was used for the initial hardware tests and Linux bring-up.

## Hardware Overview

| Component | Specification |
| --- | --- |
| FPGA | AMD Artix-7 XC7A35T-2FTG256C |
| External memory | 256 MiB DDR3L, 16-bit data bus at 800 MT/s |
| Configuration memory | Winbond W25Q256JVEIQ, 32 MiB SPI NOR flash with quad SPI support |
| System clock | 100 MHz onboard oscillator |
| Power | 5 V input through the carrier, with 3.3 V, 1.8 V, 1.35 V and 1.0 V rails generated on the module |
| Carrier interface | Two mezzanine connectors with 120 contacts in total |

### Carrier Board Interface

J700 is the 80-contact connector carrying the 5 V supply and the Ethernet interface signals. J701 is the 40-contact connector carrying JTAG, system reset and the differential reference clock input. The [connector schematic](Connectors.kicad_sch) gives the complete pin assignments for both connectors.

The onboard 100 MHz system clock and the external differential reference clock are separate inputs. The LED Blink and DDR3L tests use the onboard oscillator.

### Configuration and Status

The FPGA can be configured directly over JTAG or configured at power-up from the onboard flash. The [configuration schematic](FPGA_Config.kicad_sch) shows the mode selection resistors and flash connections.

| Indicators | Function |
| --- | --- |
| 5V, 3V3, and 1V8 | Supply rail indicators |
| INIT and DONE | FPGA configuration status |
| CALIB | Memory calibration in the DDR3L test |
| IO_1 and IO_2 | User LEDs controlled by the FPGA design |

## KiCad Project

Open [FPGA_AURA.kicad_pro](FPGA_AURA.kicad_pro) in KiCad 10. Keep the project directory intact so that the hierarchical schematic sheets and local libraries remain available.

| File or directory | Contents |
| --- | --- |
| [Schematic PDF](Schematic.pdf) | Complete schematic for review without KiCad |
| [Top-level schematic](FPGA_AURA.kicad_sch) | Power regulation, FPGA banks, memory, configuration and connectors |
| [PCB layout](FPGA_AURA.kicad_pcb) | Eight-layer board layout |
| [Libraries](Libraries/) | Project-specific symbols, footprints and 3D models |
| [Production](Production/) | Gerber and drill files |

## Hardware Validation

The initial tests verified FPGA configuration over JTAG, boot from QSPI flash and operation of the external DDR3L memory. The standalone memory test recorded at least 305 complete write and verification sweeps in 120.135 seconds with no reported errors.

Linux 6.18.10 was subsequently booted on a 100 MHz MicroBlaze processor using the Stripped System Design. This test loaded Linux over JTAG and used a UART console.
