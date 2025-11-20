// 屏幕与时序
`define SCREEN_W     640
`define SCREEN_H     480

// 颜色
`define C_BLACK      12'h000
`define C_WHITE      12'hFFF
`define C_RED        12'hF00
`define C_GREEN      12'h0F0
`define C_BLUE       12'h00F
`define C_YELLOW     12'hFF0

// 球与挡板
`define BALL_SIZE    6
`define BALL_SPEED   1
`define PADDLE_W     64
`define PADDLE_H     10
`define PADDLE_Y     460
`define PADDLE_SPEED 25

// 砖块矩阵
`define NUM_BRICKS   60
`define BRICK_COLS   10
`define BRICK_ROWS   6
`define BRICK_W      60
`define BRICK_H      16
`define BRICK_OFF_X  20
`define BRICK_OFF_Y  60

// 派生量（注意宏不支持表达式赋值为常量检查，建议用localparam在模块里派生）
