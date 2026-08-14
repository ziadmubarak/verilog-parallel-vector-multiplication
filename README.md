# Parallel INT8 Vector Dot-Product Engine on FPGA

A parameterisable 1024-element unsigned INT8 vector dot-product engine implemented in Verilog, verified in simulation, and deployed to a Digilent Nexys A7 (Xilinx Artix-7 `xc7a100tcsg324-1`) FPGA. Three parallelism factors (P = 4, P = 16, P = 32) were synthesised and compared to find the optimal performance-per-CLB trade-off. **P = 16 was selected as the final design** based on empirical evidence from a four-point sweep.

Coursework project for ELE205 HDL & Programmable Logic, University of Sheffield, May 2026.

---

## What this design does

Computes `y = Σ(a[i] × b[i])` for two 1024-element vectors of unsigned 8-bit integers, producing a 26-bit result (worst case: 1024 × 255 × 255 = 66,585,600).

The architecture pipelines three stages:

- **Multiplier array** — P parallel 8×8 shift-and-add multipliers, each completing in 8 clock cycles
- **Adder tree** — combinational binary tree that reduces P products to one partial sum in a single cycle
- **Accumulator** — 26-bit running total across 1024/P rounds

An FSM (IDLE → LOAD → MULTIPLY → ACCUMULATE → LATCH) sequences the datapath. Vectors are stored in inferred on-chip BRAM (loaded via `$readmemh` at synthesis time), which avoids the 16,384-pin IOB violation that a naive port-based implementation would trigger.

---

## Headline results

| P | Cycles / result | LUTs | FFs | CLB Equivalent | Perf (k DPS) | Perf / CLB | WNS (ns) | Status |
|---|---|---|---|---|---|---|---|---|
| 4 | 2,816 | 201 | 192 | 49.8 | 35.5 | 0.713 | +4.128 | Pass |
| **16** | **704** | **714** | **636** | **174.6** | **142.0** | **0.813** | **+0.766** | **Pass (selected)** |
| 32 | 352 | 1,402 | 1,227 | 341.8 | — | — | −0.796 | Fail |

- Performance = 100 MHz ÷ cycles per result
- CLB Equivalent = LUTs × 0.2 + FFs × 0.05
- P = 32 fails timing closure at 100 MHz (WNS = −0.796 ns, 10 failing endpoints)
- P = 16 achieves the highest perf/CLB of all synthesisable configurations

Hardware verified on the Nexys A7 with the worst-case all-255s test vector — the LED display correctly renders the full 26-bit result of 66,585,600 (`0x3F80400`) across two views selectable by SW0.

---

## Repository structure

```
parallel-vector/
├── README.md
├── report/                    Final PDF report (6 pages + appendix)
├── src/
│   ├── p4/                    P = 4 source: top module, multiplier, adder tree, accumulator, .mem files, XDC
│   ├── p16/                   P = 16 source (selected design)
│   └── p32/                   P = 32 source (fails timing — kept for evidence)
├── testbenches/               Sub-module and top-level testbenches (shared across P values)
├── results/
│   ├── p4/                    Utilisation, timing, and power report screenshots
│   ├── p16/
│   └── p32/
├── waveforms/                 Simulation waveforms (top-level + sub-modules)
└── fpga_demo/                 Nexys A7 board photos showing the worst-case dot product result
```

---

## Reproducing the results

**Tools:** Vivado 2024.1 targeting `xc7a100tcsg324-1`, 10 ns clock constraint (100 MHz).

**Simulation only:**

1. Create a new Vivado project.
2. Add all four `.v` files from any `src/pXX/` folder as design sources.
3. Add all four testbenches from `testbenches/` as simulation sources.
4. Copy `vec_a.mem` and `vec_b.mem` from the chosen `src/pXX/` folder into the project's simulation working directory.
5. Set `tb_final_top` as the simulation top and run behavioural simulation. All five tests should pass.

**Synthesis and implementation:**

1. Add the XDC file from `src/pXX/` as a constraints source.
2. Set `parallel_vector_system_top` as the design top.
3. Run Synthesis → Implementation → Generate Bitstream.
4. For P = 16, the design meets timing at 100 MHz with +0.766 ns WNS.

**FPGA deployment (Nexys A7):**

- SW4 is the active-low reset — flip up to release
- SW0 selects the LED display view (down = low 16 bits, up = high 10 bits)
- BTNC triggers a new dot-product computation
- For the all-255s test, LED 10 alone lights with SW0 down (`0x0400`), and LEDs 3–9 light with SW0 up (`0x03F8`), combining to give the full 26-bit result `0x3F80400` = 66,585,600

---

## Key design decisions

- **Shift-and-add multipliers over DSP48 blocks** — chosen for algorithmic visibility over raw speed. Zero DSP usage across all P values confirms the multipliers are implemented entirely in LUT-based logic.
- **BRAM-inferred vector storage** — moving `vec_a` and `vec_b` from top-level ports into internal arrays with `$readmemh` reduced the pin requirement from 16,414 to 20 and eliminated the IOB violation without changing the arithmetic datapath.
- **Combinational adder tree** — Verilog's `+` operator lets Vivado map the tree to dedicated FPGA carry-chain logic, which is significantly more area-efficient than manually instantiated full adders.
- **Soft-clear signal on the accumulator** — a one-cycle pulse from the FSM at the start of each new computation prevents residual accumulation between consecutive button presses on hardware.
- **Empirical parallelism ceiling** — a four-point sweep (P = 4, 8, 16, 32) established that P = 32 fails timing closure at 100 MHz, giving a hard empirical upper bound on parallelism rather than a guessed one.

---

## Documentation

The full report (`report/`) covers:

- Architectural overview and design justification
- Bit-width analysis through the datapath
- FSM specification
- Sub-module and top-level verification
- Full synthesis, implementation, timing, and power results
- Four-point efficiency sweep and P = 16 selection argument
- FPGA hardware demonstration
- Appendix: HDL file audit, detailed testbench outputs, full Vivado reports for P = 4, P = 8, and P = 32

---

## Author

Ziad Mubarak — 2nd Year Electronic and Electrical Engineering, University of Sheffield.
