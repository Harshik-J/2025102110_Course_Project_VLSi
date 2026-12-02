`timescale 1ns/1ps

module cla4(input [3:0] a,b, input cin, output [3:0] sum, output cout);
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

module cla4_registered(input clk,input [3:0] a,b,input cin,
                       output reg [3:0] sum,output reg cout);
  reg [3:0] a_q,b_q;
  reg cin_q;
  wire [3:0] sum_comb;
  wire cout_comb;
  cla4 core(a_q,b_q,cin_q,sum_comb,cout_comb);
  always @(posedge clk) begin
    a_q<=a; b_q<=b; cin_q<=cin;
    sum<=sum_comb; cout<=cout_comb;
  end
endmodule
