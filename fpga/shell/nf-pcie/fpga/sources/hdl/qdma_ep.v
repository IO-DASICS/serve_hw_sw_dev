//Copyright 1986-2020 Xilinx, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2020.2_AR75986 (lin64) Build 3064766 Wed Nov 18 09:12:47 MST 2020
//Date        : Fri Sep  9 14:43:24 2022
//Host        : ict-RH2288H-V3 running 64-bit Ubuntu 16.04.7 LTS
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
    pcie_ep_rxn,
    pcie_ep_rxp,
    pcie_ep_txn,
    pcie_ep_txp,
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
  input [15:0]pcie_ep_rxn;
  input [15:0]pcie_ep_rxp;
  output [15:0]pcie_ep_txn;
  output [15:0]pcie_ep_txp;
  input sys_clk;
  input sys_clk_gt;
  input sys_rst_n;

endmodule
