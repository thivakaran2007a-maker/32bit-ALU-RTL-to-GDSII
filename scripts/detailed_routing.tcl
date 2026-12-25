# =========================================
# ALU32 Detailed Routing
# Technology: Nangate45
# =========================================

# Load timing library
read_liberty lib/NangateOpenCellLibrary_typical.lib

# Load global routing database
read_db physical_design/alu32_grt.odb

# Load timing constraints
read_sdc constraints/alu32.sdc

# Propagate clock
set_propagated_clock [all_clocks]

# Set routing layers
set_routing_layers \
    -signal metal2-metal6 \
    -clock metal4-metal6

# Check placement legality
check_placement -verbose

puts "STARTING DETAILED ROUTING"

# Perform detailed routing
detailed_route \
    -output_drc reports/detailed_route_drc.rpt \
    -output_maze reports/maze.log \
    -output_guide_coverage reports/guide_coverage.csv \
    -verbose 1

# Check routing connectivity
puts "ROUTING CONNECTIVITY CHECK"

if {[design_is_routed]} {
    puts "ALL REQUIRED NETS ROUTED"
} else {
    puts "WARNING: UNROUTED NETS DETECTED"
}

# Report design area
report_design_area

# Save routed database
write_db physical_design/alu32_routed.odb

# Save routed DEF
write_def physical_design/alu32_routed.def

# Save routed Verilog netlist
write_verilog synth/alu32_routed.v

puts "DETAILED ROUTING RUN COMPLETED"