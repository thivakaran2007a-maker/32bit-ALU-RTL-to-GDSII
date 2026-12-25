# =========================================
# ALU32 Power Distribution Network
# Nangate45 Technology
# =========================================

# Define global power connections

add_global_connection \
    -net VDD \
    -inst_pattern {.*} \
    -pin_pattern {^VDD$} \
    -power

add_global_connection \
    -net VSS \
    -inst_pattern {.*} \
    -pin_pattern {^VSS$} \
    -ground

# Connect power and ground pins

global_connect

# Define voltage domain

set_voltage_domain \
    -name CORE \
    -power VDD \
    -ground VSS

# Define power grid

define_pdn_grid \
    -name grid \
    -voltage_domains CORE \
    -pins metal7

# Metal 1 power rails

add_pdn_stripe \
    -grid grid \
    -layer metal1 \
    -width 0.17 \
    -pitch 2.4 \
    -offset 0 \
    -followpins

# Metal 4 power straps

add_pdn_stripe \
    -grid grid \
    -layer metal4 \
    -width 0.48 \
    -pitch 56.0 \
    -offset 2

# Metal 7 power straps

add_pdn_stripe \
    -grid grid \
    -layer metal7 \
    -width 1.40 \
    -pitch 30.0 \
    -offset 2

# Connect power layers

add_pdn_connect \
    -grid grid \
    -layers {metal1 metal4}

add_pdn_connect \
    -grid grid \
    -layers {metal4 metal7}

# Generate power network

pdngen

# Save design

write_def physical_design/alu32_pdn.def

write_db physical_design/alu32_pdn.odb

puts "PDN GENERATION COMPLETED"