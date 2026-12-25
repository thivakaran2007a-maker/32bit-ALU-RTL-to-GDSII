# Implementation and verification

```mermaid
flowchart TD
  A[Verilog RTL] --> B[Icarus simulation]
  A --> C[Yosys synthesis]
  L[Nangate45 Liberty] --> C
  C --> D[Floorplan and pin placement]
  E[LEF and SDC] --> D
  D --> F[Power grid and placement]
  F --> G[Clock tree and hold repair]
  G --> H[Global and detailed routing]
  H --> I[Filler placement]
  I --> J[RC extraction and timing]
  I --> K[DEF to GDSII]
  M[Cell GDS library] --> K
  K --> N[FreePDK45 DRC]
  K --> O[Sampled connectivity]
  H -->|Routed Verilog| O
```

## Files to inspect

- `scripts/init.tcl` loads the floorplan and reconstructs the interactive track and I/O commands before power planning. Rebuilds place pins automatically.
- `scripts/post_cts.tcl` repairs short paths and legalizes the new buffers. The original settings are preserved in `docs/post_cts_original.tcl`.
- `scripts/filler.tcl` deliberately omits FILLCELL_X2. Both larger fillers and X1 remain available.
- `scripts/def2gds_filled.py` substitutes library GDS geometry for LEF abstracts. A reader warning about 2,000 DEF units per micron versus 10,000 GDS units per micron is expected. One DEF unit maps to five GDS units.
- `scripts/check_connectivity.py` assumes this ALU, 103 physical ports, single-height N/FS cells, and the supplied layer mapping. This is a project-specific check.
- `reference/reports/extracted_timing.log` lists 32 unused QN outputs and seven unloaded clock-load inverter outputs without SPEF annotations. These were traced to single-pin nets and unconnected outputs in the reference.

## Dependencies and provenance

The project includes the Nangate45 platform inputs from [OpenROAD Flow Scripts](https://github.com/The-OpenROAD-Project/OpenROAD-flow-scripts/tree/master/flow/platforms/nangate45). See [platform notes](../lib/README.md) and [license](../lib/LICENSE). The Python runner comes from [ORFS flow/util](https://github.com/The-OpenROAD-Project/OpenROAD-flow-scripts/tree/master/flow/util). The supplied FreePDK45 Python deck retains its GPLv3 notice. See [GPLv3](GPL-3.txt). No license for the student's own work is selected here.
