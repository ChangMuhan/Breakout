# Breakout Simulation Guide

Follow these steps to simulate the project:

1. **Clone the Simulator and Install Dependencies**
   Clone the [Simple-VGA-Simulator](https://github.com/pikipity/Simple-VGA-Simulator) repository and install the necessary libraries.
   ```bash
   git clone https://github.com/pikipity/Simple-VGA-Simulator.git
   ```

2. **Setup RTL Directory**
   Create a directory named `RTL` inside the `Simple-VGA-Simulator` folder. Then, copy all files from the `RTL` directory of this repository (`ChangMuhan/Breakout/RTL/`) into `Simple-VGA-Simulator/RTL`.

3. **Setup Simulation File**
   Copy the `DevelopmentBoard.v` file from `ChangMuhan/Breakout/sim/` into the `Simple-VGA-Simulator/sim/` directory.

4. **Run the Simulation**
   Run the following command in the terminal:
   ```bash
   ./sim/run_simulation.sh ./RTL
   ```

---

# Breakout
Breakout game written in Verilog.

# 11.20 
现存的bug：

1. ~~小球撞到墙顶会判定game over~~
2. VGA screen画面会右偏一点，要调vga_sync.v
3. ~~某些颜色（红色等）不能正常显示~~
4. 开始页和结束页的绘制
5. 调整砖块数量后，砖块不能居中显示，可能溢出屏幕

Advanced TODO:
1. 结束页分成游戏胜利和游戏失败（game_fsm.v多加一个状态）
2. 计分机制
3. 更改simulator，做一个可以调整参数的界面（比如小球速度，砖块数量）
