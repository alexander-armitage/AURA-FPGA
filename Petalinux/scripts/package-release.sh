#!/bin/bash
# Run on Linux after building the DDR bench and preparing the JTAG images.
set -euo pipefail
cd "$(dirname "$(realpath "$0")")/../.."
if [[ -n $(git status --porcelain --untracked-files=normal) ]]; then
    echo "Commit release sources before packaging. Check git status." >&2
    exit 1
fi
out=release-assets
ddr=Vivado/DDR3L_Test
impl=$ddr/build/ddr3_test/ddr3_test.runs/impl_1
hardware=(FPGA_AURA FPGA_AURA_Dev_Kit Schematic.pdf LICENSE)
bench=("$ddr"/{README.md,board.xdc,mig.prj,build.tcl,test.tcl,ddr-2026.1.txt,hardware-result.txt,ddr_sweep.v,ddr_sweep_tb.v} LICENSE)
extras=()
for file in bench_wrapper.bit bench_wrapper.ltx bench_wrapper_timing_summary_routed.rpt; do
    test -s "$impl/$file" || { echo "Missing $impl/$file" >&2; exit 1; }
    extras+=("--add-file=$impl/$file")
done
bash Petalinux/scripts/package-jtag.sh
for ext in zip tar.gz; do
    git archive -o "$out/AURA-Hardware-v1.0.0.$ext" HEAD "${hardware[@]}"
    git archive -o "$out/AURA-DDR3L-v1.0.0.$ext" --prefix="$ddr/prebuilt/" "${extras[@]}" --prefix= HEAD "${bench[@]}"
done
git archive -o "$out/AURA-Vivado-v1.0.0.zip" HEAD Vivado/README.md Vivado/{System_Design,Stripped_System_Design} LICENSE
git archive -o "$out/AURA-Stripped-v1.0.0.tar.gz" HEAD Vivado/Stripped_System_Design Petalinux LICENSE
git rev-parse HEAD >"$out/SOURCE_COMMIT"
cd "$out"
sha256sum AURA-{Hardware,Stripped,Linux-JTAG,DDR3L}-v1.0.0.tar.gz AURA-{Hardware,Vivado,DDR3L}-v1.0.0.zip SOURCE_COMMIT >SHA256SUMS
sha256sum -c SHA256SUMS
