# Timing experiment · post-route hold closure

A clean synthesis with Yosys 0.66 and OpenROAD 26Q4 changed the mapped netlist and placement. Both experiments used the same RTL, a 10 ns clock, 50 ps hold uncertainty, the same I/O constraints and four OpenROAD threads. Both used the corrected filler list.

| Extracted result | [Baseline](../reference/rebuild/baseline/final_ppa.log) | [Repaired](../reference/rebuild/margin25ps/final_ppa.log) |
|---|---:|---:|
| Hold repair target | 0 ps | 25 ps |
| Buffer insertion limit | 40% | 65% |
| Hold buffers inserted | 409 | 535 |
| Worst hold slack | −8.1 ps | +27.1 ps |
| Worst setup slack | +7.1274 ns | +7.1150 ns |
| Design area | 1,979 µm² | 2,079 µm² |
| Estimated vectorless power | 222 µW | 228 µW |
| DRC markers | 0 | 0 |

The first run met hold at placement but failed after extraction. Raising the repair margin and buffer budget gained 35.2 ps of post-route hold slack at a cost of 100 µm² and about 6 µW of estimated power. Setup slack decreased by 12.4 ps. These are two runs of the new flow. The original student implementation has separate evidence in the parent reference folder.

Run the repaired setting with `bash flow.sh`. For the baseline, use a separate copy of the project and replace scripts/post_cts.tcl with docs/post_cts_original.tcl. The baseline is expected to exit with a failed timing check. Review the logs inside the printed build directory. [Repaired GDS](../reference/rebuild/margin25ps/alu32_rebuild.gds)

## Portfolio bullet

Implemented an eight-operation 32-bit ALU from Verilog to routed GDSII on Nangate45. Resolved 217 reported geometry violations and evaluated the area and power cost of post-CTS hold repair at 100 MHz.
