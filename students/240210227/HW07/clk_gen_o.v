`timescale 1ns/1ps

// clk_gen_o：可编程分频器（HW04 订正版 —— 由延时写法改为可综合的计数分频）
// zq  ：输出时钟周期，单位是输入时钟 clk 的个数
// zkb ：占空比 0~100，单位是 %
// rst ：高电平复位，计数器清零、输出低
module clk_gen_o(clk_out, zkb, zq, clk, rst);

	input  [7:0]  zkb;
	input  [31:0] zq;
	input         clk;
	input         rst;
	output        clk_out;

	reg  [31:0] cnt = 32'd0;
	wire [31:0] hi_cnt;

	// 一个周期里高电平占多少个输入时钟
	assign hi_cnt = zq * zkb / 100;

	always @(posedge clk or posedge rst)
	begin
		if(rst)
			cnt <= 32'd0;
		else if(cnt >= zq - 1)
			cnt <= 32'd0;
		else
			cnt <= cnt + 1'b1;
	end

	// 计数值小于高电平个数时输出高，得到所需占空比
	assign clk_out = (cnt < hi_cnt);

endmodule
