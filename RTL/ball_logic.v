`include "params.v"
`timescale 1ns/1ps

module ball_logic(
    input clk,
    input rst_n,
    input frame_tick,      // 新增：帧同步使能
    input [1:0] game_state,
    input collision_paddle,
    input collision_brick,
    input collision_wall,
    output reg [9:0] ball_x,
    output reg [9:0] ball_y,
    output reg signed [9:0] ball_vx,
    output reg signed [9:0] ball_vy,
    output ball_lost
);
	 initial begin
        ball_x = `SCREEN_W / 2;
        ball_y = `SCREEN_H / 2;
        ball_vx = `BALL_SPEED;
        ball_vy = -`BALL_SPEED;
    end
    
    // 引入 wire 来表示下一帧的速度
    wire signed [9:0] next_ball_vx;
    wire signed [9:0] next_ball_vy;

    // 修复后的组合逻辑：
    // 当碰到顶墙、挡板或砖块时，反转垂直速度
    assign next_ball_vy = (collision_paddle || collision_brick || (ball_y <= 0)) ? -ball_vy : ball_vy;
    // 当碰到左右墙时，反转水平速度
    assign next_ball_vx = ((ball_x <= 0) || (ball_x + `BALL_SIZE >= `SCREEN_W)) ? -ball_vx : ball_vx;
    
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ball_x <= `SCREEN_W / 2;
            ball_y <= `SCREEN_H / 2;
            ball_vx <= `BALL_SPEED;
            ball_vy <= -`BALL_SPEED;
        end else if (frame_tick) begin
            if (game_state == 2'b01) begin
                // 时序逻辑：在帧同步时更新速度和位置
                // 1. 更新速度
                ball_vx <= next_ball_vx;
                ball_vy <= next_ball_vy;

                // 2. 使用更新后的速度计算新位置
                ball_x <= ball_x + next_ball_vx;
                ball_y <= ball_y + next_ball_vy;
            end
        end
    end
    
    assign ball_lost = (ball_y >= `SCREEN_H);
endmodule