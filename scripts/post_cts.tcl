# Load libraries and design
read_liberty lib/NangateOpenCellLibrary_typical.lib
read_db physical_design/alu32_cts.odb
read_sdc constraints/alu32.sdc

# Set wire RC
set_wire_rc -signal -layer metal3
set_wire_rc -clock -layer metal5

# Propagate clock
set_propagated_clock [all_clocks]

# Estimate parasitics
estimate_parasitics -placement

puts "BEFORE TIMING REPAIR"

report_checks -path_delay max
report_checks -path_delay min
report_wns -max
report_wns -min
report_tns -max
report_tns -min

# Repair hold violations
repair_timing -hold \
    -hold_margin 0.025 \
    -max_buffer_percent 65
# Connect inserted buffers
global_connect

# Legalize placement
detailed_placement
check_placement -verbose

# Update parasitics
estimate_parasitics -placement

puts "AFTER TIMING REPAIR"

report_checks -path_delay max
report_checks -path_delay min
report_wns -max
report_wns -min
report_tns -max
report_tns -min

report_clock_skew
report_design_area

# Save optimized design
write_db physical_design/alu32_post_cts.odb
write_def physical_design/alu32_post_cts.def

puts "POST CTS OPTIMIZATION COMPLETED"