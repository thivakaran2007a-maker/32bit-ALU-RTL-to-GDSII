#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build
dir=$(mktemp -d "$PWD/build/run-XXXXXX")
echo "$dir"
ln -s "$PWD"/{lib,rtl,constraints,scripts} "$dir/"
cd "$dir"
mkdir reports physical_design synth gds
yosys -s scripts/synth_nangate45.ys >reports/synthesis.log 2>&1
for stage in init global_placement detailed_placement cts post_cts global_routing detailed_routing filler final_ppa; do
  echo "$stage"
  openroad -threads 4 -exit "scripts/$stage.tcl" >"reports/$stage.log" 2>&1 || { tail -15 "reports/$stage.log"; exit 1; }
done
python3 scripts/def2gds_filled.py > reports/export.log
python3 scripts/klayout_drc.py --deck=scripts/FreePDK45_drc.py --in-gds=gds/alu32_filled.gds --report-file=reports/alu32_filled_drc.lyrdb |& tee reports/drc.log
python3 scripts/check_connectivity.py |& tee reports/connectivity.log
grep -E 'slack|Design area|^Total ' reports/final_ppa.log
grep -Eq 'Total violations: 0[[:space:]]*$' reports/drc.log
grep -q "slack (MET)" reports/final_ppa.log
! grep -q VIOLATED reports/final_ppa.log
