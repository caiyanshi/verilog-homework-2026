`timescale 1ns/1ps

// 第七次作业：一个按键 + 一个数码管 + 一个 LED
// 上电数码管显示 0、LED 熄灭；每按一次 KEY0：0 -> 1 -> 2 -> 0
// 状态 0：LED 灭；状态 1：LED 闪 1Hz；状态 2：LED 闪 2Hz
// 实例化：cd4017（HW02）、cd4511（HW05）、clk_gen_o（HW04）
// CLOCK_50 先分频出 500Hz 慢时钟，再分频出 1Hz / 2Hz 闪烁
module DE1_SoC(CLOCK_50, SW, KEY_N, LEDR,
               HEX0_N, HEX1_N, HEX2_N, HEX3_N, HEX4_N, HEX5_N);

	input         CLOCK_50;      // 50MHz 板载晶振
	input  [9:0]  SW;
	input  [3:0]  KEY_N;
	output [9:0]  LEDR;
	output [6:0]  HEX0_N;
	output [6:0]  HEX1_N;
	output [6:0]  HEX2_N;
	output [6:0]  HEX3_N;
	output [6:0]  HEX4_N;
	output [6:0]  HEX5_N;

	// 50MHz / 100000 = 500Hz，慢时钟方便消抖和观察
	wire clk500hz;

	clk_gen_o u_clk500hz(clk500hz, 8'd50, 32'd100000, CLOCK_50, 1'b0);

	// 上电复位：三个慢时钟周期后释放，保证计数器从 Q0 开始
	reg  [2:0] por = 3'b000;
	wire       rst;

	always @(posedge clk500hz)
		por <= {por[1:0], 1'b1};

	assign rst = ~por[2];

	// 按键同步 + 消抖：连续 10 个 500Hz 周期（20ms）不变才认账
	reg        key_s0    = 1'b1;
	reg        key_s1    = 1'b1;
	reg        key_state = 1'b1;
	reg  [4:0] db_cnt    = 5'd0;

	always @(posedge clk500hz)
	begin
		key_s0 <= KEY_N[0];
		key_s1 <= key_s0;
		if(key_s1 == key_state)
			db_cnt <= 5'd0;
		else if(db_cnt >= 5'd9)
		begin
			db_cnt    <= 5'd0;
			key_state <= key_s1;
		end
		else
			db_cnt <= db_cnt + 1'b1;
	end

	// 消抖后取下降沿（KEY_N 按下为 0），得到一个周期的按键脉冲
	reg key_d = 1'b1;

	always @(posedge clk500hz)
		key_d <= key_state;

	wire press;

	assign press = key_d & ~key_state;

	// cd4017 计数：press 为高那一个时钟才加一，数到 Q3 立刻复位回 Q0
	wire [9:0] q;
	wire       cout;
	wire       reset_cnt;

	assign reset_cnt = rst | q[3];

	cd4017 u_cd4017(clk500hz, reset_cnt, ~press, cout, q);

	// cd4511 译码：q 是独热码，Q1 对应 A、Q2 对应 B，
	// 于是 Q0=全 0 显示 0、Q1 显示 1、Q2 显示 2，段输出高电平点亮
	wire a, b, c, d, e, f, g;

	cd4511 u_cd4511(q[1], q[2], 1'b0, 1'b0, a, b, c, d, e, f, g);

	// DE1-SoC 数码管低电平点亮，段码取反，其余几位关掉
	assign HEX0_N = ~{g, f, e, d, c, b, a};
	assign HEX1_N = 7'h7F;
	assign HEX2_N = 7'h7F;
	assign HEX3_N = 7'h7F;
	assign HEX4_N = 7'h7F;
	assign HEX5_N = 7'h7F;

	// 500Hz 再分频：周期 500 个慢时钟 = 1Hz，250 个 = 2Hz
	wire clk_1hz;
	wire clk_2hz;

	clk_gen_o u_clk_1hz(clk_1hz, 8'd50, 32'd500, clk500hz, rst);
	clk_gen_o u_clk_2hz(clk_2hz, 8'd50, 32'd250, clk500hz, rst);

	// 状态 0 灭；状态 1 用 1Hz；状态 2 用 2Hz
	assign LEDR[0]   = (q[1] & clk_1hz) | (q[2] & clk_2hz);
	assign LEDR[9:1] = SW[9:1];

endmodule
