`timescale 1ns/1ps

module game_fsm(
    input clk,
    input rst_n,
    input btn_start,    // 开始按钮
    input game_over,    // 游戏结束信号
    input all_bricks_cleared,  // 所有砖块清除
    output reg [1:0] game_state // 00:START, 01:PLAY, 10:END
);
    initial game_state = 2'b00;
    always @(posedge clk or negedge rst_n)
        if (!rst_n)
            game_state <= 2'b00;  // 初始状态为START
        else
            case (game_state)
                2'b00:  // START状态
                    if (!btn_start)
                        game_state <= 2'b01;
                2'b01:  // PLAY状态
                    if (game_over || all_bricks_cleared)
                        game_state <= 2'b10;
                2'b10:  // END状态
                    if (!btn_start)
                        game_state <= 2'b00;
                default:
                    game_state <= 2'b00;
            endcase
endmodule
