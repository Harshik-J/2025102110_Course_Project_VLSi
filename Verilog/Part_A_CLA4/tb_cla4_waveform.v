`timescale 1ns/1ps
module tb_cla4_waveform;
 reg clk=0;always #0.6475 clk=~clk;
 reg [3:0] a=0,b=0;reg cin=0;
 wire [3:0] sum,registered_sum;wire cout,registered_cout;
 cla4 dut(a,b,cin,sum,cout);
 cla4_registered registered_dut(clk,a,b,cin,registered_sum,registered_cout);
 reg valid=0;
 reg [4:0] pending,expected_q;
 integer registered_checked=0;
 always @(posedge clk) begin
   expected_q=pending;
   pending={1'b0,a}+{1'b0,b}+cin;
   #0.001;
   if(valid) begin
     if({registered_cout,registered_sum}!==expected_q)
       $fatal(1,"CLA waveform registered-output mismatch");
     registered_checked=registered_checked+1;
   end
   valid=1;
 end
 task apply(input [3:0] av,bv,input cv);
 begin @(negedge clk);a=av;b=bv;cin=cv;#0.01;
 if({cout,sum}!==({1'b0,av}+{1'b0,bv}+cv))$fatal(1,"CLA waveform mismatch");end endtask
 initial begin
 $dumpfile("cla4_waveform.vcd");$dumpvars(0,tb_cla4_waveform);
 apply(15,0,0);apply(15,0,1);apply(15,0,0);apply(10,5,1);apply(15,15,1);apply(0,0,0);apply(8,8,0);
 repeat(2)@(posedge clk);#0.3;$display("CLA waveform PASS");$finish;
 end
endmodule
