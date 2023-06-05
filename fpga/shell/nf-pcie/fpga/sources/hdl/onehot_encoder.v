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
        case (in)
            3'd0: out = ZERO;
            3'd1: out = ONE;
            3'd2: out = TWO;
            3'd3: out = THREE;
            3'd4: out = FOUR;
            3'd5: out = FIVE;
            3'd6: out = SIX;
            default: out = SEVEN;
        endcase
    end
endmodule
