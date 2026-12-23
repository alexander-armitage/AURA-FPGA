# DDR3L validation

The independent [sweep engine](../Vivado/DDR3L_Test/ddr_sweep.v) writes 256 MiB and verifies all 256 MiB per pass. These rates count payload in both directions over the entire observation interval. They exclude one potentially partial pass. This benchmark bypasses the MicroBlaze CPU.

| Vivado | Seconds | Minimum complete passes | Minimum combined GB/s | Error flags |
| --- | ---: | ---: | ---: | ---: |
| [2025.1](../Vivado/DDR3L_Test/hardware-result.txt) | 120.449 | 306 | 1.36 | 0 |
| [2026.1](ddr-2026.1.txt) | 120.135 | 305 | 1.36 | 0 |

Compute bytes per second as `passes * 2 * 268435456 / seconds`. The 2026.1 excerpt comes from the December 23 board run. The x16 interface at 800 MT/s has a theoretical 1.6 GB/s payload limit.

## Reproduce with the current repository layout

**This replaces Linux and overwrites all DDR contents.** Power the board, attach JTAG and close other cable clients. From the repository root in a Vivado 2026.1 shell, use a fresh checkout. The build script uses the MIG writer in the adjacent System_Design Tcl. Keep that dependency when rebuilding.

```bash
cd Vivado/DDR3L_Test
vivado -mode batch -source build.tcl
impl=build/ddr3_test/ddr3_test.runs/impl_1
vivado -mode batch -log build/hardware-test.log -source test.tcl -tclargs "$impl/bench_wrapper.bit" "$impl/bench_wrapper.ltx" 120
```

Look for `DDR3L SUSTAINED PASS` and `error_flags=0`. The FPGA continues sweeping after monitoring ends. Reload the Linux JTAG package to return to Linux.

## Prebuilt DDR archive

Extract the archive in an empty directory. Run this from that directory with the same board precautions as above. Use the complete repository for the source rebuild.

```bash
vivado -mode batch -source Vivado/DDR3L_Test/test.tcl -tclargs bench_wrapper.bit bench_wrapper.ltx 120
```
