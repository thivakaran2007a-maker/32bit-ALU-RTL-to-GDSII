# ALU32 · Registered 32-bit ALU from RTL to GDSII

A 100 MHz educational ASIC implementation on Nangate45. The design accepts an operation every cycle and registers the result one cycle after sampling its inputs.

[One-page PPA report](docs/ALU32_PPA.pdf) · [Flow diagram](docs/flow.md) · [Interview notes](docs/interview.md) · [Routed layout](reference/gds/alu32_filled.gds)

<img src="docs/layout.png" width="430" alt="ALU32 routed metal layers M1 through M7 on a square die">

*Reference layout, 74.1 × 74.1 µm. Signal pins are grouped along the bottom edge. The wide horizontal bands are power straps.*

## Reference results

| Metric | Result |
|---|---:|
| Target clock | 100 MHz, 10 ns |
| Setup slack after extraction | +7.4456 ns |
| Hold slack after extraction | +0.0007 ns |
| Logic and buffer area | 1,938 µm² |
| Core utilization before fillers | 48% |
| Vectorless power, original OpenROAD 26Q2 run | 242 µW |
| Vectorless power, OpenROAD 26Q4 DEF replay | 218 µW |
| Instances | 1,424 non-fillers and 1,583 fillers |
| FreePDK45 DRC markers | 0 |
| Sampled connectivity | 103 ports, 0 missing probes, 0 split nets, 0 shorts |

The original results come from the student's Yosys 0.33 and OpenROAD 26Q2 flow, with the X2 filler correction applied. The checked-in layout was regenerated from the uploaded routed checkpoint with OpenROAD 26Q4. The [DEF replay](reference/reports/ppa_replay.log) matches the original area and slack. The power estimates use assumed activity and different tool runs. Their difference does not establish a power saving.

**Verification limits.** Hold passed by only 0.7 ps at the typical corner. Multi-corner timing and transistor-level LVS remain open. This educational library is unsuitable for fabrication.

## Datapath

```mermaid
flowchart LR
  A["A and B, 32 bits each"] --> R["Operand registers"]
  O["Opcode, 3 bits"] --> C["Opcode register"]
  R --> F["Arithmetic, logic and shifts"]
  C --> F
  F --> Q["32-bit result register"]
```

Active-high synchronous reset clears all 99 stored bits. Results wrap to 32 bits. The shift amount is B[4:0].

| Opcode | Function | Opcode | Function |
|---|---|---|---|
| 000 | A + B | 100 | A XOR B |
| 001 | A − B | 101 | Invert A |
| 010 | A AND B | 110 | Logical left shift |
| 011 | A OR B | 111 | Logical right shift |

![Rising-edge samples from the included RTL simulation](docs/wave.svg)

Values are sampled 1 ns after each labeled rising edge. ADD accepts 10 and 5 at 15 ns. Its result appears at 25 ns as SUB enters the pipeline. [Open the first cycles](reference/first_cycles.vcd) in GTKWave or regenerate the full waveform below.

## Run on Ubuntu or WSL

Start in the directory containing this README. Use Bash and Python 3. The RTL check requires Icarus Verilog with SystemVerilog support. GTKWave is optional.

```bash
sudo apt install iverilog python3-venv
bash sim.sh
# Optional, if GTKWave is installed
gtkwave build/alu32.vcd
```

The included [new testbench](tb/tb_alu32.sv) replaces missing testbench sources in the debug archive. It checks reset, back-to-back operations, wraparound, shift boundaries and 10,000 seeded operand pairs. Expect [10,016 cycle checks](reference/reports/rtl.log).

### Check the saved GDS

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
bash verify.sh
```

This step uses the Python KLayout module. Compare the output with the [connectivity log](reference/reports/connectivity.log) and [DRC log](reference/reports/klayout_filled_drc.log). For the desktop viewer, open the saved GDS and marker database together.

```bash
klayout reference/gds/alu32_filled.gds -m reference/reports/alu32_filled_drc.lyrdb
```

### Replay timing or build from RTL

For timing, provide OpenROAD with OpenRCX on PATH. For a full build, also provide Yosys with ABC. The tested rebuild used OpenROAD 26Q4-3723-ge545fa7c8a, Yosys 0.66 and the pinned KLayout module. Keep the virtual environment active.

```bash
bash ppa.sh
bash flow.sh
```

Each physical run prints its new directory under build/. The reference files stay unchanged. The full build runs synthesis through GDS export and fails if DRC, connectivity or final timing fails. Tool versions and automated placement can change the implementation. Inspect the final reports for each run.

## What changed during implementation

- **Hold repair.** The reference started with −0.130 ns hold slack. Inserting 339 hold buffers brought the design within the timing constraints. [Original repair log](reference/reports/post_cts_attempt3.log)
- **Well geometry.** The DRC marker count fell from 217 to one after initial filler placement. Replacing 320 X2 fillers with 640 X1 fillers cleared the final WELL.4 marker without changing the rule deck. [Diagnosis](docs/interview.md)
- **Fresh synthesis.** See the [rebuild comparison](docs/rebuild.md) for the effect of changing the hold repair target on a newly synthesized netlist.
