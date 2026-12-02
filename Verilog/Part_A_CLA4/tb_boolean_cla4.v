`timescale 1ns/1ps
module tb_boolean_cla4;
    reg clk=0;
    always #5 clk=~clk;
    reg [8:0] sw=0;
    wire [4:0] led;
    reg [4:0] expected;
    integer word;
    cla4_fpga_top dut(.clk(clk),.sw(sw),.led(led));
    initial begin
        for(word=0;word<512;word=word+1) begin
            @(negedge clk); #1.3; sw=word;

            repeat(6) @(posedge clk);
            #0.001;
            expected={1'b0,sw[3:0]}+{1'b0,sw[7:4]}+sw[8];
            if(led!==expected) $fatal(1,"Boolean CLA: SW=%h LED=%h expected=%h",sw,led,expected);
        end
        $display("PASS: Boolean CLA4 switch-to-LED mapping, all 512 stable input settings.");
        $finish;
    end
endmodule
