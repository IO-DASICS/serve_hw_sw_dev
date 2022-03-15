#========================================================
# Vivado BD design auto run script for mpsoc
# Based on Vivado 2019.1
# Author: Yisong Chang (changyisong@ict.ac.cn)
# Date: 09/06/2020
#========================================================

namespace eval mpsoc_bd_val {
	set design_name mpsoc
	set bd_prefix ${mpsoc_bd_val::design_name}_
	set pr_num ${::role_num}
	set pr_max 5
}


# If you do not already have an existing IP Integrator design open,
# you can create a design using the following command:
#    create_bd_design $design_name

# Creating design if needed
set errMsg ""
set nRet 0

set cur_design [current_bd_design -quiet]
set list_cells [get_bd_cells -quiet]

if { ${mpsoc_bd_val::design_name} eq "" } {
   # USE CASES:
   #    1) Design_name not set

   set errMsg "Please set the variable <design_name> to a non-empty value."
   set nRet 1

} elseif { ${cur_design} ne "" && ${list_cells} eq "" } {
   # USE CASES:
   #    2): Current design opened AND is empty AND names same.
   #    3): Current design opened AND is empty AND names diff; design_name NOT in project.
   #    4): Current design opened AND is empty AND names diff; design_name exists in project.

   if { $cur_design ne ${mpsoc_bd_val::design_name} } {
      common::send_msg_id "BD_TCL-001" "INFO" "Changing value of <design_name> from <${mpsoc_bd_val::design_name}> to <$cur_design> since current design is empty."
      set design_name [get_property NAME $cur_design]
   }
   common::send_msg_id "BD_TCL-002" "INFO" "Constructing design in IPI design <$cur_design>..."

} elseif { ${cur_design} ne "" && $list_cells ne "" && $cur_design eq ${mpsoc_bd_val::design_name} } {
   # USE CASES:
   #    5) Current design opened AND has components AND same names.

   set errMsg "Design <${mpsoc_bd_val::design_name}> already exists in your project, please set the variable <design_name> to another value."
   set nRet 1
} elseif { [get_files -quiet ${mpsoc_bd_val::design_name}.bd] ne "" } {
   # USE CASES: 
   #    6) Current opened design, has components, but diff names, design_name exists in project.
   #    7) No opened design, design_name exists in project.

   set errMsg "Design <${mpsoc_bd_val::design_name}> already exists in your project, please set the variable <design_name> to another value."
   set nRet 2

} else {
   # USE CASES:
   #    8) No opened design, design_name not in project.
   #    9) Current opened design, has components, but diff names, design_name not in project.

   common::send_msg_id "BD_TCL-003" "INFO" "Currently there is no design <${mpsoc_bd_val::design_name}> in project, so creating one..."

   create_bd_design ${mpsoc_bd_val::design_name}

   common::send_msg_id "BD_TCL-004" "INFO" "Making design <${mpsoc_bd_val::design_name}> as current_bd_design."
   current_bd_design ${mpsoc_bd_val::design_name}

}

common::send_msg_id "BD_TCL-005" "INFO" "Currently the variable <design_name> is equal to \"${mpsoc_bd_val::design_name}\"."

if { $nRet != 0 } {
   catch {common::send_msg_id "BD_TCL-114" "ERROR" $errMsg}
   return $nRet
}

##################################################################
# DESIGN PROCs
##################################################################

# Procedure to create entire design; Provide argument to make
# procedure reusable. If parentCell is "", will use root.
proc create_root_design { parentCell } {

  variable script_folder

  if { $parentCell eq "" } {
     set parentCell [get_bd_cells /]
  }

  # Get object for parentCell
  set parentObj [get_bd_cells $parentCell]
  if { $parentObj == "" } {
     catch {common::send_msg_id "BD_TCL-100" "ERROR" "Unable to find parent cell <$parentCell>!"}
     return
  }

  # Make sure parentObj is hier blk
  set parentType [get_property TYPE $parentObj]
  if { $parentType ne "hier" } {
     catch {common::send_msg_id "BD_TCL-101" "ERROR" "Parent <$parentObj> has TYPE = <$parentType>. Expected to be <hier>."}
     return
  }

  # Save current instance; Restore later
  set oldCurInst [current_bd_instance .]

  # Set parent object as current
  current_bd_instance $parentObj

#=============================================
# Create IP blocks
#=============================================

  # Create instance: Zynq MPSoC
  set zynq_mpsoc [ create_bd_cell -type ip -vlnv xilinx.com:ip:zynq_ultra_ps_e:3.3 zynq_mpsoc ]
  apply_bd_automation -rule xilinx.com:bd_rule:zynq_ultra_ps_e -config {apply_board_preset "1"} $zynq_mpsoc
  set_property -dict [ list CONFIG.PSU__USE__M_AXI_GP0 {1} \
				CONFIG.PSU__USE__M_AXI_GP1 {1} \
				CONFIG.PSU__USE__M_AXI_GP2 {1} \
				CONFIG.PSU__USE__S_AXI_GP2 {1} \
				CONFIG.PSU__USE__S_AXI_GP3 {1} \
				CONFIG.PSU__USE__S_AXI_GP4 {1} \
				CONFIG.PSU__USE__S_AXI_GP5 {1} \
				CONFIG.PSU__USE__S_AXI_GP6 {1} \
				CONFIG.PSU__MAXIGP0__DATA_WIDTH {128} \
				CONFIG.PSU__MAXIGP1__DATA_WIDTH {128} \
				CONFIG.PSU__MAXIGP2__DATA_WIDTH {32} \
				CONFIG.PSU__SAXIGP2__DATA_WIDTH {128} \
				CONFIG.PSU__SAXIGP3__DATA_WIDTH {128} \
				CONFIG.PSU__SAXIGP4__DATA_WIDTH {128} \
				CONFIG.PSU__SAXIGP5__DATA_WIDTH {128} \
				CONFIG.PSU__SAXIGP6__DATA_WIDTH {64} \
				CONFIG.PSU__CRL_APB__PL0_REF_CTRL__FREQMHZ {125} \
				CONFIG.PSU__FPGA_PL1_ENABLE {1} \
				CONFIG.PSU__CRL_APB__PL1_REF_CTRL__FREQMHZ {250} \
				CONFIG.PSU__FPGA_PL2_ENABLE {1} \
				CONFIG.PSU__CRL_APB__PL2_REF_CTRL__FREQMHZ {100} \
				CONFIG.PSU__USE__IRQ0 {1} \
				CONFIG.PSU__IRQ_P2F_UART0__INT {1} \
				CONFIG.PSU__IRQ_P2F_SDIO0__INT {1} \
				CONFIG.PSU__IRQ_P2F_SDIO1__INT {1} \
				CONFIG.PSU__IRQ_P2F_ENT0__INT {1} \
				CONFIG.PSU__IRQ_P2F_ENT3__INT {1} \
				CONFIG.PSU__HIGH_ADDRESS__ENABLE {1} \
				CONFIG.PSU__EXPAND__UPPER_LPS_SLAVES {1} \
				CONFIG.PSU__EXPAND__LOWER_LPS_SLAVES {1} ] $zynq_mpsoc

  # Create instance: AXI PCIe Root Complex
  # axi_ctl_resetn deasserted after 2 cycles of Phy Ready in root port mode
  # as indicated in pg194
  set xdma_rp_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:xdma:4.1 xdma_rp_0 ]
  set_property -dict [ list CONFIG.mode_selection {Advanced} \
				CONFIG.device_port_type {Root_Port_of_PCI_Express_Root_Complex} \
				CONFIG.functional_mode {AXI Bridge} \
				CONFIG.dma_reset_source_sel {Phy_Ready} \
				CONFIG.en_gt_selection {true} \
				CONFIG.pl_link_cap_max_link_width {X4} \
				CONFIG.pl_link_cap_max_link_speed {8.0_GT/s} \
				CONFIG.axi_addr_width {40} \
				CONFIG.pf0_class_code_sub {04} \
				CONFIG.pf0_bar0_enabled {false} \
				CONFIG.axibar2pciebar_0 {0x00000000B8000000} \
				CONFIG.c_s_axi_supports_narrow_burst {false} \
				CONFIG.plltype {QPLL1} \
				CONFIG.msi_rx_pin_en {true} \
				CONFIG.pcie_blk_locn {X1Y1} \
				CONFIG.select_quad {GTH_Quad_228} \
				CONFIG.BASEADDR {0x00000000} \
				CONFIG.HIGHADDR {0x007FFFFF} ] $xdma_rp_0

  # Create instance: AXI PCIe Root Complex
  set xdma_rp_1 [ create_bd_cell -type ip -vlnv xilinx.com:ip:xdma:4.1 xdma_rp_1 ]
  set_property -dict [ list CONFIG.mode_selection {Advanced} \
				CONFIG.device_port_type {Root_Port_of_PCI_Express_Root_Complex} \
				CONFIG.functional_mode {AXI Bridge} \
				CONFIG.dma_reset_source_sel {Phy_Ready} \
				CONFIG.en_gt_selection {true} \
				CONFIG.pl_link_cap_max_link_width {X4} \
				CONFIG.pl_link_cap_max_link_speed {8.0_GT/s} \
				CONFIG.axi_addr_width {40} \
				CONFIG.pf0_class_code_sub {04} \
				CONFIG.pf0_bar0_enabled {false} \
				CONFIG.axibar2pciebar_0 {0x00000000B8100000} \
				CONFIG.c_s_axi_supports_narrow_burst {false} \
				CONFIG.plltype {QPLL1} \
				CONFIG.msi_rx_pin_en {true} \
				CONFIG.pcie_blk_locn {X1Y2} \
				CONFIG.select_quad {GTH_Quad_229} \
				CONFIG.BASEADDR {0x00000000} \
				CONFIG.HIGHADDR {0x007FFFFF} ] $xdma_rp_1

  # Create instance: DDR4 MIG leveraged by ROLE
  set ddr4_mig [ create_bd_cell -type ip -vlnv xilinx.com:ip:ddr4:2.2 ddr4_mig ]
  set_property -dict [ list CONFIG.C0.DDR4_isCustom {false} \
      CONFIG.C0.DDR4_TimePeriod {1250} \
      CONFIG.C0.DDR4_InputClockPeriod {10000} \
      CONFIG.C0.DDR4_MemoryType {SODIMMs} \
      CONFIG.C0.DDR4_MemoryPart {MTA16ATF2G64HZ-2G3} \
      CONFIG.C0.DDR4_CasLatency {12} \
      CONFIG.C0.DDR4_AxiDataWidth {512} \
      CONFIG.System_Clock {No_Buffer} ] $ddr4_mig

  # Create instance: Address Concat for MMIO port of PCIe RP #1
  set xlconcat_rp_1_mmio_ar [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlconcat:2.1 xlconcat_rp_1_mmio_ar ]
  set_property -dict [list CONFIG.NUM_PORTS {1} CONFIG.IN0_WIDTH {23}] $xlconcat_rp_1_mmio_ar

  set xlconcat_rp_1_mmio_aw [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlconcat:2.1 xlconcat_rp_1_mmio_aw ]
  set_property -dict [list CONFIG.NUM_PORTS {1} CONFIG.IN0_WIDTH {23}] $xlconcat_rp_1_mmio_aw

  # Create instance: AXI IC for AXI-MM interfaces of ARMv8 M_HPM0_FPD
  set axi_ic_zynq_m_hpm0_fpd [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_interconnect:2.1 axi_ic_zynq_m_hpm0_fpd ]
  set_property -dict [ list CONFIG.NUM_MI {2} \
                       CONFIG.NUM_SI {1} ] $axi_ic_zynq_m_hpm0_fpd

  # Create instance: AXI IC for AXI-MM interfaces of ARMv8 M_HPM1_FPD
  set axi_ic_zynq_m_hpm1_fpd [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_interconnect:2.1 axi_ic_zynq_m_hpm1_fpd ]
  set_property -dict [ list CONFIG.NUM_MI {2} \
                       CONFIG.NUM_SI {1} ] $axi_ic_zynq_m_hpm1_fpd

  # Create instance: AXI IC for AXI-MM interfaces of PCIe RC DMA
  # S00    : PCIe #0 RP DMA port
  # S01    : PCIe #1 RP DMA port
  # M00    : To AXI_SHELL_TO_ROLE of ROLE #0
  # M01    : To M_HP0_FPD - M_HP3_FPD
  set axi_ic_pcie_rc_dma [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_interconnect:2.1 axi_ic_pcie_rc_dma ]
  set_property -dict [ list CONFIG.NUM_MI {2} \
                       CONFIG.NUM_SI {2} \
		       CONFIG.M00_HAS_REGSLICE {1} \
		       CONFIG.STRATEGY {2} ] $axi_ic_pcie_rc_dma

  # Create instance: AXI IC for AXI-MM interfaces of PCIe RC BAR
  # M00-M01: dual PCIe RP port
  # S00    : AXI IC of ARMv8 M_HPM1_FPD
  # S01    : AXI_ROLE_TO_SHELL of ROLE #0  
  set axi_ic_pcie_rc_bar [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_interconnect:2.1 axi_ic_pcie_rc_bar ]
  set_property -dict [ list CONFIG.NUM_MI {2} \
                       CONFIG.NUM_SI {2} \
		       CONFIG.S00_HAS_REGSLICE {1} ] $axi_ic_pcie_rc_bar

  # Create instance: AXI IC for AXI-MM interfaces of AXI_ROLE_TO_SHELL
  # S00 - S04: AXI_ROLE_TO_SHELL of ROLE #0 - #4
  # M00: S_HPM0_LPD
  # M01: axi_ic_pcie_rc_bar
  # M02: axi_ic_pcie_rc_mmio
  set axi_ic_role_to_shell [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_interconnect:2.1 axi_ic_role_to_shell ]
  set_property -dict [ list CONFIG.NUM_MI {3} \
                       CONFIG.NUM_SI {5} \
		       CONFIG.S00_HAS_REGSLICE {1} ] $axi_ic_role_to_shell

  # Create instance: AXI IC for PS and PL DDR interface
  # S00    : From ROLE_TO_MEM of ROLE #0 - #4 (To PS and PL DDR)
  # S01    : From AXI IC of PCIe RP DMA (To PS DDR only)
  # S02    : From ARMv8 M_HPM0_FPD (To PL DDR only)
  # M00    : To PL DDR4 Memory
  # M01-M04: To HP0 - HP3 of ARMv8
  set axi_ic_ps_pl_ddr [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_interconnect:2.1 axi_ic_ps_pl_ddr ]
  set_property -dict [ list CONFIG.NUM_MI {5} \
                       CONFIG.NUM_SI {3} \
		       CONFIG.S00_HAS_REGSLICE {4} \
		       CONFIG.M01_HAS_REGSLICE {4} \
		       CONFIG.M02_HAS_REGSLICE {4} \
		       CONFIG.M03_HAS_REGSLICE {4} \
		       CONFIG.M04_HAS_REGSLICE {4} \
		       CONFIG.STRATEGY {2} ] $axi_ic_ps_pl_ddr

  # Create instance: AXI IC for PL DDR4 MEMORY access in each ROLE
  # supporting 5 ROLEs at most
  set axi_ic_role_to_mem [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_interconnect:2.1 axi_ic_role_to_mem ]
  set_property -dict [ list CONFIG.NUM_MI {1} \
                            CONFIG.NUM_SI {5} ] $axi_ic_role_to_mem

  # Create instance: AXI IC for AXI SHELL_TO_ROLE of ROLE #0
  # S00: ARMv8 M_HPM0_LPD (from AXI_IC_MMIO)
  # S01: ARMv8 M_HPM0_FPD (cache coherent interface for DUT)
  # S02: ARMv8 M_HPM1_FPD (cache coherent interface for DUT)
  # S03: AXI DMA IC of PCIe RPs
  # M00: ROLE #0 SHELL_TO_ROLE
  # M01: ROLE #0 decoupler bridge
  # M02: ROLE #0 AXI firewall of ROLE_TO_MEM
  set axi_ic_shell_to_role_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_interconnect:2.1 axi_ic_shell_to_role_0 ]
  set_property -dict [ list CONFIG.NUM_MI {3} \
                            CONFIG.NUM_SI {4} ] $axi_ic_shell_to_role_0

  # Create instance: AXI IC for AXI SHELL_TO_ROLE of other ROLEs (#1 - #4)
  # including 1 port to MMIO space, 1 port to PR decoupler 
  # and 1 port to AXI MI-mode firewall of each ROLE
  set axi_ic_shell_to_role [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_interconnect:2.1 axi_ic_shell_to_role ]
  set_property -dict [ list CONFIG.NUM_MI {12} \
                            CONFIG.NUM_SI {1} ] $axi_ic_shell_to_role

  # Create instance: AXI IC for AXI-Lite interface access via host
  # S00    : ARMv8 M_HPM0_LPD
  # S01    : ROLE_TO_SHELL from ROLE #0 (axi_ic_role_to_shell)
  # M00-M01: MMIO port of each PCIe RP
  # M02    : axi_ic_shell_mmio
  # M03    : axi_ic_shell_to_role_0
  # M04    : axi_ic_shell_to_role
  set axi_ic_mmio [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_interconnect:2.1 axi_ic_mmio ]
  set_property -dict [ list CONFIG.NUM_MI {5} \
                            CONFIG.NUM_SI {2} ] $axi_ic_mmio

  # Create instance: AXI IC for SHELL MMIO (axi_ic_shell_mmio)
  # including 5 shell UART controllers (at most) and 1 AXI interrupt controller
  set axi_ic_shell_mmio [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_interconnect:2.1 axi_ic_shell_mmio ]
  set_property -dict [ list CONFIG.NUM_MI {6} \
                            CONFIG.NUM_SI {1} ] $axi_ic_shell_mmio

  # Create instance: IBUFDS_GTE for PCIe RP #0 reference clock
  set pcie_rc_ref_clk_buf_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:util_ds_buf:2.1 pcie_rc_ref_clk_buf_0 ]
  set_property CONFIG.C_BUF_TYPE {IBUFDSGTE} $pcie_rc_ref_clk_buf_0

  # Create instance: IBUFDS_GTE for PCIe RP #1 reference clock
  set pcie_rc_ref_clk_buf_1 [ create_bd_cell -type ip -vlnv xilinx.com:ip:util_ds_buf:2.1 pcie_rc_ref_clk_buf_1 ]
  set_property CONFIG.C_BUF_TYPE {IBUFDSGTE} $pcie_rc_ref_clk_buf_1

  # Create instance: IBUFDS and BUFG for DDR4 MIG reference clock
  set ddr4_mig_sys_clk_ibuf [ create_bd_cell -type ip -vlnv xilinx.com:ip:util_ds_buf:2.1 ddr4_mig_sys_clk_ibuf ]
  set_property CONFIG.C_BUF_TYPE {IBUFDS} $ddr4_mig_sys_clk_ibuf

  set ddr4_mig_sys_clk_bufg [ create_bd_cell -type ip -vlnv xilinx.com:ip:util_ds_buf:2.1 ddr4_mig_sys_clk_bufg ]
  set_property CONFIG.C_BUF_TYPE {BUFG} $ddr4_mig_sys_clk_bufg

  # Create instance: PCIe RP 0 AXI sync. reset generation in pl_clk1 (250MHz) domain
  create_bd_cell -type ip -vlnv xilinx.com:ip:proc_sys_reset:5.0 pcie_rp_0_sync_reset

  # Create instance: PCIe RP 1 AXI sync. reset generation in pl_clk1 (250MHz) domain
  create_bd_cell -type ip -vlnv xilinx.com:ip:proc_sys_reset:5.0 pcie_rp_1_sync_reset

  # Create instance: PCIe RC AXI sync. reset generation in pl_clk1 (250MHz) domain
  create_bd_cell -type ip -vlnv xilinx.com:ip:proc_sys_reset:5.0 pcie_rc_sync_reset

  # Create instance: PL DDR MIG AXI sync. reset generation
  create_bd_cell -type ip -vlnv xilinx.com:ip:proc_sys_reset:5.0 ddr4_mig_sync_reset

  # Create instance: AXI sync. reset generation in pl_clk0 (125MHz) domain
  create_bd_cell -type ip -vlnv xilinx.com:ip:proc_sys_reset:5.0 pl_clk_0_sync_reset

  # Create instance: AXI sync. reset generation in pl_clk2 (100MHz) domain
  create_bd_cell -type ip -vlnv xilinx.com:ip:proc_sys_reset:5.0 pl_clk_2_sync_reset

  # Create instance: Fixed wrapper components for each ROLE
  set i 0
  while {$i < ${mpsoc_bd_val::pr_max}} {
	  set uart_ip_name uart_shell_$i
	  set uart_ctrl [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_uartlite:2.0 $uart_ip_name ]
	  set_property -dict [ list CONFIG.C_BAUDRATE {115200} ] $uart_ctrl

	  ## PR decouplers between one PR region and the FPGA SHELL
	  ## configured by ARMv8 software via AXI-Lite interface
	  set decoupler_name pr_decoupler_$i
	  set decoupler_ctrl [create_bd_cell -type ip -vlnv xilinx.com:ip:dfx_decoupler:1.0 $decoupler_name]
	  set_property -dict [list CONFIG.ALL_PARAMS { \
		  HAS_SIGNAL_CONTROL 0 \
		  HAS_SIGNAL_STATUS 1 \
		  HAS_AXI_LITE 1 \
		  INTF { \
			  resetn {ID 0 VLNV xilinx.com:signal:reset_rtl:1.0 MODE slave} \
		  }}] $decoupler_ctrl
			  
	  ## AXI shutdown manager between one PR region and the FPGA SHELL
	  ### AXI shell_to_role (shell as the master)
	  ### Return OKAY in B/R channel to SHELL master when PR bus interface is shutdown
	  set decoupler_name dfx_axi_shell_to_role_$i
	  set decoupler_ctrl [create_bd_cell -type ip -vlnv xilinx.com:ip:dfx_axi_shutdown_manager:1.0 $decoupler_name]
	  set_property -dict [list CONFIG.RESET_ACTIVE_LEVEL {0} \
		          CONFIG.RP_IS_MASTER {false} \
		          CONFIG.CTRL_INTERFACE_TYPE {0} \
		          CONFIG.DP_PROTOCOL {AXI4MM} \
		          CONFIG.DP_AXI_RESP {2} ] $decoupler_ctrl
		      
	  ### AXI role_to_shell (role as the master)
	  ### Keep valid signal (BACK_PRESSURE) until PR bus interface is open
	  set decoupler_name dfx_axi_role_to_shell_$i
	  set decoupler_ctrl [create_bd_cell -type ip -vlnv xilinx.com:ip:dfx_axi_shutdown_manager:1.0 $decoupler_name]
          set_property -dict [list CONFIG.RESET_ACTIVE_LEVEL {0} \
		          CONFIG.RP_IS_MASTER {true} \
			  CONFIG.CTRL_INTERFACE_TYPE {0} \
			  CONFIG.DP_PROTOCOL {AXI4MM} \
			  CONFIG.DP_AXI_RESP {3} ] $decoupler_ctrl
			  
	   ### AXI role_to_mem (role as the master)
	   ### Keep valid signal (BACK_PRESSURE) until PR bus interface is open
	   set decoupler_name dfx_axi_role_to_mem_$i
	   set decoupler_ctrl [create_bd_cell -type ip -vlnv xilinx.com:ip:dfx_axi_shutdown_manager:1.0 $decoupler_name]
	   set_property -dict [list CONFIG.RESET_ACTIVE_LEVEL {0} \
		          CONFIG.RP_IS_MASTER {true} \
			  CONFIG.CTRL_INTERFACE_TYPE {0} \
			  CONFIG.DP_PROTOCOL {AXI4MM} \
			  CONFIG.DP_AXI_RESP {3} \
			  CONFIG.DP_AXI_DATA_WIDTH {64} \
			  CONFIG.DP_AXI_ADDR_WIDTH {40} ] $decoupler_ctrl
			  
	   ### AXI firewall for role_to_mem (role as the master)
	   ### blocking invalid AXI transactions to PL_DDR_IC
	   set decoupler_name axi_fw_role_to_mem_$i
	   set decoupler_ctrl [create_bd_cell -type ip -vlnv xilinx.com:ip:axi_firewall:1.1 $decoupler_name]
	   set_property -dict [list CONFIG.PROTOCOL {AXI4} \
		          CONFIG.FIREWALL_MODE {SI_SIDE} \
			  CONFIG.DATA_WIDTH {64} \
			  CONFIG.ADDR_WIDTH {40} ] $decoupler_ctrl
			  
	   incr i 1
  }

  # Create instance: AXI interrupt controller for SHELL AXI UART
  set axi_uart_intc [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_intc:4.1 axi_uart_intc ]
  set_property -dict [ list CONFIG.C_IRQ_CONNECTION {1} \
      CONFIG.C_IRQ_IS_LEVEL {0} ] $axi_uart_intc

  # Create instance: VCC 
  set const_vcc [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 const_vcc ]
  set_property -dict [list CONFIG.CONST_WIDTH {1} \
      CONFIG.CONST_VAL {0x1} ] $const_vcc

  # Create instance: accelerator ROLE
  set i 0
  while {$i < ${mpsoc_bd_val::pr_num}} {

    ## ROLE PR region
    set role_name accel_role_$i
    set role_ctrl [ create_bd_cell -type ip -vlnv user.org:user:accel_role:1.0 $role_name ]

    incr i 1
  }

#=============================================
# Clock ports
#=============================================

  # gt differential reference clock for pcie rp #0
  set pcie_rc_gt_ref_clk_0 [ create_bd_intf_port -mode slave -vlnv xilinx.com:interface:diff_clock_rtl:1.0 pcie_rc_gt_ref_clk_0 ]
  set_property -dict [ list config.freq_hz {100000000} ] $pcie_rc_gt_ref_clk_0

  # gt differential reference clock for pcie rp #1
  set pcie_rc_gt_ref_clk_1 [ create_bd_intf_port -mode slave -vlnv xilinx.com:interface:diff_clock_rtl:1.0 pcie_rc_gt_ref_clk_1 ]
  set_property -dict [ list config.freq_hz {100000000} ] $pcie_rc_gt_ref_clk_1

  # Differential system clock for DDR4 MIG
  set ddr4_mig_sys_clk [ create_bd_intf_port -mode Slave -vlnv xilinx.com:interface:diff_clock_rtl:1.0 ddr4_mig_sys_clk ]
  set_property -dict [ list CONFIG.FREQ_HZ {100000000} ] $ddr4_mig_sys_clk

#=============================================
# Reset ports
#=============================================

  # PCIe RC perst
  create_bd_port -dir O -type rst pcie_rc_perstn_0
  create_bd_port -dir O -type rst pcie_rc_perstn_1

  # Create instance: PL resetn inverter
  set pl_reset_gen [ create_bd_cell -type ip -vlnv xilinx.com:ip:util_vector_logic:2.0 pl_reset_gen ]
  set_property -dict [ list CONFIG.C_OPERATION {not} \
				CONFIG.C_SIZE {1} ] $pl_reset_gen

#=============================================
# GT ports
#=============================================

  # PCIe RP Slots
  create_bd_port -dir I -from 3 -to 0 pcie_exp_rxn_0
  create_bd_port -dir I -from 3 -to 0 pcie_exp_rxp_0
  create_bd_port -dir O -from 3 -to 0 pcie_exp_txn_0
  create_bd_port -dir O -from 3 -to 0 pcie_exp_txp_0

  create_bd_port -dir I -from 3 -to 0 pcie_exp_rxn_1
  create_bd_port -dir I -from 3 -to 0 pcie_exp_rxp_1
  create_bd_port -dir O -from 3 -to 0 pcie_exp_txn_1
  create_bd_port -dir O -from 3 -to 0 pcie_exp_txp_1

#=============================================
# DDR4 pins
#=============================================
  
  create_bd_intf_port -mode Master -vlnv xilinx.com:interface:ddr4_rtl:1.0 c0_ddr4

#=============================================
# System clock connection
#=============================================

  # PCIe RP #0 reference clock (100MHz)
  connect_bd_intf_net -intf_net pcie_rc_gt_ref_clk_0 \
      [get_bd_intf_pins pcie_rc_gt_ref_clk_0] \
      [get_bd_intf_pins pcie_rc_ref_clk_buf_0/CLK_IN_D]

  connect_bd_net -net pcie_rc_ref_clk_0 \
      [get_bd_pins pcie_rc_ref_clk_buf_0/IBUF_DS_ODIV2] \
      [get_bd_pins xdma_rp_0/sys_clk]

  connect_bd_net -net pcie_rc_sys_clk_0 \
      [get_bd_pins pcie_rc_ref_clk_buf_0/IBUF_OUT] \
      [get_bd_pins xdma_rp_0/sys_clk_gt]

  # PCIe RP #1 reference clock (100MHz)
  connect_bd_intf_net -intf_net pcie_rc_gt_ref_clk_1 \
      [get_bd_intf_pins pcie_rc_gt_ref_clk_1] \
      [get_bd_intf_pins pcie_rc_ref_clk_buf_1/CLK_IN_D]

  connect_bd_net -net pcie_rc_ref_clk_1 \
      [get_bd_pins pcie_rc_ref_clk_buf_1/IBUF_DS_ODIV2] \
      [get_bd_pins xdma_rp_1/sys_clk]

  connect_bd_net -net pcie_rc_sys_clk_1 \
      [get_bd_pins pcie_rc_ref_clk_buf_1/IBUF_OUT] \
      [get_bd_pins xdma_rp_1/sys_clk_gt]

  # DDR4 memory controller reference clock (100MHz)
  connect_bd_intf_net -intf_net ddr4_mig_sys_clk_in \
      [get_bd_intf_pins ddr4_mig_sys_clk] \
      [get_bd_intf_pins ddr4_mig_sys_clk_ibuf/CLK_IN_D]

  connect_bd_net -net ddr4_mig_sys_clk_ibuf_out \
      [get_bd_pins ddr4_mig_sys_clk_ibuf/IBUF_OUT] \
      [get_bd_pins ddr4_mig_sys_clk_bufg/BUFG_I]

  connect_bd_net -net ddr4_mig_sys_clk_bufg_out \
      [get_bd_pins ddr4_mig_sys_clk_bufg/BUFG_O] \
      [get_bd_pins ddr4_mig/C0_sys_clk_i]

  # PCIe RP #0 AXI clock (250MHz)
  connect_bd_net -net pcie_axi_clk [get_bd_pins xdma_rp_0/axi_aclk] \
				[get_bd_pins axi_ic_pcie_rc_dma/S00_ACLK] \
				[get_bd_pins axi_ic_pcie_rc_bar/M00_ACLK] \
				[get_bd_pins axi_ic_mmio/M00_ACLK]

  # PCIe RP #1 AXI clock (250MHz)
  connect_bd_net -net pcie_axi_clk1 [get_bd_pins xdma_rp_1/axi_aclk] \
				[get_bd_pins axi_ic_pcie_rc_dma/S01_ACLK] \
				[get_bd_pins axi_ic_pcie_rc_bar/M01_ACLK] \
				[get_bd_pins axi_ic_mmio/M01_ACLK]

  # MPSoC pl_clk1 (250MHz) for PCIe RC S_AXI and M_AXI related interfaces
  # Sync. reset generation of MPSoC pl_clk1 (250MHz) for PCIe RP #0 and #1, respectively
  connect_bd_net -net pl_clk1_out [get_bd_pins zynq_mpsoc/pl_clk1] \
				[get_bd_pins axi_ic_zynq_m_hpm0_fpd/*ACLK] \
				[get_bd_pins zynq_mpsoc/maxihpm0_fpd_aclk] \
				[get_bd_pins axi_ic_shell_to_role_0/S01_ACLK] \
				[get_bd_pins axi_ic_ps_pl_ddr/S02_ACLK] \
				[get_bd_pins axi_ic_zynq_m_hpm1_fpd/*ACLK] \
				[get_bd_pins zynq_mpsoc/maxihpm1_fpd_aclk] \
				[get_bd_pins axi_ic_shell_to_role_0/S02_ACLK] \
				[get_bd_pins axi_ic_pcie_rc_bar/S00_ACLK] \
				[get_bd_pins axi_ic_pcie_rc_bar/ACLK] \
				[get_bd_pins axi_ic_ps_pl_ddr/ACLK] \
				[get_bd_pins axi_ic_ps_pl_ddr/S01_ACLK] \
				[get_bd_pins axi_ic_pcie_rc_dma/M01_ACLK] \
				[get_bd_pins axi_ic_ps_pl_ddr/M01_ACLK] \
				[get_bd_pins zynq_mpsoc/saxihp0_fpd_aclk] \
				[get_bd_pins axi_ic_ps_pl_ddr/M02_ACLK] \
				[get_bd_pins zynq_mpsoc/saxihp1_fpd_aclk] \
				[get_bd_pins axi_ic_ps_pl_ddr/M03_ACLK] \
				[get_bd_pins zynq_mpsoc/saxihp2_fpd_aclk] \
				[get_bd_pins axi_ic_ps_pl_ddr/M04_ACLK] \
				[get_bd_pins zynq_mpsoc/saxihp3_fpd_aclk] \
				[get_bd_pins axi_ic_pcie_rc_dma/ACLK] \
				[get_bd_pins axi_ic_shell_to_role_0/S03_ACLK] \
				[get_bd_pins axi_ic_pcie_rc_dma/M00_ACLK] \
				[get_bd_pins pcie_rp_0_sync_reset/slowest_sync_clk] \
				[get_bd_pins pcie_rp_1_sync_reset/slowest_sync_clk] \
				[get_bd_pins pcie_rc_sync_reset/slowest_sync_clk]

  # DDR4 controller ui clock (200MHz) for AXI IC and AXI interface
  connect_bd_net -net ddr4_ui_clk [get_bd_pins ddr4_mig/c0_ddr4_ui_clk] \
				[get_bd_pins axi_ic_ps_pl_ddr/M00_ACLK] \
				[get_bd_pins axi_ic_shell_to_role_0/M02_ACLK] \
				[get_bd_pins accel_role_0/role_to_mem_clk] \
				[get_bd_pins axi_ic_role_to_mem/*ACLK] \
				[get_bd_pins axi_ic_ps_pl_ddr/S00_ACLK] \
				[get_bd_pins axi_ic_ps_pl_ddr/M00_ACLK] \
				[get_bd_pins dfx_axi_role_to_mem_*/clk] \
				[get_bd_pins axi_fw_role_to_mem_*/aclk] \
				[get_bd_pins ddr4_mig_sync_reset/slowest_sync_clk]


  # MMIO AXI IC clock (pl_clk0: 125MHz)
  connect_bd_net -net pl_clk0_out [get_bd_pins zynq_mpsoc/pl_clk0] \
                                [get_bd_pins pl_clk_0_sync_reset/slowest_sync_clk] \
				[get_bd_pins axi_ic_role_to_shell/M00_ACLK] \
				[get_bd_pins zynq_mpsoc/saxi_lpd_aclk] \
				[get_bd_pins axi_ic_mmio/ACLK] \
				[get_bd_pins zynq_mpsoc/maxihpm0_lpd_aclk] \
				[get_bd_pins axi_ic_mmio/S00_ACLK] \
				[get_bd_pins axi_ic_mmio/M02_ACLK] \
				[get_bd_pins axi_ic_shell_mmio/S00_ACLK] \
				[get_bd_pins axi_ic_mmio/M03_ACLK] \
				[get_bd_pins axi_ic_shell_to_role_0/S00_ACLK] \
				[get_bd_pins axi_ic_mmio/M04_ACLK] \
				[get_bd_pins axi_ic_shell_to_role/S00_ACLK]

  # ROLE source clock (pl_clk2: 100MHz) leveraged in SHELL MMIO 
  # also used as the slowest clock to 
  # generate synchronized peripharal and interconnect reset signals 
  connect_bd_net -net pl_clk2_out [get_bd_pins zynq_mpsoc/pl_clk2] \
				[get_bd_pins pl_clk_2_sync_reset/slowest_sync_clk] \
				[get_bd_pins axi_ic_role_to_shell/M01_ACLK] \
				[get_bd_pins axi_ic_pcie_rc_bar/S01_ACLK] \
				[get_bd_pins axi_ic_role_to_shell/ACLK] \
				[get_bd_pins axi_ic_role_to_shell/S*_ACLK] \
				[get_bd_pins axi_ic_role_to_shell/M02_ACLK] \
				[get_bd_pins axi_ic_mmio/S01_ACLK] \
				[get_bd_pins axi_ic_shell_mmio/ACLK] \
				[get_bd_pins axi_ic_shell_mmio/M*_ACLK] \
				[get_bd_pins uart_shell_*/s_axi_aclk] \
				[get_bd_pins axi_uart_intc/s_axi_aclk] \
				[get_bd_pins axi_ic_shell_to_role_0/ACLK] \
				[get_bd_pins axi_ic_shell_to_role_0/M00_ACLK] \
				[get_bd_pins axi_ic_shell_to_role_0/M01_ACLK] \
				[get_bd_pins accel_role_0/role_clk] \
				[get_bd_pins axi_ic_shell_to_role/ACLK] \
				[get_bd_pins dfx_axi_shell_to_role_*/clk] \
				[get_bd_pins dfx_axi_role_to_shell_*/clk] \
				[get_bd_pins pr_decoupler_*/aclk]

  # ROLE source clock (pl_clk2: 100MHz) leveraged in SHELL MMIO 
  ## ROLE clock for each FPGA region
  # Currently, we use ROLE source clock for each region
  set i 1
  set pr_decoupler_base 0
  while {$i < ${mpsoc_bd_val::pr_max}} {

    if {$i < ${mpsoc_bd_val::pr_num}} {
	connect_bd_net -net pl_clk2_out \
		[get_bd_pins accel_role_$i/role_clk]
	
	# TODO: Reset signal of memory clock domain in each ROLE 
	connect_bd_net -net ddr4_ui_clk \
		[get_bd_pins accel_role_$i/role_to_mem_clk]
    }
    
    ## ROLE MMIO
    if {$pr_decoupler_base < 10} {
      connect_bd_net -net pl_clk2_out \
          [get_bd_pins axi_ic_shell_to_role/M0${pr_decoupler_base}_ACLK]
    } else {
      connect_bd_net -net pl_clk2_out \
          [get_bd_pins axi_ic_shell_to_role/M${pr_decoupler_base}_ACLK]
    }

    incr pr_decoupler_base 1

    ## ROLE PR decoupler
    if {$pr_decoupler_base < 10} {
      connect_bd_net -net pl_clk2_out \
          [get_bd_pins axi_ic_shell_to_role/M0${pr_decoupler_base}_ACLK]
    } else {
      connect_bd_net -net pl_clk2_out \
          [get_bd_pins axi_ic_shell_to_role/M${pr_decoupler_base}_ACLK]
    }

    incr pr_decoupler_base 1

    ## ROLE AXI firewall
    if {$pr_decoupler_base < 10} {
      connect_bd_net -net ddr4_ui_clk \
          [get_bd_pins axi_ic_shell_to_role/M0${pr_decoupler_base}_ACLK]
    } else {
      connect_bd_net -net ddr4_ui_clk \
          [get_bd_pins axi_ic_shell_to_role/M${pr_decoupler_base}_ACLK]
    }

    incr pr_decoupler_base 1
    
    incr i 1
  }

#=============================================
# System reset connection
#=============================================

  connect_bd_net [get_bd_pins const_vcc/dout] \
      [get_bd_pins pl_clk_0_sync_reset/dcm_locked] \
      [get_bd_pins pcie_rp_0_sync_reset/dcm_locked] \
      [get_bd_pins pcie_rp_1_sync_reset/dcm_locked]

  # System reset (active low) for AXI PCIe RC bridge and system reset firmware
  connect_bd_net -net pl_resetn0 [get_bd_pins zynq_mpsoc/pl_resetn0] \
				[get_bd_pins xdma_rp_0/sys_rst_n] \
				[get_bd_pins xdma_rp_1/sys_rst_n] \
				[get_bd_pins pcie_rc_sync_reset/ext_reset_in] \
				[get_bd_pins ddr4_mig_sync_reset/ext_reset_in] \
				[get_bd_pins pl_clk_0_sync_reset/ext_reset_in] \
				[get_bd_pins pl_clk_2_sync_reset/ext_reset_in]

  # System reset for PL DDR4 MIG (~system reset, active high)
  connect_bd_net -net pl_resetn0 [get_bd_pins pl_reset_gen/Op1]

  connect_bd_net -net pl_reset [get_bd_pins pl_reset_gen/Res] \
				[get_bd_pins ddr4_mig/sys_rst]

  # Reset for AXI interface of PCIe RP #0
  connect_bd_net -net pcie_rp_0_axi_aresetn [get_bd_pins xdma_rp_0/axi_aresetn] \
				[get_bd_pins axi_ic_pcie_rc_dma/S00_ARESETN] \
				[get_bd_pins axi_ic_pcie_rc_bar/M00_ARESETN] 

  connect_bd_net -net pcie_rp_0_axi_ctl_aresetn [get_bd_pins xdma_rp_0/axi_ctl_aresetn] \
				[get_bd_pins axi_ic_mmio/M00_ARESETN] \
				[get_bd_pins pcie_rp_0_sync_reset/ext_reset_in]

  # Reset for AXI interface of PCIe RP #1
  connect_bd_net -net pcie_rp_1_axi_aresetn [get_bd_pins xdma_rp_1/axi_aresetn] \
				[get_bd_pins axi_ic_pcie_rc_dma/S01_ARESETN] \
				[get_bd_pins axi_ic_pcie_rc_bar/M01_ARESETN] 

  connect_bd_net -net pcie_rp_1_axi_ctl_aresetn [get_bd_pins xdma_rp_1/axi_ctl_aresetn] \
				[get_bd_pins axi_ic_mmio/M01_ARESETN] \
				[get_bd_pins pcie_rp_1_sync_reset/ext_reset_in]

  # Reset for ARM-end AXI interface of PCIe RP-related functions
  ## Create instance: pcie_rc_dcm_locked_gen 
  set pcie_rc_dcm_locked_gen [ create_bd_cell -type ip -vlnv xilinx.com:ip:util_vector_logic:2.0 pcie_rc_dcm_locked_gen ]
  set_property -dict [list CONFIG.C_SIZE {1}] $pcie_rc_dcm_locked_gen

  connect_bd_net [get_bd_pins pcie_rc_dcm_locked_gen/Op1] \
        [get_bd_ports pcie_rc_perstn_0] \
        [get_bd_pins pcie_rp_0_sync_reset/peripheral_aresetn]

  connect_bd_net [get_bd_pins pcie_rc_dcm_locked_gen/Op2] \
        [get_bd_ports pcie_rc_perstn_1] \
        [get_bd_pins pcie_rp_1_sync_reset/peripheral_aresetn]

  connect_bd_net [get_bd_pins pcie_rc_dcm_locked_gen/Res] \
        [get_bd_pins pcie_rc_sync_reset/dcm_locked]

  connect_bd_net [get_bd_pins pcie_rc_sync_reset/peripheral_aresetn] \
				[get_bd_pins axi_ic_pcie_rc_dma/M00_ARESETN] \
				[get_bd_pins axi_ic_pcie_rc_dma/M01_ARESETN] \
				[get_bd_pins axi_ic_pcie_rc_bar/S00_ARESETN] \
				[get_bd_pins axi_ic_zynq_m_hpm0_fpd/*_ARESETN] \
				[get_bd_pins axi_ic_zynq_m_hpm1_fpd/*_ARESETN] \
				[get_bd_pins axi_ic_ps_pl_ddr/S01_ARESETN] \
				[get_bd_pins axi_ic_ps_pl_ddr/S02_ARESETN] \
				[get_bd_pins axi_ic_ps_pl_ddr/M01_ARESETN] \
				[get_bd_pins axi_ic_ps_pl_ddr/M02_ARESETN] \
				[get_bd_pins axi_ic_ps_pl_ddr/M03_ARESETN] \
				[get_bd_pins axi_ic_ps_pl_ddr/M04_ARESETN] \
				[get_bd_pins axi_ic_shell_to_role_0/S01_ARESETN] \
				[get_bd_pins axi_ic_shell_to_role_0/S02_ARESETN] \
				[get_bd_pins axi_ic_shell_to_role_0/S03_ARESETN]

  connect_bd_net [get_bd_pins pcie_rc_sync_reset/interconnect_aresetn] \
				[get_bd_pins axi_ic_pcie_rc_dma/ARESETN] \
				[get_bd_pins axi_ic_pcie_rc_bar/ARESETN] \
				[get_bd_pins axi_ic_zynq_m_hpm0_fpd/ARESETN] \
				[get_bd_pins axi_ic_zynq_m_hpm1_fpd/ARESETN] \
				[get_bd_pins axi_ic_ps_pl_ddr/ARESETN]

  # Reset signals for DDR4 MIG related AXI interfaces in MIG ui clock domain
  connect_bd_net -net mig_calib_done [get_bd_pins ddr4_mig/c0_init_calib_complete] \
        [get_bd_pins ddr4_mig_sync_reset/dcm_locked]

  connect_bd_net -net ddr4_mig_rstn [get_bd_pins ddr4_mig_sync_reset/peripheral_aresetn] \
                                [get_bd_pins ddr4_mig/c0_ddr4_aresetn] \
				[get_bd_pins axi_ic_shell_to_role_0/M02_ARESETN] \
				[get_bd_pins axi_ic_ps_pl_ddr/S00_ARESETN] \
				[get_bd_pins axi_ic_ps_pl_ddr/M00_ARESETN] \
				[get_bd_pins axi_ic_role_to_mem/*_ARESETN] \
				[get_bd_pins dfx_axi_role_to_mem_*/resetn] \
				[get_bd_pins axi_fw_role_to_mem_*/aresetn]

  connect_bd_net [get_bd_pins ddr4_mig_sync_reset/interconnect_aresetn] \
				[get_bd_pins axi_ic_role_to_mem/ARESETN]

  # Sync. reset in pl_clk0 (125MHz) domain
  connect_bd_net [get_bd_pins pl_clk_0_sync_reset/peripheral_aresetn] \
                                [get_bd_pins axi_ic_role_to_shell/M00_ARESETN] \
				[get_bd_pins axi_ic_mmio/S00_ARESETN] \
				[get_bd_pins axi_ic_mmio/M02_ARESETN] \
				[get_bd_pins axi_ic_shell_mmio/S00_ARESETN] \
				[get_bd_pins axi_ic_mmio/M03_ARESETN] \
				[get_bd_pins axi_ic_shell_to_role_0/S00_ARESETN] \
				[get_bd_pins axi_ic_mmio/M04_ARESETN] \
				[get_bd_pins axi_ic_shell_to_role/S00_ARESETN]

  connect_bd_net [get_bd_pins pl_clk_0_sync_reset/interconnect_aresetn] \
				[get_bd_pins axi_ic_mmio/ARESETN]

  # Sync. reset in pl_clk2 (100MHz) domain
  connect_bd_net [get_bd_pins const_vcc/dout] [get_bd_pins pl_clk_2_sync_reset/dcm_locked]
  
  ## ROLE source clock for wrappers of each FPGA PR region
  connect_bd_net -net role_clk_if_rstn \
        [get_bd_pins pl_clk_2_sync_reset/peripheral_aresetn] \
        [get_bd_pins axi_ic_role_to_shell/S*_ARESETN] \
        [get_bd_pins axi_ic_role_to_shell/M01_ARESETN] \
        [get_bd_pins axi_ic_role_to_shell/M02_ARESETN] \
        [get_bd_pins axi_ic_pcie_rc_bar/S01_ARESETN] \
	[get_bd_pins axi_ic_shell_mmio/M*_ARESETN] \
        [get_bd_pins uart_shell_*/s_axi_aresetn] \
        [get_bd_pins axi_uart_intc/s_axi_aresetn] \
	[get_bd_pins dfx_axi_shell_to_role_*/resetn] \
	[get_bd_pins dfx_axi_role_to_shell_*/resetn] \
	[get_bd_pins pr_decoupler_*/s_axi_reg_aresetn] \
	[get_bd_pins pr_decoupler_*/s_resetn_RST] \
	[get_bd_pins axi_ic_shell_to_role_0/M00_ARESETN] \
	[get_bd_pins axi_ic_shell_to_role_0/M01_ARESETN]

  connect_bd_net -net role_clk_ic_rstn \
        [get_bd_pins pl_clk_2_sync_reset/interconnect_aresetn] \
	[get_bd_pins axi_ic_shell_mmio/ARESETN] \
        [get_bd_pins axi_ic_shell_to_role_0/ARESETN] \
        [get_bd_pins axi_ic_shell_to_role/ARESETN] \
	[get_bd_pins axi_ic_role_to_shell/ARESETN]

  ## Reset signals for MMIO in each ROLE clock domain
  set i 0
  set pr_decoupler_base 0
  while {$i < ${mpsoc_bd_val::pr_max}} {
    set block_name one_bit_cdc
    set block_cell_name role_to_mem_reset_cdc_$i
    if { [catch {set u_one_bit_cdc [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
	    catch {common::send_msg_id "BD_TCL-105" "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
	    return 1
    } elseif { $u_one_bit_cdc eq "" } {
	    catch {common::send_msg_id "BD_TCL-106" "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
	    return 1
    }

    # sync. reset signal from PR decoupler (100MHz) to DDR ui_clk domain (200MHz)
    connect_bd_net -net role_resetn_$i \
        [get_bd_pins pr_decoupler_$i/rp_resetn_RST] \
        [get_bd_pins role_to_mem_reset_cdc_$i/one_bit_in]

    connect_bd_net -net ddr4_ui_clk \
        [get_bd_pins role_to_mem_reset_cdc_$i/clk]
    
    if {$i < ${mpsoc_bd_val::pr_num}} {
	      connect_bd_net -net role_resetn_$i \
	          [get_bd_pins accel_role_$i/role_resetn]

	      # TODO: Reset signal of memory clock domain in each ROLE 
	      connect_bd_net [get_bd_pins accel_role_$i/role_to_mem_resetn] \
	          [get_bd_pins role_to_mem_reset_cdc_$i/one_bit_out]
    }

    if {$i > 0} {

    ## ROLE MMIO
    if {$pr_decoupler_base < 10} {
      if {$i > 0} {
	connect_bd_net -net role_clk_if_rstn \
	    [get_bd_pins axi_ic_shell_to_role/M0${pr_decoupler_base}_ARESETN]
      }
    } else {
	connect_bd_net -net role_clk_if_rstn \
	    [get_bd_pins axi_ic_shell_to_role/M${pr_decoupler_base}_ARESETN]
    }

    incr pr_decoupler_base 1

    ## ROLE PR decoupler
    if {$pr_decoupler_base < 10} {
      if {$i > 0} {
	connect_bd_net -net role_clk_if_rstn \
	    [get_bd_pins axi_ic_shell_to_role/M0${pr_decoupler_base}_ARESETN]
      }
    } else {
	connect_bd_net -net role_clk_if_rstn \
	    [get_bd_pins axi_ic_shell_to_role/M${pr_decoupler_base}_ARESETN]
    }

    incr pr_decoupler_base 1

    ## ROLE AXI firewall
    if {$pr_decoupler_base < 10} {
      if {$i > 0} {
        connect_bd_net -net ddr4_mig_rstn \
	    [get_bd_pins axi_ic_shell_to_role/M0${pr_decoupler_base}_ARESETN]
      }
    } else {
	connect_bd_net -net ddr4_mig_rstn \
	    [get_bd_pins axi_ic_shell_to_role/M${pr_decoupler_base}_ARESETN]
    }

    incr pr_decoupler_base 1
    }

    incr i 1
  }

#=============================================
# AXI interface connection
#=============================================
  
  # AXI IC of MPSoC M_HPM0_FPD (pl_clk1 250MHz)
  ## S00: ARMv8 M_HPM0_FPD (pl_clk1 250MHz)
  connect_bd_intf_net [get_bd_intf_pins zynq_mpsoc/M_AXI_HPM0_FPD] \
                      [get_bd_intf_pins axi_ic_zynq_m_hpm0_fpd/S00_AXI]
  
  ## M00: To AXI_SHELL_TO_ROLE of ROLE #0 (pl_clk1 250MHz)
  connect_bd_intf_net [get_bd_intf_pins axi_ic_zynq_m_hpm0_fpd/M00_AXI] \
		      [get_bd_intf_pins axi_ic_shell_to_role_0/S01_AXI]

  ## M01: To PL DDR4 Memory (pl_clk1 250MHz)
  connect_bd_intf_net [get_bd_intf_pins axi_ic_zynq_m_hpm0_fpd/M01_AXI] \
                      [get_bd_intf_pins axi_ic_ps_pl_ddr/S02_AXI]

  # AXI IC of MPSoC M_HPM1_FPD (pl_clk1 250MHz)
  ## S00: ARMv8 M_HPM1_FPD (pl_clk1 250MHz)
  connect_bd_intf_net [get_bd_intf_pins zynq_mpsoc/M_AXI_HPM1_FPD] \
                      [get_bd_intf_pins axi_ic_zynq_m_hpm1_fpd/S00_AXI]
  
  ## M00: To PCIe BAR IC (pl_clk1 250MHz)
  connect_bd_intf_net [get_bd_intf_pins axi_ic_zynq_m_hpm1_fpd/M00_AXI] \
		      [get_bd_intf_pins axi_ic_pcie_rc_bar/S00_AXI]

  ## M01: AXI_SHELL_TO_ROLE of ROLE #0 (pl_clk1 250MHz)
  connect_bd_intf_net [get_bd_intf_pins axi_ic_zynq_m_hpm1_fpd/M01_AXI] \
                      [get_bd_intf_pins axi_ic_shell_to_role_0/S02_AXI]

  # AXI IC of PCIe RC BAR (pl_clk1 250MHz)
  ## S00: M00 of AXI IC for M_HPM1_FPD (pl_clk1 250MHz)
  ## S01: M01 of AXI IC for AXI_ROLE_TO_SHELL of ROLE #0 (pl_clk2 100MHz)
  connect_bd_intf_net [get_bd_intf_pins axi_ic_role_to_shell/M01_AXI] \
		      [get_bd_intf_pins axi_ic_pcie_rc_bar/S01_AXI]

  ## M00: To PCIe RP #0 BAR (PCIe RP #0 250MHz)
  connect_bd_intf_net [get_bd_intf_pins xdma_rp_0/S_AXI_B] \
		      [get_bd_intf_pins axi_ic_pcie_rc_bar/M00_AXI]

  ## M01: To PCIe RP #1 BAR (PCIe RP #1 250MHz)
  connect_bd_intf_net [get_bd_intf_pins xdma_rp_1/S_AXI_B] \
		      [get_bd_intf_pins axi_ic_pcie_rc_bar/M01_AXI]

  # AXI IC of ROLE_TO_SHELL of ROLE #0 (role_clk, pl_clk2 100MHz)
  ## S00: AXI_ROLE_TO_SHELL of ROLE #0 (pl_clk2 100MHz)
  connect_bd_intf_net [get_bd_intf_pins axi_ic_role_to_shell/S00_AXI] \
                      [get_bd_intf_pins dfx_axi_role_to_shell_0/M_AXI]

  connect_bd_intf_net [get_bd_intf_pins dfx_axi_role_to_shell_0/S_AXI] \
                      [get_bd_intf_pins accel_role_0/axi_role_to_shell]

  ## M00: To S_AXI_HPM0_LPD of ARMv8 (to access peripharals in PS) (pl_clk0 125MHz)
  connect_bd_intf_net [get_bd_intf_pins axi_ic_role_to_shell/M00_AXI] \
                      [get_bd_intf_pins zynq_mpsoc/S_AXI_LPD]

  ## M01: To S01 of PCIe RC BAR AXI IC (pl_clk2 100MHz) 
  ## M02: To S01 of MMIO AXI IC (to access MMIO of PCIe RP) (pl_clk2 100MHz)
  connect_bd_intf_net [get_bd_intf_pins axi_ic_role_to_shell/M02_AXI] \
                      [get_bd_intf_pins axi_ic_mmio/S01_AXI]

  # AXI IC of AXI MMIO IC (pl_clk0 125MHz)
  ## S00: ARMv8 M_HPM0_LPD (pl_clk0 125MHz)
  connect_bd_intf_net [get_bd_intf_pins zynq_mpsoc/M_AXI_HPM0_LPD] \
		      [get_bd_intf_pins axi_ic_mmio/S00_AXI]
  ## S01: ROLE_TO_SHELL from ROLE #0 (to M00 and M01 only) (role_clk, pl_clk2 100MHz)

  ## M00: To MMIO of PCIe RP #0 (PCIe RP #0 250MHz)
  connect_bd_intf_net [get_bd_intf_pins xdma_rp_0/S_AXI_LITE] \
		      [get_bd_intf_pins axi_ic_mmio/M00_AXI]

  ## M01: To MMIO of PCIe RP #1 (PCIe RP #1 250MHz)
  connect_bd_intf_net [get_bd_intf_pins xdma_rp_1/S_AXI_LITE] \
		      [get_bd_intf_pins axi_ic_mmio/M01_AXI]

  connect_bd_net [get_bd_pins axi_ic_mmio/M01_AXI_araddr] [get_bd_pins xlconcat_rp_1_mmio_ar/In0]
  connect_bd_net [get_bd_pins axi_ic_mmio/M01_AXI_awaddr] [get_bd_pins xlconcat_rp_1_mmio_aw/In0]

  connect_bd_net [get_bd_pins xlconcat_rp_1_mmio_ar/dout] [get_bd_pins xdma_rp_1/s_axil_araddr]
  connect_bd_net [get_bd_pins xlconcat_rp_1_mmio_aw/dout] [get_bd_pins xdma_rp_1/s_axil_awaddr]

  ## M02: To AXI IC of SHELL MMIOs (SHELL UARTs and interrupt controller) (pl_clk0 125MHz)
  connect_bd_intf_net [get_bd_intf_pins axi_ic_mmio/M02_AXI] \
                      [get_bd_intf_pins axi_ic_shell_mmio/S00_AXI]

  ## M03: To AXI IC of SHELL_TO_ROLE of ROLE #0 (pl_clk0 125MHz)
  connect_bd_intf_net [get_bd_intf_pins axi_ic_mmio/M03_AXI] \
                      [get_bd_intf_pins axi_ic_shell_to_role_0/S00_AXI]

  ## M04: To AXI IC of SHELL_TO_ROLE of ROLE #1-#4 (pl_clk0 125MHz)
  connect_bd_intf_net [get_bd_intf_pins axi_ic_mmio/M04_AXI] \
                      [get_bd_intf_pins axi_ic_shell_to_role/S00_AXI]

  # AXI IC for SHELL MMIOs (UARTs and interrupt controller) (role_clk, pl_clk2 100MHz)
  ## S00: from AXI IC of MMIO (pl_clk0 125MHz)
  ## M00-M04: SHELL UARTs (role_clk,  pl_clk2 100MHz)
  set i 0
  while {$i < ${mpsoc_bd_val::pr_max}} {
	  connect_bd_intf_net [get_bd_intf_pins uart_shell_$i/S_AXI] \
	                      [get_bd_intf_pins axi_ic_shell_mmio/M0${i}_AXI]
		  
	  incr i 1
  }
  ## M05: AXI interrupt controller for SHELL UARTs (role_clk, pl_clk2 100MHz)
  connect_bd_intf_net [get_bd_intf_pins axi_ic_shell_mmio/M05_AXI] \
                      [get_bd_intf_pins axi_uart_intc/s_axi]

  # AXI IC for SHELL_TO_ROLE of ROLE #0 (role_clk, pl_clk2 100MHz)
  ## S00: From M03 of AXI IC MMIO (pl_clk0 125MHz)
  ## S01: From ARMv8 M_HPM0_FPD (to M00 only) (pl_clk1 250MHz)
  ## S02: From ARMv8 M_HPM1_FPD (to M00 only) (pl_clk1 250MHz)
  ## S03: From M00 of AXI IC PCIe RC DMA (to M00 only) (pl_clk1 250MHz)
  connect_bd_intf_net [get_bd_intf_pins axi_ic_shell_to_role_0/S03_AXI] \
                      [get_bd_intf_pins axi_ic_pcie_rc_dma/M00_AXI]
		      
  ## M00: To SHELL_TO_ROLE of ROLE #0 (pl_clk2 100MHz)
  connect_bd_intf_net [get_bd_intf_pins axi_ic_shell_to_role_0/M00_AXI] \
		      [get_bd_intf_pins dfx_axi_shell_to_role_0/s_axi]

  connect_bd_intf_net [get_bd_intf_pins dfx_axi_shell_to_role_0/m_axi] \
                      [get_bd_intf_pins accel_role_0/axi_shell_to_role]

  ## M01: To PR decoupler of ROLE #0 (pl_clk2 100MHz)
  connect_bd_intf_net [get_bd_intf_pins axi_ic_shell_to_role_0/M01_AXI] \
                      [get_bd_intf_pins pr_decoupler_0/s_axi_reg]

  ## M02: To AXI Firewall of ROLE #0 (mig_ui_clk 200MHz)
  connect_bd_intf_net [get_bd_intf_pins axi_ic_shell_to_role_0/M02_AXI] \
                      [get_bd_intf_pins axi_fw_role_to_mem_0/S_AXI_CTL]
    
  set block_name one_bit_cdc
  set block_cell_name shutdown_req_cdc_0
  if { [catch {set u_shutdown_req_cdc [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
	    catch {common::send_msg_id "BD_TCL-105" "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
	    return 1
  } elseif { $u_shutdown_req_cdc eq "" } {
	    catch {common::send_msg_id "BD_TCL-106" "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
	    return 1
  }

  connect_bd_net -net ddr4_ui_clk [get_bd_pins shutdown_req_cdc_0/clk]
  
  connect_bd_net [get_bd_pins pr_decoupler_0/decouple_status] \
        [get_bd_pins dfx_axi_shell_to_role_0/request_shutdown] \
        [get_bd_pins dfx_axi_role_to_shell_0/request_shutdown] \
	[get_bd_pins shutdown_req_cdc_0/one_bit_in]

  ## Sync. decouple status from pl_clk2 (100MHz) to DDR4 ui_clk (200MHz) 
  connect_bd_net [get_bd_pins shutdown_req_cdc_0/one_bit_out] \
        [get_bd_pins dfx_axi_role_to_mem_0/request_shutdown]

  # AXI IC SHELL to ROLE (ROLE #1 - ROLE #4) (role_clk, pl_clk2 100MHz)
  ## S00: From M04 of AXI IC MMIO (pl_clk0 125MHz)
  ## M00, M03, M06, M09: To MMIOs of ROLE #1 - #4 (pl_clk2 100MHz)  
  ## M01, M04, M07, M10: To PR decoupler of ROLE #1 - #4 (pl_clk2 100MHz)  
  ## M02, M05, M08, M11: To AXI Firewall of ROLE #1 - #4 (mig_ui_clk 200MHz) 
  set i 1
  set pr_decoupler_base 0
  while {$i < ${mpsoc_bd_val::pr_max}} {
	  ## ROLE MMIO
	  if {$pr_decoupler_base < 10} {
		  connect_bd_intf_net [get_bd_intf_pins axi_ic_shell_to_role/M0${pr_decoupler_base}_AXI] \
		          [get_bd_intf_pins dfx_axi_shell_to_role_$i/s_axi]
	  } else {
		  connect_bd_intf_net [get_bd_intf_pins axi_ic_shell_to_role/M${pr_decoupler_base}_AXI] \
		          [get_bd_intf_pins dfx_axi_shell_to_role_$i/s_axi]
	  }
	  
	  if {$i < ${mpsoc_bd_val::pr_num}} {
		  connect_bd_intf_net [get_bd_intf_pins dfx_axi_shell_to_role_$i/m_axi] \
		         [get_bd_intf_pins accel_role_$i/axi_shell_to_role]
	  }
	  
	  incr pr_decoupler_base 1

          ## ROLE PR decoupler
	  if {$pr_decoupler_base < 10} {
		  connect_bd_intf_net [get_bd_intf_pins axi_ic_shell_to_role/M0${pr_decoupler_base}_AXI] \
		         [get_bd_intf_pins pr_decoupler_$i/s_axi_reg]
	  } else {
		  connect_bd_intf_net [get_bd_intf_pins axi_ic_shell_to_role/M${pr_decoupler_base}_AXI] \
		         [get_bd_intf_pins pr_decoupler_$i/s_axi_reg]
	  }
	  
	  incr pr_decoupler_base 1
	  
	  ## ROLE AXI firewall
	  if {$pr_decoupler_base < 10} {
		  connect_bd_intf_net [get_bd_intf_pins axi_ic_shell_to_role/M0${pr_decoupler_base}_AXI] \
		        [get_bd_intf_pins axi_fw_role_to_mem_$i/S_AXI_CTL]
	  } else {
		  connect_bd_intf_net [get_bd_intf_pins axi_ic_shell_to_role/M${pr_decoupler_base}_AXI] \
		        [get_bd_intf_pins axi_fw_role_to_mem_$i/S_AXI_CTL]
	  }
	  
	  incr pr_decoupler_base 1
	  
	  set block_name one_bit_cdc
	  set block_cell_name shutdown_req_cdc_$i
	  if { [catch {set u_shutdown_req_cdc [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
		  catch {common::send_msg_id "BD_TCL-105" "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
		  return 1
	  } elseif { $u_shutdown_req_cdc eq "" } {
		  catch {common::send_msg_id "BD_TCL-106" "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
		  return 1
	  }
	  
	  connect_bd_net -net ddr4_ui_clk [get_bd_pins shutdown_req_cdc_$i/clk]
	  
	  connect_bd_net [get_bd_pins pr_decoupler_$i/decouple_status] \
	          [get_bd_pins dfx_axi_shell_to_role_$i/request_shutdown] \
		  [get_bd_pins dfx_axi_role_to_shell_$i/request_shutdown] \
		  [get_bd_pins shutdown_req_cdc_$i/one_bit_in]
		  
	  ## Sync. decouple status from pl_clk2 (100MHz) to DDR4 ui_clk (200MHz) 
	  connect_bd_net [get_bd_pins shutdown_req_cdc_$i/one_bit_out] \
	          [get_bd_pins dfx_axi_role_to_mem_$i/request_shutdown]
		  
	  incr i 1
  }

  # AXI IC of PS and PL Memory (pl_clk2 250MHz)
  ## S00: From AXI IC of ROLE_TO_MEM (mig_ui_clk, 200MHz)
  connect_bd_intf_net [get_bd_intf_pins axi_ic_ps_pl_ddr/S00_AXI] \
		      [get_bd_intf_pins axi_ic_role_to_mem/M00_AXI]
  ## S01: From AXI IC of PCIe RP DMA (pl_clk2 250MHz)
  connect_bd_intf_net [get_bd_intf_pins axi_ic_ps_pl_ddr/S01_AXI] \
		      [get_bd_intf_pins axi_ic_pcie_rc_dma/M01_AXI]
  ## S02: From M01 of AXI IC M_HPM0_FPD (pl_clk2 250MHz)

  ## M00: To PL DDR4 (mig_ui_clk, 200MHz)
  connect_bd_intf_net [get_bd_intf_pins axi_ic_ps_pl_ddr/M00_AXI] \
                      [get_bd_intf_pins ddr4_mig/C0_DDR4_S_AXI]

  ## M01-M04: To HP0 - HP3 of ARMv8 (pl_clk2 250MHz)
  set i 0
  set j 1
  while {$i < 4} {
	  connect_bd_intf_net [get_bd_intf_pins axi_ic_ps_pl_ddr/M0${j}_AXI] \
                      [get_bd_intf_pins zynq_mpsoc/S_AXI_HP${i}_FPD]
		      
	  incr i 1
	  incr j 1
  }
				
  # AXI IC of ROLE_TO_MEM (mig_ui_clk, 200MHz)
  set i 0
  while {$i < ${mpsoc_bd_val::pr_max}} {
	  if {$i < ${mpsoc_bd_val::pr_num}} {
		  connect_bd_intf_net [get_bd_intf_pins accel_role_$i/axi_role_to_mem] \
		          [get_bd_intf_pins axi_fw_role_to_mem_$i/S_AXI]
	  }
	  
	  connect_bd_intf_net [get_bd_intf_pins dfx_axi_role_to_mem_$i/s_axi] \
	          [get_bd_intf_pins axi_fw_role_to_mem_$i/M_AXI]
		  
	  connect_bd_intf_net [get_bd_intf_pins axi_ic_role_to_mem/S0${i}_AXI] \
	          [get_bd_intf_pins dfx_axi_role_to_mem_$i/m_axi]
		  
	  incr i 1
  }

  # AXI_ROLE_to_SHELL of each ROLE
  set i 1
  while {$i < ${mpsoc_bd_val::pr_max}} {
    connect_bd_intf_net [get_bd_intf_pins axi_ic_role_to_shell/S0${i}_AXI] \
        [get_bd_intf_pins dfx_axi_role_to_shell_$i/m_axi]
	    	
    if {$i < ${mpsoc_bd_val::pr_num}} {
	    connect_bd_intf_net [get_bd_intf_pins dfx_axi_role_to_shell_$i/s_axi] \
	        [get_bd_intf_pins accel_role_$i/axi_role_to_shell]
    }

    incr i 1
  }

  # AXI IC for PCIe RC DMA (pl_clk1 250MHz)
  ## S00: From PCIe RP #0 DMA (PCIe RP #0 250MHz)
  connect_bd_intf_net [get_bd_intf_pins xdma_rp_0/M_AXI_B] \
		      [get_bd_intf_pins axi_ic_pcie_rc_dma/S00_AXI]

  ## S01: From PCIe RP #1 DMA (PCIe RP #1 250MHz)
  connect_bd_intf_net [get_bd_intf_pins xdma_rp_1/M_AXI_B] \
		      [get_bd_intf_pins axi_ic_pcie_rc_dma/S01_AXI]

  ## M00: To S03 of AXI_IC_SHELL_TO_ROLE of ROLE #0 (pl_clk1 250MHz)
  ## M01: To S01 of AXI_IC_PS_PL_DDR (pl_clk1 250MHz)

#==============================================
# GT Port connection
#==============================================

  # PCIe RP #0 slot
  connect_bd_net [get_bd_ports pcie_exp_rxn_0] [get_bd_pins xdma_rp_0/pci_exp_rxn]
  connect_bd_net [get_bd_ports pcie_exp_rxp_0] [get_bd_pins xdma_rp_0/pci_exp_rxp]
  connect_bd_net [get_bd_ports pcie_exp_txn_0] [get_bd_pins xdma_rp_0/pci_exp_txn]
  connect_bd_net [get_bd_ports pcie_exp_txp_0] [get_bd_pins xdma_rp_0/pci_exp_txp]

  # PCIe RP #1 slot
  connect_bd_net [get_bd_ports pcie_exp_rxn_1] [get_bd_pins xdma_rp_1/pci_exp_rxn]
  connect_bd_net [get_bd_ports pcie_exp_rxp_1] [get_bd_pins xdma_rp_1/pci_exp_rxp]
  connect_bd_net [get_bd_ports pcie_exp_txn_1] [get_bd_pins xdma_rp_1/pci_exp_txn]
  connect_bd_net [get_bd_ports pcie_exp_txp_1] [get_bd_pins xdma_rp_1/pci_exp_txp]

#==============================================
# DDR4 memory connection
#==============================================

  connect_bd_intf_net [get_bd_intf_pins ddr4_mig/C0_DDR4] [get_bd_intf_ports c0_ddr4]

#=============================================
# Interrupt signal connection
#=============================================
  
  # Interrupts of UART controllers in SHELL
  set shell_uart_concat_intr [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlconcat:2.1 shell_uart_concat_intr ]
  set_property -dict [ list CONFIG.NUM_PORTS {5} ] $shell_uart_concat_intr

  set i 0
  while {$i < ${mpsoc_bd_val::pr_max}} {
    connect_bd_net [get_bd_pins uart_shell_$i/interrupt] \
        [get_bd_pins shell_uart_concat_intr/In$i]
    incr i 1
  }

  connect_bd_net [get_bd_pins shell_uart_concat_intr/dout] \
      [get_bd_pins axi_uart_intc/intr]    

  # Create instance: concat_intr to ZynqMP, and set properties
  set concat_intr [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlconcat:2.1 concat_intr ]
  set_property -dict [ list CONFIG.NUM_PORTS {7} ] $concat_intr
	  
  connect_bd_net [get_bd_pins xdma_rp_0/interrupt_out] [get_bd_pins concat_intr/In0]
  connect_bd_net [get_bd_pins xdma_rp_0/interrupt_out_msi_vec0to31] [get_bd_pins concat_intr/In1]
  connect_bd_net [get_bd_pins xdma_rp_0/interrupt_out_msi_vec32to63] [get_bd_pins concat_intr/In2]
  connect_bd_net [get_bd_pins xdma_rp_1/interrupt_out] [get_bd_pins concat_intr/In3]
  connect_bd_net [get_bd_pins xdma_rp_1/interrupt_out_msi_vec0to31] [get_bd_pins concat_intr/In4]
  connect_bd_net [get_bd_pins xdma_rp_1/interrupt_out_msi_vec32to63] [get_bd_pins concat_intr/In5]

  connect_bd_net [get_bd_pins axi_uart_intc/irq] [get_bd_pins concat_intr/In6]

  connect_bd_net [get_bd_pins concat_intr/dout] [get_bd_pins zynq_mpsoc/pl_ps_irq0]

  # Create instance: concat_intr to ROLE #0, and set properties
  set concat_intr_role_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlconcat:2.1 concat_intr_role_0 ]
  set_property -dict [ list CONFIG.NUM_PORTS {9} ] $concat_intr_role_0

  connect_bd_net [get_bd_pins zynq_mpsoc/ps_pl_irq_enet0] [get_bd_pins concat_intr_role_0/In0]
  connect_bd_net [get_bd_pins zynq_mpsoc/ps_pl_irq_sdio0] [get_bd_pins concat_intr_role_0/In1]
  connect_bd_net [get_bd_pins zynq_mpsoc/ps_pl_irq_uart0] [get_bd_pins concat_intr_role_0/In2]
  connect_bd_net [get_bd_pins xdma_rp_0/interrupt_out] [get_bd_pins concat_intr_role_0/In3]
  connect_bd_net [get_bd_pins xdma_rp_0/interrupt_out_msi_vec0to31] [get_bd_pins concat_intr_role_0/In4]
  connect_bd_net [get_bd_pins xdma_rp_0/interrupt_out_msi_vec32to63] [get_bd_pins concat_intr_role_0/In5]
  connect_bd_net [get_bd_pins xdma_rp_1/interrupt_out] [get_bd_pins concat_intr_role_0/In6]
  connect_bd_net [get_bd_pins xdma_rp_1/interrupt_out_msi_vec0to31] [get_bd_pins concat_intr_role_0/In7]
  connect_bd_net [get_bd_pins xdma_rp_1/interrupt_out_msi_vec32to63] [get_bd_pins concat_intr_role_0/In8]

  connect_bd_net [get_bd_pins concat_intr_role_0/dout] \
                 [get_bd_pins accel_role_0/shell_to_role_intr] \
                 [get_bd_pins accel_role_1/shell_to_role_intr] \
                 [get_bd_pins accel_role_2/shell_to_role_intr] \
                 [get_bd_pins accel_role_3/shell_to_role_intr] \
                 [get_bd_pins accel_role_4/shell_to_role_intr]

#=============================================
# MISC port connection
#=============================================

  #connect_bd_net -net mig_calib_done [get_bd_ports ddr4_mig_calib_done]

  set i 0
  while {$i < ${mpsoc_bd_val::pr_max}} {
    connect_bd_net [get_bd_pins uart_shell_$i/tx]\
        [get_bd_pins accel_role_$i/role_uart_rx]

    connect_bd_net [get_bd_pins uart_shell_$i/rx]\
        [get_bd_pins accel_role_$i/role_uart_tx]

    incr i 1
  }

#=============================================
# Address segments
#=============================================
  
  # AXI PCIe RP #0 M_AXI
  ## To ZynqMP HP0 - HP3
  create_bd_addr_seg -range 0x80000000  -offset 0x00000000  [get_bd_addr_spaces xdma_rp_0/M_AXI_B] [get_bd_addr_segs zynq_mpsoc/SAXIGP2/HP0_DDR_LOW]  PCIE_RP0_HP0_DDR_LOW
  create_bd_addr_seg -range 0x100000000 -offset 0x800000000 [get_bd_addr_spaces xdma_rp_0/M_AXI_B] [get_bd_addr_segs zynq_mpsoc/SAXIGP3/HP1_DDR_HIGH] PCIE_RP0_HP1_DDR_HIGH
  create_bd_addr_seg -range 0x100000000 -offset 0x900000000 [get_bd_addr_spaces xdma_rp_0/M_AXI_B] [get_bd_addr_segs zynq_mpsoc/SAXIGP4/HP2_DDR_HIGH] PCIE_RP0_HP2_DDR_HIGH
  create_bd_addr_seg -range 0x100000000 -offset 0xA00000000 [get_bd_addr_spaces xdma_rp_0/M_AXI_B] [get_bd_addr_segs zynq_mpsoc/SAXIGP5/HP3_DDR_HIGH] PCIE_RP0_HP3_DDR_HIGH
  create_bd_addr_seg -range 0x80000000  -offset 0xB00000000 [get_bd_addr_spaces xdma_rp_0/M_AXI_B] [get_bd_addr_segs zynq_mpsoc/SAXIGP2/HP0_DDR_HIGH] PCIE_RP0_HP0_DDR_HIGH
  ## To RISC-V io_front port in ROLE #0
  create_bd_addr_seg -range 0x8000000    -offset 0xB0000000   [get_bd_addr_spaces xdma_rp_0/M_AXI_B] [get_bd_addr_segs accel_role_0/axi_shell_to_role/io_front_0] PCIE_RP0_IO_FRONT0
  create_bd_addr_seg -range 0x1000000000 -offset 0x1000000000 [get_bd_addr_spaces xdma_rp_0/M_AXI_B] [get_bd_addr_segs accel_role_0/axi_shell_to_role/io_front_1] PCIE_RP0_IO_FRONT1

  # AXI PCIe RP #1 M_AXI
  ## To ZynqMP HP0 - HP3
  create_bd_addr_seg -range 0x80000000  -offset 0x00000000  [get_bd_addr_spaces xdma_rp_1/M_AXI_B] [get_bd_addr_segs zynq_mpsoc/SAXIGP2/HP0_DDR_LOW]  PCIE_RP1_HP0_DDR_LOW
  create_bd_addr_seg -range 0x100000000 -offset 0x800000000 [get_bd_addr_spaces xdma_rp_1/M_AXI_B] [get_bd_addr_segs zynq_mpsoc/SAXIGP3/HP1_DDR_HIGH] PCIE_RP1_HP1_DDR_HIGH
  create_bd_addr_seg -range 0x100000000 -offset 0x900000000 [get_bd_addr_spaces xdma_rp_1/M_AXI_B] [get_bd_addr_segs zynq_mpsoc/SAXIGP4/HP2_DDR_HIGH] PCIE_RP1_HP2_DDR_HIGH
  create_bd_addr_seg -range 0x100000000 -offset 0xA00000000 [get_bd_addr_spaces xdma_rp_1/M_AXI_B] [get_bd_addr_segs zynq_mpsoc/SAXIGP5/HP3_DDR_HIGH] PCIE_RP1_HP3_DDR_HIGH
  create_bd_addr_seg -range 0x80000000  -offset 0xB00000000 [get_bd_addr_spaces xdma_rp_1/M_AXI_B] [get_bd_addr_segs zynq_mpsoc/SAXIGP2/HP0_DDR_HIGH] PCIE_RP1_HP0_DDR_HIGH
  ## To RISC-V io_front port in ROLE #0
  create_bd_addr_seg -range 0x8000000    -offset 0xB0000000   [get_bd_addr_spaces xdma_rp_1/M_AXI_B] [get_bd_addr_segs accel_role_0/axi_shell_to_role/io_front_0] PCIE_RP1_IO_FRONT0
  create_bd_addr_seg -range 0x1000000000 -offset 0x1000000000 [get_bd_addr_spaces xdma_rp_1/M_AXI_B] [get_bd_addr_segs accel_role_0/axi_shell_to_role/io_front_1] PCIE_RP1_IO_FRONT1

  # Zynq MPSoC
  ## PCIe RC MMIO controller
  create_bd_addr_seg -range 0x800000 -offset 0x80000000 [get_bd_addr_spaces zynq_mpsoc/Data] [get_bd_addr_segs xdma_rp_0/S_AXI_LITE/CTL0] PCIE_RC_CTL_0
  create_bd_addr_seg -range 0x800000 -offset 0x80800000 [get_bd_addr_spaces zynq_mpsoc/Data] [get_bd_addr_segs xdma_rp_1/S_AXI_LITE/CTL0] PCIE_RC_CTL_1

  ## SHELL UART address space
  set i 0
  set addr_base 0x81000000
  while {$i < ${mpsoc_bd_val::pr_max}} {
    set addr [expr $addr_base + 0x1000]
    create_bd_addr_seg -range 0x1000 -offset $addr_base [get_bd_addr_spaces zynq_mpsoc/Data] [get_bd_addr_segs uart_shell_$i/S_AXI/Reg] UART_SHELL_$i
    incr i 1
    set addr_base $addr
  }

  ## SHELL UART interrupt controller
  create_bd_addr_seg -range 0x1000 -offset 0x81005000 [get_bd_addr_spaces zynq_mpsoc/Data] [get_bd_addr_segs axi_uart_intc/s_axi/Reg] UART_INTC

  ## ROLE MMIO address space
  set i 0
  set addr_base 0x82000000
  while {$i < ${mpsoc_bd_val::pr_num}} {
    set addr [expr $addr_base + 0x100000]
    create_bd_addr_seg -range 0x100000 -offset $addr_base [get_bd_addr_spaces zynq_mpsoc/Data] [get_bd_addr_segs accel_role_$i/axi_shell_to_role/reg0] ROLE_MMIO_$i
    incr i 1
    set addr_base $addr
  }

  ## PCIe BAR space
  create_bd_addr_seg -range 0x100000 -offset 0xB8000000 [get_bd_addr_spaces zynq_mpsoc/Data] [get_bd_addr_segs xdma_rp_0/S_AXI_B/BAR0] PCIE_RC_BAR0_0
  create_bd_addr_seg -range 0x100000 -offset 0xB8100000 [get_bd_addr_spaces zynq_mpsoc/Data] [get_bd_addr_segs xdma_rp_1/S_AXI_B/BAR0] PCIE_RC_BAR0_1

  ## IO_FRONT_0 of ROLE #0
  create_bd_addr_seg -range 0x8000000 -offset 0xB0000000 [get_bd_addr_spaces zynq_mpsoc/Data] [get_bd_addr_segs accel_role_0/axi_shell_to_role/io_front_0] ARM_TO_ROLE_0_IO_FRONT_0
  
  ## IO_FRONT_1 of ROLE #1
  create_bd_addr_seg -range 0x1000000000 -offset 0x1000000000 [get_bd_addr_spaces zynq_mpsoc/Data] [get_bd_addr_segs accel_role_0/axi_shell_to_role/io_front_1] ARM_TO_ROLE_0_IO_FRONT_1

  ## PL DDR4 
  create_bd_addr_seg -range 0x400000000 -offset 0x2000000000 [get_bd_addr_spaces zynq_mpsoc/Data] [get_bd_addr_segs ddr4_mig/C0_DDR4_MEMORY_MAP/C0_DDR4_ADDRESS_BLOCK] ARM_TO_PL_DDR4

  ## ROLE PR region decoupler
  set i 0
  set addr_base 0x81010000
  while {$i < ${mpsoc_bd_val::pr_max}} {
    set addr [expr $addr_base + 0x1000]
    create_bd_addr_seg -range 0x1000 -offset $addr_base [get_bd_addr_spaces zynq_mpsoc/Data] [get_bd_addr_segs pr_decoupler_$i/s_axi_reg/Reg] SEG_pr_decoupler_$i
    set addr_base $addr

    incr i 1
  }

  ## ROLE AXI firewalls
  set i 0
  set addr_base 0x81020000
  while {$i < ${mpsoc_bd_val::pr_max}} {
    set addr [expr $addr_base + 0x1000]
    create_bd_addr_seg -range 0x1000 -offset $addr_base [get_bd_addr_spaces zynq_mpsoc/Data] [get_bd_addr_segs axi_fw_role_to_mem_$i/S_AXI_CTL/Control] SEG_axi_firewall_$i
    set addr_base $addr

    incr i 1
  }

  # Accelerator ROLE
  ## PL DDR4
  set i 0
  while {$i < ${mpsoc_bd_val::pr_num}} {
    ## To Zynq PS DDR (16GB)
    create_bd_addr_seg -range 0x80000000  -offset 0x00000000  [get_bd_addr_spaces accel_role_$i/axi_role_to_mem] [get_bd_addr_segs zynq_mpsoc/SAXIGP2/HP0_DDR_LOW]  ROLE_${i}_HP0_DDR_LOW
    create_bd_addr_seg -range 0x100000000 -offset 0x800000000 [get_bd_addr_spaces accel_role_$i/axi_role_to_mem] [get_bd_addr_segs zynq_mpsoc/SAXIGP3/HP1_DDR_HIGH] ROLE_${i}_HP1_DDR_HIGH
    create_bd_addr_seg -range 0x100000000 -offset 0x900000000 [get_bd_addr_spaces accel_role_$i/axi_role_to_mem] [get_bd_addr_segs zynq_mpsoc/SAXIGP4/HP2_DDR_HIGH] ROLE_${i}_HP2_DDR_HIGH
    create_bd_addr_seg -range 0x100000000 -offset 0xA00000000 [get_bd_addr_spaces accel_role_$i/axi_role_to_mem] [get_bd_addr_segs zynq_mpsoc/SAXIGP5/HP3_DDR_HIGH] ROLE_${i}_HP3_DDR_HIGH
    create_bd_addr_seg -range 0x80000000  -offset 0xB00000000 [get_bd_addr_spaces accel_role_$i/axi_role_to_mem] [get_bd_addr_segs zynq_mpsoc/SAXIGP2/HP0_DDR_HIGH] ROLE_${i}_HP0_DDR_HIGH
    ## To PL DDR (16GB)
    create_bd_addr_seg -range 0x400000000 -offset 0x2000000000 [get_bd_addr_spaces accel_role_$i/axi_role_to_mem] [get_bd_addr_segs ddr4_mig/C0_DDR4_MEMORY_MAP/C0_DDR4_ADDRESS_BLOCK] ROLE_${i}_TO_PL_DDR4
    incr i 1
  }

  ## ROLE #0 to PCIe BAR and MMIO
  create_bd_addr_seg -range 0x800000 -offset 0x80000000 [get_bd_addr_spaces accel_role_0/axi_role_to_shell] [get_bd_addr_segs xdma_rp_0/S_AXI_LITE/CTL0] ROLE_0_PCIE_RC_CTL_0
  create_bd_addr_seg -range 0x800000 -offset 0x80800000 [get_bd_addr_spaces accel_role_0/axi_role_to_shell] [get_bd_addr_segs xdma_rp_1/S_AXI_LITE/CTL0] ROLE_0_PCIE_RC_CTL_1
  create_bd_addr_seg -range 0x100000 -offset 0xB8000000 [get_bd_addr_spaces accel_role_0/axi_role_to_shell] [get_bd_addr_segs xdma_rp_0/S_AXI_B/BAR0] PCIE_RC_BAR0_0
  create_bd_addr_seg -range 0x100000 -offset 0xB8100000 [get_bd_addr_spaces accel_role_0/axi_role_to_shell] [get_bd_addr_segs xdma_rp_1/S_AXI_B/BAR0] PCIE_RC_BAR0_1

  create_bd_addr_seg -range 0x10000 -offset 0xFF000000 [get_bd_addr_spaces accel_role_0/axi_role_to_shell] [get_bd_addr_segs zynq_mpsoc/SAXIGP6/LPD_UART0] SEG_LPD_UART0
  create_bd_addr_seg -range 0x10000 -offset 0xFF0B0000 [get_bd_addr_spaces accel_role_0/axi_role_to_shell] [get_bd_addr_segs zynq_mpsoc/SAXIGP6/LPD_GEM0] SEG_LPD_GEM0
  create_bd_addr_seg -range 0x10000 -offset 0xFF160000 [get_bd_addr_spaces accel_role_0/axi_role_to_shell] [get_bd_addr_segs zynq_mpsoc/SAXIGP6/LPD_SD0] SEG_LPD_SD1

#=============================================
# Finish BD creation 
#=============================================

  # Restore current instance
  current_bd_instance $oldCurInst

  save_bd_design
}
# End of create_root_design()


##################################################################
# MAIN FLOW
##################################################################

create_root_design ""

