# ALU32 interview notes

## A 30-second explanation

I implemented a registered 32-bit ALU with eight operations in Verilog and took it through Yosys synthesis and OpenROAD place and route on Nangate45. The 100 MHz reference met setup and hold at the typical corner, although hold had only 0.7 ps of margin. I investigated a mismatch between a filler cell’s abstract width and its GDS boundary. Replacing X2 fillers with pairs of X1 fillers cleared the final well marker under the supplied rule deck.

## Questions to practise

**Why 99 flip-flops?** Two 32-bit operands, a 3-bit opcode and a 32-bit result give 32 + 32 + 3 + 32 = 99 stored bits. The arithmetic and logic network is combinational.

**What happens on consecutive edges?** At 15 ns the input registers capture 10, 5 and ADD. At 25 ns the output register captures 15 while the input registers accept 20, 8 and SUB. At 35 ns the result is 12. Nonblocking assignments preserve this sequencing.

**How do shifts behave?** Only the bottom five bits of B select the amount. Shifting by 32 is equivalent to shifting by zero. The right shift fills with zeros. Arithmetic wraps to 32 bits and there is no carry flag.

**Why can timing fail despite large setup slack?** Setup checks the latest arrival against a later capture edge. Hold checks the earliest arrival near the same edge. A short path from an input to a register can change too soon. A slower clock generally cannot fix this same-edge issue.

**Why pay for extra buffers?** Added delay protects hold, but costs area and can increase switching power and reduce setup slack. Compare the two rebuilds before selecting a margin. The margin controls repair effort and leaves the SDC constraints intact.

**What caused the last WELL.4 marker?** The X2 LEF reserved 380 nm while its supplied GDS boundary spanned 190 nm. The marker occurred near the right end of row 25. The original placed layout had 217 markers, ordinary fill left one, and excluding X2 cleared it. The rule file was unchanged.

**Why can two power reports differ?** Both are vectorless estimates. Tool versions, default activity assumptions and how the implementation is loaded can affect the estimate. Use a representative switching trace, matching corner and identical options before comparing power.

**Does a connectivity pass prove transistor equivalence?** The checker compares placement, standard-cell geometry, and the connected components reached at sampled pin locations with a routed Verilog reference. It uses DEF locations and LEF access rectangles. Transistor extraction, full device comparison, and RTL equivalence are separate checks.

**What remains open?** Additional process, voltage and temperature corners, representative activity analysis, and transistor-level LVS. Nangate45 is an educational platform.
