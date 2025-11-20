`timescale 1ns/1ps


module clk_div(
	input clk, //50mhz
	input rst_n,
	
	output reg clk_vga //25mhz

);

reg clk_25;

always @(posedge clk or negedge rst_n) begin
	if(!rst_n)begin
		clk_25 <= 0;
	end
	else begin
		clk_25 <= ~clk_25;
	end
end

assign clk_vga = clk_25;

endmodule