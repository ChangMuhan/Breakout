`timescale 1ns/1ps

module button_debounce(
    input clk,           // 时钟信号 (假设25MHz)
    input rst_n,         // 复位信号，低电平有效
    input btn_raw,       // 原始按钮输入
    output btn_debounced // 消抖后输出
);

// 参数定义
parameter CLK_FREQ = 25_000_000;   // 时钟频率25MHz
parameter DEBOUNCE_TIME = 20;      // 消抖时间20ms
parameter CNT_MAX = CLK_FREQ / 1000 * DEBOUNCE_TIME - 1; // 20ms计数值

// 内部寄存器
reg [19:0] cnt_press;    // 按下计数器
reg [19:0] cnt_release;  // 释放计数器
reg btn_debounced_reg = 1'b1;   // 消抖后输出寄存器
reg btn_prev = 1'b1;            // 前一个时钟周期的按钮状态

// 计数器逻辑
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        cnt_press <= 20'b0;
        cnt_release <= 20'b0;
        btn_prev <= 1'b1;
        btn_debounced_reg <= 1'b1;
    end else begin
        // 存储前一个状态
        btn_prev <= btn_debounced_reg;
        
        // 按下计数器
        if (btn_raw == 1'b0) begin  // 按钮按下（假设低电平有效）
            cnt_release <= 20'b0;
            if (cnt_press < CNT_MAX) begin
                cnt_press <= cnt_press + 1'b1;
            end
        end else begin
            cnt_press <= 20'b0;
        end
        
        // 释放计数器
        if (btn_raw == 1'b1) begin  // 按钮释放
            cnt_press <= 20'b0;
            if (cnt_release < CNT_MAX) begin
                cnt_release <= cnt_release + 1'b1;
            end
        end else begin
            cnt_release <= 20'b0;
        end
        
        // 更新消抖后输出
        if (cnt_press == CNT_MAX) begin
            btn_debounced_reg <= 1'b0;  // 确认按下
        end else if (cnt_release == CNT_MAX) begin
            btn_debounced_reg <= 1'b1;  // 确认释放
        end
    end
end

// 边沿检测
reg btn_prev_debounced;
wire btn_falling_edge;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        btn_prev_debounced <= 1'b1;
    end else begin
        btn_prev_debounced <= btn_debounced_reg;
    end
end

assign btn_falling_edge = (btn_prev_debounced == 1'b1 && btn_debounced_reg == 1'b0);
assign btn_debounced = btn_debounced_reg;

endmodule