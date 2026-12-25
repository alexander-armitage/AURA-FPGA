# DDR3L Test

## Introduction

The DDR3L Test was developed to verify the external memory interface before booting Linux on the AURA FPGA. It exercises the entire 256 MiB of DDR3L independently of the MicroBlaze processor.

## Design Overview

The [sweep engine](sources/ddr_sweep.v) communicates with the Memory Interface Generator (MIG) over AXI. The [MIG configuration](sources/mig.prj) defines the memory interface. The [board constraints](constraints/board.xdc) assign the system clock and status LEDs.

After MIG calibration, the sweep engine writes 65,536 consecutive 4 KiB pages, starting at byte zero. It then reads all 65,536 pages in the same order. Each page is a 256-beat AXI burst. Each beat carries 16 bytes with every byte lane enabled. This covers byte addresses 0x00000000 through 0x0fffffff, including the last byte.

MIG runs the x16 DDR3L bus at 400 MHz (800 MT/s). The internal AXI interface is 128 bits wide at 100 MHz. The engine offers consecutive data beats whenever the memory controller is ready, with one burst outstanding at a time. DDR refresh, command turnaround, and controller backpressure affect the achieved bandwidth.

A 128-bit pattern depends on the beat address and pass number. Consecutive even/odd passes use complementary patterns. Each read beat is compared with its expected value. The engine also checks AXI write and read responses and the position of the last beat. The completed-pass counter advances only after the final read of the final page succeeds. The next sweep starts automatically.

| Board indicator | Meaning |
| --- | --- |
| CALIB | MIG reports initialization and calibration complete. |
| IO_1 | At least one whole-memory sweep has passed and no failure has latched. |

The first failure freezes the engine. The debug probes retain the failing byte address, expected and observed 128-bit data, and flags. Flag bits 0 through 3 denote data mismatch, incorrect read-burst length, read response error and write response error, respectively. For a write response error, the address identifies the burst and the read-data probes are inapplicable.

## Building the Project

From `Vivado/DDR3L_Test` in the Vivado 2026.1 Tcl Console, with no project open, run the [build script](scripts/build.tcl). Move an existing `build/` directory aside first.

```tcl
source scripts/build.tcl
```

The build generates the FPGA bitstream and matching probes under `build/ddr3_test/ddr3_test.runs/impl_1/`. Open `build/ddr3_test/ddr3_test.xpr` to inspect the project.

## Hardware Testing

**Save any work on the board first. The test overwrites the entire contents of DDR3L memory.**

Power the board, connect the JTAG programmer and close any open Hardware Manager connection. Run the [test script](scripts/test.tcl) from a Vivado shell in the same directory.

```text
vivado -mode batch -source scripts/test.tcl
```

The default duration is 120 seconds. The host samples the hardware via VIO, checks calibration, progress and sticky errors, and prints status roughly every ten seconds. For the reported minimum byte count, it excludes the first sweep that may already be underway when sampling begins. Hardware keeps testing after the monitor exits, until a failure, power cycle or reconfiguration. The test leaves the boot flash unchanged.

## Simulation

The [simulation testbench](sources/ddr_sweep_tb.v) models two pages with AXI backpressure. It lets two passes finish, then flips one read bit at byte 4800. The simulation checks the counter, error flag, recorded address, and one-bit difference in the captured data. Run the following commands from an empty simulation directory created directly inside `Vivado/DDR3L_Test`.

```text
xvlog ../sources/ddr_sweep.v ../sources/ddr_sweep_tb.v
xelab --timescale 1ns/1ps ddr_sweep_tb -s sweep_sim
xsim sweep_sim -runall
```

## Results

The Vivado 2026.1 board run completed at least 305 full sweeps in 120.135 seconds with zero error flags, for at least 1.36 GBps of combined write and verified read payload.

### Earlier Board Run

The hardware trace shows a 120.449-second observation. The pass counter rose from 2 to 309 with zero error flags. Excluding the sweep in progress at the start gives at least 306 whole write-and-verify sweeps within the interval, or **76.5 GiB written and 76.5 GiB read and verified**. The combined payload rate was at least 1.36 GBps.
