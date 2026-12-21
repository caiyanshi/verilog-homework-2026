`timescale 1ns/1ps
// 时钟生成模块：输出周期 20ns 的方波
module clk_gen_o(clk);
	output clk;
	reg clk;

	initial
	begin
		clk = 1'b0;
		forever #10 clk = ~clk;
	end
endmodule

// 双 LED 闪烁模块：两个计数器分别对时钟分频
// led_fast 每 5 个时钟翻转一次，led_slow 每 50 个时钟翻转一次
module led_blink(clk, led_fast, led_slow);
	input clk;
	output led_fast, led_slow;
	reg led_fast, led_slow;

	reg [3:0] cnt_fast;
	reg [5:0] cnt_slow;

	initial
	begin
		cnt_fast = 4'd0;
		cnt_slow = 6'd0;
		led_fast = 1'b0;
		led_slow = 1'b0;
	end

	always @(posedge clk)
	begin
		if (cnt_fast == 4'd4)
		begin
			cnt_fast <= 4'd0;
			led_fast <= ~led_fast;
		end
		else
			cnt_fast <= cnt_fast + 1'b1;
	end

	always @(posedge clk)
	begin
		if (cnt_slow == 6'd49)
		begin
			cnt_slow <= 6'd0;
			led_slow <= ~led_slow;
		end
		else
			cnt_slow <= cnt_slow + 1'b1;
	end
endmodule
