# =========================================
# ALU32 Detailed Placement and Legalization
# Technology: Nangate45
# =========================================

# Load timing library
read_liberty lib/NangateOpenCellLibrary_typical.lib

# Load global placement database
read_db physical_design/alu32_global.odb

# Load timing constraints
read_sdc constraints/alu32.sdc

# Set wire RC estimation layer
set_wire_rc -layer metal3

# Report initial design area
report_design_area

# Perform detailed placement
detailed_placement

# Optimize cell orientations
optimize_mirroring

# Verify placement legality
check_placement -verbose

# Estimate placement parasitics
estimate_parasitics -placement

# Setup timing report
report_checks -path_delay max

# Hold timing report
report_checks -path_delay min

# Timing metrics
report_wns
report_tns

# Final design area
report_design_area

# Save detailed placement
write_def physical_design/alu32_detailed.def

write_db physical_design/alu32_detailed.odb

puts "DETAILED PLACEMENT COMPLETED"