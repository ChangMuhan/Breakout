`include "params.vh"
`timescale 1ns/1ps

module vga_sync(
    input clk_vga,
    input rst_n,
    output hsync,       // 行同步
    output vsync,       // 列同步
    output [9:0] h_cnt, // 水平计数器 (当前像素X坐标)
    output [9:0] v_cnt, // 垂直计数器 (当前像素Y坐标)
    output video_on,    // 有效显示区域标志
    output frame_tick  // 帧同步脉冲 (Clock Enable)
);
    // VGA 640x480 @ 60Hz timing parameters
    // Based on the working example vga_ctrl.v
    localparam H_DISPLAY = `SCREEN_W; // 640 from params.vh
    localparam V_DISPLAY = `SCREEN_H; // 480 from params.vh

    // Horizontal Timing (Total 800)
    localparam H_SYNC  = 10'd96;
    localparam H_BACK  = 10'd40;
    localparam H_LEFT  = 10'd8;

    localparam H_RIGHT = 10'd8;
    localparam H_FRONT = 10'd8;
    localparam H_TOTAL = 10'd800;

	 
    localparam V_SYNC  = 10'd2;
    localparam V_BACK  = 10'd25;
    localparam V_TOP   = 10'd8;

    localparam V_BOTTOM= 10'd8;
    localparam V_FRONT = 10'd2;
    localparam V_TOTAL = 10'd525;

    // Internal counters for horizontal and vertical position
    reg [9:0] cnt_h;
    reg [9:0] cnt_v;

    // Counter for line sync
    always @(posedge clk_vga or negedge rst_n) begin
        if (!rst_n)
            cnt_h <= 10'd0;
        else if (cnt_h == H_TOTAL - 1'b1)
            cnt_h <= 10'd0;
        else
            cnt_h <= cnt_h + 1'b1;
    end

    // Generate line sync signal (active-high pulse as in original code)
    assign hsync = (cnt_h <= H_SYNC - 1'b1) ? 1'b1 : 1'b0;

    // Counter for field sync
    always @(posedge clk_vga or negedge rst_n) begin
        if (!rst_n)
            cnt_v <= 10'd0;
        else if ((cnt_v == V_TOTAL - 1'b1) && (cnt_h == H_TOTAL - 1'b1))
            cnt_v <= 10'd0;
        else if (cnt_h == H_TOTAL - 1'b1)
            cnt_v <= cnt_v + 1'b1;
        else
            cnt_v <= cnt_v;
    end

    // Generate field sync signal (active-high pulse as in original code)
    assign vsync = (cnt_v <= V_SYNC - 1'b1) ? 1'b1 : 1'b0;


    //assign video_on = (h_cnt_r > H_FRONT)&&(h_cnt_r < H_DISPLAY+H_FRONT) && (v_cnt_r < V_DISPLAY);
	 
	 assign video_on = ( (cnt_h >= H_SYNC + H_BACK + H_LEFT - 1'b1)
                         && (cnt_h <  H_SYNC + H_BACK + H_LEFT + H_DISPLAY - 1'b1)
                         && (cnt_v >= V_SYNC + V_BACK + V_TOP)
                         && (cnt_v <  V_SYNC + V_BACK + V_TOP + V_DISPLAY) );

    assign h_cnt = (video_on)
                 ? (cnt_h - (H_SYNC + H_BACK + H_LEFT - 1'b1)) : 10'h3ff;
    assign v_cnt = (video_on)
                 ? (cnt_v - (V_SYNC + V_BACK + V_TOP))        : 10'h3ff;
    // Generate a single-cycle pulse at the start of each frame (for game logic sync)
    assign frame_tick = (h_cnt == 0 && v_cnt == 0);

endmodule