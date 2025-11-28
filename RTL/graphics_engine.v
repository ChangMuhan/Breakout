`include "params.v"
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
    // 砖块可视状态位（1=存在，0=消失），按行优先展开
    input      [`BRICK_ROWS*`BRICK_COLS-1:0] brick_status,
    output reg [11:0]  rgb              // 4位R、4位G、4位B
);

    // ==========================================
    // 新位图数据定义
    // ==========================================
    
    // START 位图: 16行，每行10个字节 (80 bits)
    reg [79:0] start_bitmap [0:15];
    
    // END 位图: 16行，每行6个字节 (48 bits)
    reg [47:0] end_bitmap [0:15];

    initial begin
        // --- START Bitmap Init ---
        // 数据来源：static const unsigned char bitmap_bit_bytes[] (每排10个字节)
        // 注意：Verilog数组高位在左，对应字节数组的index 0
        start_bitmap[0]  = {8'b00000000, 8'b00000000, 8'b00000000, 8'b00000000, 8'b00000000, 8'b00000000, 8'b00000000, 8'b00000000, 8'b00000000, 8'b00000000};
        start_bitmap[1]  = {8'b01111111, 8'b00000000, 8'b11111111, 8'b11000000, 8'b00001110, 8'b00000001, 8'b11111111, 8'b00000000, 8'b11111111, 8'b11000000};
        start_bitmap[2]  = {8'b01110111, 8'b00000000, 8'b11011100, 8'b11000000, 8'b00001111, 8'b00000000, 8'b01110111, 8'b10000000, 8'b11011100, 8'b11000000};
        start_bitmap[3]  = {8'b11100011, 8'b00000000, 8'b11011100, 8'b11000000, 8'b00011111, 8'b00000000, 8'b01110011, 8'b10000000, 8'b11011100, 8'b11000000};
        start_bitmap[4]  = {8'b11110000, 8'b00000000, 8'b00011100, 8'b00000000, 8'b00011111, 8'b00000000, 8'b01110011, 8'b10000000, 8'b00011100, 8'b00000000};
        start_bitmap[5]  = {8'b01111000, 8'b00000000, 8'b00011100, 8'b00000000, 8'b00011011, 8'b10000000, 8'b01110111, 8'b10000000, 8'b00011100, 8'b00000000};
        start_bitmap[6]  = {8'b00111110, 8'b00000000, 8'b00011100, 8'b00000000, 8'b00111011, 8'b10000000, 8'b01111110, 8'b00000000, 8'b00011100, 8'b00000000};
        start_bitmap[7]  = {8'b00001111, 8'b00000000, 8'b00011100, 8'b00000000, 8'b00110011, 8'b10000000, 8'b01111110, 8'b00000000, 8'b00011100, 8'b00000000};
        start_bitmap[8]  = {8'b11000111, 8'b10000000, 8'b00011100, 8'b00000000, 8'b01111111, 8'b11000000, 8'b01110111, 8'b00000000, 8'b00011100, 8'b00000000};
        start_bitmap[9]  = {8'b11100011, 8'b10000000, 8'b00011100, 8'b00000000, 8'b01100001, 8'b11000000, 8'b01110111, 8'b10000000, 8'b00011100, 8'b00000000};
        start_bitmap[10] = {8'b11110111, 8'b00000000, 8'b00011100, 8'b00000000, 8'b11100000, 8'b11100000, 8'b01110011, 8'b11000000, 8'b00011100, 8'b00000000};
        start_bitmap[11] = {8'b11111110, 8'b00000000, 8'b00111111, 8'b00000001, 8'b11110011, 8'b11110001, 8'b11111001, 8'b11110000, 8'b00111111, 8'b00000000};
        start_bitmap[12] = {80{1'b0}};
        start_bitmap[13] = {80{1'b0}};
        start_bitmap[14] = {80{1'b0}};
        start_bitmap[15] = {80{1'b0}};

        // --- END Bitmap Init ---
        // 数据来源：static const unsigned char bitmap_bit_bytes[] (每排6个字节)
        end_bitmap[0]  = {8'b00000000, 8'b00000000, 8'b00000000, 8'b00000000, 8'b00000000, 8'b00000000};
        end_bitmap[1]  = {8'b11111111, 8'b10000001, 8'b11110001, 8'b11110001, 8'b11111111, 8'b10000000};
        end_bitmap[2]  = {8'b01110001, 8'b10000000, 8'b01111000, 8'b11100000, 8'b01110011, 8'b11000000};
        end_bitmap[3]  = {8'b01110000, 8'b00000000, 8'b01111100, 8'b11100000, 8'b01110001, 8'b11100000};
        end_bitmap[4]  = {8'b01110011, 8'b00000000, 8'b01111100, 8'b11100000, 8'b01110000, 8'b11100000};
        end_bitmap[5]  = {8'b01110011, 8'b00000000, 8'b01101110, 8'b11100000, 8'b01110000, 8'b11110000};
        end_bitmap[6]  = {8'b01111111, 8'b00000000, 8'b01100111, 8'b11100000, 8'b01110000, 8'b11110000};
        end_bitmap[7]  = {8'b01110011, 8'b00000000, 8'b01100111, 8'b11100000, 8'b01110000, 8'b11110000};
        end_bitmap[8]  = {8'b01110011, 8'b00000000, 8'b01100011, 8'b11100000, 8'b01110000, 8'b11100000};
        end_bitmap[9]  = {8'b01110000, 8'b11000000, 8'b01100001, 8'b11100000, 8'b01110001, 8'b11100000};
        end_bitmap[10] = {8'b01110001, 8'b11000000, 8'b01100000, 8'b11100000, 8'b01110011, 8'b11000000};
        end_bitmap[11] = {8'b11111111, 8'b10000000, 8'b11111000, 8'b11100001, 8'b11111111, 8'b10000000};
        end_bitmap[12] = {48{1'b0}};
        end_bitmap[13] = {48{1'b0}};
        end_bitmap[14] = {48{1'b0}};
        end_bitmap[15] = {48{1'b0}};
    end

    // ==========================================
    // 显示逻辑
    // ==========================================
    
    // 全局放大倍数 (16像素高 -> 64像素高)
    localparam SCALE = 4; 
    
    // --------- START (80x16) ---------
    localparam START_W = 80;
    localparam START_H = 16;
    // 屏幕居中计算
    localparam START_X = (`SCREEN_W - START_W * SCALE) / 2; // (640 - 320) / 2 = 160
    localparam START_Y = (`SCREEN_H - START_H * SCALE) / 2; // (480 - 64) / 2 = 208
    
    wire pixel_on_start;
    wire in_start_region;
    wire [9:0] rel_x_start;
    wire [9:0] rel_y_start;
    
    assign in_start_region = (h_cnt >= START_X) && (h_cnt < START_X + START_W * SCALE) &&
                             (v_cnt >= START_Y) && (v_cnt < START_Y + START_H * SCALE);
                             
    assign rel_x_start = (h_cnt - START_X) / SCALE;
    assign rel_y_start = (v_cnt - START_Y) / SCALE;
    
    // 查找位图: 数组高位对应屏幕左侧
    assign pixel_on_start = in_start_region && start_bitmap[rel_y_start][79 - rel_x_start];


    // --------- END (48x16) ---------
    localparam END_W = 48;
    localparam END_H = 16;
    // 屏幕居中计算
    localparam END_X = (`SCREEN_W - END_W * SCALE) / 2; // (640 - 192) / 2 = 224
    localparam END_Y = (`SCREEN_H - END_H * SCALE) / 2; // (480 - 64) / 2 = 208
    
    wire pixel_on_end;
    wire in_end_region;
    wire [9:0] rel_x_end;
    wire [9:0] rel_y_end;
    
    assign in_end_region = (h_cnt >= END_X) && (h_cnt < END_X + END_W * SCALE) &&
                           (v_cnt >= END_Y) && (v_cnt < END_Y + END_H * SCALE);
                           
    assign rel_x_end = (h_cnt - END_X) / SCALE;
    assign rel_y_end = (v_cnt - END_Y) / SCALE;

    // 查找位图
    assign pixel_on_end = in_end_region && end_bitmap[rel_y_end][47 - rel_x_end];


    // ==========================================
    // 游戏逻辑部分 (球、砖块、挡板)
    // ==========================================

    // 像素命中测试：球与挡板
    wire hit_ball = (h_cnt >= ball_x) && (h_cnt < ball_x + `BALL_SIZE) &&
                    (v_cnt >= ball_y) && (v_cnt < ball_y + `BALL_SIZE);

    wire hit_paddle = (h_cnt >= paddle_x) && (h_cnt < paddle_x + `PADDLE_W) &&
                      (v_cnt >= `PADDLE_Y) && (v_cnt < `PADDLE_Y + `PADDLE_H);

    // 砖块索引计算
    wire in_brick_area = (h_cnt >= `BRICK_OFF_X) &&
                         (h_cnt <  `BRICK_OFF_X + `BRICK_COLS*`BRICK_W) &&
                         (v_cnt >= `BRICK_OFF_Y) &&
                         (v_cnt <  `BRICK_OFF_Y + `BRICK_ROWS*`BRICK_H);

    wire [9:0] rel_x = h_cnt - `BRICK_OFF_X;
    wire [9:0] rel_y = v_cnt - `BRICK_OFF_Y;

    wire [9:0] col_calc = rel_x / `BRICK_W;
    wire [9:0] row_calc = rel_y / `BRICK_H;

    wire [6:0] brick_col = (col_calc < `BRICK_COLS) ? col_calc[6:0] : {7{1'b0}};
    wire [6:0] brick_row = (row_calc < `BRICK_ROWS) ? row_calc[6:0] : {7{1'b0}};

    wire [15:0] brick_index = brick_row * `BRICK_COLS + brick_col;

    wire hit_brick_cell = in_brick_area &&
                          (brick_status[brick_index] == 1'b1);

    // 砖块着色策略
    reg [11:0] brick_color;
    always @(*) begin
        case (brick_row[2:0])
            3'd0: brick_color = `C_RED;
            3'd1: brick_color = `C_YELLOW;
            3'd2: brick_color = 12'h0FF;
            3'd3: brick_color = 12'hF0F;
            3'd4: brick_color = 12'h0F8;
            default: brick_color = `C_BLUE;
        endcase
    end


    // ==========================================
    // 像素合成输出
    // ==========================================
    always @(*) begin
        if (!video_on) begin
            rgb = `C_BLACK; // 消隐期输出黑
        end else begin
            case (game_state)
                2'b00: begin // START
                    if (pixel_on_start)
                        rgb = `C_WHITE;
                    else
                        rgb = `C_BLACK;
                end
                2'b01: begin // PLAY
                    if (hit_ball) begin
                        rgb = `C_WHITE;
                    end else if (hit_paddle) begin
                        rgb = `C_GREEN;
                    end else if (hit_brick_cell) begin
                        reg [9:0] cell_x, cell_y;
                        begin
                            cell_x = rel_x - brick_col*`BRICK_W;
                            cell_y = rel_y - brick_row*`BRICK_H;
                            if ((cell_x == 0) || (cell_x == `BRICK_W-1) ||
                                (cell_y == 0) || (cell_y == `BRICK_H-1))
                                rgb = `C_WHITE;
                            else
                                rgb = brick_color;
                        end
                    end else begin
                        rgb = `C_BLACK;
                    end
                end
                2'b10: begin // END
                    if (pixel_on_end)
                        rgb = `C_WHITE;
                    else
                        rgb = `C_BLACK;
                end
                default: begin
                    rgb = `C_BLACK;
                end
            endcase
        end
    end
endmodule