`include "params.vh"
`timescale 1ns/1ps

module graphics_engine (
    input              clk_vga,         // 像素时钟（约25 MHz）
    input      [9:0]   h_cnt,           // 当前像素X（0..639）
    input      [9:0]   v_cnt,           // 当前像素Y（0..479）
    input              video_on,        // 仅在有效显示区为1
    input      [1:0]   game_state,      // 00:START, 01:PLAY, 10:END
    input      [9:0]   ball_x,
    input      [9:0]   ball_y,
    input      [9:0]   paddle_x,
    // 砖块可视状态位（1=存在，0=消失），按行优先展开：index = row*BRICK_COLS + col
    input      [`BRICK_ROWS*`BRICK_COLS-1:0] brick_status,
    output reg [11:0]  rgb              // 4位R、4位G、4位B
);
    localparam integer NUM_BRICKS = `BRICK_ROWS*`BRICK_COLS;

    // -------- 像素命中测试：球与挡板 --------
    wire hit_ball = (h_cnt >= ball_x) && (h_cnt < ball_x + `BALL_SIZE) &&
                    (v_cnt >= ball_y) && (v_cnt < ball_y + `BALL_SIZE); // [web:22][web:23]

    wire hit_paddle = (h_cnt >= paddle_x) && (h_cnt < paddle_x + `PADDLE_W) &&
                      (v_cnt >= `PADDLE_Y) && (v_cnt < `PADDLE_Y + `PADDLE_H); // [web:22][web:23]

    // -------- 砖块索引计算（AABB + 直接映射）--------
    // 将当前像素坐标映射到砖块网格的列和行；若超出砖块区域则认为未命中
    wire in_brick_area = (h_cnt >= `BRICK_OFF_X) &&
                         (h_cnt <  `BRICK_OFF_X + `BRICK_COLS*`BRICK_W) &&
                         (v_cnt >= `BRICK_OFF_Y) &&
                         (v_cnt <  `BRICK_OFF_Y + `BRICK_ROWS*`BRICK_H); // [web:22][web:23]

    wire [9:0] rel_x = h_cnt - `BRICK_OFF_X;
    wire [9:0] rel_y = v_cnt - `BRICK_OFF_Y;

    // 计算所在砖块的列与行（整除）
    wire [9:0] col_calc = rel_x / `BRICK_W;
    wire [9:0] row_calc = rel_y / `BRICK_H;

    // 限制范围避免越界
    wire [6:0] brick_col = (col_calc < `BRICK_COLS) ? col_calc[6:0] : {7{1'b0}};
    wire [6:0] brick_row = (row_calc < `BRICK_ROWS) ? row_calc[6:0] : {7{1'b0}};

    // 线性索引：row-major
    wire [15:0] brick_index = brick_row * `BRICK_COLS + brick_col;

    // 当前像素是否命中到一个“仍存在”的砖块单元内
    wire hit_brick_cell = in_brick_area &&
                          (brick_status[brick_index] == 1'b1); // [web:22][web:23]

    // -------- 砖块着色策略（分行上色便于调试）--------
    reg [11:0] brick_color;
    always @(*) begin
        case (brick_row[2:0])               // 仅按行低3位着色
            3'd0: brick_color = `C_RED;
            3'd1: brick_color = `C_YELLOW;
            3'd2: brick_color = 12'h0FF;    // 青色
            3'd3: brick_color = 12'hF0F;    // 品红
            3'd4: brick_color = 12'h0F8;    // 青绿
            default: brick_color = `C_BLUE;
        endcase
    end

    // -------- START/END 页面简易背景 --------
    wire hit_title_box =
        (h_cnt >= (`SCREEN_W/2 - 120)) && (h_cnt < (`SCREEN_W/2 + 120)) &&
        (v_cnt >= (`SCREEN_H/2 - 24))  && (v_cnt < (`SCREEN_H/2 + 24)); // [web:22][web:23]

    // -------- 像素合成 --------
    always @(*) begin
        if (!video_on) begin
            rgb = `C_BLACK; // 消隐期输出黑 [web:22][web:23]
        end else begin
            case (game_state)
                2'b00: begin // START
                    // 背景深蓝 + 中央白框
                    if (hit_title_box) rgb = `C_WHITE;                 // [web:22][web:23]
                    else               rgb = 12'h118;                 // [web:22][web:23]
                end
                2'b01: begin // PLAY
                    // 绘制优先级：球 > 挡板 > 砖块 > 背景
                    if (hit_ball) begin
                        rgb = `C_WHITE;                                 // [web:22][web:23]
                    end else if (hit_paddle) begin
                        rgb = `C_GREEN;                                 // [web:22][web:23]
                    end else if (hit_brick_cell) begin
                        // 砖块边缘描边，提高观感
                        // 计算该像素在砖块单元内的相对坐标
                        // 注意：单元内坐标用于边框判定
                        // cell_x = rel_x % BRICK_W, cell_y = rel_y % BRICK_H
                        // 用减法实现取模以保持综合友好
                        // 这里重新计算局部坐标，避免多余资源
                        // （对时序较紧可在上面缓存）
                        reg [9:0] cell_x, cell_y;
                        begin
                            cell_x = rel_x - brick_col*`BRICK_W;
                            cell_y = rel_y - brick_row*`BRICK_H;
                            if ((cell_x == 0) || (cell_x == `BRICK_W-1) ||
                                (cell_y == 0) || (cell_y == `BRICK_H-1))
                                rgb = `C_WHITE;                         // 描边 [web:22][web:23]
                            else
                                rgb = brick_color;                      // 实心 [web:22][web:23]
                        end
                    end else begin
                        rgb = `C_BLACK;                                  // 背景 [web:22][web:23]
                    end
                end
                2'b10: begin // END
                    if (hit_title_box) rgb = `C_YELLOW;                 // [web:22][web:23]
                    else               rgb = 12'h222;                  // [web:22][web:23]
                end
                default: begin
                    rgb = `C_BLACK;                                     // [web:22][web:23]
                end
            endcase
        end
    end
endmodule
