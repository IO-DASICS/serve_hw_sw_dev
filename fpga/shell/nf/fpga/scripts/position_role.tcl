#========================================================
# Vivado BD design auto run script for mpsoc
# Based on Vivado 2019.1
# Author: Yisong Chang (changyisong@ict.ac.cn)
# Date: 09/06/2020
#========================================================

namespace eval mpsoc_bd_val {
	set design_name position_role
	set bd_prefix ${mpsoc_bd_val::design_name}_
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

  # Create instance: AXI IC for AXI-Lite slave instance of PCIe RC
  set axi_ic_role [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_interconnect:2.1 axi_ic_role ]
  set_property -dict [ list CONFIG.NUM_MI {4} \
      CONFIG.NUM_SI {1} ] $axi_ic_role

  # Create instance: AXI interrupt controller for SHELL AXI UART
  set axi_intc [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_intc:4.1 axi_intc ]
  set_property -dict [ list CONFIG.C_IRQ_CONNECTION {1} \
      CONFIG.C_IRQ_IS_LEVEL {0} ] $axi_intc

  # Create instance: UART controller
  set uart_ctrl [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_uartlite:2.0 uart_ctrl]
  set_property -dict [ list CONFIG.C_BAUDRATE {115200} ] $uart_ctrl

  # Create instance: clock wizard
  set cpu_clk_gen [ create_bd_cell -type ip -vlnv xilinx.com:ip:clk_wiz:6.0 cpu_clk_gen ]
  set_property -dict [list CONFIG.JITTER_OPTIONS {PS} \
                        CONFIG.PRIM_SOURCE {No_buffer} \
			CONFIG.CLKOUT1_REQUESTED_OUT_FREQ {200} \
			CONFIG.RESET_TYPE {ACTIVE_LOW} \
			CONFIG.RESET_PORT {resetn} ] $cpu_clk_gen

  # Create instance: Reset infrastructure for custom CPU sub systems
  set cpu_clk_reset_gen [ create_bd_cell -type ip -vlnv xilinx.com:ip:proc_sys_reset:5.0 cpu_clk_reset_gen ]

  # Create instance: 64-bit to 32-bit memory data width converter
  set axi_role_to_mem_downsizer [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_dwidth_converter:2.1 axi_role_to_mem_downsizer ]
  set_property -dict [list CONFIG.MI_DATA_WIDTH.VALUE_SRC {USER} \
                     CONFIG.SI_DATA_WIDTH {64} \
		     CONFIG.MI_DATA_WIDTH {32} ] $axi_role_to_mem_downsizer

  # Create instance: 64-bit to 32-bit memory data width converter
  set axi_role_to_mem_upsizer [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_dwidth_converter:2.1 axi_role_to_mem_upsizer ]
  set_property -dict [list CONFIG.MI_DATA_WIDTH.VALUE_SRC {USER} \
                     CONFIG.SI_DATA_WIDTH {32} \
		     CONFIG.MI_DATA_WIDTH {64} ] $axi_role_to_mem_upsizer

  # Create instance: 64-bit to 32-bit memory data width converter
  set axi_role_to_shell_downsizer [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_dwidth_converter:2.1 axi_role_to_shell_downsizer ]
  set_property -dict [list CONFIG.MI_DATA_WIDTH.VALUE_SRC {USER} \
                     CONFIG.SI_DATA_WIDTH {64} \
		     CONFIG.MI_DATA_WIDTH {32} ] $axi_role_to_shell_downsizer

  # Create instance: 64-bit to 32-bit memory data width converter
  set axi_role_to_shell_upsizer [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_dwidth_converter:2.1 axi_role_to_shell_upsizer ]
  set_property -dict [list CONFIG.MI_DATA_WIDTH.VALUE_SRC {USER} \
                     CONFIG.SI_DATA_WIDTH {32} \
		     CONFIG.MI_DATA_WIDTH {64} ] $axi_role_to_shell_upsizer

#=============================================
# Clock ports
#=============================================

  # Single-end input clock 
  create_bd_port -dir I -type clk role_clk
  set_property CONFIG.FREQ_HZ 100000000 [get_bd_ports role_clk]

#=============================================
# Reset ports
#=============================================

  # PCIe RC perst
  create_bd_port -dir I -type rst role_resetn
  set_property CONFIG.ASSOCIATED_RESET {role_resetn} [get_bd_ports role_clk]

#=============================================
# AXI ports
#=============================================
  
  set axi_shell_to_role [ create_bd_intf_port -mode Slave -vlnv xilinx.com:interface:aximm_rtl:1.0 axi_shell_to_role]
  set_property -dict [ list CONFIG.PROTOCOL {AXI4} \
				CONFIG.ADDR_WIDTH {40} \
				CONFIG.DATA_WIDTH {64} \
				CONFIG.ID_WIDTH {1} \
				CONFIG.HAS_REGION {0} ] $axi_shell_to_role

  set axi_role_to_shell [ create_bd_intf_port -mode Master -vlnv xilinx.com:interface:aximm_rtl:1.0 axi_role_to_shell]
  set_property -dict [ list CONFIG.PROTOCOL {AXI4} \
				CONFIG.ADDR_WIDTH {40} \
				CONFIG.DATA_WIDTH {64} ] $axi_role_to_shell

  set axi_role_to_mem [ create_bd_intf_port -mode Master -vlnv xilinx.com:interface:aximm_rtl:1.0 axi_role_to_mem]
  set_property -dict [ list CONFIG.PROTOCOL {AXI4} \
				CONFIG.ADDR_WIDTH {40} \
				CONFIG.DATA_WIDTH {64} ] $axi_role_to_mem

  set_property CONFIG.ASSOCIATED_BUSIF {axi_shell_to_role:axi_role_to_shell:axi_role_to_mem} [get_bd_ports role_clk]

#=============================================
# System clock connection
#=============================================

  connect_bd_net [get_bd_pins cpu_clk_gen/clk_in1] \
      [get_bd_pins axi_ic_role/*_ACLK] \
      [get_bd_pins uart_ctrl/s_axi_aclk] \
      [get_bd_pins axi_intc/s_axi_aclk] \
      [get_bd_pins axi_role_to_mem_downsizer/s_axi_aclk] \
      [get_bd_pins axi_role_to_mem_upsizer/s_axi_aclk] \
      [get_bd_pins axi_role_to_shell_downsizer/s_axi_aclk] \
      [get_bd_pins axi_role_to_shell_upsizer/s_axi_aclk] \
      [get_bd_ports role_clk]

  connect_bd_net [get_bd_pins cpu_clk_gen/clk_out1] \
      [get_bd_pins axi_ic_role/ACLK] \
      [get_bd_pins cpu_clk_reset_gen/slowest_sync_clk]

  connect_bd_net [get_bd_pins cpu_clk_gen/locked] \
          [get_bd_pins cpu_clk_reset_gen/dcm_locked]

#=============================================
# System reset connection
#=============================================

  connect_bd_net [get_bd_pins axi_ic_role/S00_ARESETN] \
      [get_bd_pins axi_ic_role/M*_ARESETN] \
      [get_bd_pins uart_ctrl/s_axi_aresetn] \
      [get_bd_pins axi_intc/s_axi_aresetn] \
      [get_bd_pins axi_role_to_mem_downsizer/s_axi_aresetn] \
      [get_bd_pins axi_role_to_mem_upsizer/s_axi_aresetn] \
      [get_bd_pins axi_role_to_shell_downsizer/s_axi_aresetn] \
      [get_bd_pins axi_role_to_shell_upsizer/s_axi_aresetn] \
      [get_bd_pins cpu_clk_gen/resetn] \
      [get_bd_pins cpu_clk_reset_gen/ext_reset_in] \
      [get_bd_ports role_resetn]

  connect_bd_net [get_bd_pins axi_ic_role/ARESETN] \
      [get_bd_pins cpu_clk_reset_gen/interconnect_aresetn]

#=============================================
# MISC connection
#=============================================
  create_bd_port -dir I -from 8 -to 0 -type intr shell_to_role_intr
  create_bd_port -dir I role_uart_rx
  create_bd_port -dir O role_uart_tx

  connect_bd_net [get_bd_ports shell_to_role_intr] \
      [get_bd_pins axi_intc/intr]    

  connect_bd_net [get_bd_pins uart_ctrl/tx]\
      [get_bd_ports role_uart_tx]

  connect_bd_net [get_bd_pins uart_ctrl/rx]\
      [get_bd_ports role_uart_rx]

#=============================================
# AXI interface connection
#=============================================

  connect_bd_intf_net [get_bd_intf_ports axi_shell_to_role] \
				[get_bd_intf_pins axi_ic_role/S00_AXI]

  connect_bd_intf_net [get_bd_intf_pins axi_ic_role/M02_AXI] \
				[get_bd_intf_pins axi_intc/s_axi]

  connect_bd_intf_net [get_bd_intf_pins axi_ic_role/M03_AXI] \
				[get_bd_intf_pins uart_ctrl/S_AXI]

  connect_bd_intf_net [get_bd_intf_pins axi_ic_role/M00_AXI] \
      [get_bd_intf_pins axi_role_to_mem_downsizer/S_AXI]
  connect_bd_intf_net [get_bd_intf_pins axi_role_to_mem_downsizer/M_AXI] \
      [get_bd_intf_pins axi_role_to_mem_upsizer/S_AXI]
  connect_bd_intf_net [get_bd_intf_pins axi_role_to_mem_upsizer/M_AXI] \
      [get_bd_intf_ports axi_role_to_mem]

  connect_bd_intf_net [get_bd_intf_pins axi_ic_role/M01_AXI] \
      [get_bd_intf_pins axi_role_to_shell_downsizer/S_AXI]
  connect_bd_intf_net [get_bd_intf_pins axi_role_to_shell_downsizer/M_AXI] \
      [get_bd_intf_pins axi_role_to_shell_upsizer/S_AXI]
  connect_bd_intf_net [get_bd_intf_pins axi_role_to_shell_upsizer/M_AXI] \
      [get_bd_intf_ports axi_role_to_shell]

  create_bd_addr_seg -range 0x8000000000 -offset 0x00000000 [get_bd_addr_spaces axi_shell_to_role] [get_bd_addr_segs axi_role_to_mem/Reg] role_to_mem_space
  create_bd_addr_seg -range 0x3000000000 -offset 0x8000000000 [get_bd_addr_spaces axi_shell_to_role] [get_bd_addr_segs axi_role_to_shell/Reg] role_to_shell_space
  create_bd_addr_seg -range 0x10000 -offset 0xB000000000 [get_bd_addr_spaces axi_shell_to_role] [get_bd_addr_segs axi_intc/s_axi/Reg] axi_intc_space
  create_bd_addr_seg -range 0x10000 -offset 0xB000010000 [get_bd_addr_spaces axi_shell_to_role] [get_bd_addr_segs uart_ctrl/S_AXI/Reg] axi_uart_space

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

