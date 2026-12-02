`timescale 1ns/1ps

module simd8(input [7:0] a,b, input cin,simd_mode,
             output [7:0] sum, output cout,carry_lo);
  wire upper_cin=carry_lo & ~simd_mode;
  simd_cla4_core low_core(a[3:0],b[3:0],cin,sum[3:0],carry_lo);
  simd_cla4_core high_core(a[7:4],b[7:4],upper_cin,sum[7:4],cout);
endmodule

module baseline8(input [7:0] a,b,input cin,
                 output [7:0] sum,output cout,carry_lo);
  simd_cla4_core low_core(a[3:0],b[3:0],cin,sum[3:0],carry_lo);
  simd_cla4_core high_core(a[7:4],b[7:4],carry_lo,sum[7:4],cout);
endmodule

module simd8_registered(input clk,input [7:0] a,b,input cin,simd_mode,
                        output reg [7:0] sum,output reg cout,carry_lo);
  reg [7:0] a_q,b_q;
  reg cin_q;
  wire [7:0] sum_comb;
  wire cout_comb,carry_lo_comb;
  simd8 datapath(a_q,b_q,cin_q,simd_mode,sum_comb,cout_comb,carry_lo_comb);
  always @(posedge clk) begin
    a_q<=a; b_q<=b; cin_q<=cin;
    sum<=sum_comb; cout<=cout_comb; carry_lo<=carry_lo_comb;
  end
endmodule

module simd_cla4_core(input [3:0] a,b,input cin,
                     output [3:0] sum,output cout);
  wire [3:0] p=a^b, g=a&b;
  wire [4:0] c;
  assign c[0]=cin;
  assign c[1]=g[0] | (p[0]&cin);
  assign c[2]=g[1] | (p[1]&g[0]) | (p[1]&p[0]&cin);
  assign c[3]=g[2] | (p[2]&g[1]) | (p[2]&p[1]&g[0]) | (p[2]&p[1]&p[0]&cin);
  assign c[4]=g[3] | (p[3]&g[2]) | (p[3]&p[2]&g[1]) | (p[3]&p[2]&p[1]&g[0]) | (p[3]&p[2]&p[1]&p[0]&cin);
  assign sum=p^c[3:0];
  assign cout=c[4];
endmodule
