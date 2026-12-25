# AURA FPGA Development Kit

## Introduction

The AURA FPGA Development Kit is a carrier board designed for the initial bring-up of the AURA FPGA system-on-module (SoM). It provides a 5 V power input, access to the JTAG interface and a reset button. The remaining signals are brought out to headers and SMA connectors so that external peripherals can be tested individually.

## Hardware Overview

The SoM connects to the development kit through two mezzanine connectors. The carrier provides access to both 1.8 V and 3.3 V I/O banks.

| Reference | Interface | Function |
| --- | --- | --- |
| J1 | Barrel jack | 5 V supply input |
| J2 and J3 | SMA | Positive and negative inputs for the external differential reference clock |
| J4 | 10-pin JTAG | FPGA configuration and debugging |
| J5 and J6 | Ethernet 0 and 1 | MII signals for external Ethernet PHYs |
| J7 | 1.8 V I/O | UART, SPI and I²C |
| J8 | 3.3 V I/O | UART, SPI, I²C, SD card SPI signals and CAN logic signals |
| SW1 | System reset | Asserts the active-low reset signal on the SoM |

The Ethernet headers expose the FPGA signals required by an external PHY. A CAN transceiver is required to connect the CAN logic signals to a physical CAN bus.

## Initial Bring-Up

1. With power disconnected, align both mezzanine connectors and seat the SoM on the carrier.
2. Connect the JTAG programmer to J4. Pin 1 is TCK. Check the programmer pinout against the [schematic](FPGA_AURA_Dev_Kit.kicad_sch).
3. Apply 5 V at J1 and check the power indicators on the SoM.
4. In Vivado Hardware Manager, select **Open Target → Auto Connect** and confirm that the XC7A35T is detected.
5. Use the LED Blink Test to check JTAG configuration and the onboard oscillator before testing the DDR3L interface.

### Serial Console

The Stripped System Design uses UART_0 on the **3.3 V header J8**. A second UART_0 is available at 1.8 V on J7. The pin directions below are relative to the FPGA.

| J8 pin | Signal | Connection to a USB-to-UART adapter |
| --- | --- | --- |
| 19 | Ground | Ground |
| 20 | RX_0 | Adapter transmit output |
| 21 | TX_0 | Adapter receive input |

Use a 3.3 V logic-level adapter and leave its supply pin disconnected. The Linux console operates at 115200 baud with hardware flow control disabled. For the tested Numato programmer, refer to the connection table in the PetaLinux guide as the printed labels follow the target signals.

## KiCad Project

Open [FPGA_AURA_Dev_Kit.kicad_pro](FPGA_AURA_Dev_Kit.kicad_pro) in KiCad 10. Keep the [Libraries](Libraries/) directory alongside the project so that the SoM footprint, connector models and local symbols remain available.

| File or directory | Contents |
| --- | --- |
| [Schematic](FPGA_AURA_Dev_Kit.kicad_sch) | Connector pin assignments, power input and reset circuit |
| [PCB layout](FPGA_AURA_Dev_Kit.kicad_pcb) | Carrier board layout and mechanical arrangement of the SoM |
| [Production](Production/) | Gerber and drill files |

The development kit release ZIP also includes a PDF of the schematic.
