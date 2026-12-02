`timescale 1ns/1ps

module cla4_fpga_top (
    input wire clk,
    input wire [8:0] sw,
    output wire [4:0] led
);
    (* ASYNC_REG = "TRUE" *) reg [8:0] sw_meta;
    (* ASYNC_REG = "TRUE" *) reg [8:0] sw_sync;
    always @(posedge clk) begin
        sw_meta <= sw;
        sw_sync <= sw_meta;
    end
    cla4_registered datapath (
        .clk(clk), .a(sw_sync[3:0]), .b(sw_sync[7:4]), .cin(sw_sync[8]),
        .sum(led[3:0]), .cout(led[4])
    );
endmodule
