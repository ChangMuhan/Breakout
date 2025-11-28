`include "params.vh"
`timescale 1ns/1ps

module collision_detect(
    input [9:0] ball_x, ball_y,
    input [9:0] paddle_x,
    input [`NUM_BRICKS-1:0] brick_status,
    output collision_paddle,
    output reg collision_brick,
    output collision_wall,
    output reg [$clog2(`NUM_BRICKS)-1:0] brick_hit_index
);
    
    // 与挡板的碰撞
    assign collision_paddle = (ball_y + `BALL_SIZE >= `PADDLE_Y) &&
                             (ball_y <= `PADDLE_Y + `PADDLE_H) &&
                             (ball_x + `BALL_SIZE >= paddle_x) &&
                             (ball_x <= paddle_x + `PADDLE_W);
    
    // 与墙壁的碰撞 (左右墙和顶墙)
    assign collision_wall = (ball_x <= 0) || (ball_x + `BALL_SIZE >= `SCREEN_W) ||
                           (ball_y <= 0);

    // 与砖块的碰撞
    // 1. 计算球中心点所在的砖块网格坐标
    wire [9:0] ball_center_x = ball_x + (`BALL_SIZE / 2);
    wire [9:0] ball_center_y = ball_y + (`BALL_SIZE / 2);

    // 2. 判断球中心是否在整个砖块区域内
    wire in_brick_area = (ball_center_x >= `BRICK_OFF_X) &&
                         (ball_center_x < `BRICK_OFF_X + `BRICK_COLS * `BRICK_W) &&
                         (ball_center_y >= `BRICK_OFF_Y) &&
                         (ball_center_y < `BRICK_OFF_Y + `BRICK_ROWS * `BRICK_H);

    // 3. 计算相对坐标和对应的砖块行列号
    wire [9:0] rel_x = ball_center_x - `BRICK_OFF_X;
    wire [9:0] rel_y = ball_center_y - `BRICK_OFF_Y;
    
    wire [$clog2(`BRICK_COLS)-1:0] hit_col = rel_x / `BRICK_W;
    wire [$clog2(`BRICK_ROWS)-1:0] hit_row = rel_y / `BRICK_H;
    
    // 4. 计算砖块的线性索引 (row-major)
    wire [$clog2(`NUM_BRICKS)-1:0] calculated_index = hit_row * `BRICK_COLS + hit_col;

    // 5. 组合逻辑判断碰撞
    always @(*) begin
        // 只有当球中心进入砖块区域，并且对应位置的砖块是存在的(status=1)，才认为发生碰撞
        if (in_brick_area && brick_status[calculated_index]) begin
            collision_brick = 1'b1;
            brick_hit_index = calculated_index;
        end else begin
            collision_brick = 1'b0;
            brick_hit_index = 0; // 无碰撞时索引无效
        end
    end

endmodule