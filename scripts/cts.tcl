# =========================================
# ALU32 Clock Tree Synthesis
# Technology: Nangate45
# Frequency: 100 MHz
# =========================================

# Load timing library
read_liberty lib/NangateOpenCellLibrary_typical.lib

# Load detailed placement
read_db physical_design/alu32_detailed.odb

# Read timing constraints
read_sdc constraints/alu32.sdc

# Set wire resistance and capacitance
set_wire_rc -signal -layer metal3
set_wire_rc -clock -layer metal5

# Estimate initial parasitics
estimate_parasitics -placement

# Perform clock tree synthesis
clock_tree_synthesis \
    -root_buf CLKBUF_X3 \
    -buf_list {CLKBUF_X1 CLKBUF_X2 CLKBUF_X3} \
    -sink_clustering_enable

# Connect newly inserted cell power pins
global_connect

# Legalize inserted clock buffers
detailed_placement

# Check placement
check_placement -verbose

# Enable propagated clock analysis
set_propagated_clock [all_clocks]

# Update parasitic estimates
estimate_parasitics -placement

# Report clock tree statistics
report_cts

# Report clock skew
report_clock_skew

# Setup timing
report_checks -path_delay max

# Hold timing
report_checks -path_delay min

# Timing metrics
report_wns
report_tns

# Report updated area
report_design_area

# Save CTS results
write_def physical_design/alu32_cts.def

write_db physical_design/alu32_cts.odb

puts "CLOCK TREE SYNTHESIS COMPLETED"