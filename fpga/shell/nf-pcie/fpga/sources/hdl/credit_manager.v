module credit_manager (
    input           axi_aclk,
    input           axi_aresetn,

    input           tm_dsc_sts_vld,
    output          tm_dsc_sts_rdy,
    input           tm_dsc_sts_byp,
    input           tm_dsc_sts_dir,
    input           tm_dsc_sts_mm,
    input [10:0]    tm_dsc_sts_qid,
    input [15:0]    tm_dsc_sts_avl,
    input           tm_dsc_sts_qinv,
    input           tm_dsc_sts_qen,
    input           tm_dsc_sts_irq_arm,
    input           tm_dsc_sts_error,
    input [15:0]    tm_dsc_sts_pidx,
    input [2:0]     tm_dsc_sts_port_id,
    
    output          dsc_crdt_in_vld,
    input           dsc_crdt_in_rdy,
    output          dsc_crdt_in_dir,
    output          dsc_crdt_in_fence,
    output [10:0]   dsc_crdt_in_qid,
    output [15:0]   dsc_crdt_in_crdt,

    output          crdt_fifo_wr_en,
    output [18:0]   crdt_fifo_din,
    output          crdt_fifo_rd_en,
    input [18:0]    crdt_fifo_dout,
    input           crdt_fifo_empty,
    input           crdt_fifo_full
);
    wire [2:0]      tm_qid;
    wire [2:0]      crdt_qid;
    reg [15:0]      prev_pidx[7:0];

    always @ (posedge axi_aclk) begin
        if (~axi_aresetn) begin
            prev_pidx[0] <= 16'd0; prev_pidx[1] <= 16'd0; prev_pidx[2] <= 16'd0; prev_pidx[3] <= 16'd0;
            prev_pidx[4] <= 16'd0; prev_pidx[5] <= 16'd0; prev_pidx[6] <= 16'd0; prev_pidx[7] <= 16'd0;
        end else if (dsc_crdt_in_vld & dsc_crdt_in_rdy) begin
            prev_pidx[crdt_qid] <= crdt_fifo_dout[15:0];
        end
    end

    assign tm_qid = tm_dsc_sts_qid - 11'd9;
    assign crdt_qid = crdt_fifo_dout[18:16];

    assign tm_dsc_sts_rdy = ~crdt_fifo_full;

    assign dsc_crdt_in_vld = ~crdt_fifo_empty;
    assign dsc_crdt_in_dir = 1'b1; // C2H
    assign dsc_crdt_in_fence = 1'b0;
    assign dsc_crdt_in_qid = {8'b0, crdt_qid} + 11'd9;
    assign dsc_crdt_in_crdt = crdt_fifo_dout[15:0] - prev_pidx[crdt_qid];

    assign crdt_fifo_wr_en = tm_dsc_sts_vld & tm_dsc_sts_rdy;
    assign crdt_fifo_din[15:0] = tm_dsc_sts_pidx;
    assign crdt_fifo_din[18:16] = tm_qid;
    assign crdt_fifo_rd_en = dsc_crdt_in_vld & dsc_crdt_in_rdy;
endmodule