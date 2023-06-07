module counter (
    input sig0,
    input sig1,
    input sig2,
    input sig3,
    input clk,
    input resetn,
    output [31:0] out
);

    reg [8:0] out0;
    reg [8:0] out1;
    reg [8:0] out2;
    reg [8:0] out3;
    
    assign out = {out3, out2, out1, out0};

  // This always block will be triggered at the rising edge of clk (0->1)
  // Once inside this block, it checks if the reset is 0, if yes then change out to zero
  // If reset is 1, then design should be allowed to count up, so increment counter
  always @ (posedge clk) begin
      if (~resetn) begin
        out0 <= 8'h0;
      end else if (sig0) begin
        out0 <= out0 + 8'h1;
      end
  end
  always @ (posedge clk) begin
      if (~resetn) begin
        out1 <= 8'h0;
      end else if (sig1) begin
        out1 <= out1 + 8'h1;
      end
  end
  always @ (posedge clk) begin
      if (~resetn) begin
        out2 <= 8'h0;
      end else if (sig2) begin
        out2 <= out2 + 8'h1;
      end
  end
  always @ (posedge clk) begin
      if (~resetn) begin
        out3 <= 8'h0;
      end else if (sig3) begin
        out3 <= out3 + 8'h1;
      end
  end
endmodule