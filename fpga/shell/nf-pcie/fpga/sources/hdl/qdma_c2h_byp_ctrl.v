module qdma_c2h_byp_ctrl (
    input axi_aclk,
    input axi_aresetn,

    output [63:0]c2h_byp_in_st_0_addr,
    output [10:0]c2h_byp_in_st_0_qid,
    output c2h_byp_in_st_0_error,
    output [7:0]c2h_byp_in_st_0_func,
    output [2:0]c2h_byp_in_st_0_port_id,
    output [6:0]c2h_byp_in_st_0_pfch_tag,
    output c2h_byp_in_st_0_valid,
    input c2h_byp_in_st_0_ready,

    input [511:0] s_axis_c2h_byp_in_tdata,
    input         s_axis_c2h_byp_in_tlast,
    output        s_axis_c2h_byp_in_tready,
    input         s_axis_c2h_byp_in_tvalid,
    input [63:0]  s_axis_c2h_byp_in_tkeep,

    input [255:0]c2h_byp_out_0_dsc,
    input c2h_byp_out_0_st_mm,
    input [1:0]c2h_byp_out_0_dsc_sz,
    input [10:0]c2h_byp_out_0_qid,
    input c2h_byp_out_0_error,
    input [7:0]c2h_byp_out_0_func,
    input [15:0]c2h_byp_out_0_cidx,
    input [2:0]c2h_byp_out_0_port_id,
    input [6:0]c2h_byp_out_0_pfch_tag,
    input [2:0]c2h_byp_out_0_fmt,
    input c2h_byp_out_0_valid,
    output c2h_byp_out_0_ready,

    output [7:0]  m_axis_c2h_byp_out_tdest,
    output [511:0]m_axis_c2h_byp_out_tdata,
    output reg    m_axis_c2h_byp_out_tlast,
    input         m_axis_c2h_byp_out_tready,
    output        m_axis_c2h_byp_out_tvalid,
    output [63:0] m_axis_c2h_byp_out_tkeep,
    output [ 7:0] m_axis_c2h_byp_out_tid,

    input c2h_byp_in_should_send,
    output c2h_byp_in_sent,

    input [31:0] pfch_tag_lsb,
    input [31:0] pfch_tag_msb,

    output [31:0] cidx_regs,

    output [31:0] byp_out_count_lsb,
    output [31:0] byp_out_count_msb
);
    wire has_avilable_bd;
    reg count;
    reg [6:0] cidx[7:0];
    reg [6:0] used_cidx[7:0];
    reg [15:0] byp_out_count[3:0];
    wire [6:0] pfch_tag[7:0];
    wire [6:0] next_used_cidx;

    wire [3:0] out_data_qid;
    wire [3:0] in_data_qid;

    assign out_data_qid = c2h_byp_out_0_qid - 11'd9;
    assign in_data_qid = c2h_byp_in_st_0_qid - 11'd9;

    assign byp_out_count_msb[31:16] = byp_out_count[3];
    assign byp_out_count_msb[15:0] = byp_out_count[2];
    assign byp_out_count_lsb[31:16] = byp_out_count[1];
    assign byp_out_count_lsb[15:0] = byp_out_count[0];

    always @ (posedge axi_aclk)
    begin
        if (~axi_aresetn) 
        begin
            m_axis_c2h_byp_out_tlast <= 1'b0;
            count <= 1'b0;
        end
        else if (c2h_byp_out_0_dsc_sz == 2'd3 && count == 2'd0) 
        begin
            m_axis_c2h_byp_out_tlast <= 1'b0;
            count <= 1'b1;
        end
        else
        begin
            m_axis_c2h_byp_out_tlast <= 1'b1;
            count <= 1'b0;
        end
    end

    always @ (posedge axi_aclk)
    begin
        if (~axi_aresetn)
        begin
            byp_out_count[0] <= 15'b0; byp_out_count[1] <= 15'b0; byp_out_count[2] <= 15'b0; byp_out_count[3] <= 15'b0;
        end
        else if (c2h_byp_out_0_ready & c2h_byp_out_0_valid)
        begin
            byp_out_count[out_data_qid] <= byp_out_count[out_data_qid] + 1;
        end
    end

    always @ (posedge axi_aclk)
    begin
        if (~axi_aresetn)
        begin
            cidx[0] <= 7'b0; cidx[1] <= 7'b0; cidx[2] <= 7'b0; cidx[3] <= 7'b0;
            cidx[4] <= 7'b0; cidx[5] <= 7'b0; cidx[6] <= 7'b0; cidx[7] <= 7'b0;
        end
        else if (c2h_byp_out_0_ready & c2h_byp_out_0_valid)
        begin
            cidx[out_data_qid] <= c2h_byp_out_0_cidx[6:0];
        end
    end

    always @ (posedge axi_aclk)
    begin
        if (~axi_aresetn)
        begin
            used_cidx[0] <= 7'b0; used_cidx[1] <= 7'b0; used_cidx[2] <= 7'b0; used_cidx[3] <= 7'b0;
            used_cidx[4] <= 7'b0; used_cidx[5] <= 7'b0; used_cidx[6] <= 7'b0; used_cidx[7] <= 7'b0;
        end
        else if (c2h_byp_in_st_0_ready & c2h_byp_in_st_0_valid)
        begin
            used_cidx[in_data_qid] <= next_used_cidx;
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
    assign next_used_cidx = used_cidx[in_data_qid] + 1;
    assign has_avilable_bd = used_cidx[in_data_qid] != cidx[in_data_qid];
    assign c2h_byp_in_st_0_addr = {16'b0, s_axis_c2h_byp_in_tdata[47:0]};
    assign c2h_byp_in_st_0_qid = s_axis_c2h_byp_in_tdata[74:64];
    assign c2h_byp_in_st_0_port_id = s_axis_c2h_byp_in_tdata[77:75];
    assign c2h_byp_in_st_0_pfch_tag = pfch_tag[in_data_qid];
    assign c2h_byp_in_st_0_func = 8'b0;

    assign c2h_byp_in_st_0_valid = s_axis_c2h_byp_in_tvalid & c2h_byp_in_should_send;
    assign s_axis_c2h_byp_in_tready = c2h_byp_in_st_0_ready & c2h_byp_in_should_send;

    assign c2h_byp_in_st_0_error = 1'b0;

    assign m_axis_c2h_byp_out_tdest = 8'h1E;
    assign m_axis_c2h_byp_out_tid = 8'h22;
    assign m_axis_c2h_byp_out_tvalid = c2h_byp_out_0_valid;
    assign c2h_byp_out_0_ready = m_axis_c2h_byp_out_tready;
    assign m_axis_c2h_byp_out_tkeep = 64'hFFFFFFFFFFFFFFFF;

    assign m_axis_c2h_byp_out_tdata[255:0] = c2h_byp_out_0_dsc;
    assign m_axis_c2h_byp_out_tdata[256] = c2h_byp_out_0_st_mm;
    assign m_axis_c2h_byp_out_tdata[257] = c2h_byp_out_0_error;
    assign m_axis_c2h_byp_out_tdata[260:258] = c2h_byp_out_0_port_id;
    assign m_axis_c2h_byp_out_tdata[263:261] = c2h_byp_out_0_fmt;
    assign m_axis_c2h_byp_out_tdata[274:264] = out_data_qid;
    assign m_axis_c2h_byp_out_tdata[276:275] = c2h_byp_out_0_dsc_sz;
    assign m_axis_c2h_byp_out_tdata[303:288] = c2h_byp_out_0_cidx;
    assign m_axis_c2h_byp_out_tdata[311:304] = c2h_byp_out_0_func;
    assign m_axis_c2h_byp_out_tdata[321:312] = used_cidx[out_data_qid];
    assign m_axis_c2h_byp_out_tdata[328:322] = pfch_tag[out_data_qid];

    assign cidx_regs[15:0] = {6'b0, used_cidx[22]};
    assign cidx_regs[31:16] = {6'b0, cidx[22]};

    assign c2h_byp_in_sent = c2h_byp_in_st_0_valid & s_axis_c2h_byp_in_tready;

    assign pfch_tag[0] = pfch_tag_lsb[6:0];
    assign pfch_tag[1] = pfch_tag_lsb[13:8];
    assign pfch_tag[2] = pfch_tag_lsb[22:16];
    assign pfch_tag[3] = pfch_tag_lsb[30:24];
    assign pfch_tag[4] = pfch_tag_msb[6:0];
    assign pfch_tag[5] = pfch_tag_msb[13:8];
    assign pfch_tag[6] = pfch_tag_msb[22:16];
    assign pfch_tag[7] = pfch_tag_msb[30:24];

endmodule
