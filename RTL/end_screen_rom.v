`include "params.vh"
`timescale 1ns/1ps

module end_screen_rom (
    input wire clk,
    input wire [18:0] addr, // 地址线, 640*480 = 307200, 需要19位地址
    output reg [11:0] dout // 12位颜色数据输出
);

    // 定义一个足够大的存储阵列来存放 640x480 的图片数据
    localparam int ROM_DEPTH = `SCREEN_W * `SCREEN_H;
    reg [11:0] mem [0:ROM_DEPTH-1];

    // 在FPGA上电时（或在模拟开始时）从HEX文件加载数据
    initial begin
        $readmemh("../RTL/end_screen.hex", mem);
    end

    // ROM是时序读，以确保在FPGA硬件上有更好的时序表现
    always @(posedge clk) begin
        dout <= mem[addr];
    end

endmodule