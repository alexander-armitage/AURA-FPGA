# AURA DDR3L sustained-load bench

Copy this folder anywhere or extract the DDR3L release. It includes its own MIG configuration (`mig.prj`, 128-bit AXI), pin constraints and RTL. Vivado 2026.1 with Artix-7 support is sufficient. Neither system design nor PetaLinux is required.

**Save any work on the board first.** The sustained bench replaces all contents of external DDR and uses volatile FPGA configuration over JTAG.

## What runs on the board

After MIG calibration, the sweep engine writes 65,536 consecutive 4 KiB pages, starting at byte zero. It then reads all 65,536 pages in the same order. Each page is a 256-beat AXI burst. Each beat carries 16 bytes with every byte lane enabled. This covers byte addresses 0x00000000 through 0x0fffffff, including the last byte.

MIG runs the x16 DDR3L bus at 400 MHz (800 MT/s). The internal AXI interface is 128 bits wide at 100 MHz. The engine offers consecutive data beats whenever the memory controller is ready, with one burst outstanding at a time. DDR refresh, command turnaround, and controller backpressure affect the achieved bandwidth.

A 128-bit pattern depends on the beat address and pass number. Consecutive even/odd passes use complementary patterns. Each read beat is compared with its expected value. The engine also checks AXI write and read responses and the position of the last beat. The completed-pass counter advances only after the final read of the final page succeeds. The next sweep starts automatically.

| Board indicator | Meaning |
| --- | --- |
| CALIB | MIG reports initialization and calibration complete. |
| IO_1 | At least one whole-memory sweep has passed and no failure has latched. |

The first failure freezes the engine. The debug probes retain the failing byte address, expected and observed 128-bit data, and flags. Flag bits 0 through 3 denote data mismatch, incorrect read-burst length, read response error and write response error, respectively. For a write response error, the address identifies the burst and the read-data probes are inapplicable.

## Running the test

Open a Vivado shell in this folder (`Vivado/DDR3L_Test` in the archive). If building from source, run the following first. Skip it to use the release's prebuilt files.

```text
vivado -mode batch -source build.tcl
```

Power the board, connect JTAG and run the 120-second test.

```text
vivado -mode batch -source test.tcl
```

The script uses `build/ddr3_test/ddr3_test.runs/impl_1/` when present, otherwise `prebuilt/`. An incomplete implementation stops the test. To select the packaged pair explicitly and set the duration, use

```text
vivado -mode batch -source test.tcl -tclargs prebuilt/bench_wrapper.bit prebuilt/bench_wrapper.ltx 120
```

Open `build/ddr3_test/ddr3_test.xpr` to inspect a local build.

The duration is in seconds. The host samples the hardware via VIO, checks calibration, progress and sticky errors, and prints status roughly every ten seconds. For the reported minimum byte count, it excludes the first sweep that may already be underway when sampling begins. Hardware keeps testing after the monitor exits, until a failure, power cycle or reconfiguration. A power cycle restores the blink design saved in boot flash.

## Checking the error detector in simulation

`ddr_sweep_tb.v` models two pages with AXI backpressure. It lets two passes finish, then flips one read bit at byte 4800. The simulation checks the counter, error flag, recorded address, and one-bit difference in the captured data. From a scratch directory:

```text
xvlog <path-to-ddr3_test>/ddr_sweep.v <path-to-ddr3_test>/ddr_sweep_tb.v
xelab --timescale 1ns/1ps ddr_sweep_tb -s sweep_sim
xsim sweep_sim -runall
```

## Recorded board result

The [Vivado 2026.1 board run](ddr-2026.1.txt) completed at least 305 full sweeps in 120.135 seconds with zero error flags, for at least 1.36 GB/s of combined write and verified read payload.

### Earlier board run

The [hardware trace](hardware-result.txt) shows a 120.449-second observation. The pass counter rose from 2 to 309 with zero error flags. Excluding the sweep in progress at the start gives at least 306 whole write-and-verify sweeps within the interval, or **76.5 GiB written and 76.5 GiB read and verified**. The combined payload rate was at least 1.36 GB/s. The release includes the routed timing report alongside the prebuilt bitstream.
