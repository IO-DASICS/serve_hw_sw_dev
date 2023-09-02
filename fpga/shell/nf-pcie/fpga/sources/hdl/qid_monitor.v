module qid_monitor(
    input          clk,
    input          resetn,
    input  [ 10:0] qid,
    output [127:0] qid_mon_group     
);
    reg [127:0] qid_mon_group_reg;

    always @ (posedge clk) begin
        if (~resetn) begin
            qid_mon_group_reg <= 128'b0;
        end else begin
            qid_mon_group_reg[qid] = 1'b1;
        end
    end

    assign qid_mon_group = qid_mon_group_reg;

endmodule