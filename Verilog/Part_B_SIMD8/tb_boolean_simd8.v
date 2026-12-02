`timescale 1ns/1ps
module tb_boolean_simd8;
    reg clk=0;
    always #5 clk=~clk;
    reg [15:0] sw=0;
    reg [1:0] btn=0;
    wire [9:0] led;
    reg [4:0] lo,hi;
    reg [8:0] total;
    reg [9:0] expected;
    reg [31:0] lfsr=32'h20251021;
    integer i,checked=0;
    simd8_fpga_top dut(.clk(clk),.sw(sw),.btn(btn),.led(led));
    task check_setting(input [7:0] a,b,input cin,mode);
    begin
        @(negedge clk); #1.3; sw={b,a};btn={mode,cin};
        repeat(6) @(posedge clk);
        #0.001;
        lo={1'b0,a[3:0]}+{1'b0,b[3:0]}+cin;
        hi={1'b0,a[7:4]}+{1'b0,b[7:4]};
        total={1'b0,a}+{1'b0,b}+cin;
        expected=mode ? {hi[4],lo[4],hi[3:0],lo[3:0]} : {total[8],lo[4],total[7:0]};
        if(led!==expected) $fatal(1,"Boolean SIMD: A=%h B=%h Cin=%b mode=%b LED=%h expected=%h",a,b,cin,mode,led,expected);
        checked=checked+1;
    end
    endtask
    initial begin
        check_setting(8'h0f,8'h01,0,0);
        check_setting(8'h0f,8'h01,0,1);
        check_setting(8'hff,8'h00,0,0);
        check_setting(8'hff,8'h00,1,0);
        check_setting(8'hff,8'h00,0,1);
        check_setting(8'hff,8'h00,1,1);
        check_setting(8'hff,8'hff,1,0);
        check_setting(8'hff,8'hff,1,1);
        for(i=0;i<1024;i=i+1) begin
            lfsr={lfsr[30:0],lfsr[31]^lfsr[21]^lfsr[1]^lfsr[0]};
            check_setting(lfsr[7:0],lfsr[15:8],lfsr[16],lfsr[17]);
        end
        $display("PASS: Boolean SIMD8 switch/button-to-LED mapping, %0d stable settings, both modes and carries.",checked);
        $finish;
    end
endmodule
