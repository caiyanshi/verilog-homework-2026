`timescale 1ns/1ps
module clk_gen_o(clk_out, zkb, zq, clk, rst);
	input  [7:0]  zkb;
	input  [31:0] zq;
	input         clk, rst;
	output        clk_out;
	reg  [31:0]   cnt = 32'd0;
	wire [31:0]   hi_cnt = zq * zkb / 100;
	always @(posedge clk or posedge rst)
	begin
		if (rst)                cnt <= 32'd0;
		else if (cnt >= zq - 1) cnt <= 32'd0;
		else                    cnt <= cnt + 1'b1;
	end
	assign clk_out = (cnt < hi_cnt);
endmodule
