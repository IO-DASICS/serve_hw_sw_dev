module qdma_ep_axis_wrapper(
    axi_aclk,
    axi_aresetn,
    
    s_axis_h2c_0_err,
    s_axis_h2c_0_mdata,
    s_axis_h2c_0_mty,
    s_axis_h2c_0_port_id,
    s_axis_h2c_0_qid,
    s_axis_h2c_0_tcrc,
    s_axis_h2c_0_tdata,
    s_axis_h2c_0_tlast,
    s_axis_h2c_0_tready,
    s_axis_h2c_0_tvalid,
    s_axis_h2c_0_zero_byte,

    m_axis_h2c_tdest,
    m_axis_h2c_tdata,
    m_axis_h2c_tlast,
    m_axis_h2c_tready,
    m_axis_h2c_tvalid,
    m_axis_h2c_tkeep
);

  input         s_axis_h2c_0_err;
  input [31:0]  s_axis_h2c_0_mdata;
  input [5:0]   s_axis_h2c_0_mty;
  input [2:0]   s_axis_h2c_0_port_id;
  input [10:0]  s_axis_h2c_0_qid;
  input [31:0]  s_axis_h2c_0_tcrc;
  input [511:0] s_axis_h2c_0_tdata;
  input         s_axis_h2c_0_tlast;
  output        s_axis_h2c_0_tready;
  input         s_axis_h2c_0_tvalid;
  input         s_axis_h2c_0_zero_byte;

  output [3:0]  m_axis_h2c_tdest;
  output [511:0]m_axis_h2c_tdata;
  output        m_axis_h2c_tlast;
  input         m_axis_h2c_tready;
  output        m_axis_h2c_tvalid;
  output [63:0] m_axis_h2c_tkeep;

  assign m_axis_h2c_tdest  = s_axis_h2c_0_qid[6:3]; 
  assign m_axis_h2c_tdata  = s_axis_h2c_0_tdata;
  assign m_axis_h2c_tlast  = s_axis_h2c_0_tlast;
  assign m_axis_h2c_tvalid = s_axis_h2c_0_tvalid;
  assign m_axis_h2c_tkeep  = 64'hFFFFFFFFFFFFFFFF;
  assign s_axis_h2c_0_tready = m_axis_h2c_tready;

endmodule