`timescale 1ns/1ps
module display_driver(
    input clk_vga,
    input [11:0] rgb_in,
    output [3:0] vga_r,
    output [3:0] vga_g,
    output [3:0] vga_b
);
    assign vga_r = rgb_in[11:8];
    assign vga_g = rgb_in[7:4];
    assign vga_b = rgb_in[3:0];
endmodule
