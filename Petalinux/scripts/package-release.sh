#!/bin/bash
# Package from a clean release commit after building the DDR bench.
set -euo pipefail
cd "$(dirname "$(realpath "$0")")/../.."
git diff --quiet HEAD || { echo "Commit tracked release changes first" >&2; exit 1; }
out=release-assets
impl=Vivado/DDR3L_Test/build/ddr3_test/ddr3_test.runs/impl_1
bash Petalinux/scripts/package-jtag.sh
git archive --format=tar.gz -o "$out/AURA-Hardware-v1.0.0.tar.gz" HEAD FPGA_AURA FPGA_AURA_Dev_Kit Schematic.pdf LICENSE
git archive --format=tar.gz -o "$out/AURA-Stripped-v1.0.0.tar.gz" HEAD Vivado/Stripped_System_Design Vivado/constraints/linux AURA-HW Petalinux aura-linux LICENSE
tar -czf "$out/AURA-DDR3L-v1.0.0.tar.gz" Petalinux/DDR-results.md Petalinux/ddr-2026.1.txt Vivado/DDR3L_Test/{test.tcl,hardware-result.txt,ddr_sweep.v,ddr_sweep_tb.v} -C "$impl" bench_wrapper.bit bench_wrapper.ltx bench_wrapper_timing_summary_routed.rpt
git rev-parse HEAD >"$out/SOURCE_COMMIT"
cd "$out"
sha256sum AURA-{Hardware,Stripped,Linux-JTAG,DDR3L}-v1.0.0.tar.gz SOURCE_COMMIT >SHA256SUMS
sha256sum -c SHA256SUMS
