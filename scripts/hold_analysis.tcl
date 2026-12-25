# Load timing library
read_liberty lib/NangateOpenCellLibrary_typical.lib

# Load original CTS checkpoint
read_db physical_design/alu32_cts.odb

# Load constraints
read_sdc constraints/alu32.sdc

# Set wire RC
set_wire_rc -signal -layer metal3
set_wire_rc -clock -layer metal5

# Propagate clock
set_propagated_clock [all_clocks]

# Estimate parasitics
estimate_parasitics -placement

# Reset paths
puts "===== RESET PATHS ====="

report_checks \
    -from [get_ports rst] \
    -path_delay min \
    -group_path_count 5

# Operand and opcode input paths
puts "===== DATA INPUT PATHS ====="

report_checks \
    -from [get_ports {a[*] b[*] opcode[*]}] \
    -path_delay min \
    -group_path_count 5

# Internal register paths
puts "===== REGISTER PATHS ====="

report_checks \
    -from [all_registers] \
    -to [all_registers] \
    -path_delay min \
    -group_path_count 5

# Output paths
puts "===== OUTPUT PATHS ====="

report_checks \
    -to [all_outputs] \
    -path_delay min \
    -group_path_count 5

# Overall timing summary
puts "===== TIMING SUMMARY ====="

report_wns -min
report_tns -min

puts "HOLD ANALYSIS COMPLETED"