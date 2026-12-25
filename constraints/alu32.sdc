# ==========================================
# 32-bit ALU Timing Constraints
# Target Frequency: 100 MHz
# ==========================================

# 1. Create clock
create_clock -name clk -period 10.0 [get_ports clk]

# 2. Setup uncertainty
set_clock_uncertainty -setup 0.2 [get_clocks clk]

# 3. Hold uncertainty
set_clock_uncertainty -hold 0.05 [get_clocks clk]

# 4. Select data inputs and synchronous reset
set data_inputs [get_ports {a[*] b[*] opcode[*] rst}]

# 5. Input delays
set_input_delay -clock clk -max 2.0 $data_inputs
set_input_delay -clock clk -min 0.0 $data_inputs

# 6. Output delays
set_output_delay -clock clk -max 2.0 [all_outputs]
set_output_delay -clock clk -min 0.0 [all_outputs]