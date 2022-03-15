/* =========================================
* Top module wrapper of an accelerator role
*
* Author: Yisong Chang (changyisong@ict.ac.cn)
* Date: 29/01/2021
* Version: v0.0.1
*===========================================
*/

`timescale 10 ns / 1 ns

module accel_role (
  /* accelerator source clock */
  input        role_clk,
  input        role_resetn,

  /* memory interface clock */
  input        role_to_mem_clk,
  input        role_to_mem_resetn,

  /* potential interrupt signals */
  input  [8:0] shell_to_role_intr,

  /* UART Tx/Rx to SHELL */
  input        role_uart_rx,
  output       role_uart_tx,

  /* AXI4 master: 
  *  to SHELL DDR4 memory controller */
  output [39:0] axi_role_to_mem_araddr,
  output [1:0]  axi_role_to_mem_arburst,
  output [3:0]  axi_role_to_mem_arcache,
  output [7:0]  axi_role_to_mem_arlen,
  output [0:0]  axi_role_to_mem_arlock,
  output [2:0]  axi_role_to_mem_arprot,
  output [3:0]  axi_role_to_mem_arqos,
  input         axi_role_to_mem_arready,
  output [3:0]	axi_role_to_mem_arregion,
  output [2:0]	axi_role_to_mem_arsize,
  output        axi_role_to_mem_arvalid,
  output [39:0]	axi_role_to_mem_awaddr,
  output [1:0]	axi_role_to_mem_awburst,
  output [3:0]	axi_role_to_mem_awcache,
  output [7:0]	axi_role_to_mem_awlen,
  output [0:0]	axi_role_to_mem_awlock,
  output [2:0]	axi_role_to_mem_awprot,
  output [3:0]	axi_role_to_mem_awqos,
  input         axi_role_to_mem_awready,
  output [3:0]	axi_role_to_mem_awregion,
  output [2:0]	axi_role_to_mem_awsize,
  output        axi_role_to_mem_awvalid,
  output        axi_role_to_mem_bready,
  input  [1:0]  axi_role_to_mem_bresp,
  input         axi_role_to_mem_bvalid,
  input  [63:0] axi_role_to_mem_rdata,
  input         axi_role_to_mem_rlast,
  output        axi_role_to_mem_rready,
  input  [1:0]  axi_role_to_mem_rresp,
  input         axi_role_to_mem_rvalid,
  output [63:0] axi_role_to_mem_wdata,
  output        axi_role_to_mem_wlast,
  input         axi_role_to_mem_wready,
  output [7:0]  axi_role_to_mem_wstrb,
  output        axi_role_to_mem_wvalid,

  /* AXI4 master: 
  *  to SHELL peripherals */
  output [39:0] axi_role_to_shell_araddr,
  output [1:0]  axi_role_to_shell_arburst,
  output [3:0]  axi_role_to_shell_arcache,
  output [7:0]  axi_role_to_shell_arlen,
  output [0:0]  axi_role_to_shell_arlock,
  output [2:0]  axi_role_to_shell_arprot,
  output [3:0]  axi_role_to_shell_arqos,
  input         axi_role_to_shell_arready,
  output [3:0]	axi_role_to_shell_arregion,
  output [2:0]	axi_role_to_shell_arsize,
  output        axi_role_to_shell_arvalid,
  output [39:0]	axi_role_to_shell_awaddr,
  output [1:0]	axi_role_to_shell_awburst,
  output [3:0]	axi_role_to_shell_awcache,
  output [7:0]	axi_role_to_shell_awlen,
  output [0:0]	axi_role_to_shell_awlock,
  output [2:0]	axi_role_to_shell_awprot,
  output [3:0]	axi_role_to_shell_awqos,
  input         axi_role_to_shell_awready,
  output [3:0]	axi_role_to_shell_awregion,
  output [2:0]	axi_role_to_shell_awsize,
  output        axi_role_to_shell_awvalid,
  output        axi_role_to_shell_bready,
  input  [1:0]  axi_role_to_shell_bresp,
  input         axi_role_to_shell_bvalid,
  input  [63:0] axi_role_to_shell_rdata,
  input         axi_role_to_shell_rlast,
  output        axi_role_to_shell_rready,
  input  [1:0]  axi_role_to_shell_rresp,
  input         axi_role_to_shell_rvalid,
  output [63:0] axi_role_to_shell_wdata,
  output        axi_role_to_shell_wlast,
  input         axi_role_to_shell_wready,
  output [7:0]  axi_role_to_shell_wstrb,
  output        axi_role_to_shell_wvalid,

  /* AXI4 slave: 
  *  from SHELL to MMIO registers and memory coherent interface in role */
  input [39:0] axi_shell_to_role_araddr,
  input [1:0]  axi_shell_to_role_arburst,
  input [3:0]  axi_shell_to_role_arcache,
  input [7:0]  axi_shell_to_role_arlen,
  input [0:0]  axi_shell_to_role_arlock,
  input [2:0]  axi_shell_to_role_arprot,
  input [3:0]  axi_shell_to_role_arqos,
  input [5:0]  axi_shell_to_role_arid,
  output       axi_shell_to_role_arready,
  input [3:0]  axi_shell_to_role_arregion,
  input [2:0]  axi_shell_to_role_arsize,
  input        axi_shell_to_role_arvalid,
  input [39:0] axi_shell_to_role_awaddr,
  input [1:0]  axi_shell_to_role_awburst,
  input [3:0]  axi_shell_to_role_awcache,
  input [7:0]  axi_shell_to_role_awlen,
  input [0:0]  axi_shell_to_role_awlock,
  input [2:0]  axi_shell_to_role_awprot,
  input [3:0]  axi_shell_to_role_awqos,
  input [5:0]  axi_shell_to_role_awid,
  output       axi_shell_to_role_awready,
  input [3:0]  axi_shell_to_role_awregion,
  input [2:0]  axi_shell_to_role_awsize,
  input        axi_shell_to_role_awvalid,
  input        axi_shell_to_role_bready,
  output [1:0] axi_shell_to_role_bresp,
  output       axi_shell_to_role_bvalid,
  output [5:0] axi_shell_to_role_bid,
  output [63:0] axi_shell_to_role_rdata,
  output       axi_shell_to_role_rlast,
  input        axi_shell_to_role_rready,
  output [1:0] axi_shell_to_role_rresp,
  output       axi_shell_to_role_rvalid,
  output [5:0] axi_shell_to_role_rid,
  input [63:0] axi_shell_to_role_wdata,
  input        axi_shell_to_role_wlast,
  output       axi_shell_to_role_wready,
  input [7:0]  axi_shell_to_role_wstrb,
  input        axi_shell_to_role_wvalid
);

 endmodule
