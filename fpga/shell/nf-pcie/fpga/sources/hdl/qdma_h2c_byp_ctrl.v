module qdma_h2c_byp_ctrl (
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

    input [511:0] s_axis_h2c_byp_in_tdata,
    input         s_axis_h2c_byp_in_tlast,
    output        s_axis_h2c_byp_in_tready,
    input         s_axis_h2c_byp_in_tvalid,
    input [63:0]  s_axis_h2c_byp_in_tkeep,

    input [255:0]h2c_byp_out_0_dsc,
    input h2c_byp_out_0_st_mm,
    input [1:0]h2c_byp_out_0_dsc_sz,
    input [10:0]h2c_byp_out_0_qid,
    input h2c_byp_out_0_error,
    input [7:0]h2c_byp_out_0_func,
    input [15:0]h2c_byp_out_0_cidx,
    input [2:0]h2c_byp_out_0_port_id,
    input [2:0]h2c_byp_out_0_fmt,
    input h2c_byp_out_0_valid,
    output h2c_byp_out_0_ready,

    output [7:0]  m_axis_h2c_byp_out_tdest,
    output [511:0]m_axis_h2c_byp_out_tdata,
    output reg    m_axis_h2c_byp_out_tlast,
    input         m_axis_h2c_byp_out_tready,
    output        m_axis_h2c_byp_out_tvalid,
    output [63:0] m_axis_h2c_byp_out_tkeep,
    output [ 7:0] m_axis_h2c_byp_out_tid,

    output [31:0] cidx_regs
);
    wire has_avilable_bd;
    reg count;
    reg [9:0] cidx[63:0];
    reg [9:0] used_cidx[63:0];
    wire [9:0] next_used_cidx;

    always @ (posedge axi_aclk)
    begin
        if (~axi_aresetn) 
        begin
            m_axis_h2c_byp_out_tlast <= 1'b0;
            count <= 1'b0;
        end
        else if (h2c_byp_out_0_dsc_sz == 2'd3 && count == 2'd0) 
        begin
            m_axis_h2c_byp_out_tlast <= 1'b0;
            count <= 1'b1;
        end
        else
        begin
            m_axis_h2c_byp_out_tlast <= 1'b1;
            count <= 1'b0;
        end
    end

    always @ (posedge axi_aclk)
    begin
        if (~axi_aresetn)
        begin
            cidx[0] <= 10'b0; cidx[1] <= 10'b0; cidx[2] <= 10'b0; cidx[3] <= 10'b0; cidx[4] <= 10'b0;
            cidx[5] <= 10'b0; cidx[6] <= 10'b0; cidx[7] <= 10'b0; cidx[8] <= 10'b0; cidx[9] <= 10'b0;
            cidx[10] <= 10'b0; cidx[11] <= 10'b0; cidx[12] <= 10'b0; cidx[13] <= 10'b0; cidx[14] <= 10'b0;
            cidx[15] <= 10'b0; cidx[16] <= 10'b0; cidx[17] <= 10'b0; cidx[18] <= 10'b0; cidx[19] <= 10'b0;
            cidx[20] <= 10'b0; cidx[21] <= 10'b0; cidx[22] <= 10'b0; cidx[23] <= 10'b0; cidx[24] <= 10'b0;
            cidx[25] <= 10'b0; cidx[26] <= 10'b0; cidx[27] <= 10'b0; cidx[28] <= 10'b0; cidx[29] <= 10'b0;
            cidx[30] <= 10'b0; cidx[31] <= 10'b0; cidx[32] <= 10'b0; cidx[33] <= 10'b0; cidx[34] <= 10'b0;
            cidx[35] <= 10'b0; cidx[36] <= 10'b0; cidx[37] <= 10'b0; cidx[38] <= 10'b0; cidx[39] <= 10'b0;
            cidx[40] <= 10'b0; cidx[41] <= 10'b0; cidx[42] <= 10'b0; cidx[43] <= 10'b0; cidx[44] <= 10'b0;
            cidx[45] <= 10'b0; cidx[46] <= 10'b0; cidx[47] <= 10'b0; cidx[48] <= 10'b0; cidx[49] <= 10'b0;
            cidx[50] <= 10'b0; cidx[51] <= 10'b0; cidx[52] <= 10'b0; cidx[53] <= 10'b0; cidx[54] <= 10'b0;
            cidx[55] <= 10'b0; cidx[56] <= 10'b0; cidx[57] <= 10'b0; cidx[58] <= 10'b0; cidx[59] <= 10'b0;
            cidx[50] <= 10'b0; cidx[61] <= 10'b0; cidx[62] <= 10'b0; cidx[63] <= 10'b0;
        end
        else if (h2c_byp_out_0_ready & h2c_byp_out_0_valid)
        begin
            cidx[h2c_byp_out_0_qid] <= h2c_byp_out_0_cidx[9:0];
        end
    end

    always @ (posedge axi_aclk)
    begin
        if (~axi_aresetn)
        begin
            used_cidx[0] <= 10'b0; used_cidx[1] <= 10'b0; used_cidx[2] <= 10'b0; used_cidx[3] <= 10'b0; used_cidx[4] <= 10'b0;
            used_cidx[5] <= 10'b0; used_cidx[6] <= 10'b0; used_cidx[7] <= 10'b0; used_cidx[8] <= 10'b0; used_cidx[9] <= 10'b0;
            used_cidx[10] <= 10'b0; used_cidx[11] <= 10'b0; used_cidx[12] <= 10'b0; used_cidx[13] <= 10'b0; used_cidx[14] <= 10'b0;
            used_cidx[15] <= 10'b0; used_cidx[16] <= 10'b0; used_cidx[17] <= 10'b0; used_cidx[18] <= 10'b0; used_cidx[19] <= 10'b0;
            used_cidx[20] <= 10'b0; used_cidx[21] <= 10'b0; used_cidx[22] <= 10'b0; used_cidx[23] <= 10'b0; used_cidx[24] <= 10'b0;
            used_cidx[25] <= 10'b0; used_cidx[26] <= 10'b0; used_cidx[27] <= 10'b0; used_cidx[28] <= 10'b0; used_cidx[29] <= 10'b0;
            used_cidx[30] <= 10'b0; used_cidx[31] <= 10'b0; used_cidx[32] <= 10'b0; used_cidx[33] <= 10'b0; used_cidx[34] <= 10'b0;
            used_cidx[35] <= 10'b0; used_cidx[36] <= 10'b0; used_cidx[37] <= 10'b0; used_cidx[38] <= 10'b0; used_cidx[39] <= 10'b0;
            used_cidx[40] <= 10'b0; used_cidx[41] <= 10'b0; used_cidx[42] <= 10'b0; used_cidx[43] <= 10'b0; used_cidx[44] <= 10'b0;
            used_cidx[45] <= 10'b0; used_cidx[46] <= 10'b0; used_cidx[47] <= 10'b0; used_cidx[48] <= 10'b0; used_cidx[49] <= 10'b0;
            used_cidx[50] <= 10'b0; used_cidx[51] <= 10'b0; used_cidx[52] <= 10'b0; used_cidx[53] <= 10'b0; used_cidx[54] <= 10'b0;
            used_cidx[55] <= 10'b0; used_cidx[56] <= 10'b0; used_cidx[57] <= 10'b0; used_cidx[58] <= 10'b0; used_cidx[59] <= 10'b0;
            used_cidx[50] <= 10'b0; used_cidx[61] <= 10'b0; used_cidx[62] <= 10'b0; used_cidx[63] <= 10'b0;
        end
        else if (h2c_byp_in_st_0_ready & h2c_byp_in_st_0_valid)
        begin
            used_cidx[h2c_byp_in_st_0_qid] <= next_used_cidx;
        end
    end

    /* encapsulation of AR signals to QDMA bypass BD format 
     * 96-bit length single-beat packet
     * 95:32  64-bit bypass BD address
     * 31:30  2-bit reserved zero
     * 29:14  16-bit bypass BD length
     * 13:11  3-bit bypass port ID (i.e., ARID)
     * 10: 0  11-bit bypass BD qid 
     */
    assign next_used_cidx = (used_cidx[h2c_byp_in_st_0_qid] + 1) % 10'd1023;
    assign has_avilable_bd = used_cidx[h2c_byp_in_st_0_qid] != cidx[h2c_byp_in_st_0_qid];
    assign h2c_byp_in_st_0_addr = {16'b0, s_axis_h2c_byp_in_tdata[47:0]};
    assign h2c_byp_in_st_0_qid = s_axis_h2c_byp_in_tdata[74:64];
    assign h2c_byp_in_st_0_port_id = s_axis_h2c_byp_in_tdata[77:75];
    assign h2c_byp_in_st_0_len = s_axis_h2c_byp_in_tdata[93:78];
    assign h2c_byp_in_st_0_cidx = {6'b0, next_used_cidx};
    assign h2c_byp_in_st_0_func = 8'b0;

    assign h2c_byp_in_st_0_valid = s_axis_h2c_byp_in_tvalid;
    assign s_axis_h2c_byp_in_tready = h2c_byp_in_st_0_ready;

    assign h2c_byp_in_st_0_eop = 1'b1;
    assign h2c_byp_in_st_0_sop = 1'b1;

    assign h2c_byp_in_st_0_mrkr_req = 1'b0;
    assign h2c_byp_in_st_0_no_dma = 1'b0;
    assign h2c_byp_in_st_0_error = 1'b0;
    assign h2c_byp_in_st_0_sdi = used_cidx[h2c_byp_in_st_0_qid] % 10'd64 == 0; // TODO: Should be 0 in the future

    assign m_axis_h2c_byp_out_tdest = 8'h1F;
    assign m_axis_h2c_byp_out_tid = m_axis_h2c_byp_out_tdest;
    assign m_axis_h2c_byp_out_tvalid = h2c_byp_out_0_valid;
    assign h2c_byp_out_0_ready = m_axis_h2c_byp_out_tready;
    assign m_axis_h2c_byp_out_tkeep = 64'hFFFFFFFFFFFFFFFF;

    assign m_axis_h2c_byp_out_tdata[255:0] = h2c_byp_out_0_dsc;
    assign m_axis_h2c_byp_out_tdata[256] = h2c_byp_out_0_st_mm;
    assign m_axis_h2c_byp_out_tdata[257] = h2c_byp_out_0_error;
    assign m_axis_h2c_byp_out_tdata[260:258] = h2c_byp_out_0_port_id;
    assign m_axis_h2c_byp_out_tdata[263:261] = h2c_byp_out_0_fmt;
    assign m_axis_h2c_byp_out_tdata[274:264] = h2c_byp_out_0_qid;
    assign m_axis_h2c_byp_out_tdata[276:275] = h2c_byp_out_0_dsc_sz;
    assign m_axis_h2c_byp_out_tdata[303:288] = h2c_byp_out_0_cidx;
    assign m_axis_h2c_byp_out_tdata[311:304] = h2c_byp_out_0_func;
    assign m_axis_h2c_byp_out_tdata[321:312] = used_cidx[h2c_byp_out_0_qid];

    assign cidx_regs[15:0] = {6'b0, used_cidx[22]};
    assign cidx_regs[31:16] = {6'b0, cidx[22]};

endmodule
