`include "params.vh"
`timescale 1ns/1ps
module paddle_control(
    input clk,
    input rst_n,
    input frame_tick,
    input btn_left,
    input btn_right,
    input [1:0] game_state,
    output reg [9:0] paddle_x
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            paddle_x <= 400;
        else if (frame_tick) begin
            if (game_state == 2'b01) begin
                // 处理左移
                if (!btn_left && paddle_x > `PADDLE_SPEED) begin
                    paddle_x <= paddle_x - `PADDLE_SPEED;
                end
                // 处理右移
                if (!btn_right && paddle_x < (`SCREEN_W - `PADDLE_W - `PADDLE_SPEED)) begin
                    paddle_x <= paddle_x + `PADDLE_SPEED;
                end
            end
        end
    end
endmodule