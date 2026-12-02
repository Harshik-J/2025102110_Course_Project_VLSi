`timescale 1ns/1ps
module tb_waveform;
 reg clk=0; always #1.1 clk=~clk;
 reg [7:0] a=0,b=0; reg cin=0,simd_mode=0;
 wire [7:0] sum,qsum; wire cout,carry_lo,qcout,qcarry;
 simd8 dut(a,b,cin,simd_mode,sum,cout,carry_lo);
 simd8_registered registered_dut(clk,a,b,cin,simd_mode,qsum,qcout,qcarry);
 reg valid=0;
 reg [7:0] previous_a,previous_b;
 reg previous_cin;
 reg [4:0] expected_lo,expected_hi;
 reg [8:0] expected_total;
 reg [9:0] expected_q;
 integer registered_checked=0;
 always @(posedge clk) begin

   expected_lo={1'b0,previous_a[3:0]}+{1'b0,previous_b[3:0]}+previous_cin;
   expected_hi={1'b0,previous_a[7:4]}+{1'b0,previous_b[7:4]};
   expected_total={1'b0,previous_a}+{1'b0,previous_b}+previous_cin;
   expected_q=simd_mode ? {expected_hi[4],expected_lo[4],expected_hi[3:0],expected_lo[3:0]}
                        : {expected_total[8],expected_lo[4],expected_total[7:0]};
   previous_a=a;previous_b=b;previous_cin=cin;
   #0.001;
   if(valid) begin
     if({qcout,qcarry,qsum}!==expected_q)
       $fatal(1,"SIMD waveform registered-output mismatch");
     registered_checked=registered_checked+1;
   end
   valid=1;
 end
 task apply(input [7:0] av,bv,input cv,mv);
 begin
  @(negedge clk); a=av;b=bv;cin=cv;
  @(posedge clk); #0.15;simd_mode=mv;
  #0.1;
  if (!mv && {cout,sum} !== ({1'b0,av}+{1'b0,bv}+cv)) $fatal(1,"mode0");
  if (mv && ({carry_lo,sum[3:0]} !== ({1'b0,av[3:0]}+{1'b0,bv[3:0]}+cv) || {cout,sum[7:4]} !== ({1'b0,av[7:4]}+{1'b0,bv[7:4]}))) $fatal(1,"mode1");
 end endtask
 initial begin
  $dumpfile("simd_waveform.vcd");$dumpvars(0,tb_waveform);
  apply(8'hff,0,0,0);apply(8'hff,0,1,0);apply(8'hff,0,0,0);
  apply(8'hff,0,1,1);apply(8'hff,0,0,1);
  apply(8'h8f,8'h71,0,1);apply(8'hff,8'h01,0,0);
  apply(8'h55,8'haa,1,0);apply(0,0,0,0);
  repeat(2) @(posedge clk);#0.5;$display("Waveform checks PASS");$finish;
 end
endmodule
