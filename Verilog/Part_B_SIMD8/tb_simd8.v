`timescale 1ns/1ps
module tb_simd8;
 reg [7:0] a,b;reg cin,simd_mode;wire [7:0] sum,base_sum;wire cout,carry_lo,base_cout,base_lo;
 reg [9:0] expected;reg [4:0] lo,hi;reg [8:0] total;reg [4:0] previous_upper;
 integer i,independence;
 simd8 dut(a,b,cin,simd_mode,sum,cout,carry_lo);
 baseline8 direct(a,b,cin,base_sum,base_cout,base_lo);
 initial begin
  independence=0;
  for(i=0;i<262144;i=i+1) begin

   cin=i[0];a=i[8:1];b=i[16:9];simd_mode=i[17];
   lo={1'b0,a[3:0]}+{1'b0,b[3:0]}+cin;
   hi={1'b0,a[7:4]}+{1'b0,b[7:4]};
   total={1'b0,a}+{1'b0,b}+cin;
   expected=simd_mode ? {hi[4],lo[4],hi[3:0],lo[3:0]} : {total[8],lo[4],total[7:0]};
   #1;
   if({cout,carry_lo,sum}!==expected) $fatal(1,"SIMD mismatch word=%0d",i);
   if({base_cout,base_sum}!==total || base_lo!==lo[4]) $fatal(1,"Baseline mismatch word=%0d",i);
   if(simd_mode) begin
    if(!cin) previous_upper={cout,sum[7:4]};
    else begin
     if({cout,sum[7:4]}!==previous_upper) $fatal(1,"Upper lane depends on lower Cin");
     independence=independence+1;
    end
   end
  end
  $display("PASS: SIMD8 262144/262144 exhaustive states; baseline matches; %0d upper-lane independence checks.",independence);$finish;
 end
endmodule
