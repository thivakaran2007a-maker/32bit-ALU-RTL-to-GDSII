# =========================================
# 32-bit ALU Floorplanning
# Technology: Nangate45
# Utilization: 40%
# =========================================

# Read technology LEF
read_lef lib/NangateOpenCellLibrary.tech.lef

# Read standard-cell LEF
read_lef lib/NangateOpenCellLibrary.macro.mod.lef

# Read Liberty file
read_liberty lib/NangateOpenCellLibrary_typical.lib

# Read synthesized netlist
read_verilog synth/alu32_mapped.v

# Link design
link_design alu32

# Read timing constraints
read_sdc constraints/alu32.sdc

# Initialize floorplan
initialize_floorplan \
    -utilization 40 \
    -aspect_ratio 1.0 \
    -core_space 5 \
    -site FreePDK45_38x28_10R_NP_162NW_34O

# Report design area
report_design_area

# Save floorplan
write_def physical_design/alu32_floorplan.def

# Save OpenROAD database
write_db physical_design/alu32_floorplan.odb

puts "FLOORPLANNING COMPLETED"