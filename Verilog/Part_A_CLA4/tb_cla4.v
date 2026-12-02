`timescale 1ns/1ps
module tb_cla4;
 reg [3:0] a,b; reg cin; wire [3:0] sum;wire cout;
 reg [4:0] expected;integer i;
 cla4 dut(a,b,cin,sum,cout);
 initial begin
  for(i=0;i<512;i=i+1) begin
   {cin,b,a}=i; expected={1'b0,a}+{1'b0,b}+cin; #1;
   if({cout,sum}!==expected) $fatal(1,"CLA4 mismatch word=%0d",i);
  end
  $display("PASS: CLA4 512/512 exhaustive input states.");$finish;
 end
endmodule
