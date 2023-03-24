module qdma_h2c_byp_in_from_axis (
    input axi_aclk,
    input axi_aresetn,

    output [63:0]h2c_byp_in_st_0_addr,
    output [15:0]h2c_byp_in_st_0_len,
    output h2c_byp_in_st_0_sop,
    output h2c_byp_in_st_0_eop,
    output h2c_byp_in_st_0_sdi,
    output h2c_byp_in_st_0_mrkr_req,
    output h2c_byp_in_st_0_no_dma,
    output [10:0]h2c_byp_in_st_0_qid,
    output h2c_byp_in_st_0_error,
    output [7:0]h2c_byp_in_st_0_func,
    output [15:0]h2c_byp_in_st_0_cidx,
    output [2:0]h2c_byp_in_st_0_port_id,
    output h2c_byp_in_st_0_valid,
    input h2c_byp_in_st_0_ready,

    input [3:0]   s_axis_c2h_tdest,
    input [511:0] s_axis_c2h_tdata,
    input         s_axis_c2h_tlast,
    output        s_axis_c2h_tready,
    input         s_axis_c2h_tvalid,
    input [63:0]  s_axis_c2h_tkeep,
    input [7:0]   s_axis_c2h_tid
);
    reg packet_started;

    always @(posedge axi_aclk)
    begin
        if (s_axis_c2h_tready & s_axis_c2h_tvalid)
        begin
            packet_started <= ~s_axis_c2h_tlast;
        end
    end

    assign h2c_byp_in_st_0_addr = s_axis_c2h_tdata[63:0];
    assign h2c_byp_in_st_0_len = s_axis_c2h_tdata[79:64];
    assign h2c_byp_in_st_0_cidx = s_axis_c2h_tdata[95:80];
    assign h2c_byp_in_st_0_qid = 11'h3F;
    assign h2c_byp_in_st_0_func = s_axis_c2h_tdata[103:96];
    assign h2c_byp_in_st_0_port_id = s_axis_c2h_tdata[106:104];

    assign h2c_byp_in_st_0_valid = s_axis_c2h_tvalid;
    assign s_axis_c2h_tready = h2c_byp_in_st_0_ready;

    assign h2c_byp_in_st_0_eop = s_axis_c2h_tready & s_axis_c2h_tvalid & s_axis_c2h_tlast;
    assign h2c_byp_in_st_0_sop = s_axis_c2h_tready & s_axis_c2h_tvalid & ~packet_started;

    assign h2c_byp_in_st_0_mrkr_req = 1'b0;
    assign h2c_byp_in_st_0_no_dma = 1'b0;
    assign h2c_byp_in_st_0_error = 1'b0;
    assign h2c_byp_in_st_0_sdi = 1'b1; // TODO: Should be 0 in the future

endmodule