# AURA DDR3L sustained-load bench

Open `sustained-run/build/ddr3_test.xpr` in Vivado 2025.1 to inspect the implemented hardware. The older project directly under `build/` is the sampled bring-up test. The sustained bench replaces all contents of external DDR and uses volatile FPGA configuration over JTAG.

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

With the board powered and JTAG connected, run the following from this directory in a Vivado command prompt. This reprograms SRAM and starts a fresh test.

```text
vivado -mode batch -log sustained-run/hardware-test.log -source test.tcl -tclargs sustained-run/build/ddr3_test.runs/impl_1/bench_wrapper.bit sustained-run/build/ddr3_test.runs/impl_1/bench_wrapper.ltx 120
```

The duration is in seconds. The host samples the hardware via VIO, checks calibration, progress and sticky errors, and prints status roughly every ten seconds. For the reported minimum byte count, it excludes the first sweep that may already be underway when sampling begins. Hardware keeps testing after the monitor exits, until a failure, power cycle or reconfiguration. A power cycle restores the blink design saved in boot flash.

For a fresh build, start Vivado from an empty output directory and run `vivado -mode batch -source <path-to-ddr3_test>/build.tcl`. The build script reuses the board project's MIG configuration and widens its internal AXI port. It saves the project and implementation outputs under `build/`.

## Checking the error detector in simulation

`ddr_sweep_tb.v` models two pages with AXI backpressure. It lets two passes finish, then flips one read bit at byte 4800. The simulation checks the counter, error flag, recorded address, and one-bit difference in the captured data. From a scratch directory:

```text
xvlog <path-to-ddr3_test>/ddr_sweep.v <path-to-ddr3_test>/ddr_sweep_tb.v
xelab --timescale 1ns/1ps ddr_sweep_tb -s sweep_sim
xsim sweep_sim -runall
```

## Recorded board result

The [hardware trace](hardware-result.txt) shows a 120.449-second observation. The pass counter rose from 2 to 309 with zero error flags. Excluding the sweep in progress at the start gives at least 306 whole write-and-verify sweeps within the interval, or **76.5 GiB written and 76.5 GiB read and verified**. The combined payload rate was at least 1.36 GB/s. The full Vivado transcript is in `sustained-run/hardware-test.log`, and the routed timing report is alongside the bitstream.
