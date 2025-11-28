`timescale 1ns / 1ns

module DevelopmentBoard(
    input wire clk, //50MHz
    input wire reset, B2, B3, B4, B5,
	 // reset is "a"
	 // B2 is "s"
	 // B3 is "d"
	 // B4 is "f"
	 // B5 is "g"
    output wire h_sync, v_sync,
    output wire [15:0] rgb,
	
	output wire led1,
	output wire led2,
	output wire led3,
	output wire led4,
	output wire led5
);

wire [3:0] vga_r, vga_g, vga_b;

assign rgb = {{vga_r, vga_r[0]}, {vga_g, vga_g[1:0]}, {vga_b, vga_b[0]}};

top_breakout top_breakout_inst
 (
 .clk (clk), 
 .rst_n (reset), 
 .btn_left (B3), 
 .btn_right(B5), 
 .btn_start(B2),

 .hsync(h_sync),
 .vsync(v_sync),
 .vga_r(vga_r),
 .vga_g(vga_g), 
 .vga_b(vga_b)
 );


endmodule
