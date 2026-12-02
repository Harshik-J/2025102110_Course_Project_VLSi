`timescale 1ns/1ps
module tb_simd8_registered;
 reg clk=0;always #1.1 clk=~clk;
 reg [7:0] a=0,b=0;reg cin=0,simd_mode=0;
 wire [7:0] sum;wire cout,carry_lo;reg [9:0] pending;
 reg [4:0] lo,hi;reg [8:0] total;reg [17:0] word;reg [31:0] lfsr=32'h20251021;
 integer i,checked;
 simd8_registered dut(clk,a,b,cin,simd_mode,sum,cout,carry_lo);
 initial begin
  checked=0;
  for(i=0;i<263168;i=i+1) begin
   @(negedge clk);
   if(i<262144) word=i;
   else begin lfsr={lfsr[30:0],lfsr[31]^lfsr[21]^lfsr[1]^lfsr[0]};word=lfsr[17:0];end
   cin=word[0];a=word[8:1];b=word[16:9];
   @(posedge clk);#0.001;
   if(i>0) begin
    if({cout,carry_lo,sum}!==pending) $fatal(1,"Registered mismatch transaction=%0d",i-1);
    checked=checked+1;
   end
   lo={1'b0,a[3:0]}+{1'b0,b[3:0]}+cin;
   hi={1'b0,a[7:4]}+{1'b0,b[7:4]};total={1'b0,a}+{1'b0,b}+cin;
   pending=word[17] ? {hi[4],lo[4],hi[3:0],lo[3:0]} : {total[8],lo[4],total[7:0]};

   #0.149;simd_mode=word[17];
  end
  @(posedge clk);#0.001;
  if({cout,carry_lo,sum}!==pending) $fatal(1,"Final registered mismatch");
  checked=checked+1;
  $display("PASS: %0d registered transactions, one-cycle latency; exhaustive states plus 1024 LFSR transitions.",checked);$finish;
 end
endmodule
