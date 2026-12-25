# =========================================
# ALU32 Global Placement
# Technology: Nangate45
# =========================================

# Load timing library
read_liberty lib/NangateOpenCellLibrary_typical.lib

# Load saved PDN database
read_db physical_design/alu32_pdn.odb

# Load timing constraints
read_sdc constraints/alu32.sdc

# Set estimated wire RC layer
set_wire_rc -layer metal3

# Report initial area
report_design_area

# Perform global placement
global_placement -density 0.55

# Estimate wire parasitics
estimate_parasitics -placement

# Generate timing reports
report_checks -path_delay max
report_checks -path_delay min

# Report timing metrics
report_wns
report_tns

# Report area after placement
report_design_area

# Save placement results
write_def physical_design/alu32_global.def

write_db physical_design/alu32_global.odb

puts "GLOBAL PLACEMENT COMPLETED"