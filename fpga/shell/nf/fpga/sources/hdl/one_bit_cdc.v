
module one_bit_cdc (
	input    clk,
	input    one_bit_in,


	output   one_bit_out
);

(*ASYNC_REG = "TRUE"*) reg [2:0] cdc_pipe = 3'd0;

always @ (posedge clk)
begin
	cdc_pipe <= {cdc_pipe[1:0], one_bit_in};
end

assign one_bit_out = cdc_pipe[2];

endmodule

