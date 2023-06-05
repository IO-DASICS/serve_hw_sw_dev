module onehot_encoder (
    input  [2:0] in,
    output reg [7:0] out
);
    parameter ZERO  = 8'b00000001,
              ONE   = 8'b00000010,
              TWO   = 8'b00000100,
              THREE = 8'b00001000,
              FOUR  = 8'b00010000,
              FIVE  = 8'b00100000,
              SIX   = 8'b01000000,
              SEVEN = 8'b10000000;
    
    always @(*)
    begin
        out = 8'b1 << in;
    end
endmodule
