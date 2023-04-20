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
    output [ 7:0] m_axis_h2c_byp_out_tid
);
    wire has_avilable_bd;
    reg count;
    reg [9:0] cidx[63:0];
    reg [9:0] used_cidx[63:0];
    wire [9:0] next_used_cidx;

    always @ (posedge axi_aclk)
    begin
        if (axi_aresetn) 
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
        if (h2c_byp_out_0_ready & h2c_byp_out_0_valid)
        begin
            cidx[h2c_byp_out_0_qid] <= h2c_byp_out_0_cidx[9:0];
        end
    end

    always @ (posedge axi_aclk)
    begin
        if (h2c_byp_in_st_0_ready & h2c_byp_in_st_0_valid)
        begin
            used_cidx[h2c_byp_in_st_0_qid] <= next_used_cidx;
        end
    end

    genvar i;
    generate  
        for (i = 0; i < 64; i = i + 1) begin
            always @ (posedge axi_aclk)
            begin
                if (axi_aresetn)
                begin
                    used_cidx[i] <= 10'b0;
                    cidx[i] <= 10'b0;
                end
            end
        end
    endgenerate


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

endmodule
