module counter (
    input sig0,
    input sig1,
    input sig2,
    input sig3,
    input clk,
    output reg[31:0] out
);

    initial begin
        out <= 0;
    end

  // This always block will be triggered at the rising edge of clk (0->1)
  // Once inside this block, it checks if the reset is 0, if yes then change out to zero
  // If reset is 1, then design should be allowed to count up, so increment counter
  always @ (posedge clk) begin
      if (sig0) begin
        out <= out + 32'h1;
      end
      if (sig1) begin
        out <= out + 32'h100;
      end
      if (sig2) begin
        out <= out + 32'h10000;
      end
      if (sig3) begin
        out <= out + 32'h1000000;
      end
  end
endmodule