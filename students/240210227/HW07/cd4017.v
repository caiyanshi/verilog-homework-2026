module cd4017(clk, reset, inhibit, cout, q);
	input clk, reset, inhibit;
	output cout;
	output [9:0] q;
	reg [3:0] count = 4'd0;
	always @(posedge clk or posedge reset)
	begin
		if (reset)         count <= 4'd0;
		else if (!inhibit) count <= (count == 9) ? 4'd0 : count + 1'b1;
	end
	assign q    = 10'b0000_0000_01 << count;
	assign cout = !(count < 9);
endmodule
