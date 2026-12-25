# ALU32 Post-Route Power Analysis

read_liberty lib/NangateOpenCellLibrary_typical.lib

read_db physical_design/alu32_routed.odb

read_sdc constraints/alu32.sdc

set_propagated_clock [all_clocks]

read_spef physical_design/alu32.spef

puts "===== PARASITIC COVERAGE ====="

report_parasitic_annotation -report_unannotated

puts "===== POWER ANALYSIS ====="

report_power

puts "===== DESIGN AREA ====="

report_design_area

puts "===== SETUP TIMING ====="

report_checks -path_delay max -digits 4

puts "===== HOLD TIMING ====="

report_checks -path_delay min -digits 4

puts "===== TIMING SUMMARY ====="

report_wns -max
report_wns -min
report_tns -max
report_tns -min

puts "POWER ANALYSIS COMPLETED"