`include "params.v"
`timescale 1ns/1ps


module top_breakout(
    input clk,
    input rst_n,
    input btn_left,
    input btn_right,
    input btn_start,
    output hsync, vsync,
    output [3:0] vga_r, vga_g, vga_b
);
    
    wire clk_vga;
    wire [9:0] h_cnt, v_cnt;
    wire video_on;
    wire frame_tick; // 帧同步信号
    wire [1:0] game_state;
    wire btn_left_db, btn_right_db, btn_start_db;
    
    wire [9:0] ball_x, ball_y;
    wire signed [9:0] ball_vx, ball_vy;
    wire ball_lost;

    wire [9:0] paddle_x;

    wire [`NUM_BRICKS-1:0] brick_status;
    wire [$clog2(`NUM_BRICKS)-1:0] brick_hit_index;
    wire all_bricks_cleared;

    wire collision_paddle;
    wire collision_brick;
    wire collision_wall;

    wire [11:0] rgb;
    
    clk_div u_clk_div(.clk(clk), .rst_n(rst_n), .clk_vga(clk_vga));
    
    vga_sync u_vga_sync(
        .clk_vga(clk_vga), .rst_n(rst_n),
        .hsync(hsync), .vsync(vsync),
        .h_cnt(h_cnt), .v_cnt(v_cnt),
        .video_on(video_on),
        .frame_tick(frame_tick) // 从 vga_sync 获取 frame_tick
    );
    
	button_debounce u_btn_left(.clk(clk_vga), .rst_n(rst_n),.btn_raw(btn_left), .btn_debounced(btn_left_db));
	button_debounce u_btn_right(.clk(clk_vga),.rst_n(rst_n), .btn_raw(btn_right), .btn_debounced(btn_right_db));
	button_debounce u_btn_start(.clk(clk_vga), .rst_n(rst_n),.btn_raw(btn_start), .btn_debounced(btn_start_db));
    
    game_fsm u_fsm(
        .clk(clk_vga), .rst_n(rst_n),
        .btn_start(btn_start_db),
        .game_over(ball_lost),
        .all_bricks_cleared(all_bricks_cleared),
        .game_state(game_state)
    );
    
    paddle_control u_paddle(
        .clk(clk_vga), .rst_n(rst_n),
        .frame_tick(frame_tick), // 传入 frame_tick
        .btn_left(btn_left_db),
		  .btn_right(btn_right_db),
        .game_state(game_state),
        .paddle_x(paddle_x)
    );
    
    ball_logic u_ball(
        .clk(clk_vga), .rst_n(rst_n),
        .frame_tick(frame_tick), // 传入 frame_tick
        .game_state(game_state),
        .collision_paddle(collision_paddle),
        .collision_brick(collision_brick),
        .collision_wall(collision_wall),
        .ball_x(ball_x), .ball_y(ball_y),
        .ball_vx(ball_vx), .ball_vy(ball_vy),
        .ball_lost(ball_lost)
    );

    brick_controller u_brick_controller (
        .clk(clk_vga), .rst_n(rst_n),
        .frame_tick(frame_tick), // 传入 frame_tick
        .game_state(game_state),
        .collision_brick(collision_brick),
        .brick_hit_index(brick_hit_index),
        .brick_status(brick_status),
        .all_bricks_cleared(all_bricks_cleared)
    );
    
    collision_detect u_collision_detect(
        .ball_x(ball_x), .ball_y(ball_y),
        .paddle_x(paddle_x),
        .brick_status(brick_status),
        .collision_paddle(collision_paddle),
        .collision_brick(collision_brick),
        .collision_wall(collision_wall),
        .brick_hit_index(brick_hit_index)
    );
    
    graphics_engine u_graphics(
        .clk_vga(clk_vga),
        .h_cnt(h_cnt), .v_cnt(v_cnt),
        .video_on(video_on),
        .game_state(game_state),
        .ball_x(ball_x), .ball_y(ball_y),
        .paddle_x(paddle_x),
        .brick_status(brick_status),
        .rgb(rgb)
    );
    
    display_driver u_display(
        .clk_vga(clk_vga),
        .rgb_in(rgb),
        .vga_r(vga_r), .vga_g(vga_g), .vga_b(vga_b) // 修正接线
    );

endmodule
