* Include the shared reusable CLA, DFF and carry-gate definitions.
.include "cla4_dff_carry_gate_library.inc"
* Run from this folder: ngspice -b simd8_registered_schematic.inc
* Two identical CLA4 definitions; the lower raw carry is not registered in the inter-core path.
Xra0 D_a0 a0 clk vdd 0 DFF_AB
Xra1 D_a1 a1 clk vdd 0 DFF_AB
Xra2 D_a2 a2 clk vdd 0 DFF_AB
Xra3 D_a3 a3 clk vdd 0 DFF_AB
Xra4 D_a4 a4 clk vdd 0 DFF_AB
Xra5 D_a5 a5 clk vdd 0 DFF_AB
Xra6 D_a6 a6 clk vdd 0 DFF_AB
Xra7 D_a7 a7 clk vdd 0 DFF_AB
Xrb0 D_b0 b0 clk vdd 0 DFF_AB
Xrb1 D_b1 b1 clk vdd 0 DFF_AB
Xrb2 D_b2 b2 clk vdd 0 DFF_AB
Xrb3 D_b3 b3 clk vdd 0 DFF_AB
Xrb4 D_b4 b4 clk vdd 0 DFF_AB
Xrb5 D_b5 b5 clk vdd 0 DFF_AB
Xrb6 D_b6 b6 clk vdd 0 DFF_AB
Xrb7 D_b7 b7 clk vdd 0 DFF_AB
Xrc0 D_c0 c0 clk vdd 0 DFF_CIN
Xlo a0 a1 a2 a3 b0 b1 b2 b3 c0 phi vdd s0 s1 s2 s3 c4_raw 0 CLA4
Xhi a4 a5 a6 a7 b4 b5 b6 b7 cin_hi phi vdd s4 s5 s6 s7 c8_raw 0 CLA4
Xgate c4_raw mode cin_hi vdd 0 CARRY_GATE
Xos0 s0 Q_s0 clk vdd 0 DFF_OUT_LOAD
Xos1 s1 Q_s1 clk vdd 0 DFF_OUT_LOAD
Xos2 s2 Q_s2 clk vdd 0 DFF_OUT_LOAD
Xos3 s3 Q_s3 clk vdd 0 DFF_OUT_LOAD
Xos4 s4 Q_s4 clk vdd 0 DFF_OUT_LOAD
Xos5 s5 Q_s5 clk vdd 0 DFF_OUT_LOAD
Xos6 s6 Q_s6 clk vdd 0 DFF_OUT_LOAD
Xos7 s7 Q_s7 clk vdd 0 DFF_OUT_LOAD
Xoc4 c4_raw Q_c4 clk vdd 0 DFF_OUT_LOAD
Xoc8 c8_raw Q_c8 clk vdd 0 DFF_OUT_LOAD