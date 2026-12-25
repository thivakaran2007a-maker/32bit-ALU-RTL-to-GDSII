# =========================================
# ALU32 Global Routing
# Technology: Nangate45
# =========================================

# Load timing library
read_liberty lib/NangateOpenCellLibrary_typical.lib

# Load optimized post-CTS design
read_db physical_design/alu32_post_cts.odb

# Load timing constraints
read_sdc constraints/alu32.sdc

# Propagate clock
set_propagated_clock [all_clocks]

# Set wire RC
set_wire_rc -signal -layer metal3
set_wire_rc -clock -layer metal5

# Check placement
check_placement -verbose

# Set routing layers
set_routing_layers \
    -signal metal2-metal6 \
    -clock metal4-metal6

# Perform global routing
global_route \
    -guide_file physical_design/alu32.guide \
    -congestion_iterations 50 \
    -congestion_report_file reports/congestion.rpt \
    -verbose

# Estimate parasitics from global routing
estimate_parasitics -global_routing

puts "POST GLOBAL ROUTING TIMING"

# Setup timing
report_checks -path_delay max -digits 4

# Hold timing
report_checks -path_delay min -digits 4

# Timing metrics
report_wns -max
report_wns -min

report_tns -max
report_tns -min

# Report area
report_design_area

# Save global routing database
write_db physical_design/alu32_grt.odb

# Save DEF
write_def physical_design/alu32_grt.def

puts "GLOBAL ROUTING COMPLETED"