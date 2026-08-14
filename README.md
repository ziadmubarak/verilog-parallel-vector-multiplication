# Parallel INT8 Vector Dot-Product Engine on FPGA

A parameterisable 1024-element unsigned INT8 vector dot-product engine implemented in Verilog, verified in simulation, and deployed to a Digilent Nexys A7 (Xilinx Artix-7 `xc7a100tcsg324-1`). Four parallelism factors (P = 4, 8, 16, 32) were synthesised and compared to find the optimal performance-per-CLB configuration. **P = 16 was selected as the final design** — it achieves the highest perf/CLB ratio while still meeting timing closure at 100 MHz.

Coursework project for **ELE205 HDL & Programmable Logic**, University of Sheffield, May 2026.

Author: Ziad Mubarak (Reg No. 240133290)

---

## What this design computes

`y = Σ(a[i] × b[i])` for `i = 0` to `1023`, where `a[i]` and `b[i]` are unsigned 8-bit integers. The result is a 26-bit dot product, with a worst-case value of `1024 × 255 × 255 = 66,585,600` (`0x3F80400`).

## Architecture

The design pipelines three stages under a five-state Moore FSM (IDLE → LOAD → MULTIPLY → ACCUMULATE → LATCH):

- **Multiplier array** — 16 parallel 8×8 shift-and-add multipliers, each producing a 16-bit product over 8 clock cycles
- **Adder tree** — 4-level combinational binary tree that reduces the 16 products to a single 20-bit partial sum in one clock cycle
- **Accumulator** — 26-bit running total across 64 rounds, holding the final result when done

Input vectors are stored in on-chip BRAM (loaded via `$readmemh` at synthesis time), which avoids the 16,384-pin IOB violation that a naive port-based implementation would trigger.

## Bit-width analysis

| Stage | Operation | Worst-case value | Bits required |
|---|---|---|---|
| Multiplier output | 255 × 255 | 65,025 | 16 |
| Adder tree level 1 | 65,025 + 65,025 | 130,050 | 17 |
| Adder tree level 2 | 130,050 + 130,050 | 260,100 | 18 |
| Adder tree level 3 | 260,100 + 260,100 | 520,200 | 19 |
| Adder tree level 4 | 520,200 + 520,200 | 1,040,400 | 20 |
| **Accumulator** | 64 × 1,040,400 | **66,585,600** | **26** |

---

## Headline results

Synthesis in Vivado 2024.1, targeting `xc7a100tcsg324-1` with a 10 ns clock constraint (100 MHz).

| P | Cycles / result | LUTs | FFs | CLB Equivalent | Perf (k DPS) | Perf / CLB | WNS (ns) | Status |
|---|---|---|---|---|---|---|---|---|
| 4 | 2,816 | 201 | 192 | 49.8 | 35.5 | 0.713 | +4.128 | Pass |
| 8 | 1,408 | 419 | 346 | 101.1 | 71.0 | 0.703 | +1.784 | Pass |
| **16** | **704** | **714** | **636** | **174.6** | **142.0** | **0.813** | **+0.766** | **Pass (selected)** |
| 32 | 352 | 1,402 | 1,227 | 341.8 | — | — | −0.796 | Fail |

- Performance = 100 MHz ÷ cycles per result
- CLB Equivalent = LUTs × 0.2 + FFs × 0.05
- P = 32 fails timing closure at 100 MHz (WNS = −0.796 ns, 10 failing endpoints) — a five-level adder tree exceeds the 10 ns clock period
- Doubling P roughly doubles the LUT cost and halves the cycle count; P = 16 hits the sweet spot with the highest perf/CLB of all synthesisable configurations

**Selected design (P = 16)**: 714 LUTs (1.1% of the device), 636 flip-flops (<1%), 1 BRAM (0.5%), 20 bonded IOBs, zero DSP48 blocks. Total power 0.142 W (0.045 W dynamic, 0.097 W static).

Hardware verified on the Nexys A7 with the worst-case all-255s test vector — the LED display correctly renders the 26-bit result of 66,585,600 across two views (SW0 low = low 16 bits, SW0 high = high 10 bits).

---

## Repository structure

```
parallel-vector/
├── README.md
├── report/                    Final PDF report (6 pages + appendix)
├── src/
│   ├── p4/                    P = 4 source (2-level adder tree, 256 rounds)
│   ├── p16/                   P = 16 source (selected design, 4-level tree, 64 rounds)
│   └── p32/                   P = 32 source (5-level tree, 32 rounds - fails timing)
├── testbenches/               Sub-module and top-level testbenches
├── results/
│   ├── p4/                    Utilisation, timing, and power screenshots
│   ├── p16/
│   └── p32/
├── waveforms/                 Simulation waveforms (top-level + sub-modules)
└── fpga_demo/                 Nexys A7 board photos showing the worst-case dot product
```

Each `src/pXX/` folder contains the full set of files needed to build that configuration in Vivado: `parallel_vector_system_top.v`, `Multiplier_8_by_8.v`, `Adder_Tree.v`, `Accumulator.v`, `vec_a.mem`, `vec_b.mem`, and the Nexys A7 XDC constraints file.

The multiplier module (`Multiplier_8_by_8.v`) is identical across all three configurations — parallelism is controlled at the top level by the number of multiplier instances, not by widening the multiplier itself. Only the top module, adder tree, and accumulator scale with P.

The P = 8 configuration is included in Table 2 as a data point from the sweep but is not shipped as a separate source folder — its numbers came from an intermediate synthesis run during the design exploration phase.

---

## Reproducing the results

**Tools:** Vivado 2024.1 targeting `xc7a100tcsg324-1`, 10 ns clock constraint (100 MHz).

**Simulation:**

1. Create a new Vivado project.
2. Add the four `.v` files from any `src/pXX/` folder as design sources.
3. Add all four testbenches from `testbenches/` as simulation sources.
4. Copy `vec_a.mem` and `vec_b.mem` from the same `src/pXX/` folder into the simulation working directory.
5. Set `tb_final_top` as the simulation top and run behavioural simulation. All five tests should pass.

**Synthesis and implementation:**

1. Add the XDC file from `src/pXX/` as a constraints source.
2. Set `parallel_vector_system_top` as the design top.
3. Run Synthesis → Implementation → Generate Bitstream.
4. For P = 16, the design meets timing at 100 MHz with +0.766 ns WNS.

**FPGA deployment (Nexys A7):**

- **SW4** is the active-low reset — flip up to release
- **SW0** selects the LED display view (down = low 16 bits, up = high 10 bits)
- **BTNC** triggers a new dot-product computation
- With the all-255s `.mem` files loaded: LED 10 alone lights when SW0 is down (`0x0400`); LEDs 3-9 light when SW0 is up (`0x03F8`); combined they represent the full 26-bit result `0x3F80400` = 66,585,600

---

## Key design decisions

- **Shift-and-add multipliers over DSP48 blocks** — chosen for algorithmic visibility rather than raw throughput. Zero DSP usage across all P values confirms multipliers implement entirely in LUT-based logic.
- **BRAM-inferred vector storage** — moving `vec_a` and `vec_b` from top-level ports into internal arrays with `$readmemh` reduced the pin requirement from 16,414 to 20, eliminating the IOB violation without changing the arithmetic datapath.
- **Combinational adder tree using `+` operator** — Vivado maps this to dedicated FPGA carry-chain logic, significantly more area-efficient than manually instantiated full adders.
- **Soft-clear signal on the accumulator** — a one-cycle pulse from the FSM at the start of each new computation prevents residual accumulation between consecutive button presses on hardware.
- **Empirical parallelism ceiling** — the four-point sweep established that P = 32 fails timing closure at 100 MHz, giving a hard empirical upper bound on parallelism rather than an assumed one.

---

## Verification approach

Bottom-up decomposition:

- **Multiplier** — 6 cases including worst-case 255 × 255 = 65,025
- **Adder tree** — 5 cases including worst-case all-max inputs (16 × 65,025 = 1,040,400)
- **Accumulator** — 6 cases including worst-case running total (64 × 1,040,400 = 66,585,600), directly validating the 26-bit width
- **Top-level** — 5 end-to-end tests (all-ones, all-zeros, worst-case max, incrementing pattern, random vectors) — all pass, confirming correct datapath behaviour and FSM control

---

## Documentation

The full report (`report/`) covers:

- Architectural overview and design justification
- Bit-width analysis through the datapath
- FSM specification
- Sub-module and top-level verification
- Full synthesis, implementation, timing, and power results for P = 16
- Four-point efficiency sweep (P = 4, 8, 16, 32) and P = 16 selection argument
- FPGA hardware demonstration
- **Appendix A**: audit of supplied HDL files with reasoning for each disposition
- **Appendix B**: detailed testbench outputs and sub-module waveforms
- **Appendix C**: full Vivado utilisation, timing, and power reports for P = 4, P = 8, and P = 32

---

## Author

Ziad Mubarak — 2nd Year Electronic and Electrical Engineering, University of Sheffield.
Reg No. 240133290
