# ALU32 Filler Cell Insertion

read_liberty lib/NangateOpenCellLibrary_typical.lib

read_db physical_design/alu32_routed.odb

puts "===== FILLER INSERTION STARTED ====="

filler_placement {
    FILLCELL_X32
    FILLCELL_X16
    FILLCELL_X8
    FILLCELL_X4
    FILLCELL_X1
}

global_connect

check_placement -verbose

check_power_grid -net VDD
check_power_grid -net VSS

if {[design_is_routed]} {
    puts "ALL REQUIRED NETS ROUTED"
} else {
    error "UNROUTED NETS FOUND"
}

write_db physical_design/alu32_filled.odb
write_def physical_design/alu32_filled.def

puts "===== FILLER INSERTION COMPLETED ====="
