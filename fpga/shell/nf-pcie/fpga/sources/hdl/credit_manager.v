module credit_manager (
    input           axi_aclk,
    input           axi_aresetn,

    input           tm_dsc_sts_0_vld,
    output          tm_dsc_sts_0_rdy,
    input           tm_dsc_sts_0_byp,
    input           tm_dsc_sts_0_dir,
    input           tm_dsc_sts_0_mm,
    input [10:0]    tm_dsc_sts_0_qid,
    input [15:0]    tm_dsc_sts_0_avl,
    input           tm_dsc_sts_0_qinv,
    input           tm_dsc_sts_0_qen,
    input           tm_dsc_sts_0_irq_arm,
    input           tm_dsc_sts_0_error,
    input [13:0]    tm_dsc_sts_0_pidx,
    input [2:0]     tm_dsc_sts_0_port_id,
    
    output          dsc_crdt_in_0_vld,
    input           dsc_crdt_in_0_rdy,
    output          dsc_crdt_in_0_dir,
    output          dsc_crdt_in_0_fence,
    output [10:0]   dsc_crdt_in_0_qid,
    output [13:0]   dsc_crdt_in_0_crdt,

    output          crdt_fifo_wr_en,
    output [16:0]   crdt_fifo_din,
    output          crdt_fifo_rd_en,
    input [16:0]    crdt_fifo_dout,
    input           crdt_fifo_empty,
    input           crdt_fifo_full
);
    wire [2:0]      tm_qid;
    wire [2:0]      crdt_qid;
    reg [13:0]      prev_pidx[7:0];

    always @ (posedge axi_aclk) begin
        if (~axi_aresetn) begin
            prev_pidx[0] <= 14'd0; prev_pidx[1] <= 14'd0; prev_pidx[2] <= 14'd0; prev_pidx[3] <= 14'd0;
            prev_pidx[4] <= 14'd0; prev_pidx[5] <= 14'd0; prev_pidx[6] <= 14'd0; prev_pidx[7] <= 14'd0;
        end else if (dsc_crdt_in_0_vld & dsc_crdt_in_0_rdy) begin
            prev_pidx[crdt_qid] <= crdt_fifo_dout[13:0];
        end
    end

    assign tm_qid = tm_dsc_sts_0_qid - 11'd9;
    assign crdt_qid = crdt_fifo_dout[16:14];

    assign tm_dsc_sts_0_rdy = ~crdt_fifo_full;

    assign dsc_crdt_in_0_vld = ~crdt_fifo_empty;
    assign dsc_crdt_in_0_dir = 1'b1; // C2H
    assign dsc_crdt_in_0_fence = 1'b0;
    assign dsc_crdt_in_0_qid = {8'b0, crdt_qid} + 11'd9;
    assign dsc_crdt_in_0_crdt = crdt_fifo_dout[13:0] - prev_pidx[crdt_qid];

    assign crdt_fifo_wr_en = tm_dsc_sts_0_vld & tm_dsc_sts_0_rdy;
    assign crdt_fifo_din[13:0] = tm_dsc_sts_0_pidx;
    assign crdt_fifo_din[16:14] = tm_qid;
    assign crdt_fifo_rd_en = dsc_crdt_in_0_vld & dsc_crdt_in_0_rdy;
endmodule