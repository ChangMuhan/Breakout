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

# Video Link

[bilibili](https://www.bilibili.com/video/BV1622VBHEn8)

