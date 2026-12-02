`timescale 1ns/1ps

module tb_cla4_registered;
  reg clk=0;
  always #0.6475 clk=~clk;
  reg [3:0] a=0,b=0;
  reg cin=0;
  wire [3:0] sum;
  wire cout;
  reg [4:0] pending;
  reg [8:0] word;
  reg [31:0] lfsr=32'h20251021;
  integer i,checked=0;
  cla4_registered dut(clk,a,b,cin,sum,cout);
  initial begin
    for(i=0;i<1024;i=i+1) begin
      @(negedge clk);
      if(i<512) word=i;
      else begin
        lfsr={lfsr[30:0],lfsr[31]^lfsr[21]^lfsr[1]^lfsr[0]};
        word=lfsr[8:0];
      end
      {cin,b,a}=word;
      @(posedge clk); #0.001;
      if(i>0) begin
        if({cout,sum}!==pending)
          $fatal(1,"Registered CLA4 mismatch transaction=%0d",i-1);
        checked=checked+1;
      end
      pending={1'b0,a}+{1'b0,b}+cin;
    end
    @(posedge clk); #0.001;
    if({cout,sum}!==pending) $fatal(1,"Final registered CLA4 mismatch");
    checked=checked+1;
    $display("PASS: CLA4 %0d registered transactions; 512 exhaustive states plus 512 LFSR transitions; one-cycle latency.",checked);
    $finish;
  end
endmodule
