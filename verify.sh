#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build
dir=$(mktemp -d "$PWD/build/check-XXXXXX")
echo "Check directory $dir"
ln -s "$PWD"/{lib,scripts,reference/gds,reference/physical_design,reference/synth} "$dir/"
cd "$dir"
python3 scripts/check_connectivity.py |& tee connectivity.log
python3 scripts/klayout_drc.py --deck=scripts/FreePDK45_drc.py --in-gds=gds/alu32_filled.gds --report-file=checked.lyrdb |& tee drc.log
grep -Eq 'Total violations: 0[[:space:]]*$' drc.log
