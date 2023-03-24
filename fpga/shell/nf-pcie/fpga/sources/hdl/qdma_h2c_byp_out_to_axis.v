module qdma_h2c_byp_out_to_axis (
    input axi_aclk,
    input axi_aresetn,
    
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

    output [7:0]  m_axis_h2c_tdest,
    output [511:0]m_axis_h2c_tdata,
    output reg    m_axis_h2c_tlast,
    input         m_axis_h2c_tready,
    output        m_axis_h2c_tvalid,
    output [63:0] m_axis_h2c_tkeep,
    output [ 7:0] m_axis_h2c_tid
);
    reg count;

    always @ (posedge axi_aclk)
    begin
        if (h2c_byp_out_0_dsc_sz == 2'd3 && count == 2'd0) 
        begin
            m_axis_h2c_tlast <= 1'b0;
            count <= 1'b1;
        end
        else
        begin
            m_axis_h2c_tlast <= 1'b1;
            count <= 1'b0;
        end
    end

    assign m_axis_h2c_tdest = 8'h3F;
    assign m_axis_h2c_tvalid = h2c_byp_out_0_valid;
    assign h2c_byp_out_0_ready = m_axis_h2c_tready;
    assign m_axis_h2c_tkeep = 64'hFFFFFFFFFFFFFFFF;

    assign m_axis_h2c_tdata[255:0] = h2c_byp_out_0_dsc;
    assign m_axis_h2c_tdata[256] = h2c_byp_out_0_st_mm;
    assign m_axis_h2c_tdata[257] = h2c_byp_out_0_error;
    assign m_axis_h2c_tdata[260:258] = h2c_byp_out_0_port_id;
    assign m_axis_h2c_tdata[263:261] = h2c_byp_out_0_fmt;
    assign m_axis_h2c_tdata[274:264] = h2c_byp_out_0_qid;
    assign m_axis_h2c_tdata[276:275] = h2c_byp_out_0_dsc_sz;
    assign m_axis_h2c_tdata[303:288] = h2c_byp_out_0_cidx;
    assign m_axis_h2c_tdata[311:304] = h2c_byp_out_0_func;
    
endmodule