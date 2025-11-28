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

    // -------- 新增：实例化开始界面 ROM --------
    wire [18:0] rom_addr;
    wire [11:0] start_screen_rgb;
	 wire [11:0] end_screen_rgb;

    // 计算ROM的地址：addr = y * width + x
    // 确保h_cnt和v_cnt在有效范围内才计算，避免使用无效值-1作为地址
    assign rom_addr = (video_on) ? (v_cnt * `SCREEN_W) + h_cnt : 0;

    start_screen_rom u_start_screen_rom (
        .clk(clk_vga),
        .addr(rom_addr),
        .dout(start_screen_rgb)
    );
    
	 end_screen_rom u_end_screen_rom (
        .clk(clk_vga),
        .addr(rom_addr),
        .dout(end_screen_rgb)
    );
    
	 

    // -------- 像素命中测试：球与挡板 --------
    wire hit_ball = (h_cnt >= ball_x) && (h_cnt < ball_x + `BALL_SIZE) &&
                    (v_cnt >= ball_y) && (v_cnt < ball_y + `BALL_SIZE);

    wire hit_paddle = (h_cnt >= paddle_x) && (h_cnt < paddle_x + `PADDLE_W) &&
                      (v_cnt >= `PADDLE_Y) && (v_cnt < `PADDLE_Y + `PADDLE_H);

    // -------- 砖块索引计算（AABB + 直接映射）--------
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

    // -------- 砖块着色策略（分行上色便于调试）--------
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



    // -------- 像素合成 --------
    always @(*) begin
        if (!video_on) begin
            rgb = `C_BLACK; // 消隐期输出黑
        end else begin
            case (game_state)
                2'b00: begin // START
                    // 修改：直接使用ROM输出的颜色
                    rgb = start_screen_rgb;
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
                    rgb = end_screen_rgb;
                end
                default: begin
                    rgb = `C_BLACK;
                end
            endcase
        end
    end
endmodule