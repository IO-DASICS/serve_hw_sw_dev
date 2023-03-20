module counter (
    input sig,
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
      if (sig) begin
        out <= out + 1;
      end else begin
        out <= out;
      end
  end
endmodule