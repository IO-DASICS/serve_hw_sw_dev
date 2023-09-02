#========================================================
# Vivado BD design auto run script for mpsoc
# Based on Vivado 2020.2
# Author: Yisong Chang (changyisong@ict.ac.cn)
# Date: 08/09/2022
#========================================================

namespace eval mpsoc_bd_val {
  set design_name pcie_ep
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

  # Create instance: AXI PCIe Endpoint
  set qdma_ep [ create_bd_cell -type ip -vlnv xilinx.com:ip:qdma:4.0 qdma_ep ]
  set_property -dict [ list CONFIG.mode_selection {Advanced} \
    CONFIG.en_gt_selection {true} \
    CONFIG.pcie_blk_locn {X1Y0} \
    CONFIG.select_quad {GTH_Quad_227} \
    CONFIG.dma_intf_sel_qdma {AXI_Stream_with_Completion} \
    CONFIG.no_uram {true} \
    CONFIG.tl_pf_enable_reg {4} \
    CONFIG.pf0_bar0_64bit_qdma {false} \
      CONFIG.pf0_bar1_enabled_qdma {true} \
      CONFIG.pf0_bar1_64bit_qdma {false} \
      CONFIG.pf0_pciebar2axibar_1 {0x0000000080000000} \
      CONFIG.pf0_bar1_size_qdma {4} \
      CONFIG.pf0_bar1_type_qdma {AXI_Lite_Master} \
      CONFIG.pf0_bar1_scale_qdma {Megabytes} \
      CONFIG.pf0_bar2_type_qdma {AXI_Bridge_Master} \
      CONFIG.pf0_pciebar2axibar_2 {0x00000000A0000000} \
      CONFIG.pf0_bar2_64bit_qdma {true} \
      CONFIG.pf0_bar2_size_qdma {4} \
      CONFIG.pf0_bar2_scale_qdma {Megabytes} \
      CONFIG.pf0_base_class_menu_qdma {Processing_accelerators} \
      CONFIG.pf0_class_code_base_qdma {12} \
      CONFIG.barlite_mb_pf0 {1} \
      CONFIG.pf0_bar2_prefetchable_qdma {true} \
      CONFIG.PF0_SRIOV_FIRST_VF_OFFSET {4} \
      CONFIG.pf0_ari_enabled {true} \
    CONFIG.pf1_bar0_64bit_qdma {false} \
      CONFIG.pf1_bar1_enabled_qdma {true} \
      CONFIG.pf1_bar1_64bit_qdma {false} \
      CONFIG.pf1_pciebar2axibar_1 {0x0000000080000000} \
      CONFIG.pf1_bar1_size_qdma {4} \
      CONFIG.pf1_bar1_type_qdma {AXI_Lite_Master} \
      CONFIG.pf1_bar1_scale_qdma {Megabytes} \
      CONFIG.pf1_bar2_type_qdma {AXI_Bridge_Master} \
      CONFIG.pf1_pciebar2axibar_2 {0x00000000A0000000} \
      CONFIG.pf1_bar2_64bit_qdma {true} \
      CONFIG.pf1_bar2_size_qdma {4} \
      CONFIG.pf1_bar2_scale_qdma {Megabytes} \
      CONFIG.pf1_base_class_menu_qdma {Processing_accelerators} \
      CONFIG.pf1_class_code_base_qdma {12} \
      CONFIG.barlite_mb_pf1 {1} \
      CONFIG.pf1_bar2_prefetchable_qdma {true} \
      CONFIG.PF1_SRIOV_FIRST_VF_OFFSET {7} \
    CONFIG.pf2_bar0_64bit_qdma {false} \
      CONFIG.pf2_bar1_enabled_qdma {true} \
      CONFIG.pf2_bar1_64bit_qdma {false} \
      CONFIG.pf2_pciebar2axibar_1 {0x0000000080000000} \
      CONFIG.pf2_bar1_size_qdma {4} \
      CONFIG.pf2_bar1_type_qdma {AXI_Lite_Master} \
      CONFIG.pf2_bar1_scale_qdma {Megabytes} \
      CONFIG.pf2_bar2_type_qdma {AXI_Bridge_Master} \
      CONFIG.pf2_pciebar2axibar_2 {0x00000000A0000000} \
      CONFIG.pf2_bar2_64bit_qdma {true} \
      CONFIG.pf2_bar2_size_qdma {4} \
      CONFIG.pf2_bar2_scale_qdma {Megabytes} \
      CONFIG.pf2_base_class_menu_qdma {Processing_accelerators} \
      CONFIG.pf2_class_code_base_qdma {12} \
      CONFIG.barlite_mb_pf2 {1} \
      CONFIG.pf2_bar2_prefetchable_qdma {true} \
      CONFIG.PF2_SRIOV_FIRST_VF_OFFSET {10} \
    CONFIG.pf3_bar0_64bit_qdma {false} \
      CONFIG.pf3_bar1_enabled_qdma {true} \
      CONFIG.pf3_bar1_64bit_qdma {false} \
      CONFIG.pf3_pciebar2axibar_1 {0x0000000080000000} \
      CONFIG.pf3_bar1_size_qdma {4} \
      CONFIG.pf3_bar1_type_qdma {AXI_Lite_Master} \
      CONFIG.pf3_bar1_scale_qdma {Megabytes} \
      CONFIG.pf3_bar2_type_qdma {AXI_Bridge_Master} \
      CONFIG.pf3_pciebar2axibar_2 {0x00000000A0000000} \
      CONFIG.pf3_bar2_64bit_qdma {true} \
      CONFIG.pf3_bar2_size_qdma {4} \
      CONFIG.pf3_bar2_scale_qdma {Megabytes} \
      CONFIG.pf3_base_class_menu_qdma {Processing_accelerators} \
      CONFIG.pf3_class_code_base_qdma {12} \
      CONFIG.barlite_mb_pf3 {1} \
      CONFIG.pf3_bar2_prefetchable_qdma {true} \
      CONFIG.PF3_SRIOV_FIRST_VF_OFFSET {13} \
    CONFIG.SRIOV_CAP_ENABLE {true} \
    CONFIG.acs_ext_cap_enable {true} \
    CONFIG.MAILBOX_ENABLE {true} \
    CONFIG.flr_enable {true} \
    CONFIG.SRIOV_FIRST_VF_OFFSET {4} \
    CONFIG.en_axi_mm_qdma {false} \
    CONFIG.en_bridge_slv {false} \
    CONFIG.xdma_axilite_slave {false} \
    CONFIG.axilite_master_en {true} \
    CONFIG.axist_bypass_en {true} \
    CONFIG.pcie_extended_tag {true} \
    CONFIG.dsc_byp_mode {Descriptor_bypass_and_internal} \
    CONFIG.cfg_mgmt_if {true} \
    CONFIG.cfg_ext_if {false} \
    CONFIG.testname {st} ] $qdma_ep

  set qdma_ep_soft_rst_n [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 qdma_ep_soft_rst_n ]
  set_property -dict [list CONFIG.CONST_WIDTH {1} \
      CONFIG.CONST_VAL {0x1} ] $qdma_ep_soft_rst_n

  # constant for ready signal
  set ready_set [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 ready_set ]
  set_property -dict [list CONFIG.CONST_WIDTH {1} \
      CONFIG.CONST_VAL {0x1} ] $ready_set

#=============================================
# Clock ports
#=============================================

  # PCIe Endpoint input sys_clk
  create_bd_port -dir I -type clk sys_clk
  create_bd_port -dir I -type clk sys_clk_gt

  # PCIe EP AXI clock
  create_bd_port -dir O -type clk axi_aclk

#=============================================
# Reset ports
#=============================================

  # PCIe EP perst
  create_bd_port -dir I -type rst sys_rst_n 

  # PCIe EP AXI reset signal
  create_bd_port -dir O -type rst axi_aresetn

  set_property CONFIG.ASSOCIATED_RESET {axi_aresetn} \
      [get_bd_ports axi_aclk]

#=============================================
# GT ports
#=============================================
  # PCIe EP Slot
  create_bd_port -dir I -from 15 -to 0 pcie_ep_rxn
  create_bd_port -dir I -from 15 -to 0 pcie_ep_rxp
  create_bd_port -dir O -from 15 -to 0 pcie_ep_txn
  create_bd_port -dir O -from 15 -to 0 pcie_ep_txp

#=============================================
# System clock connection
#=============================================
  
  # PCIe EP reference clock and system clk (100MHz)
  connect_bd_net [get_bd_ports sys_clk] \
      [get_bd_pins qdma_ep/sys_clk]

  connect_bd_net [get_bd_ports sys_clk_gt] \
      [get_bd_pins qdma_ep/sys_clk_gt]

  # AXI clock output
  connect_bd_net [get_bd_pins qdma_ep/axi_aclk] \
        [get_bd_ports axi_aclk]

#=============================================
# System reset connection
#=============================================

  # perst for AXI PCIe Endpoint
  connect_bd_net [get_bd_pins qdma_ep/sys_rst_n] \
        [get_bd_ports sys_rst_n]

  connect_bd_net [get_bd_pins qdma_ep/soft_reset_n] \
        [get_bd_pins qdma_ep_soft_rst_n/dout]

  # AXI resetn output
  connect_bd_net [get_bd_pins qdma_ep/axi_aresetn] \
        [get_bd_ports axi_aresetn]

#==============================================
# GT Port connection
#==============================================
  # PCIe EP slot
  connect_bd_net [get_bd_ports pcie_ep_rxn] [get_bd_pins qdma_ep/pci_exp_rxn]
  connect_bd_net [get_bd_ports pcie_ep_rxp] [get_bd_pins qdma_ep/pci_exp_rxp]
  connect_bd_net [get_bd_ports pcie_ep_txn] [get_bd_pins qdma_ep/pci_exp_txn]
  connect_bd_net [get_bd_ports pcie_ep_txp] [get_bd_pins qdma_ep/pci_exp_txp]

#=============================================
# Make AXI-Lite port external
#=============================================

  make_bd_intf_pins_external [get_bd_intf_pins qdma_ep/M_AXI_BRIDGE]

#=============================================
# Make AXI-Stream ports of DMA channels external
#=============================================

  make_bd_intf_pins_external [get_bd_intf_pins qdma_ep/M_AXIS_H2C]
  make_bd_intf_pins_external [get_bd_intf_pins qdma_ep/S_AXIS_C2H]
  make_bd_intf_pins_external [get_bd_intf_pins qdma_ep/S_AXIS_C2H_CMPT]
  make_bd_intf_pins_external [get_bd_intf_pins qdma_ep/H2C_BYP_IN_ST]
  make_bd_intf_pins_external [get_bd_intf_pins qdma_ep/C2H_BYP_IN_ST]
  make_bd_intf_pins_external [get_bd_intf_pins qdma_ep/H2C_BYP_OUT]
  make_bd_intf_pins_external [get_bd_intf_pins qdma_ep/C2H_BYP_OUT]
  make_bd_intf_pins_external [get_bd_intf_pins qdma_ep/DSC_CRDT_IN]
  make_bd_intf_pins_external [get_bd_intf_pins qdma_ep/TM_DSC_STS]

#=============================================
# Constant ready signal
#=============================================

  connect_bd_net [get_bd_pins ready_set/dout] \
      [get_bd_pins qdma_ep/qsts_out_rdy]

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

