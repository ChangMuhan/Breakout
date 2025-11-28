`include "params.v"
`timescale 1ns/1ps

module brick_controller(
    input clk,
    input rst_n,
    input frame_tick, // 新增：帧同步使能
    input [1:0] game_state,
    input collision_brick,
    input [$clog2(`NUM_BRICKS)-1:0] brick_hit_index,
    output reg [`NUM_BRICKS-1:0] brick_status,
    output all_bricks_cleared
);
    initial brick_status = {`NUM_BRICKS{1'b1}};
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            brick_status <= {`NUM_BRICKS{1'b1}};
        end else if (frame_tick) begin // 只在帧同步时更新
            if (game_state == 2'b01 && collision_brick) begin
                brick_status[brick_hit_index] <= 1'b0;
            end
        end
    end
    
    assign all_bricks_cleared = (brick_status == 0);
endmodule