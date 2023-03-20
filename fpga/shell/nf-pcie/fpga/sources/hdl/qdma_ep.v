//Copyright 1986-2020 Xilinx, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2020.2_AR75986 (lin64) Build 3064766 Wed Nov 18 09:12:47 MST 2020
//Date        : Tue Nov  8 01:55:12 2022
//Host        : 888dd5ba7f59 running 64-bit Ubuntu 22.04.1 LTS
//Command     : generate_target pcie_ep_wrapper.bd
//Design      : pcie_ep_wrapper
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

module qdma_ep
   (M_AXI_BRIDGE_0_araddr,
    M_AXI_BRIDGE_0_arburst,
    M_AXI_BRIDGE_0_arcache,
    M_AXI_BRIDGE_0_arid,
    M_AXI_BRIDGE_0_arlen,
    M_AXI_BRIDGE_0_arlock,
    M_AXI_BRIDGE_0_arprot,
    M_AXI_BRIDGE_0_arready,
    M_AXI_BRIDGE_0_arsize,
    M_AXI_BRIDGE_0_aruser,
    M_AXI_BRIDGE_0_arvalid,
    M_AXI_BRIDGE_0_awaddr,
    M_AXI_BRIDGE_0_awburst,
    M_AXI_BRIDGE_0_awcache,
    M_AXI_BRIDGE_0_awid,
    M_AXI_BRIDGE_0_awlen,
    M_AXI_BRIDGE_0_awlock,
    M_AXI_BRIDGE_0_awprot,
    M_AXI_BRIDGE_0_awready,
    M_AXI_BRIDGE_0_awsize,
    M_AXI_BRIDGE_0_awuser,
    M_AXI_BRIDGE_0_awvalid,
    M_AXI_BRIDGE_0_bid,
    M_AXI_BRIDGE_0_bready,
    M_AXI_BRIDGE_0_bresp,
    M_AXI_BRIDGE_0_bvalid,
    M_AXI_BRIDGE_0_rdata,
    M_AXI_BRIDGE_0_rid,
    M_AXI_BRIDGE_0_rlast,
    M_AXI_BRIDGE_0_rready,
    M_AXI_BRIDGE_0_rresp,
    M_AXI_BRIDGE_0_rvalid,
    M_AXI_BRIDGE_0_wdata,
    M_AXI_BRIDGE_0_wlast,
    M_AXI_BRIDGE_0_wready,
    M_AXI_BRIDGE_0_wstrb,
    M_AXI_BRIDGE_0_wvalid,
    axi_aclk,
    axi_aresetn,
    m_axis_h2c_0_err,
    m_axis_h2c_0_mdata,
    m_axis_h2c_0_mty,
    m_axis_h2c_0_port_id,
    m_axis_h2c_0_qid,
    m_axis_h2c_0_tcrc,
    m_axis_h2c_0_tdata,
    m_axis_h2c_0_tlast,
    m_axis_h2c_0_tready,
    m_axis_h2c_0_tvalid,
    m_axis_h2c_0_zero_byte,
    pcie_ep_rxn,
    pcie_ep_rxp,
    pcie_ep_txn,
    pcie_ep_txp,
    s_axis_c2h_0_ctrl_has_cmpt,
    s_axis_c2h_0_ctrl_len,
    s_axis_c2h_0_ctrl_marker,
    s_axis_c2h_0_ctrl_port_id,
    s_axis_c2h_0_ctrl_qid,
    s_axis_c2h_0_ecc,
    s_axis_c2h_0_mty,
    s_axis_c2h_0_tcrc,
    s_axis_c2h_0_tdata,
    s_axis_c2h_0_tlast,
    s_axis_c2h_0_tready,
    s_axis_c2h_0_tvalid,
    s_axis_c2h_cmpt_0_cmpt_type,
    s_axis_c2h_cmpt_0_col_idx,
    s_axis_c2h_cmpt_0_data,
    s_axis_c2h_cmpt_0_dpar,
    s_axis_c2h_cmpt_0_err_idx,
    s_axis_c2h_cmpt_0_marker,
    s_axis_c2h_cmpt_0_no_wrb_marker,
    s_axis_c2h_cmpt_0_port_id,
    s_axis_c2h_cmpt_0_qid,
    s_axis_c2h_cmpt_0_size,
    s_axis_c2h_cmpt_0_tready,
    s_axis_c2h_cmpt_0_tvalid,
    s_axis_c2h_cmpt_0_user_trig,
    s_axis_c2h_cmpt_0_wait_pld_pkt_id,
    sys_clk,
    sys_clk_gt,
    sys_rst_n);
  output [63:0]M_AXI_BRIDGE_0_araddr;
  output [1:0]M_AXI_BRIDGE_0_arburst;
  output [3:0]M_AXI_BRIDGE_0_arcache;
  output [3:0]M_AXI_BRIDGE_0_arid;
  output [7:0]M_AXI_BRIDGE_0_arlen;
  output M_AXI_BRIDGE_0_arlock;
  output [2:0]M_AXI_BRIDGE_0_arprot;
  input M_AXI_BRIDGE_0_arready;
  output [2:0]M_AXI_BRIDGE_0_arsize;
  output [54:0]M_AXI_BRIDGE_0_aruser;
  output M_AXI_BRIDGE_0_arvalid;
  output [63:0]M_AXI_BRIDGE_0_awaddr;
  output [1:0]M_AXI_BRIDGE_0_awburst;
  output [3:0]M_AXI_BRIDGE_0_awcache;
  output [3:0]M_AXI_BRIDGE_0_awid;
  output [7:0]M_AXI_BRIDGE_0_awlen;
  output M_AXI_BRIDGE_0_awlock;
  output [2:0]M_AXI_BRIDGE_0_awprot;
  input M_AXI_BRIDGE_0_awready;
  output [2:0]M_AXI_BRIDGE_0_awsize;
  output [54:0]M_AXI_BRIDGE_0_awuser;
  output M_AXI_BRIDGE_0_awvalid;
  input [3:0]M_AXI_BRIDGE_0_bid;
  output M_AXI_BRIDGE_0_bready;
  input [1:0]M_AXI_BRIDGE_0_bresp;
  input M_AXI_BRIDGE_0_bvalid;
  input [511:0]M_AXI_BRIDGE_0_rdata;
  input [3:0]M_AXI_BRIDGE_0_rid;
  input M_AXI_BRIDGE_0_rlast;
  output M_AXI_BRIDGE_0_rready;
  input [1:0]M_AXI_BRIDGE_0_rresp;
  input M_AXI_BRIDGE_0_rvalid;
  output [511:0]M_AXI_BRIDGE_0_wdata;
  output M_AXI_BRIDGE_0_wlast;
  input M_AXI_BRIDGE_0_wready;
  output [63:0]M_AXI_BRIDGE_0_wstrb;
  output M_AXI_BRIDGE_0_wvalid;
  output axi_aclk;
  output axi_aresetn;
  output m_axis_h2c_0_err;
  output [31:0]m_axis_h2c_0_mdata;
  output [5:0]m_axis_h2c_0_mty;
  output [2:0]m_axis_h2c_0_port_id;
  output [10:0]m_axis_h2c_0_qid;
  output [31:0]m_axis_h2c_0_tcrc;
  output [511:0]m_axis_h2c_0_tdata;
  output m_axis_h2c_0_tlast;
  input m_axis_h2c_0_tready;
  output m_axis_h2c_0_tvalid;
  output m_axis_h2c_0_zero_byte;
  input [15:0]pcie_ep_rxn;
  input [15:0]pcie_ep_rxp;
  output [15:0]pcie_ep_txn;
  output [15:0]pcie_ep_txp;
  input s_axis_c2h_0_ctrl_has_cmpt;
  input [15:0]s_axis_c2h_0_ctrl_len;
  input s_axis_c2h_0_ctrl_marker;
  input [2:0]s_axis_c2h_0_ctrl_port_id;
  input [10:0]s_axis_c2h_0_ctrl_qid;
  input [6:0]s_axis_c2h_0_ecc;
  input [5:0]s_axis_c2h_0_mty;
  input [31:0]s_axis_c2h_0_tcrc;
  input [511:0]s_axis_c2h_0_tdata;
  input s_axis_c2h_0_tlast;
  output s_axis_c2h_0_tready;
  input s_axis_c2h_0_tvalid;
  input [1:0]s_axis_c2h_cmpt_0_cmpt_type;
  input [2:0]s_axis_c2h_cmpt_0_col_idx;
  input [511:0]s_axis_c2h_cmpt_0_data;
  input [15:0]s_axis_c2h_cmpt_0_dpar;
  input [2:0]s_axis_c2h_cmpt_0_err_idx;
  input s_axis_c2h_cmpt_0_marker;
  input s_axis_c2h_cmpt_0_no_wrb_marker;
  input [2:0]s_axis_c2h_cmpt_0_port_id;
  input [10:0]s_axis_c2h_cmpt_0_qid;
  input [1:0]s_axis_c2h_cmpt_0_size;
  output s_axis_c2h_cmpt_0_tready;
  input s_axis_c2h_cmpt_0_tvalid;
  input s_axis_c2h_cmpt_0_user_trig;
  input [15:0]s_axis_c2h_cmpt_0_wait_pld_pkt_id;
  input sys_clk;
  input sys_clk_gt;
  input sys_rst_n;

endmodule
