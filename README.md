# Registered CLA and SIMD Adder

VLSI Design course project — Harshik Jain, 2025102110, IIIT Hyderabad.

The project implements a registered 4-bit carry lookahead adder and an 8-bit adder that switches between connected 8-bit addition and two independent 4-bit lanes. The transistor design uses 180 nm models at 1.8 V, transmission-gate master–slave flip-flops and domino carry logic.

[Open the project report](Report/Harshik%20Jain%202025102110.pdf)

## Files

| Folder | Contents |
| --- | --- |
| `Report/` | Final project report, including measurements and hardware evidence. |
| `NGSPICE/Models/` | Supplied transistor model file used by the simulation decks. |
| `NGSPICE/Part_A_CLA4/Blocks/` | Schematic and extracted simulations for each P/G, carry, sum and DFF variant. |
| `NGSPICE/Part_A_CLA4/Full_Circuit/` | Complete registered CLA simulations at the common reference period and tested operating limits. |
| `NGSPICE/Part_A_CLA4/Timing_and_Power/` | Critical-path, clock-boundary and power experiments. |
| `NGSPICE/Part_B_SIMD8/` | Carry-gate, baseline 8-bit and SIMD functional, delay and power experiments. |
| `Magic/` | Own block and complete-circuit layouts and supplied technology files. |
| `Magic/Extracted_Netlists/` | Block capacitance netlists and complete RC netlists associated with report simulations. |
| `Verilog/Part_A_CLA4/` | CLA RTL, verification and waveform benches, prepared board wrapper, constraints and waveform views. |
| `Verilog/Part_B_SIMD8/` | Corresponding SIMD files. |
| `fig/` | Figures used in the report: native simulation captures, diagrams and hardware photographs. |

## Tools

NGSPICE, Magic, Icarus Verilog (`iverilog` and `vvp`), and GTKWave are used for local simulation and viewing. Vivado is needed for FPGA synthesis and implementation. The prepared board interface targets `xc7s50csga324-1`.

## Run SPICE

Run a `.cir` file from its own directory, keeping the folder structure unchanged so relative model/library includes resolve:

```bash
cd NGSPICE/Part_A_CLA4/Blocks
ngspice -b pg0_schematic.cir
```

A complete CLA example:

```bash
cd NGSPICE/Part_A_CLA4/Full_Circuit
ngspice -b cla4_registered_schematic_T1.295ns_directed.cir
```

Each deck contains its stimulus, supply, loads and transient analysis. It writes a `.raw` waveform in the same directory. To view that result, start NGSPICE in that directory and enter:

```text
load cla4_registered_schematic_T1.295ns_directed.raw
plot v(clk) v(phi)
plot v(s0) v(Q_s0)
```

The directed schematic/RC pair uses the same 1.295 ns reference period. The `fmax_functional` pair uses the respective tested schematic and extracted periods. A fixed-period functional deck does not itself search for maximum frequency. Some decks save waveforms rather than automatically printing a correctness result. `.inc` and `.spice` circuit definitions and the transistor models are dependencies, not standalone experiments. Full extracted runs can take considerable time.

## Run Verilog

From `Verilog/Part_A_CLA4/`:

```bash
iverilog -g2012 -s tb_cla4 -o /tmp/cla4_comb cla4.v tb_cla4.v
vvp /tmp/cla4_comb
iverilog -g2012 -s tb_cla4_registered -o /tmp/cla4_reg cla4.v tb_cla4_registered.v
vvp /tmp/cla4_reg
iverilog -g2012 -s tb_cla4_waveform -o /tmp/cla4_wave cla4.v tb_cla4_waveform.v
vvp /tmp/cla4_wave
gtkwave cla4_waveform.vcd cla4_waveform.gtkw
```

From `Verilog/Part_B_SIMD8/`:

```bash
iverilog -g2012 -s tb_simd8 -o /tmp/simd_comb simd8.v tb_simd8.v
vvp /tmp/simd_comb
iverilog -g2012 -s tb_simd8_registered -o /tmp/simd_reg simd8.v tb_simd8_registered.v
vvp /tmp/simd_reg
iverilog -g2012 -s tb_waveform -o /tmp/simd_wave simd8.v tb_waveform.v
vvp /tmp/simd_wave
gtkwave simd_waveform.vcd simd_waveform.gtkw
```

Prepared board-interface tests, from the corresponding part directory:

```bash
iverilog -g2012 -s tb_boolean_cla4 -o /tmp/cla4_board cla4.v cla4_fpga_top.v tb_boolean_cla4.v
vvp /tmp/cla4_board
```

```bash
iverilog -g2012 -s tb_boolean_simd8 -o /tmp/simd_board simd8.v simd8_fpga_top.v tb_boolean_simd8.v
vvp /tmp/simd_board
```

To build for the board, add the relevant RTL and `*_fpga_top.v` to a Vivado project for the stated device, select that wrapper as the top, and add the matching `.xdc`. These manual board wrappers are preparation sources; the exact oscilloscope-build sources and bitstreams are not included.

## Open layouts

From `Magic/`, load the original technology file and a layout:

```bash
magic -T SCN6M_DEEP.09.tech27 part1_registered.mag
```

`scmos_rc_compatible.tech` is the compatibility copy used for the extraction workflow. Preserve the child `.mag` files when opening hierarchical layouts.

## Verification status and limitations

All eight delivered Verilog benches passed the latest local check. All 20 Magic layouts passed the recent DRC check. All 54 SPICE decks completed shortened startup checks; 18 original-duration runs completed in the initial timed check. The remaining 36 are undergoing full-length reruns. That rerun is not yet complete, and successful simulation execution alone is not an exhaustive correctness certificate.

The report retains these limitations: negative FPGA setup slack, incomplete source provenance for the separate oscilloscope build, and a baseline carry pulse above the declared low-voltage guard despite correct sampled arithmetic. FPGA board observations are not presented as 100 MHz timing closure. The stated CMOS limits are tested nominal fixed-phase operating points, not PVT signoff.

## Reference illustrations

The six basic-gate stick illustrations in the report are reproduced with credit from Divyam Kabra's supplied reference project report, page 4, Figure 11. The project uses its own transistor design, layouts and numerical results; its TG flip-flops differ from the reference TSPC design. Supplied technology and transistor model files are retained as project dependencies.
