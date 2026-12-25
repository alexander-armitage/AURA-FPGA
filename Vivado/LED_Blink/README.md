# LED Blink Test

## Introduction

The LED Blink Test was the first design used to bring up the AURA FPGA. It provides a visual check of FPGA configuration, the system clock and the user LEDs without relying on external memory or a processor.

## Design Overview

The [Verilog module](sources/LED_Blink.v) uses a counter driven by the 100 MHz oscillator to toggle IO_1. IO_2 is held high to indicate that the design is configured. The active-low reset clears the counter and IO_1.

| Signal | FPGA pin | Function |
| --- | --- | --- |
| `CLK` | N11 | 100 MHz system clock |
| `nRESET` | T2 | Active-low system reset |
| `LED[0]` | K13 | IO_1, blinking |
| `LED[1]` | L13 | IO_2, continuously illuminated |

The [constraints](constraints/Simple_Constraints.xdc) also configure the bitstream for quad SPI boot with 32-bit addressing.

## Building the Project

In the Vivado 2026.1 Tcl Console, change to `Vivado/LED_Blink` with no project open and run the [build script](scripts/build.tcl).

```tcl
source scripts/build.tcl
```

The project is generated at `build/LED_Blink.xpr`. Move an existing `build/` directory aside before rebuilding.

## Hardware Testing

1. Power the board and connect the JTAG programmer to J4 on the development kit.
2. In Hardware Manager, select **Open Target → Auto Connect**.
3. Right-click the XC7A35T, select **Program Device** and choose `build/LED_Blink.runs/impl_1/LED_Blink.bit`.
4. Confirm that IO_1 blinks and IO_2 remains on. Hold SW1 to clear IO_1, then release it to restart the counter.

This test loads the design into volatile FPGA memory. Testing power-on configuration requires a separate flash programming step. Back up any existing flash contents before replacing the boot image.
