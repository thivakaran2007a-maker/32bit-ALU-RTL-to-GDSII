# =====================================
# ALU32 Antenna Verification
# =====================================

read_liberty lib/NangateOpenCellLibrary_typical.lib

read_db physical_design/alu32_routed.odb

read_sdc constraints/alu32.sdc

puts "===== ANTENNA CHECK STARTED ====="

check_antennas \
    -report_file reports/antenna.rpt

puts "===== POWER GRID CHECK ====="

check_power_grid -net VDD
check_power_grid -net VSS

puts "===== PLACEMENT CHECK ====="

check_placement -verbose

puts "===== ROUTING CHECK ====="

if {[design_is_routed]} {
    puts "ALL REQUIRED NETS ROUTED"
} else {
    error "UNROUTED NETS FOUND"
}

puts "===== VERIFICATION COMPLETED ====="