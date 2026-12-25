# ==========================================
# ALU32 - Parasitic Extraction
# Technology: Nangate45
# ==========================================

# Load timing library
read_liberty lib/NangateOpenCellLibrary_typical.lib

# Load detailed routed design
read_lef lib/NangateOpenCellLibrary.tech.lef
read_lef lib/NangateOpenCellLibrary.macro.mod.lef
read_def physical_design/alu32_filled.def

# Load timing constraints
read_sdc constraints/alu32.sdc

# Enable propagated clocks
set_propagated_clock [all_clocks]

# Verify routing
if {![design_is_routed]} {
    error "Design contains unrouted nets"
}

puts "STARTING PARASITIC EXTRACTION"

# Define extraction corner
define_process_corner -ext_model_index 0 X

# Extract resistance and capacitance
extract_parasitics \
    -ext_model_file lib/rcx_patterns.rules

# Generate SPEF file
write_spef physical_design/alu32.spef

# Load extracted parasitics for timing analysis
read_spef physical_design/alu32.spef

puts "PARASITIC EXTRACTION COMPLETED"

# ==========================================
# Post-routing timing analysis
# ==========================================

puts "===== SETUP TIMING ====="

report_checks -path_delay max -digits 4

puts "===== HOLD TIMING ====="

report_checks -path_delay min -digits 4

puts "===== TIMING SUMMARY ====="

report_wns -max
report_wns -min

report_tns -max
report_tns -min

report_power
report_clock_skew
check_power_grid -net VDD
check_power_grid -net VSS
# Report design area
report_design_area

puts "POST ROUTE TIMING ANALYSIS COMPLETED"