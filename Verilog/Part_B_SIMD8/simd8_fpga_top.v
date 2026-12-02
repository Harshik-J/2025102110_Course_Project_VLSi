`timescale 1ns/1ps

module simd8_fpga_top (
    input wire clk,
    input wire [15:0] sw,
    input wire [1:0] btn,
    output wire [9:0] led
);
    (* ASYNC_REG = "TRUE" *) reg [15:0] sw_meta;
    (* ASYNC_REG = "TRUE" *) reg [15:0] sw_sync;
    (* ASYNC_REG = "TRUE" *) reg [1:0] btn_meta;
    (* ASYNC_REG = "TRUE" *) reg [1:0] btn_sync;
    always @(posedge clk) begin
        sw_meta <= sw;
        sw_sync <= sw_meta;
        btn_meta <= btn;
        btn_sync <= btn_meta;
    end

    simd8_registered datapath (
        .clk(clk), .a(sw_sync[7:0]), .b(sw_sync[15:8]),
        .cin(btn_sync[0]), .simd_mode(btn_sync[1]),
        .sum(led[7:0]), .cout(led[9]), .carry_lo(led[8])
    );
endmodule
