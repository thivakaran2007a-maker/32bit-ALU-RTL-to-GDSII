#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build
dir=$(mktemp -d "$PWD/build/ppa-XXXXXX")
echo "$dir"
ln -s "$PWD"/{lib,scripts,constraints} "$dir/"
mkdir "$dir/physical_design"
cp reference/physical_design/alu32_filled.def "$dir/physical_design/"
cd "$dir"
openroad -threads 4 -exit scripts/reference_ppa.tcl |& tee ppa.log
grep -q 'slack (MET)' ppa.log
! grep -q VIOLATED ppa.log
