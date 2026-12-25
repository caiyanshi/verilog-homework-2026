`timescale 1ns/1ps
module DE1_SoC(CLOCK_50, KEY_N, LEDR, HEX0_N, HEX1_N, HEX2_N, HEX3_N, HEX4_N, HEX5_N);
	input CLOCK_50;
	input [3:0] KEY_N;
	output [9:0] LEDR;
	output [6:0] HEX0_N, HEX1_N, HEX2_N, HEX3_N, HEX4_N, HEX5_N;
	wire w500hz, clk1hz, clk2hz, cout;
	wire [9:0] q;
	wire a, b, c, d, e, f, g;
	reg [1:0] key_sync = 2'b11;
	always @(posedge CLOCK_50) key_sync <= {key_sync[0], KEY_N[0]};
	clk_gen_o u_clk500hz(w500hz, 8'd50, 32'd100000, CLOCK_50, 1'b0);
	clk_gen_o u_clk1hz(clk1hz, 8'd50, 32'd500, w500hz, 1'b0);
	clk_gen_o u_clk2hz(clk2hz, 8'd50, 32'd250, w500hz, 1'b0);
	cd4017 u_cd4017(~key_sync[1], q[3], 1'b0, cout, q);
	cd4511 u_cd4511(q[1], q[2], 1'b0, 1'b0, a, b, c, d, e, f, g);
	assign HEX0_N = ~{g, f, e, d, c, b, a};
	assign {HEX5_N, HEX4_N, HEX3_N, HEX2_N, HEX1_N} = {35{1'b1}};
	assign LEDR = {9'd0, (q[1] & clk1hz) | (q[2] & clk2hz)};
endmodule
