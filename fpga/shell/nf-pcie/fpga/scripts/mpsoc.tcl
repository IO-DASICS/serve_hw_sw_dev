
################################################################
# This is a generated script based on design: mpsoc
#
# Though there are limitations about the generated script,
# the main purpose of this utility is to make learning
# IP Integrator Tcl commands easier.
################################################################

namespace eval _tcl {
proc get_script_folder {} {
   set script_path [file normalize [info script]]
   set script_folder [file dirname $script_path]
   return $script_folder
}
}
variable script_folder
set script_folder [_tcl::get_script_folder]

################################################################
# Check if script is running in correct Vivado version.
################################################################
set scripts_vivado_version 2020.2
set current_vivado_version [version -short]

if { [string first $scripts_vivado_version $current_vivado_version] == -1 } {
   puts ""
   catch {common::send_gid_msg -ssname BD::TCL -id 2041 -severity "ERROR" "This script was generated using Vivado <$scripts_vivado_version> and is being run in <$current_vivado_version> of Vivado. Please run the script in Vivado <$scripts_vivado_version> then open the design in Vivado <$current_vivado_version>. Upgrade the design by running \"Tools => Report => Report IP Status...\", then run write_bd_tcl to create an updated script."}

   return 1
}

################################################################
# START
################################################################

# To test this script, run the following commands from Vivado Tcl console:
# source mpsoc_script.tcl


# The design that will be created by this Tcl script contains the following 
# module references:
# counter, counter, ar_to_bd_pktizer, ar_to_bd_pktizer, axis_ic_connector, axis_ic_connector, axis_ic_connector, axis_ic_connector, axis_ic_connector, axis_ic_connector, axis_ic_connector, axis_ic_connector, axis_tdest_width_converter, axis_tvalid_gating, fifo, fifo, credit_manager, dbchecker_wrapper, qdma_c2h_byp_ctrl, qdma_ep, qdma_ep_axis_wrapper, qdma_h2c_byp_ctrl, w_data_connector

# Please add the sources of those modules before sourcing this Tcl script.

# If there is no project opened, this script will create a
# project, but make sure you do not have an existing project
# <./myproj/project_1.xpr> in the current working folder.

set list_projs [get_projects -quiet]
if { $list_projs eq "" } {
   create_project project_1 myproj -part xczu19eg-ffvc1760-2-e
   set_property BOARD_PART sugon:nf_card:part0:2.0 [current_project]
}


# CHANGE DESIGN NAME HERE
variable design_name
set design_name mpsoc

# If you do not already have an existing IP Integrator design open,
# you can create a design using the following command:
#    create_bd_design $design_name

# Creating design if needed
set errMsg ""
set nRet 0

set cur_design [current_bd_design -quiet]
set list_cells [get_bd_cells -quiet]

if { ${design_name} eq "" } {
   # USE CASES:
   #    1) Design_name not set

   set errMsg "Please set the variable <design_name> to a non-empty value."
   set nRet 1

} elseif { ${cur_design} ne "" && ${list_cells} eq "" } {
   # USE CASES:
   #    2): Current design opened AND is empty AND names same.
   #    3): Current design opened AND is empty AND names diff; design_name NOT in project.
   #    4): Current design opened AND is empty AND names diff; design_name exists in project.

   if { $cur_design ne $design_name } {
      common::send_gid_msg -ssname BD::TCL -id 2001 -severity "INFO" "Changing value of <design_name> from <$design_name> to <$cur_design> since current design is empty."
      set design_name [get_property NAME $cur_design]
   }
   common::send_gid_msg -ssname BD::TCL -id 2002 -severity "INFO" "Constructing design in IPI design <$cur_design>..."

} elseif { ${cur_design} ne "" && $list_cells ne "" && $cur_design eq $design_name } {
   # USE CASES:
   #    5) Current design opened AND has components AND same names.

   set errMsg "Design <$design_name> already exists in your project, please set the variable <design_name> to another value."
   set nRet 1
} elseif { [get_files -quiet ${design_name}.bd] ne "" } {
   # USE CASES: 
   #    6) Current opened design, has components, but diff names, design_name exists in project.
   #    7) No opened design, design_name exists in project.

   set errMsg "Design <$design_name> already exists in your project, please set the variable <design_name> to another value."
   set nRet 2

} else {
   # USE CASES:
   #    8) No opened design, design_name not in project.
   #    9) Current opened design, has components, but diff names, design_name not in project.

   common::send_gid_msg -ssname BD::TCL -id 2003 -severity "INFO" "Currently there is no design <$design_name> in project, so creating one..."

   create_bd_design $design_name

   common::send_gid_msg -ssname BD::TCL -id 2004 -severity "INFO" "Making design <$design_name> as current_bd_design."
   current_bd_design $design_name

}

common::send_gid_msg -ssname BD::TCL -id 2005 -severity "INFO" "Currently the variable <design_name> is equal to \"$design_name\"."

if { $nRet != 0 } {
   catch {common::send_gid_msg -ssname BD::TCL -id 2006 -severity "ERROR" $errMsg}
   return $nRet
}

set bCheckIPsPassed 1
##################################################################
# CHECK IPs
##################################################################
set bCheckIPs 1
if { $bCheckIPs == 1 } {
   set list_check_ips "\ 
xilinx.com:ip:axi_gpio:2.0\
xilinx.com:ip:axi_intc:4.1\
xilinx.com:ip:xlconcat:2.1\
xilinx.com:ip:axi_mcdma:1.1\
xilinx.com:ip:axis_dwidth_converter:1.1\
xilinx.com:ip:xlconstant:1.1\
xilinx.com:ip:util_ds_buf:2.1\
xilinx.com:ip:util_vector_logic:2.0\
xilinx.com:ip:proc_sys_reset:5.0\
xilinx.com:ip:xlslice:1.0\
xilinx.com:ip:system_ila:1.1\
xilinx.com:ip:xdma:4.1\
xilinx.com:ip:zynq_ultra_ps_e:3.3\
"

   set list_ips_missing ""
   common::send_gid_msg -ssname BD::TCL -id 2011 -severity "INFO" "Checking if the following IPs exist in the project's IP catalog: $list_check_ips ."

   foreach ip_vlnv $list_check_ips {
      set ip_obj [get_ipdefs -all $ip_vlnv]
      if { $ip_obj eq "" } {
         lappend list_ips_missing $ip_vlnv
      }
   }

   if { $list_ips_missing ne "" } {
      catch {common::send_gid_msg -ssname BD::TCL -id 2012 -severity "ERROR" "The following IPs are not found in the IP Catalog:\n  $list_ips_missing\n\nResolution: Please add the repository containing the IP(s) to the project." }
      set bCheckIPsPassed 0
   }

}

##################################################################
# CHECK Modules
##################################################################
set bCheckModules 1
if { $bCheckModules == 1 } {
   set list_check_mods "\ 
counter\
counter\
ar_to_bd_pktizer\
ar_to_bd_pktizer\
axis_ic_connector\
axis_ic_connector\
axis_ic_connector\
axis_ic_connector\
axis_ic_connector\
axis_ic_connector\
axis_ic_connector\
axis_ic_connector\
axis_tdest_width_converter\
axis_tvalid_gating\
fifo\
fifo\
credit_manager\
dbchecker_wrapper\
qdma_c2h_byp_ctrl\
qdma_ep\
qdma_ep_axis_wrapper\
qdma_h2c_byp_ctrl\
w_data_connector\
"

   set list_mods_missing ""
   common::send_gid_msg -ssname BD::TCL -id 2020 -severity "INFO" "Checking if the following modules exist in the project's sources: $list_check_mods ."

   foreach mod_vlnv $list_check_mods {
      if { [can_resolve_reference $mod_vlnv] == 0 } {
         lappend list_mods_missing $mod_vlnv
      }
   }

   if { $list_mods_missing ne "" } {
      catch {common::send_gid_msg -ssname BD::TCL -id 2021 -severity "ERROR" "The following module(s) are not found in the project: $list_mods_missing" }
      common::send_gid_msg -ssname BD::TCL -id 2022 -severity "INFO" "Please add source files for the missing module(s) above."
      set bCheckIPsPassed 0
   }
}

if { $bCheckIPsPassed != 1 } {
  common::send_gid_msg -ssname BD::TCL -id 2023 -severity "WARNING" "Will not continue with creation of design due to the error(s) above."
  return 3
}

##################################################################
# DESIGN PROCs
##################################################################



# Procedure to create entire design; Provide argument to make
# procedure reusable. If parentCell is "", will use root.
proc create_root_design { parentCell } {

  variable script_folder
  variable design_name

  if { $parentCell eq "" } {
     set parentCell [get_bd_cells /]
  }

  # Get object for parentCell
  set parentObj [get_bd_cells $parentCell]
  if { $parentObj == "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2090 -severity "ERROR" "Unable to find parent cell <$parentCell>!"}
     return
  }

  # Make sure parentObj is hier blk
  set parentType [get_property TYPE $parentObj]
  if { $parentType ne "hier" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2091 -severity "ERROR" "Parent <$parentObj> has TYPE = <$parentType>. Expected to be <hier>."}
     return
  }

  # Save current instance; Restore later
  set oldCurInst [current_bd_instance .]

  # Set parent object as current
  current_bd_instance $parentObj


  # Create interface ports
  set c0_ddr4 [ create_bd_intf_port -mode Master -vlnv xilinx.com:interface:ddr4_rtl:1.0 c0_ddr4 ]

  set pcie_ep_gt_ref_clk [ create_bd_intf_port -mode Slave -vlnv xilinx.com:interface:diff_clock_rtl:1.0 pcie_ep_gt_ref_clk ]
  set_property -dict [ list \
   CONFIG.FREQ_HZ {100000000} \
   ] $pcie_ep_gt_ref_clk

  set pcie_rc_gt_ref_clk_0 [ create_bd_intf_port -mode Slave -vlnv xilinx.com:interface:diff_clock_rtl:1.0 pcie_rc_gt_ref_clk_0 ]
  set_property -dict [ list \
   CONFIG.FREQ_HZ {100000000} \
   ] $pcie_rc_gt_ref_clk_0

  set pcie_rc_gt_ref_clk_1 [ create_bd_intf_port -mode Slave -vlnv xilinx.com:interface:diff_clock_rtl:1.0 pcie_rc_gt_ref_clk_1 ]
  set_property -dict [ list \
   CONFIG.FREQ_HZ {100000000} \
   ] $pcie_rc_gt_ref_clk_1


  # Create ports
  set pcie_ep_perstn [ create_bd_port -dir I -type rst pcie_ep_perstn ]
  set pcie_ep_rxn [ create_bd_port -dir I -from 15 -to 0 pcie_ep_rxn ]
  set pcie_ep_rxp [ create_bd_port -dir I -from 15 -to 0 pcie_ep_rxp ]
  set pcie_ep_txn [ create_bd_port -dir O -from 15 -to 0 pcie_ep_txn ]
  set pcie_ep_txp [ create_bd_port -dir O -from 15 -to 0 pcie_ep_txp ]
  set pcie_rc_perstn_0 [ create_bd_port -dir O -from 0 -to 0 -type rst pcie_rc_perstn_0 ]
  set pcie_rc_perstn_1 [ create_bd_port -dir O -from 0 -to 0 -type rst pcie_rc_perstn_1 ]
  set pcie_rp_rxn_0 [ create_bd_port -dir I -from 3 -to 0 pcie_rp_rxn_0 ]
  set pcie_rp_rxn_1 [ create_bd_port -dir I -from 3 -to 0 pcie_rp_rxn_1 ]
  set pcie_rp_rxp_0 [ create_bd_port -dir I -from 3 -to 0 pcie_rp_rxp_0 ]
  set pcie_rp_rxp_1 [ create_bd_port -dir I -from 3 -to 0 pcie_rp_rxp_1 ]
  set pcie_rp_txn_0 [ create_bd_port -dir O -from 3 -to 0 pcie_rp_txn_0 ]
  set pcie_rp_txn_1 [ create_bd_port -dir O -from 3 -to 0 pcie_rp_txn_1 ]
  set pcie_rp_txp_0 [ create_bd_port -dir O -from 3 -to 0 pcie_rp_txp_0 ]
  set pcie_rp_txp_1 [ create_bd_port -dir O -from 3 -to 0 pcie_rp_txp_1 ]

  # Create instance: axi_gpio_0, and set properties
  set axi_gpio_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_gpio:2.0 axi_gpio_0 ]
  set_property -dict [ list \
   CONFIG.C_ALL_INPUTS {1} \
   CONFIG.C_ALL_INPUTS_2 {1} \
   CONFIG.C_IS_DUAL {1} \
 ] $axi_gpio_0

  # Create instance: axi_gpio_1, and set properties
  set axi_gpio_1 [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_gpio:2.0 axi_gpio_1 ]
  set_property -dict [ list \
   CONFIG.C_ALL_INPUTS {1} \
   CONFIG.C_ALL_INPUTS_2 {1} \
   CONFIG.C_IS_DUAL {1} \
 ] $axi_gpio_1

  # Create instance: axi_gpio_byp, and set properties
  set axi_gpio_byp [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_gpio:2.0 axi_gpio_byp ]
  set_property -dict [ list \
   CONFIG.C_ALL_INPUTS {1} \
   CONFIG.C_ALL_INPUTS_2 {1} \
   CONFIG.C_IS_DUAL {1} \
 ] $axi_gpio_byp

  # Create instance: axi_gpio_pfch_tag, and set properties
  set axi_gpio_pfch_tag [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_gpio:2.0 axi_gpio_pfch_tag ]
  set_property -dict [ list \
   CONFIG.C_ALL_INPUTS {0} \
   CONFIG.C_ALL_INPUTS_2 {0} \
   CONFIG.C_ALL_OUTPUTS {1} \
   CONFIG.C_ALL_OUTPUTS_2 {1} \
   CONFIG.C_IS_DUAL {1} \
 ] $axi_gpio_pfch_tag

  # Create instance: axi_ic_dbchecker, and set properties
  set axi_ic_dbchecker [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_interconnect:2.1 axi_ic_dbchecker ]
  set_property -dict [ list \
   CONFIG.NUM_MI {1} \
   CONFIG.NUM_SI {2} \
   CONFIG.STRATEGY {2} \
 ] $axi_ic_dbchecker

  # Create instance: axi_ic_mcdma, and set properties
  set axi_ic_mcdma [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_interconnect:2.1 axi_ic_mcdma ]
  set_property -dict [ list \
   CONFIG.M00_HAS_REGSLICE {4} \
   CONFIG.NUM_MI {1} \
   CONFIG.NUM_SI {1} \
 ] $axi_ic_mcdma

  # Create instance: axi_ic_mcdma_mmio, and set properties
  set axi_ic_mcdma_mmio [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_interconnect:2.1 axi_ic_mcdma_mmio ]
  set_property -dict [ list \
   CONFIG.M00_HAS_REGSLICE {4} \
   CONFIG.M01_HAS_REGSLICE {4} \
   CONFIG.M02_HAS_REGSLICE {4} \
   CONFIG.M03_HAS_REGSLICE {4} \
   CONFIG.M04_HAS_REGSLICE {4} \
   CONFIG.NUM_MI {6} \
   CONFIG.NUM_SI {1} \
   CONFIG.S00_HAS_REGSLICE {3} \
 ] $axi_ic_mcdma_mmio

  # Create instance: axi_ic_nvme_qe_dma, and set properties
  set axi_ic_nvme_qe_dma [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_interconnect:2.1 axi_ic_nvme_qe_dma ]
  set_property -dict [ list \
   CONFIG.M00_HAS_REGSLICE {4} \
   CONFIG.NUM_MI {1} \
   CONFIG.NUM_SI {8} \
 ] $axi_ic_nvme_qe_dma

  # Create instance: axi_ic_nvme_qe_dma_mmio, and set properties
  set axi_ic_nvme_qe_dma_mmio [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_interconnect:2.1 axi_ic_nvme_qe_dma_mmio ]
  set_property -dict [ list \
   CONFIG.M00_HAS_REGSLICE {4} \
   CONFIG.M01_HAS_REGSLICE {4} \
   CONFIG.M02_HAS_REGSLICE {4} \
   CONFIG.M03_HAS_REGSLICE {4} \
   CONFIG.M04_HAS_REGSLICE {4} \
   CONFIG.M05_HAS_REGSLICE {4} \
   CONFIG.M06_HAS_REGSLICE {4} \
   CONFIG.M07_HAS_REGSLICE {4} \
   CONFIG.NUM_MI {8} \
   CONFIG.NUM_SI {1} \
   CONFIG.S00_HAS_REGSLICE {3} \
 ] $axi_ic_nvme_qe_dma_mmio

  # Create instance: axi_ic_pcie_rc_bar, and set properties
  set axi_ic_pcie_rc_bar [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_interconnect:2.1 axi_ic_pcie_rc_bar ]
  set_property -dict [ list \
   CONFIG.NUM_MI {2} \
   CONFIG.NUM_SI {1} \
   CONFIG.S00_HAS_REGSLICE {1} \
 ] $axi_ic_pcie_rc_bar

  # Create instance: axi_ic_pcie_rc_dma, and set properties
  set axi_ic_pcie_rc_dma [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_interconnect:2.1 axi_ic_pcie_rc_dma ]
  set_property -dict [ list \
   CONFIG.M00_HAS_REGSLICE {1} \
   CONFIG.NUM_MI {1} \
   CONFIG.NUM_SI {2} \
   CONFIG.STRATEGY {2} \
 ] $axi_ic_pcie_rc_dma

  # Create instance: axi_ic_pcie_rc_mmio, and set properties
  set axi_ic_pcie_rc_mmio [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_interconnect:2.1 axi_ic_pcie_rc_mmio ]
  set_property -dict [ list \
   CONFIG.NUM_MI {3} \
   CONFIG.NUM_SI {1} \
 ] $axi_ic_pcie_rc_mmio

  # Create instance: axi_mcdma_intr, and set properties
  set axi_mcdma_intr [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_intc:4.1 axi_mcdma_intr ]
  set_property -dict [ list \
   CONFIG.C_IRQ_CONNECTION {1} \
   CONFIG.C_IRQ_IS_LEVEL {0} \
 ] $axi_mcdma_intr

  # Create instance: axi_mcdma_intr_concat, and set properties
  set axi_mcdma_intr_concat [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlconcat:2.1 axi_mcdma_intr_concat ]
  set_property -dict [ list \
   CONFIG.NUM_PORTS {5} \
 ] $axi_mcdma_intr_concat

  # Create instance: axi_nvme_qe_dma_0, and set properties
  set axi_nvme_qe_dma_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_mcdma:1.1 axi_nvme_qe_dma_0 ]
  set_property -dict [ list \
   CONFIG.c_addr_width {40} \
   CONFIG.c_include_mm2s_dre {1} \
   CONFIG.c_include_s2mm_dre {1} \
   CONFIG.c_m_axi_mm2s_data_width {128} \
   CONFIG.c_m_axi_s2mm_data_width {512} \
   CONFIG.c_m_axis_mm2s_tdata_width {128} \
   CONFIG.c_mm2s_burst_size {256} \
   CONFIG.c_num_mm2s_channels {4} \
   CONFIG.c_num_s2mm_channels {4} \
   CONFIG.c_prmry_is_aclk_async {1} \
   CONFIG.c_s2mm_burst_size {64} \
   CONFIG.c_sg_include_stscntrl_strm {0} \
   CONFIG.c_sg_length_width {16} \
   CONFIG.c_sg_use_stsapp_length {0} \
 ] $axi_nvme_qe_dma_0

  # Create instance: axi_nvme_qe_dma_intc_0, and set properties
  set axi_nvme_qe_dma_intc_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_intc:4.1 axi_nvme_qe_dma_intc_0 ]
  set_property -dict [ list \
   CONFIG.C_IRQ_CONNECTION {1} \
   CONFIG.C_IRQ_IS_LEVEL {0} \
 ] $axi_nvme_qe_dma_intc_0

  # Create instance: axi_nvme_qe_dma_intr_concat_0, and set properties
  set axi_nvme_qe_dma_intr_concat_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlconcat:2.1 axi_nvme_qe_dma_intr_concat_0 ]
  set_property -dict [ list \
   CONFIG.NUM_PORTS {32} \
 ] $axi_nvme_qe_dma_intr_concat_0

  # Create instance: axis_dwidth_converter_r, and set properties
  set axis_dwidth_converter_r [ create_bd_cell -type ip -vlnv xilinx.com:ip:axis_dwidth_converter:1.1 axis_dwidth_converter_r ]
  set_property -dict [ list \
   CONFIG.HAS_MI_TKEEP {1} \
   CONFIG.HAS_TKEEP {1} \
   CONFIG.HAS_TLAST {1} \
   CONFIG.M_TDATA_NUM_BYTES {64} \
   CONFIG.S_TDATA_NUM_BYTES {16} \
   CONFIG.TUSER_BITS_PER_BYTE {1} \
 ] $axis_dwidth_converter_r

  # Create instance: axis_ic_h2c_req_in, and set properties
  set axis_ic_h2c_req_in [ create_bd_cell -type ip -vlnv xilinx.com:ip:axis_interconnect:2.1 axis_ic_h2c_req_in ]
  set_property -dict [ list \
   CONFIG.ARB_ON_MAX_XFERS {1} \
   CONFIG.ARB_ON_TLAST {1} \
   CONFIG.ENABLE_ADVANCED_OPTIONS {1} \
   CONFIG.M00_FIFO_DEPTH {64} \
   CONFIG.M00_FIFO_MODE {1} \
   CONFIG.M01_FIFO_DEPTH {64} \
   CONFIG.M01_FIFO_MODE {1} \
   CONFIG.M02_FIFO_DEPTH {64} \
   CONFIG.M02_FIFO_MODE {1} \
   CONFIG.M03_FIFO_DEPTH {64} \
   CONFIG.M03_FIFO_MODE {1} \
   CONFIG.M04_FIFO_DEPTH {64} \
   CONFIG.M04_FIFO_MODE {1} \
   CONFIG.M05_FIFO_DEPTH {64} \
   CONFIG.M05_FIFO_MODE {1} \
   CONFIG.M06_FIFO_DEPTH {64} \
   CONFIG.M06_FIFO_MODE {1} \
   CONFIG.M07_FIFO_DEPTH {64} \
   CONFIG.M07_FIFO_MODE {1} \
   CONFIG.NUM_MI {8} \
   CONFIG.NUM_SI {1} \
   CONFIG.S00_FIFO_DEPTH {64} \
   CONFIG.S00_FIFO_MODE {1} \
   CONFIG.XBAR_TDATA_NUM_BYTES {64} \
 ] $axis_ic_h2c_req_in

  # Create instance: axis_ic_h2c_req_out, and set properties
  set axis_ic_h2c_req_out [ create_bd_cell -type ip -vlnv xilinx.com:ip:axis_interconnect:2.1 axis_ic_h2c_req_out ]
  set_property -dict [ list \
   CONFIG.ARB_ON_MAX_XFERS {0} \
   CONFIG.ARB_ON_TLAST {1} \
   CONFIG.ENABLE_ADVANCED_OPTIONS {1} \
   CONFIG.M00_AXIS_BASETDEST {0x00000000} \
   CONFIG.M00_AXIS_HIGHTDEST {0x000000FF} \
   CONFIG.M00_FIFO_DEPTH {64} \
   CONFIG.M00_FIFO_MODE {1} \
   CONFIG.NUM_MI {1} \
   CONFIG.NUM_SI {8} \
   CONFIG.S00_FIFO_DEPTH {64} \
   CONFIG.S00_FIFO_MODE {1} \
   CONFIG.S01_FIFO_DEPTH {64} \
   CONFIG.S01_FIFO_MODE {1} \
   CONFIG.S02_FIFO_DEPTH {64} \
   CONFIG.S02_FIFO_MODE {1} \
   CONFIG.S03_FIFO_DEPTH {64} \
   CONFIG.S03_FIFO_MODE {1} \
   CONFIG.S04_FIFO_DEPTH {64} \
   CONFIG.S04_FIFO_MODE {1} \
   CONFIG.S05_FIFO_DEPTH {64} \
   CONFIG.S05_FIFO_MODE {1} \
   CONFIG.S06_FIFO_DEPTH {64} \
   CONFIG.S06_FIFO_MODE {1} \
   CONFIG.S07_FIFO_DEPTH {64} \
   CONFIG.S07_FIFO_MODE {1} \
   CONFIG.XBAR_TDATA_NUM_BYTES {64} \
 ] $axis_ic_h2c_req_out

  # Create instance: axis_ic_qdma_c2h, and set properties
  set axis_ic_qdma_c2h [ create_bd_cell -type ip -vlnv xilinx.com:ip:axis_interconnect:2.1 axis_ic_qdma_c2h ]
  set_property -dict [ list \
   CONFIG.ARB_ON_MAX_XFERS {1} \
   CONFIG.ARB_ON_TLAST {1} \
   CONFIG.ENABLE_ADVANCED_OPTIONS {1} \
   CONFIG.M00_AXIS_BASETDEST {00000000000000000000000000000000} \
   CONFIG.M00_AXIS_HIGHTDEST {0x000000FF} \
   CONFIG.M00_FIFO_DEPTH {4096} \
   CONFIG.M00_FIFO_MODE {1} \
   CONFIG.M01_AXIS_BASETDEST {0X00000100} \
   CONFIG.M01_AXIS_HIGHTDEST {0X00000100} \
   CONFIG.M01_FIFO_DEPTH {4096} \
   CONFIG.M01_FIFO_MODE {1} \
   CONFIG.NUM_MI {2} \
   CONFIG.NUM_SI {1} \
   CONFIG.S00_FIFO_DEPTH {4096} \
   CONFIG.S00_FIFO_MODE {1} \
   CONFIG.XBAR_TDATA_NUM_BYTES {64} \
 ] $axis_ic_qdma_c2h

  # Create instance: axis_ic_qdma_c2h_data, and set properties
  set axis_ic_qdma_c2h_data [ create_bd_cell -type ip -vlnv xilinx.com:ip:axis_interconnect:2.1 axis_ic_qdma_c2h_data ]
  set_property -dict [ list \
   CONFIG.ARB_ON_MAX_XFERS {0} \
   CONFIG.ARB_ON_TLAST {1} \
   CONFIG.ENABLE_ADVANCED_OPTIONS {1} \
   CONFIG.M00_AXIS_BASETDEST {0x00000000} \
   CONFIG.M00_AXIS_HIGHTDEST {0x000000FF} \
   CONFIG.M00_FIFO_DEPTH {64} \
   CONFIG.M00_FIFO_MODE {1} \
   CONFIG.NUM_MI {1} \
   CONFIG.NUM_SI {2} \
   CONFIG.S00_FIFO_DEPTH {64} \
   CONFIG.S00_FIFO_MODE {1} \
   CONFIG.S01_FIFO_DEPTH {64} \
   CONFIG.S01_FIFO_MODE {1} \
   CONFIG.XBAR_TDATA_NUM_BYTES {64} \
 ] $axis_ic_qdma_c2h_data

  # Create instance: axis_ic_qdma_h2c, and set properties
  set axis_ic_qdma_h2c [ create_bd_cell -type ip -vlnv xilinx.com:ip:axis_interconnect:2.1 axis_ic_qdma_h2c ]
  set_property -dict [ list \
   CONFIG.ENABLE_ADVANCED_OPTIONS {1} \
   CONFIG.M00_AXIS_BASETDEST {00000000000000000000000000000000} \
   CONFIG.M00_AXIS_HIGHTDEST {0x00000008} \
   CONFIG.M00_FIFO_DEPTH {4096} \
   CONFIG.M00_FIFO_MODE {1} \
   CONFIG.M01_AXIS_BASETDEST {0x00000009} \
   CONFIG.M01_AXIS_HIGHTDEST {0x00000010} \
   CONFIG.M01_FIFO_DEPTH {4096} \
   CONFIG.M01_FIFO_MODE {1} \
   CONFIG.NUM_MI {2} \
   CONFIG.NUM_SI {3} \
   CONFIG.XBAR_TDATA_NUM_BYTES {64} \
 ] $axis_ic_qdma_h2c

  # Create instance: concat_intr, and set properties
  set concat_intr [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlconcat:2.1 concat_intr ]
  set_property -dict [ list \
   CONFIG.NUM_PORTS {7} \
 ] $concat_intr

  # Create instance: const_axcache, and set properties
  set const_axcache [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 const_axcache ]
  set_property -dict [ list \
   CONFIG.CONST_VAL {0xb} \
   CONFIG.CONST_WIDTH {4} \
 ] $const_axcache

  # Create instance: const_axprot, and set properties
  set const_axprot [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 const_axprot ]
  set_property -dict [ list \
   CONFIG.CONST_VAL {0x2} \
   CONFIG.CONST_WIDTH {3} \
 ] $const_axprot

  # Create instance: const_vcc, and set properties
  set const_vcc [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 const_vcc ]
  set_property -dict [ list \
   CONFIG.CONST_VAL {0x1} \
   CONFIG.CONST_WIDTH {1} \
 ] $const_vcc

  # Create instance: packet_counter_6, and set properties
  set block_name counter
  set block_cell_name packet_counter_6
  if { [catch {set packet_counter_6 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $packet_counter_6 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: packet_counter_7, and set properties
  set block_name counter
  set block_cell_name packet_counter_7
  if { [catch {set packet_counter_7 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $packet_counter_7 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: pcie_ep_ref_clk_buf, and set properties
  set pcie_ep_ref_clk_buf [ create_bd_cell -type ip -vlnv xilinx.com:ip:util_ds_buf:2.1 pcie_ep_ref_clk_buf ]
  set_property -dict [ list \
   CONFIG.C_BUF_TYPE {IBUFDSGTE} \
 ] $pcie_ep_ref_clk_buf

  # Create instance: pcie_rc_dcm_locked_gen, and set properties
  set pcie_rc_dcm_locked_gen [ create_bd_cell -type ip -vlnv xilinx.com:ip:util_vector_logic:2.0 pcie_rc_dcm_locked_gen ]
  set_property -dict [ list \
   CONFIG.C_SIZE {1} \
 ] $pcie_rc_dcm_locked_gen

  # Create instance: pcie_rc_ref_clk_buf_0, and set properties
  set pcie_rc_ref_clk_buf_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:util_ds_buf:2.1 pcie_rc_ref_clk_buf_0 ]
  set_property -dict [ list \
   CONFIG.C_BUF_TYPE {IBUFDSGTE} \
 ] $pcie_rc_ref_clk_buf_0

  # Create instance: pcie_rc_ref_clk_buf_1, and set properties
  set pcie_rc_ref_clk_buf_1 [ create_bd_cell -type ip -vlnv xilinx.com:ip:util_ds_buf:2.1 pcie_rc_ref_clk_buf_1 ]
  set_property -dict [ list \
   CONFIG.C_BUF_TYPE {IBUFDSGTE} \
 ] $pcie_rc_ref_clk_buf_1

  # Create instance: pcie_rc_sync_reset, and set properties
  set pcie_rc_sync_reset [ create_bd_cell -type ip -vlnv xilinx.com:ip:proc_sys_reset:5.0 pcie_rc_sync_reset ]

  # Create instance: pcie_rp_0_sync_reset, and set properties
  set pcie_rp_0_sync_reset [ create_bd_cell -type ip -vlnv xilinx.com:ip:proc_sys_reset:5.0 pcie_rp_0_sync_reset ]

  # Create instance: pcie_rp_1_sync_reset, and set properties
  set pcie_rp_1_sync_reset [ create_bd_cell -type ip -vlnv xilinx.com:ip:proc_sys_reset:5.0 pcie_rp_1_sync_reset ]

  # Create instance: qid_slice_to_tdest, and set properties
  set qid_slice_to_tdest [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlslice:1.0 qid_slice_to_tdest ]
  set_property -dict [ list \
   CONFIG.DIN_FROM {1} \
   CONFIG.DIN_TO {0} \
   CONFIG.DIN_WIDTH {8} \
   CONFIG.DOUT_WIDTH {2} \
 ] $qid_slice_to_tdest

  # Create instance: system_ila_0, and set properties
  set system_ila_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:system_ila:1.1 system_ila_0 ]
  set_property -dict [ list \
   CONFIG.ALL_PROBE_SAME_MU_CNT {1} \
   CONFIG.C_BRAM_CNT {0} \
   CONFIG.C_DATA_DEPTH {1024} \
   CONFIG.C_PROBE0_MU_CNT {1} \
   CONFIG.C_SLOT_0_MAX_RD_BURSTS {2} \
   CONFIG.C_SLOT_0_MAX_WR_BURSTS {2} \
   CONFIG.C_TRIGOUT_EN {true} \
 ] $system_ila_0

  # Create instance: system_ila_1, and set properties
  set system_ila_1 [ create_bd_cell -type ip -vlnv xilinx.com:ip:system_ila:1.1 system_ila_1 ]
  set_property -dict [ list \
   CONFIG.ALL_PROBE_SAME_MU_CNT {1} \
   CONFIG.C_BRAM_CNT {6} \
   CONFIG.C_DATA_DEPTH {1024} \
   CONFIG.C_NUM_MONITOR_SLOTS {2} \
   CONFIG.C_PROBE0_MU_CNT {1} \
   CONFIG.C_SLOT {0} \
   CONFIG.C_SLOT_0_MAX_RD_BURSTS {2} \
   CONFIG.C_SLOT_0_MAX_WR_BURSTS {2} \
   CONFIG.C_TRIGIN_EN {true} \
 ] $system_ila_1

  # Create instance: u_ar_to_bd_pktizer, and set properties
  set block_name ar_to_bd_pktizer
  set block_cell_name u_ar_to_bd_pktizer
  if { [catch {set u_ar_to_bd_pktizer [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $u_ar_to_bd_pktizer eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: u_aw_to_bd_pktizer, and set properties
  set block_name ar_to_bd_pktizer
  set block_cell_name u_aw_to_bd_pktizer
  if { [catch {set u_aw_to_bd_pktizer [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $u_aw_to_bd_pktizer eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: u_axis_ic_connector0, and set properties
  set block_name axis_ic_connector
  set block_cell_name u_axis_ic_connector0
  if { [catch {set u_axis_ic_connector0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $u_axis_ic_connector0 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: u_axis_ic_connector1, and set properties
  set block_name axis_ic_connector
  set block_cell_name u_axis_ic_connector1
  if { [catch {set u_axis_ic_connector1 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $u_axis_ic_connector1 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: u_axis_ic_connector2, and set properties
  set block_name axis_ic_connector
  set block_cell_name u_axis_ic_connector2
  if { [catch {set u_axis_ic_connector2 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $u_axis_ic_connector2 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: u_axis_ic_connector3, and set properties
  set block_name axis_ic_connector
  set block_cell_name u_axis_ic_connector3
  if { [catch {set u_axis_ic_connector3 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $u_axis_ic_connector3 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: u_axis_ic_connector4, and set properties
  set block_name axis_ic_connector
  set block_cell_name u_axis_ic_connector4
  if { [catch {set u_axis_ic_connector4 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $u_axis_ic_connector4 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: u_axis_ic_connector5, and set properties
  set block_name axis_ic_connector
  set block_cell_name u_axis_ic_connector5
  if { [catch {set u_axis_ic_connector5 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $u_axis_ic_connector5 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: u_axis_ic_connector6, and set properties
  set block_name axis_ic_connector
  set block_cell_name u_axis_ic_connector6
  if { [catch {set u_axis_ic_connector6 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $u_axis_ic_connector6 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: u_axis_ic_connector7, and set properties
  set block_name axis_ic_connector
  set block_cell_name u_axis_ic_connector7
  if { [catch {set u_axis_ic_connector7 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $u_axis_ic_connector7 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: u_axis_tdest_width_converter, and set properties
  set block_name axis_tdest_width_converter
  set block_cell_name u_axis_tdest_width_converter
  if { [catch {set u_axis_tdest_width_converter [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $u_axis_tdest_width_converter eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: u_axis_tvalid_gating, and set properties
  set block_name axis_tvalid_gating
  set block_cell_name u_axis_tvalid_gating
  if { [catch {set u_axis_tvalid_gating [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $u_axis_tvalid_gating eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: u_cmpt_fifo, and set properties
  set block_name fifo
  set block_cell_name u_cmpt_fifo
  if { [catch {set u_cmpt_fifo [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $u_cmpt_fifo eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: u_crdt_fifo, and set properties
  set block_name fifo
  set block_cell_name u_crdt_fifo
  if { [catch {set u_crdt_fifo [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $u_crdt_fifo eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: u_credit_manager, and set properties
  set block_name credit_manager
  set block_cell_name u_credit_manager
  if { [catch {set u_credit_manager [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $u_credit_manager eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: u_dbchecker_wrapper, and set properties
  set block_name dbchecker_wrapper
  set block_cell_name u_dbchecker_wrapper
  if { [catch {set u_dbchecker_wrapper [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $u_dbchecker_wrapper eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: u_qdma_c2h_byp_ctrl, and set properties
  set block_name qdma_c2h_byp_ctrl
  set block_cell_name u_qdma_c2h_byp_ctrl
  if { [catch {set u_qdma_c2h_byp_ctrl [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $u_qdma_c2h_byp_ctrl eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: u_qdma_ep, and set properties
  set block_name qdma_ep
  set block_cell_name u_qdma_ep
  if { [catch {set u_qdma_ep [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $u_qdma_ep eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: u_qdma_ep_axis_wrapper, and set properties
  set block_name qdma_ep_axis_wrapper
  set block_cell_name u_qdma_ep_axis_wrapper
  if { [catch {set u_qdma_ep_axis_wrapper [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $u_qdma_ep_axis_wrapper eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: u_qdma_h2c_byp_ctrl, and set properties
  set block_name qdma_h2c_byp_ctrl
  set block_cell_name u_qdma_h2c_byp_ctrl
  if { [catch {set u_qdma_h2c_byp_ctrl [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $u_qdma_h2c_byp_ctrl eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: u_w_data_connector, and set properties
  set block_name w_data_connector
  set block_cell_name u_w_data_connector
  if { [catch {set u_w_data_connector [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $u_w_data_connector eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: xdma_rp_0, and set properties
  set xdma_rp_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:xdma:4.1 xdma_rp_0 ]
  set_property -dict [ list \
   CONFIG.BASEADDR {0x00000000} \
   CONFIG.HIGHADDR {0x007FFFFF} \
   CONFIG.axi_addr_width {64} \
   CONFIG.axibar2pciebar_0 {0x00000000A0000000} \
   CONFIG.c_s_axi_supports_narrow_burst {false} \
   CONFIG.device_port_type {Root_Port_of_PCI_Express_Root_Complex} \
   CONFIG.dma_reset_source_sel {Phy_Ready} \
   CONFIG.en_gt_selection {true} \
   CONFIG.functional_mode {AXI_Bridge} \
   CONFIG.mode_selection {Advanced} \
   CONFIG.msi_rx_pin_en {TRUE} \
   CONFIG.pcie_blk_locn {X1Y1} \
   CONFIG.pf0_bar0_enabled {false} \
   CONFIG.pf0_class_code_sub {04} \
   CONFIG.pl_link_cap_max_link_speed {8.0_GT/s} \
   CONFIG.pl_link_cap_max_link_width {X4} \
   CONFIG.plltype {QPLL1} \
   CONFIG.select_quad {GTH_Quad_228} \
 ] $xdma_rp_0

  # Create instance: xdma_rp_1, and set properties
  set xdma_rp_1 [ create_bd_cell -type ip -vlnv xilinx.com:ip:xdma:4.1 xdma_rp_1 ]
  set_property -dict [ list \
   CONFIG.BASEADDR {0x00000000} \
   CONFIG.HIGHADDR {0x007FFFFF} \
   CONFIG.axi_addr_width {64} \
   CONFIG.axibar2pciebar_0 {0x00000000A1000000} \
   CONFIG.c_s_axi_supports_narrow_burst {false} \
   CONFIG.device_port_type {Root_Port_of_PCI_Express_Root_Complex} \
   CONFIG.dma_reset_source_sel {Phy_Ready} \
   CONFIG.en_gt_selection {true} \
   CONFIG.functional_mode {AXI_Bridge} \
   CONFIG.mode_selection {Advanced} \
   CONFIG.msi_rx_pin_en {TRUE} \
   CONFIG.pcie_blk_locn {X1Y2} \
   CONFIG.pf0_bar0_enabled {false} \
   CONFIG.pf0_class_code_sub {04} \
   CONFIG.pl_link_cap_max_link_speed {8.0_GT/s} \
   CONFIG.pl_link_cap_max_link_width {X4} \
   CONFIG.plltype {QPLL1} \
   CONFIG.select_quad {GTH_Quad_229} \
 ] $xdma_rp_1

  # Create instance: zynq_mpsoc, and set properties
  set zynq_mpsoc [ create_bd_cell -type ip -vlnv xilinx.com:ip:zynq_ultra_ps_e:3.3 zynq_mpsoc ]
  set_property -dict [ list \
   CONFIG.PSU_BANK_0_IO_STANDARD {LVCMOS33} \
   CONFIG.PSU_BANK_1_IO_STANDARD {LVCMOS33} \
   CONFIG.PSU_BANK_2_IO_STANDARD {LVCMOS33} \
   CONFIG.PSU_DDR_RAM_HIGHADDR {0x3FFFFFFFF} \
   CONFIG.PSU_DDR_RAM_HIGHADDR_OFFSET {0x800000000} \
   CONFIG.PSU_DDR_RAM_LOWADDR_OFFSET {0x80000000} \
   CONFIG.PSU_DYNAMIC_DDR_CONFIG_EN {0} \
   CONFIG.PSU_MIO_0_DIRECTION {out} \
   CONFIG.PSU_MIO_0_INPUT_TYPE {cmos} \
   CONFIG.PSU_MIO_0_POLARITY {Default} \
   CONFIG.PSU_MIO_10_DIRECTION {inout} \
   CONFIG.PSU_MIO_10_POLARITY {Default} \
   CONFIG.PSU_MIO_11_DIRECTION {inout} \
   CONFIG.PSU_MIO_11_POLARITY {Default} \
   CONFIG.PSU_MIO_12_DIRECTION {out} \
   CONFIG.PSU_MIO_12_INPUT_TYPE {cmos} \
   CONFIG.PSU_MIO_12_POLARITY {Default} \
   CONFIG.PSU_MIO_13_DIRECTION {inout} \
   CONFIG.PSU_MIO_13_POLARITY {Default} \
   CONFIG.PSU_MIO_14_DIRECTION {inout} \
   CONFIG.PSU_MIO_14_POLARITY {Default} \
   CONFIG.PSU_MIO_15_DIRECTION {inout} \
   CONFIG.PSU_MIO_15_POLARITY {Default} \
   CONFIG.PSU_MIO_16_DIRECTION {inout} \
   CONFIG.PSU_MIO_16_POLARITY {Default} \
   CONFIG.PSU_MIO_1_DIRECTION {inout} \
   CONFIG.PSU_MIO_1_POLARITY {Default} \
   CONFIG.PSU_MIO_21_DIRECTION {inout} \
   CONFIG.PSU_MIO_21_POLARITY {Default} \
   CONFIG.PSU_MIO_22_DIRECTION {out} \
   CONFIG.PSU_MIO_22_INPUT_TYPE {cmos} \
   CONFIG.PSU_MIO_22_POLARITY {Default} \
   CONFIG.PSU_MIO_26_DIRECTION {out} \
   CONFIG.PSU_MIO_26_INPUT_TYPE {cmos} \
   CONFIG.PSU_MIO_26_POLARITY {Default} \
   CONFIG.PSU_MIO_27_DIRECTION {out} \
   CONFIG.PSU_MIO_27_INPUT_TYPE {cmos} \
   CONFIG.PSU_MIO_27_POLARITY {Default} \
   CONFIG.PSU_MIO_28_DIRECTION {out} \
   CONFIG.PSU_MIO_28_INPUT_TYPE {cmos} \
   CONFIG.PSU_MIO_28_POLARITY {Default} \
   CONFIG.PSU_MIO_29_DIRECTION {out} \
   CONFIG.PSU_MIO_29_INPUT_TYPE {cmos} \
   CONFIG.PSU_MIO_29_POLARITY {Default} \
   CONFIG.PSU_MIO_2_DIRECTION {inout} \
   CONFIG.PSU_MIO_2_POLARITY {Default} \
   CONFIG.PSU_MIO_30_DIRECTION {out} \
   CONFIG.PSU_MIO_30_INPUT_TYPE {cmos} \
   CONFIG.PSU_MIO_30_POLARITY {Default} \
   CONFIG.PSU_MIO_31_DIRECTION {out} \
   CONFIG.PSU_MIO_31_INPUT_TYPE {cmos} \
   CONFIG.PSU_MIO_31_POLARITY {Default} \
   CONFIG.PSU_MIO_32_DIRECTION {in} \
   CONFIG.PSU_MIO_32_DRIVE_STRENGTH {12} \
   CONFIG.PSU_MIO_32_POLARITY {Default} \
   CONFIG.PSU_MIO_32_SLEW {fast} \
   CONFIG.PSU_MIO_33_DIRECTION {in} \
   CONFIG.PSU_MIO_33_DRIVE_STRENGTH {12} \
   CONFIG.PSU_MIO_33_POLARITY {Default} \
   CONFIG.PSU_MIO_33_SLEW {fast} \
   CONFIG.PSU_MIO_34_DIRECTION {in} \
   CONFIG.PSU_MIO_34_DRIVE_STRENGTH {12} \
   CONFIG.PSU_MIO_34_POLARITY {Default} \
   CONFIG.PSU_MIO_34_SLEW {fast} \
   CONFIG.PSU_MIO_35_DIRECTION {in} \
   CONFIG.PSU_MIO_35_DRIVE_STRENGTH {12} \
   CONFIG.PSU_MIO_35_POLARITY {Default} \
   CONFIG.PSU_MIO_35_SLEW {fast} \
   CONFIG.PSU_MIO_36_DIRECTION {in} \
   CONFIG.PSU_MIO_36_DRIVE_STRENGTH {12} \
   CONFIG.PSU_MIO_36_POLARITY {Default} \
   CONFIG.PSU_MIO_36_SLEW {fast} \
   CONFIG.PSU_MIO_37_DIRECTION {in} \
   CONFIG.PSU_MIO_37_DRIVE_STRENGTH {12} \
   CONFIG.PSU_MIO_37_POLARITY {Default} \
   CONFIG.PSU_MIO_37_SLEW {fast} \
   CONFIG.PSU_MIO_3_DIRECTION {inout} \
   CONFIG.PSU_MIO_3_POLARITY {Default} \
   CONFIG.PSU_MIO_46_DIRECTION {in} \
   CONFIG.PSU_MIO_46_DRIVE_STRENGTH {12} \
   CONFIG.PSU_MIO_46_POLARITY {Default} \
   CONFIG.PSU_MIO_46_SLEW {fast} \
   CONFIG.PSU_MIO_47_DIRECTION {out} \
   CONFIG.PSU_MIO_47_INPUT_TYPE {cmos} \
   CONFIG.PSU_MIO_47_POLARITY {Default} \
   CONFIG.PSU_MIO_4_DIRECTION {inout} \
   CONFIG.PSU_MIO_4_POLARITY {Default} \
   CONFIG.PSU_MIO_5_DIRECTION {out} \
   CONFIG.PSU_MIO_5_INPUT_TYPE {cmos} \
   CONFIG.PSU_MIO_5_POLARITY {Default} \
   CONFIG.PSU_MIO_76_DIRECTION {out} \
   CONFIG.PSU_MIO_76_INPUT_TYPE {cmos} \
   CONFIG.PSU_MIO_76_POLARITY {Default} \
   CONFIG.PSU_MIO_77_DIRECTION {inout} \
   CONFIG.PSU_MIO_77_POLARITY {Default} \
   CONFIG.PSU_MIO_7_DIRECTION {out} \
   CONFIG.PSU_MIO_7_INPUT_TYPE {cmos} \
   CONFIG.PSU_MIO_7_POLARITY {Default} \
   CONFIG.PSU_MIO_8_DIRECTION {inout} \
   CONFIG.PSU_MIO_8_POLARITY {Default} \
   CONFIG.PSU_MIO_9_DIRECTION {inout} \
   CONFIG.PSU_MIO_9_POLARITY {Default} \
   CONFIG.PSU_MIO_TREE_PERIPHERALS {Quad SPI Flash#Quad SPI Flash#Quad SPI Flash#Quad SPI Flash#Quad SPI Flash#Quad SPI Flash##Quad SPI Flash#Quad SPI Flash#Quad SPI Flash#Quad SPI Flash#Quad SPI Flash#Quad SPI Flash#SD 0#SD 0#SD 0#SD 0#####SD 0#SD 0####Gem 0#Gem 0#Gem 0#Gem 0#Gem 0#Gem 0#Gem 0#Gem 0#Gem 0#Gem 0#Gem 0#Gem 0#########UART 0#UART 0#############################MDIO 0#MDIO 0} \
   CONFIG.PSU_MIO_TREE_SIGNALS {sclk_out#miso_mo1#mo2#mo3#mosi_mi0#n_ss_out##n_ss_out_upper#mo_upper[0]#mo_upper[1]#mo_upper[2]#mo_upper[3]#sclk_out_upper#sdio0_data_out[0]#sdio0_data_out[1]#sdio0_data_out[2]#sdio0_data_out[3]#####sdio0_cmd_out#sdio0_clk_out####rgmii_tx_clk#rgmii_txd[0]#rgmii_txd[1]#rgmii_txd[2]#rgmii_txd[3]#rgmii_tx_ctl#rgmii_rx_clk#rgmii_rxd[0]#rgmii_rxd[1]#rgmii_rxd[2]#rgmii_rxd[3]#rgmii_rx_ctl#########rxd#txd#############################gem0_mdc#gem0_mdio_out} \
   CONFIG.PSU_SD0_INTERNAL_BUS_WIDTH {4} \
   CONFIG.PSU__ACT_DDR_FREQ_MHZ {800.000000} \
   CONFIG.PSU__AFI0_COHERENCY {0} \
   CONFIG.PSU__AFI1_COHERENCY {0} \
   CONFIG.PSU__CRF_APB__ACPU_CTRL__ACT_FREQMHZ {1325.000000} \
   CONFIG.PSU__CRF_APB__ACPU_CTRL__DIVISOR0 {1} \
   CONFIG.PSU__CRF_APB__APLL_CTRL__DIV2 {1} \
   CONFIG.PSU__CRF_APB__APLL_CTRL__FBDIV {53} \
   CONFIG.PSU__CRF_APB__APLL_CTRL__FRACDATA {0.000000} \
   CONFIG.PSU__CRF_APB__APLL_FRAC_CFG__ENABLED {0} \
   CONFIG.PSU__CRF_APB__APLL_TO_LPD_CTRL__DIVISOR0 {3} \
   CONFIG.PSU__CRF_APB__DBG_FPD_CTRL__ACT_FREQMHZ {250.000000} \
   CONFIG.PSU__CRF_APB__DBG_FPD_CTRL__DIVISOR0 {2} \
   CONFIG.PSU__CRF_APB__DBG_TRACE_CTRL__DIVISOR0 {5} \
   CONFIG.PSU__CRF_APB__DBG_TSTMP_CTRL__ACT_FREQMHZ {250.000000} \
   CONFIG.PSU__CRF_APB__DBG_TSTMP_CTRL__DIVISOR0 {2} \
   CONFIG.PSU__CRF_APB__DDR_CTRL__ACT_FREQMHZ {400.000000} \
   CONFIG.PSU__CRF_APB__DDR_CTRL__DIVISOR0 {3} \
   CONFIG.PSU__CRF_APB__DDR_CTRL__FREQMHZ {1067} \
   CONFIG.PSU__CRF_APB__DPDMA_REF_CTRL__ACT_FREQMHZ {600.000000} \
   CONFIG.PSU__CRF_APB__DPDMA_REF_CTRL__DIVISOR0 {2} \
   CONFIG.PSU__CRF_APB__DPLL_CTRL__DIV2 {1} \
   CONFIG.PSU__CRF_APB__DPLL_CTRL__FBDIV {48} \
   CONFIG.PSU__CRF_APB__DPLL_CTRL__FRACDATA {0.000000} \
   CONFIG.PSU__CRF_APB__DPLL_FRAC_CFG__ENABLED {0} \
   CONFIG.PSU__CRF_APB__DPLL_TO_LPD_CTRL__DIVISOR0 {3} \
   CONFIG.PSU__CRF_APB__DP_AUDIO_REF_CTRL__DIVISOR0 {63} \
   CONFIG.PSU__CRF_APB__DP_AUDIO_REF_CTRL__DIVISOR1 {1} \
   CONFIG.PSU__CRF_APB__DP_STC_REF_CTRL__DIVISOR0 {6} \
   CONFIG.PSU__CRF_APB__DP_STC_REF_CTRL__DIVISOR1 {10} \
   CONFIG.PSU__CRF_APB__DP_VIDEO_REF_CTRL__DIVISOR0 {5} \
   CONFIG.PSU__CRF_APB__DP_VIDEO_REF_CTRL__DIVISOR1 {1} \
   CONFIG.PSU__CRF_APB__GDMA_REF_CTRL__ACT_FREQMHZ {600.000000} \
   CONFIG.PSU__CRF_APB__GDMA_REF_CTRL__DIVISOR0 {2} \
   CONFIG.PSU__CRF_APB__GPU_REF_CTRL__ACT_FREQMHZ {600.000000} \
   CONFIG.PSU__CRF_APB__GPU_REF_CTRL__DIVISOR0 {2} \
   CONFIG.PSU__CRF_APB__PCIE_REF_CTRL__DIVISOR0 {6} \
   CONFIG.PSU__CRF_APB__SATA_REF_CTRL__DIVISOR0 {5} \
   CONFIG.PSU__CRF_APB__TOPSW_LSBUS_CTRL__ACT_FREQMHZ {100.000000} \
   CONFIG.PSU__CRF_APB__TOPSW_LSBUS_CTRL__DIVISOR0 {5} \
   CONFIG.PSU__CRF_APB__TOPSW_MAIN_CTRL__ACT_FREQMHZ {525.000000} \
   CONFIG.PSU__CRF_APB__TOPSW_MAIN_CTRL__DIVISOR0 {2} \
   CONFIG.PSU__CRF_APB__VPLL_CTRL__DIV2 {1} \
   CONFIG.PSU__CRF_APB__VPLL_CTRL__FBDIV {42} \
   CONFIG.PSU__CRF_APB__VPLL_CTRL__FRACDATA {0.000000} \
   CONFIG.PSU__CRF_APB__VPLL_FRAC_CFG__ENABLED {0} \
   CONFIG.PSU__CRF_APB__VPLL_TO_LPD_CTRL__DIVISOR0 {2} \
   CONFIG.PSU__CRL_APB__ADMA_REF_CTRL__ACT_FREQMHZ {500.000000} \
   CONFIG.PSU__CRL_APB__ADMA_REF_CTRL__DIVISOR0 {2} \
   CONFIG.PSU__CRL_APB__AFI6_REF_CTRL__DIVISOR0 {3} \
   CONFIG.PSU__CRL_APB__AMS_REF_CTRL__ACT_FREQMHZ {50.000000} \
   CONFIG.PSU__CRL_APB__AMS_REF_CTRL__DIVISOR0 {30} \
   CONFIG.PSU__CRL_APB__AMS_REF_CTRL__DIVISOR1 {1} \
   CONFIG.PSU__CRL_APB__CAN0_REF_CTRL__DIVISOR0 {15} \
   CONFIG.PSU__CRL_APB__CAN0_REF_CTRL__DIVISOR1 {1} \
   CONFIG.PSU__CRL_APB__CAN1_REF_CTRL__DIVISOR0 {15} \
   CONFIG.PSU__CRL_APB__CAN1_REF_CTRL__DIVISOR1 {1} \
   CONFIG.PSU__CRL_APB__CPU_R5_CTRL__ACT_FREQMHZ {500.000000} \
   CONFIG.PSU__CRL_APB__CPU_R5_CTRL__DIVISOR0 {2} \
   CONFIG.PSU__CRL_APB__DBG_LPD_CTRL__ACT_FREQMHZ {250.000000} \
   CONFIG.PSU__CRL_APB__DBG_LPD_CTRL__DIVISOR0 {6} \
   CONFIG.PSU__CRL_APB__DLL_REF_CTRL__ACT_FREQMHZ {1500.000000} \
   CONFIG.PSU__CRL_APB__GEM0_REF_CTRL__ACT_FREQMHZ {125.000000} \
   CONFIG.PSU__CRL_APB__GEM0_REF_CTRL__DIVISOR0 {12} \
   CONFIG.PSU__CRL_APB__GEM0_REF_CTRL__DIVISOR1 {1} \
   CONFIG.PSU__CRL_APB__GEM1_REF_CTRL__ACT_FREQMHZ {125.000000} \
   CONFIG.PSU__CRL_APB__GEM1_REF_CTRL__DIVISOR0 {12} \
   CONFIG.PSU__CRL_APB__GEM1_REF_CTRL__DIVISOR1 {1} \
   CONFIG.PSU__CRL_APB__GEM2_REF_CTRL__DIVISOR0 {12} \
   CONFIG.PSU__CRL_APB__GEM2_REF_CTRL__DIVISOR1 {1} \
   CONFIG.PSU__CRL_APB__GEM3_REF_CTRL__DIVISOR0 {12} \
   CONFIG.PSU__CRL_APB__GEM3_REF_CTRL__DIVISOR1 {1} \
   CONFIG.PSU__CRL_APB__GEM_TSU_REF_CTRL__ACT_FREQMHZ {250.000000} \
   CONFIG.PSU__CRL_APB__GEM_TSU_REF_CTRL__DIVISOR0 {6} \
   CONFIG.PSU__CRL_APB__GEM_TSU_REF_CTRL__DIVISOR1 {1} \
   CONFIG.PSU__CRL_APB__GEM_TSU_REF_CTRL__SRCSEL {IOPLL} \
   CONFIG.PSU__CRL_APB__I2C0_REF_CTRL__DIVISOR0 {15} \
   CONFIG.PSU__CRL_APB__I2C0_REF_CTRL__DIVISOR1 {1} \
   CONFIG.PSU__CRL_APB__I2C1_REF_CTRL__DIVISOR0 {15} \
   CONFIG.PSU__CRL_APB__I2C1_REF_CTRL__DIVISOR1 {1} \
   CONFIG.PSU__CRL_APB__IOPLL_CTRL__DIV2 {1} \
   CONFIG.PSU__CRL_APB__IOPLL_CTRL__FBDIV {60} \
   CONFIG.PSU__CRL_APB__IOPLL_CTRL__FRACDATA {0.000000} \
   CONFIG.PSU__CRL_APB__IOPLL_FRAC_CFG__ENABLED {0} \
   CONFIG.PSU__CRL_APB__IOPLL_TO_FPD_CTRL__DIVISOR0 {3} \
   CONFIG.PSU__CRL_APB__IOU_SWITCH_CTRL__ACT_FREQMHZ {250.000000} \
   CONFIG.PSU__CRL_APB__IOU_SWITCH_CTRL__DIVISOR0 {4} \
   CONFIG.PSU__CRL_APB__LPD_LSBUS_CTRL__ACT_FREQMHZ {100.000000} \
   CONFIG.PSU__CRL_APB__LPD_LSBUS_CTRL__DIVISOR0 {15} \
   CONFIG.PSU__CRL_APB__LPD_SWITCH_CTRL__ACT_FREQMHZ {500.000000} \
   CONFIG.PSU__CRL_APB__LPD_SWITCH_CTRL__DIVISOR0 {2} \
   CONFIG.PSU__CRL_APB__NAND_REF_CTRL__DIVISOR0 {15} \
   CONFIG.PSU__CRL_APB__NAND_REF_CTRL__DIVISOR1 {1} \
   CONFIG.PSU__CRL_APB__PCAP_CTRL__ACT_FREQMHZ {187.500000} \
   CONFIG.PSU__CRL_APB__PCAP_CTRL__DIVISOR0 {8} \
   CONFIG.PSU__CRL_APB__PL0_REF_CTRL__ACT_FREQMHZ {125.000000} \
   CONFIG.PSU__CRL_APB__PL0_REF_CTRL__DIVISOR0 {12} \
   CONFIG.PSU__CRL_APB__PL0_REF_CTRL__DIVISOR1 {1} \
   CONFIG.PSU__CRL_APB__PL0_REF_CTRL__FREQMHZ {125} \
   CONFIG.PSU__CRL_APB__PL0_REF_CTRL__SRCSEL {IOPLL} \
   CONFIG.PSU__CRL_APB__PL1_REF_CTRL__ACT_FREQMHZ {250.000000} \
   CONFIG.PSU__CRL_APB__PL1_REF_CTRL__DIVISOR0 {4} \
   CONFIG.PSU__CRL_APB__PL1_REF_CTRL__DIVISOR1 {1} \
   CONFIG.PSU__CRL_APB__PL1_REF_CTRL__FREQMHZ {250} \
   CONFIG.PSU__CRL_APB__PL1_REF_CTRL__SRCSEL {RPLL} \
   CONFIG.PSU__CRL_APB__PL2_REF_CTRL__ACT_FREQMHZ {100.000000} \
   CONFIG.PSU__CRL_APB__PL2_REF_CTRL__DIVISOR0 {10} \
   CONFIG.PSU__CRL_APB__PL2_REF_CTRL__DIVISOR1 {1} \
   CONFIG.PSU__CRL_APB__PL2_REF_CTRL__FREQMHZ {100} \
   CONFIG.PSU__CRL_APB__PL2_REF_CTRL__SRCSEL {RPLL} \
   CONFIG.PSU__CRL_APB__PL3_REF_CTRL__DIVISOR0 {4} \
   CONFIG.PSU__CRL_APB__PL3_REF_CTRL__DIVISOR1 {1} \
   CONFIG.PSU__CRL_APB__QSPI_REF_CTRL__ACT_FREQMHZ {300.000000} \
   CONFIG.PSU__CRL_APB__QSPI_REF_CTRL__DIVISOR0 {5} \
   CONFIG.PSU__CRL_APB__QSPI_REF_CTRL__DIVISOR1 {1} \
   CONFIG.PSU__CRL_APB__RPLL_CTRL__DIV2 {1} \
   CONFIG.PSU__CRL_APB__RPLL_CTRL__FBDIV {40} \
   CONFIG.PSU__CRL_APB__RPLL_CTRL__FRACDATA {0.000000} \
   CONFIG.PSU__CRL_APB__RPLL_FRAC_CFG__ENABLED {0} \
   CONFIG.PSU__CRL_APB__RPLL_TO_FPD_CTRL__DIVISOR0 {2} \
   CONFIG.PSU__CRL_APB__SDIO0_REF_CTRL__ACT_FREQMHZ {200.000000} \
   CONFIG.PSU__CRL_APB__SDIO0_REF_CTRL__DIVISOR0 {5} \
   CONFIG.PSU__CRL_APB__SDIO0_REF_CTRL__DIVISOR1 {1} \
   CONFIG.PSU__CRL_APB__SDIO1_REF_CTRL__DIVISOR0 {7} \
   CONFIG.PSU__CRL_APB__SDIO1_REF_CTRL__DIVISOR1 {1} \
   CONFIG.PSU__CRL_APB__SPI0_REF_CTRL__DIVISOR0 {7} \
   CONFIG.PSU__CRL_APB__SPI0_REF_CTRL__DIVISOR1 {1} \
   CONFIG.PSU__CRL_APB__SPI1_REF_CTRL__DIVISOR0 {7} \
   CONFIG.PSU__CRL_APB__SPI1_REF_CTRL__DIVISOR1 {1} \
   CONFIG.PSU__CRL_APB__TIMESTAMP_REF_CTRL__ACT_FREQMHZ {50.000000} \
   CONFIG.PSU__CRL_APB__TIMESTAMP_REF_CTRL__DIVISOR0 {1} \
   CONFIG.PSU__CRL_APB__UART0_REF_CTRL__ACT_FREQMHZ {100.000000} \
   CONFIG.PSU__CRL_APB__UART0_REF_CTRL__DIVISOR0 {15} \
   CONFIG.PSU__CRL_APB__UART0_REF_CTRL__DIVISOR1 {1} \
   CONFIG.PSU__CRL_APB__UART1_REF_CTRL__DIVISOR0 {15} \
   CONFIG.PSU__CRL_APB__UART1_REF_CTRL__DIVISOR1 {1} \
   CONFIG.PSU__CRL_APB__USB0_BUS_REF_CTRL__DIVISOR0 {6} \
   CONFIG.PSU__CRL_APB__USB0_BUS_REF_CTRL__DIVISOR1 {1} \
   CONFIG.PSU__CRL_APB__USB1_BUS_REF_CTRL__DIVISOR0 {6} \
   CONFIG.PSU__CRL_APB__USB1_BUS_REF_CTRL__DIVISOR1 {1} \
   CONFIG.PSU__CRL_APB__USB3_DUAL_REF_CTRL__DIVISOR0 {5} \
   CONFIG.PSU__CRL_APB__USB3_DUAL_REF_CTRL__DIVISOR1 {15} \
   CONFIG.PSU__DDRC__CL {11} \
   CONFIG.PSU__DDRC__COMPONENTS {UDIMM} \
   CONFIG.PSU__DDRC__CWL {11} \
   CONFIG.PSU__DDRC__DEVICE_CAPACITY {8192 MBits} \
   CONFIG.PSU__DDRC__DIMM_ADDR_MIRROR {1} \
   CONFIG.PSU__DDRC__RANK_ADDR_COUNT {1} \
   CONFIG.PSU__DDRC__ROW_ADDR_COUNT {16} \
   CONFIG.PSU__DDRC__SB_TARGET {15-15-15} \
   CONFIG.PSU__DDRC__SPEED_BIN {DDR4_2133P} \
   CONFIG.PSU__DDRC__T_FAW {21} \
   CONFIG.PSU__DDRC__T_RAS_MIN {33} \
   CONFIG.PSU__DDRC__T_RC {46.5} \
   CONFIG.PSU__DDRC__T_RCD {15} \
   CONFIG.PSU__DDRC__T_RP {15} \
   CONFIG.PSU__DDR_HIGH_ADDRESS_GUI_ENABLE {1} \
   CONFIG.PSU__DDR_SW_REFRESH_ENABLED {0} \
   CONFIG.PSU__DDR__INTERFACE__FREQMHZ {533.500} \
   CONFIG.PSU__DLL__ISUSED {1} \
   CONFIG.PSU__ENET0__FIFO__ENABLE {0} \
   CONFIG.PSU__ENET0__GRP_MDIO__ENABLE {1} \
   CONFIG.PSU__ENET0__GRP_MDIO__IO {MIO 76 .. 77} \
   CONFIG.PSU__ENET0__PERIPHERAL__ENABLE {1} \
   CONFIG.PSU__ENET0__PERIPHERAL__IO {MIO 26 .. 37} \
   CONFIG.PSU__ENET0__PTP__ENABLE {0} \
   CONFIG.PSU__ENET0__TSU__ENABLE {0} \
   CONFIG.PSU__ENET1__FIFO__ENABLE {0} \
   CONFIG.PSU__ENET1__GRP_MDIO__ENABLE {0} \
   CONFIG.PSU__ENET1__PERIPHERAL__ENABLE {1} \
   CONFIG.PSU__ENET1__PERIPHERAL__IO {GT Lane1} \
   CONFIG.PSU__ENET1__PTP__ENABLE {0} \
   CONFIG.PSU__ENET1__TSU__ENABLE {0} \
   CONFIG.PSU__EXPAND__LOWER_LPS_SLAVES {1} \
   CONFIG.PSU__FPGA_PL1_ENABLE {1} \
   CONFIG.PSU__FPGA_PL2_ENABLE {1} \
   CONFIG.PSU__GEM0_COHERENCY {0} \
   CONFIG.PSU__GEM0_ROUTE_THROUGH_FPD {0} \
   CONFIG.PSU__GEM1_COHERENCY {0} \
   CONFIG.PSU__GEM1_ROUTE_THROUGH_FPD {0} \
   CONFIG.PSU__GEM1__REF_CLK_FREQ {125} \
   CONFIG.PSU__GEM1__REF_CLK_SEL {Ref Clk1} \
   CONFIG.PSU__GEM__TSU__ENABLE {0} \
   CONFIG.PSU__HIGH_ADDRESS__ENABLE {1} \
   CONFIG.PSU__MAXIGP0__DATA_WIDTH {128} \
   CONFIG.PSU__MAXIGP1__DATA_WIDTH {128} \
   CONFIG.PSU__MAXIGP2__DATA_WIDTH {32} \
   CONFIG.PSU__OVERRIDE__BASIC_CLOCK {0} \
   CONFIG.PSU__PL_CLK1_BUF {TRUE} \
   CONFIG.PSU__PL_CLK2_BUF {TRUE} \
   CONFIG.PSU__PROTECTION__MASTERS {USB1:NonSecure;0|USB0:NonSecure;0|S_AXI_LPD:NA;0|S_AXI_HPC1_FPD:NA;1|S_AXI_HPC0_FPD:NA;1|S_AXI_HP3_FPD:NA;1|S_AXI_HP2_FPD:NA;1|S_AXI_HP1_FPD:NA;1|S_AXI_HP0_FPD:NA;1|S_AXI_ACP:NA;0|S_AXI_ACE:NA;0|SD1:NonSecure;0|SD0:NonSecure;1|SATA1:NonSecure;0|SATA0:NonSecure;0|RPU1:Secure;1|RPU0:Secure;1|QSPI:NonSecure;1|PMU:NA;1|PCIe:NonSecure;0|NAND:NonSecure;0|LDMA:NonSecure;1|GPU:NonSecure;1|GEM3:NonSecure;0|GEM2:NonSecure;0|GEM1:NonSecure;1|GEM0:NonSecure;1|FDMA:NonSecure;1|DP:NonSecure;0|DAP:NA;1|Coresight:NA;1|CSU:NA;1|APU:NA;1} \
   CONFIG.PSU__PROTECTION__SLAVES { \
     LPD;USB3_1_XHCI;FE300000;FE3FFFFF;0|LPD;USB3_1;FF9E0000;FF9EFFFF;0|LPD;USB3_0_XHCI;FE200000;FE2FFFFF;0|LPD;USB3_0;FF9D0000;FF9DFFFF;0|LPD;UART1;FF010000;FF01FFFF;0|LPD;UART0;FF000000;FF00FFFF;1|LPD;TTC3;FF140000;FF14FFFF;0|LPD;TTC2;FF130000;FF13FFFF;0|LPD;TTC1;FF120000;FF12FFFF;0|LPD;TTC0;FF110000;FF11FFFF;0|FPD;SWDT1;FD4D0000;FD4DFFFF;0|LPD;SWDT0;FF150000;FF15FFFF;0|LPD;SPI1;FF050000;FF05FFFF;0|LPD;SPI0;FF040000;FF04FFFF;0|FPD;SMMU_REG;FD5F0000;FD5FFFFF;1|FPD;SMMU;FD800000;FDFFFFFF;1|FPD;SIOU;FD3D0000;FD3DFFFF;1|FPD;SERDES;FD400000;FD47FFFF;1|LPD;SD1;FF170000;FF17FFFF;0|LPD;SD0;FF160000;FF16FFFF;1|FPD;SATA;FD0C0000;FD0CFFFF;0|LPD;RTC;FFA60000;FFA6FFFF;1|LPD;RSA_CORE;FFCE0000;FFCEFFFF;1|LPD;RPU;FF9A0000;FF9AFFFF;1|LPD;R5_TCM_RAM_GLOBAL;FFE00000;FFE3FFFF;1|LPD;R5_1_Instruction_Cache;FFEC0000;FFECFFFF;1|LPD;R5_1_Data_Cache;FFED0000;FFEDFFFF;1|LPD;R5_1_BTCM_GLOBAL;FFEB0000;FFEBFFFF;1|LPD;R5_1_ATCM_GLOBAL;FFE90000;FFE9FFFF;1|LPD;R5_0_Instruction_Cache;FFE40000;FFE4FFFF;1|LPD;R5_0_Data_Cache;FFE50000;FFE5FFFF;1|LPD;R5_0_BTCM_GLOBAL;FFE20000;FFE2FFFF;1|LPD;R5_0_ATCM_GLOBAL;FFE00000;FFE0FFFF;1|LPD;QSPI_Linear_Address;C0000000;DFFFFFFF;1|LPD;QSPI;FF0F0000;FF0FFFFF;1|LPD;PMU_RAM;FFDC0000;FFDDFFFF;1|LPD;PMU_GLOBAL;FFD80000;FFDBFFFF;1|FPD;PCIE_MAIN;FD0E0000;FD0EFFFF;0|FPD;PCIE_LOW;E0000000;EFFFFFFF;0|FPD;PCIE_HIGH2;8000000000;BFFFFFFFFF;0|FPD;PCIE_HIGH1;600000000;7FFFFFFFF;0|FPD;PCIE_DMA;FD0F0000;FD0FFFFF;0|FPD;PCIE_ATTRIB;FD480000;FD48FFFF;0|LPD;OCM_XMPU_CFG;FFA70000;FFA7FFFF;1|LPD;OCM_SLCR;FF960000;FF96FFFF;1|OCM;OCM;FFFC0000;FFFFFFFF;1|LPD;NAND;FF100000;FF10FFFF;0|LPD;MBISTJTAG;FFCF0000;FFCFFFFF;1|LPD;LPD_XPPU_SINK;FF9C0000;FF9CFFFF;1|LPD;LPD_XPPU;FF980000;FF98FFFF;1|LPD;LPD_SLCR_SECURE;FF4B0000;FF4DFFFF;1|LPD;LPD_SLCR;FF410000;FF4AFFFF;1|LPD;LPD_GPV;FE100000;FE1FFFFF;1|LPD;LPD_DMA_7;FFAF0000;FFAFFFFF;1|LPD;LPD_DMA_6;FFAE0000;FFAEFFFF;1|LPD;LPD_DMA_5;FFAD0000;FFADFFFF;1|LPD;LPD_DMA_4;FFAC0000;FFACFFFF;1|LPD;LPD_DMA_3;FFAB0000;FFABFFFF;1|LPD;LPD_DMA_2;FFAA0000;FFAAFFFF;1|LPD;LPD_DMA_1;FFA90000;FFA9FFFF;1|LPD;LPD_DMA_0;FFA80000;FFA8FFFF;1|LPD;IPI_CTRL;FF380000;FF3FFFFF;1|LPD;IOU_SLCR;FF180000;FF23FFFF;1|LPD;IOU_SECURE_SLCR;FF240000;FF24FFFF;1|LPD;IOU_SCNTRS;FF260000;FF26FFFF;1|LPD;IOU_SCNTR;FF250000;FF25FFFF;1|LPD;IOU_GPV;FE000000;FE0FFFFF;1|LPD;I2C1;FF030000;FF03FFFF;0|LPD;I2C0;FF020000;FF02FFFF;0|FPD;GPU;FD4B0000;FD4BFFFF;1|LPD;GPIO;FF0A0000;FF0AFFFF;1|LPD;GEM3;FF0E0000;FF0EFFFF;0|LPD;GEM2;FF0D0000;FF0DFFFF;0|LPD;GEM1;FF0C0000;FF0CFFFF;1|LPD;GEM0;FF0B0000;FF0BFFFF;1|FPD;FPD_XMPU_SINK;FD4F0000;FD4FFFFF;1|FPD;FPD_XMPU_CFG;FD5D0000;FD5DFFFF;1|FPD;FPD_SLCR_SECURE;FD690000;FD6CFFFF;1|FPD;FPD_SLCR;FD610000;FD68FFFF;1|FPD;FPD_DMA_CH7;FD570000;FD57FFFF;1|FPD;FPD_DMA_CH6;FD560000;FD56FFFF;1|FPD;FPD_DMA_CH5;FD550000;FD55FFFF;1|FPD;FPD_DMA_CH4;FD540000;FD54FFFF;1|FPD;FPD_DMA_CH3;FD530000;FD53FFFF;1|FPD;FPD_DMA_CH2;FD520000;FD52FFFF;1|FPD;FPD_DMA_CH1;FD510000;FD51FFFF;1|FPD;FPD_DMA_CH0;FD500000;FD50FFFF;1|LPD;EFUSE;FFCC0000;FFCCFFFF;1|FPD;Display Port;FD4A0000;FD4AFFFF;0|FPD;DPDMA;FD4C0000;FD4CFFFF;0|FPD;DDR_XMPU5_CFG;FD050000;FD05FFFF;1|FPD;DDR_XMPU4_CFG;FD040000;FD04FFFF;1|FPD;DDR_XMPU3_CFG;FD030000;FD03FFFF;1|FPD;DDR_XMPU2_CFG;FD020000;FD02FFFF;1|FPD;DDR_XMPU1_CFG;FD010000;FD01FFFF;1|FPD;DDR_XMPU0_CFG;FD000000;FD00FFFF;1|FPD;DDR_QOS_CTRL;FD090000;FD09FFFF;1|FPD;DDR_PHY;FD080000;FD08FFFF;1|DDR;DDR_LOW;0;7FFFFFFF;1|DDR;DDR_HIGH;800000000;B7FFFFFFF;1|FPD;DDDR_CTRL;FD070000;FD070FFF;1|LPD;Coresight;FE800000;FEFFFFFF;1|LPD;CSU_DMA;FFC80000;FFC9FFFF;1|LPD;CSU;FFCA0000;FFCAFFFF;1|LPD;CRL_APB;FF5E0000;FF85FFFF;1|FPD;CRF_APB;FD1A0000;FD2DFFFF;1|FPD;CCI_REG;FD5E0000;FD5EFFFF;1|LPD;CAN1;FF070000;FF07FFFF;0|LPD;CAN0;FF060000;FF06FFFF;0|FPD;APU;FD5C0000;FD5CFFFF;1|LPD;APM_INTC_IOU;FFA20000;FFA2FFFF;1|LPD;APM_FPD_LPD;FFA30000;FFA3FFFF;1|FPD;APM_5;FD490000;FD49FFFF;1|FPD;APM_0;FD0B0000;FD0BFFFF;1|LPD;APM2;FFA10000;FFA1FFFF;1|LPD;APM1;FFA00000;FFA0FFFF;1|LPD;AMS;FFA50000;FFA5FFFF;1|FPD;AFI_5;FD3B0000;FD3BFFFF;1|FPD;AFI_4;FD3A0000;FD3AFFFF;1|FPD;AFI_3;FD390000;FD39FFFF;1|FPD;AFI_2;FD380000;FD38FFFF;1|FPD;AFI_1;FD370000;FD37FFFF;1|FPD;AFI_0;FD360000;FD36FFFF;1|LPD;AFIFM6;FF9B0000;FF9BFFFF;1|FPD;ACPU_GIC;F9010000;F907FFFF;1 \
   } \
   CONFIG.PSU__PSS_REF_CLK__FREQMHZ {50} \
   CONFIG.PSU__QSPI_COHERENCY {0} \
   CONFIG.PSU__QSPI_ROUTE_THROUGH_FPD {0} \
   CONFIG.PSU__QSPI__GRP_FBCLK__ENABLE {0} \
   CONFIG.PSU__QSPI__PERIPHERAL__DATA_MODE {x4} \
   CONFIG.PSU__QSPI__PERIPHERAL__ENABLE {1} \
   CONFIG.PSU__QSPI__PERIPHERAL__IO {MIO 0 .. 12} \
   CONFIG.PSU__QSPI__PERIPHERAL__MODE {Dual Parallel} \
   CONFIG.PSU__SAXIGP0__DATA_WIDTH {128} \
   CONFIG.PSU__SAXIGP1__DATA_WIDTH {128} \
   CONFIG.PSU__SAXIGP2__DATA_WIDTH {128} \
   CONFIG.PSU__SAXIGP3__DATA_WIDTH {128} \
   CONFIG.PSU__SAXIGP4__DATA_WIDTH {128} \
   CONFIG.PSU__SAXIGP5__DATA_WIDTH {128} \
   CONFIG.PSU__SD0_COHERENCY {0} \
   CONFIG.PSU__SD0_ROUTE_THROUGH_FPD {0} \
   CONFIG.PSU__SD0__DATA_TRANSFER_MODE {4Bit} \
   CONFIG.PSU__SD0__GRP_CD__ENABLE {0} \
   CONFIG.PSU__SD0__GRP_POW__ENABLE {0} \
   CONFIG.PSU__SD0__GRP_WP__ENABLE {0} \
   CONFIG.PSU__SD0__PERIPHERAL__ENABLE {1} \
   CONFIG.PSU__SD0__PERIPHERAL__IO {MIO 13 .. 16 21 22} \
   CONFIG.PSU__SD0__RESET__ENABLE {0} \
   CONFIG.PSU__SD0__SLOT_TYPE {SD 2.0} \
   CONFIG.PSU__TSU__BUFG_PORT_PAIR {0} \
   CONFIG.PSU__UART0__BAUD_RATE {115200} \
   CONFIG.PSU__UART0__MODEM__ENABLE {0} \
   CONFIG.PSU__UART0__PERIPHERAL__ENABLE {1} \
   CONFIG.PSU__UART0__PERIPHERAL__IO {MIO 46 .. 47} \
   CONFIG.PSU__USE__IRQ0 {1} \
   CONFIG.PSU__USE__M_AXI_GP0 {1} \
   CONFIG.PSU__USE__M_AXI_GP1 {1} \
   CONFIG.PSU__USE__M_AXI_GP2 {1} \
   CONFIG.PSU__USE__S_AXI_GP0 {1} \
   CONFIG.PSU__USE__S_AXI_GP1 {1} \
   CONFIG.PSU__USE__S_AXI_GP2 {1} \
   CONFIG.PSU__USE__S_AXI_GP3 {1} \
   CONFIG.PSU__USE__S_AXI_GP4 {1} \
   CONFIG.PSU__USE__S_AXI_GP5 {1} \
   CONFIG.SUBPRESET1 {Custom} \
 ] $zynq_mpsoc

  # Create interface connections
  connect_bd_intf_net -intf_net S00_AXIS_2 [get_bd_intf_pins axis_ic_h2c_req_out/S00_AXIS] [get_bd_intf_pins u_axis_ic_connector0/m_axis_ic]
  connect_bd_intf_net -intf_net S00_AXI_1 [get_bd_intf_pins axi_ic_mcdma_mmio/M00_AXI] [get_bd_intf_pins axi_ic_nvme_qe_dma_mmio/S00_AXI]
  connect_bd_intf_net -intf_net S01_AXIS_1 [get_bd_intf_pins axis_ic_h2c_req_out/S01_AXIS] [get_bd_intf_pins u_axis_ic_connector1/m_axis_ic]
  connect_bd_intf_net -intf_net S02_AXIS_1 [get_bd_intf_pins axis_ic_h2c_req_out/S02_AXIS] [get_bd_intf_pins u_axis_ic_connector2/m_axis_ic]
  connect_bd_intf_net -intf_net S03_AXIS_1 [get_bd_intf_pins axis_ic_h2c_req_out/S03_AXIS] [get_bd_intf_pins u_axis_ic_connector3/m_axis_ic]
  connect_bd_intf_net -intf_net S04_AXIS_1 [get_bd_intf_pins axis_ic_h2c_req_out/S04_AXIS] [get_bd_intf_pins u_axis_ic_connector4/m_axis_ic]
  connect_bd_intf_net -intf_net S05_AXIS_1 [get_bd_intf_pins axis_ic_h2c_req_out/S05_AXIS] [get_bd_intf_pins u_axis_ic_connector5/m_axis_ic]
  connect_bd_intf_net -intf_net S06_AXIS_1 [get_bd_intf_pins axis_ic_h2c_req_out/S06_AXIS] [get_bd_intf_pins u_axis_ic_connector6/m_axis_ic]
  connect_bd_intf_net -intf_net S07_AXIS_1 [get_bd_intf_pins axis_ic_h2c_req_out/S07_AXIS] [get_bd_intf_pins u_axis_ic_connector7/m_axis_ic]
  connect_bd_intf_net -intf_net axi_ic_dbchecker_M00_AXI [get_bd_intf_pins axi_ic_dbchecker/M00_AXI] [get_bd_intf_pins zynq_mpsoc/S_AXI_HPC0_FPD]
connect_bd_intf_net -intf_net [get_bd_intf_nets axi_ic_dbchecker_M00_AXI] [get_bd_intf_pins axi_ic_dbchecker/M00_AXI] [get_bd_intf_pins system_ila_1/SLOT_1_AXI]
  connect_bd_intf_net -intf_net axi_ic_mcdma_M00_AXI [get_bd_intf_pins axi_ic_mcdma/M00_AXI] [get_bd_intf_pins zynq_mpsoc/S_AXI_HPC1_FPD]
  connect_bd_intf_net -intf_net axi_ic_mcdma_mmio_M01_AXI [get_bd_intf_pins axi_ic_mcdma_mmio/M01_AXI] [get_bd_intf_pins axi_mcdma_intr/s_axi]
  connect_bd_intf_net -intf_net axi_ic_mcdma_mmio_M02_AXI [get_bd_intf_pins axi_gpio_0/S_AXI] [get_bd_intf_pins axi_ic_mcdma_mmio/M02_AXI]
  connect_bd_intf_net -intf_net axi_ic_mcdma_mmio_M03_AXI [get_bd_intf_pins axi_gpio_1/S_AXI] [get_bd_intf_pins axi_ic_mcdma_mmio/M03_AXI]
  connect_bd_intf_net -intf_net axi_ic_mcdma_mmio_M04_AXI [get_bd_intf_pins axi_gpio_pfch_tag/S_AXI] [get_bd_intf_pins axi_ic_mcdma_mmio/M04_AXI]
  connect_bd_intf_net -intf_net axi_ic_mcdma_mmio_M05_AXI [get_bd_intf_pins axi_gpio_byp/S_AXI] [get_bd_intf_pins axi_ic_mcdma_mmio/M05_AXI]
  connect_bd_intf_net -intf_net axi_ic_nvme_qe_dma_M00_AXI [get_bd_intf_pins axi_ic_mcdma/S00_AXI] [get_bd_intf_pins axi_ic_nvme_qe_dma/M00_AXI]
  connect_bd_intf_net -intf_net axi_ic_nvme_qe_dma_mmio_M00_AXI [get_bd_intf_pins axi_ic_nvme_qe_dma_mmio/M00_AXI] [get_bd_intf_pins axi_nvme_qe_dma_0/S_AXI_LITE]
  connect_bd_intf_net -intf_net axi_ic_nvme_qe_dma_mmio_M01_AXI [get_bd_intf_pins axi_ic_nvme_qe_dma_mmio/M01_AXI] [get_bd_intf_pins axi_nvme_qe_dma_intc_0/s_axi]
  connect_bd_intf_net -intf_net axi_ic_pcie_rc_bar_M00_AXI [get_bd_intf_pins axi_ic_pcie_rc_bar/M00_AXI] [get_bd_intf_pins xdma_rp_0/S_AXI_B]
  connect_bd_intf_net -intf_net axi_ic_pcie_rc_bar_M01_AXI [get_bd_intf_pins axi_ic_pcie_rc_bar/M01_AXI] [get_bd_intf_pins xdma_rp_1/S_AXI_B]
  connect_bd_intf_net -intf_net axi_ic_pcie_rc_dma_M00_AXI [get_bd_intf_pins axi_ic_pcie_rc_dma/M00_AXI] [get_bd_intf_pins u_dbchecker_wrapper/s_axi_io_rx]
connect_bd_intf_net -intf_net [get_bd_intf_nets axi_ic_pcie_rc_dma_M00_AXI] [get_bd_intf_pins axi_ic_pcie_rc_dma/M00_AXI] [get_bd_intf_pins system_ila_1/SLOT_0_AXI]
  connect_bd_intf_net -intf_net axi_ic_pcie_rc_mmio_M00_AXI [get_bd_intf_pins axi_ic_pcie_rc_mmio/M00_AXI] [get_bd_intf_pins xdma_rp_0/S_AXI_LITE]
  connect_bd_intf_net -intf_net axi_ic_pcie_rc_mmio_M01_AXI [get_bd_intf_pins axi_ic_pcie_rc_mmio/M01_AXI] [get_bd_intf_pins xdma_rp_1/S_AXI_LITE]
  connect_bd_intf_net -intf_net axi_ic_pcie_rc_mmio_M02_AXI [get_bd_intf_pins axi_ic_pcie_rc_mmio/M02_AXI] [get_bd_intf_pins u_dbchecker_wrapper/s_axil_ctrl]
  connect_bd_intf_net -intf_net axi_nvme_qe_dma_0_M_AXI_MM2S [get_bd_intf_pins axi_ic_nvme_qe_dma/S02_AXI] [get_bd_intf_pins axi_nvme_qe_dma_0/M_AXI_MM2S]
  connect_bd_intf_net -intf_net axi_nvme_qe_dma_0_M_AXI_S2MM [get_bd_intf_pins axi_ic_nvme_qe_dma/S01_AXI] [get_bd_intf_pins axi_nvme_qe_dma_0/M_AXI_S2MM]
  connect_bd_intf_net -intf_net axi_nvme_qe_dma_0_M_AXI_SG [get_bd_intf_pins axi_ic_nvme_qe_dma/S00_AXI] [get_bd_intf_pins axi_nvme_qe_dma_0/M_AXI_SG]
  connect_bd_intf_net -intf_net axis_dwidth_converter_r_M_AXIS [get_bd_intf_pins axis_dwidth_converter_r/M_AXIS] [get_bd_intf_pins u_w_data_connector/s_axis]
  connect_bd_intf_net -intf_net axis_ic_h2c_req_in_M00_AXIS [get_bd_intf_pins axis_ic_h2c_req_in/M00_AXIS] [get_bd_intf_pins u_axis_ic_connector0/s_axis_ic]
  connect_bd_intf_net -intf_net axis_ic_h2c_req_in_M01_AXIS [get_bd_intf_pins axis_ic_h2c_req_in/M01_AXIS] [get_bd_intf_pins u_axis_ic_connector1/s_axis_ic]
  connect_bd_intf_net -intf_net axis_ic_h2c_req_in_M02_AXIS [get_bd_intf_pins axis_ic_h2c_req_in/M02_AXIS] [get_bd_intf_pins u_axis_ic_connector2/s_axis_ic]
  connect_bd_intf_net -intf_net axis_ic_h2c_req_in_M03_AXIS [get_bd_intf_pins axis_ic_h2c_req_in/M03_AXIS] [get_bd_intf_pins u_axis_ic_connector3/s_axis_ic]
  connect_bd_intf_net -intf_net axis_ic_h2c_req_in_M04_AXIS [get_bd_intf_pins axis_ic_h2c_req_in/M04_AXIS] [get_bd_intf_pins u_axis_ic_connector4/s_axis_ic]
  connect_bd_intf_net -intf_net axis_ic_h2c_req_in_M05_AXIS [get_bd_intf_pins axis_ic_h2c_req_in/M05_AXIS] [get_bd_intf_pins u_axis_ic_connector5/s_axis_ic]
  connect_bd_intf_net -intf_net axis_ic_h2c_req_in_M06_AXIS [get_bd_intf_pins axis_ic_h2c_req_in/M06_AXIS] [get_bd_intf_pins u_axis_ic_connector6/s_axis_ic]
  connect_bd_intf_net -intf_net axis_ic_h2c_req_in_M07_AXIS [get_bd_intf_pins axis_ic_h2c_req_in/M07_AXIS] [get_bd_intf_pins u_axis_ic_connector7/s_axis_ic]
  connect_bd_intf_net -intf_net axis_ic_h2c_req_out_M00_AXIS [get_bd_intf_pins axis_ic_h2c_req_out/M00_AXIS] [get_bd_intf_pins u_axis_tdest_width_converter/s_axis]
  connect_bd_intf_net -intf_net axis_ic_qdma_c2h_M00_AXIS [get_bd_intf_pins axis_ic_qdma_c2h/M00_AXIS] [get_bd_intf_pins axis_ic_qdma_c2h_data/S01_AXIS]
  connect_bd_intf_net -intf_net axis_ic_qdma_c2h_data_M00_AXIS [get_bd_intf_pins axis_ic_qdma_c2h_data/M00_AXIS] [get_bd_intf_pins u_qdma_ep_axis_wrapper/s_axis_c2h]
  connect_bd_intf_net -intf_net axis_ic_qdma_h2c_M00_AXIS [get_bd_intf_pins axi_nvme_qe_dma_0/S_AXIS_S2MM] [get_bd_intf_pins axis_ic_qdma_h2c/M00_AXIS]
  connect_bd_intf_net -intf_net pcie_ep_gt_ref_clk [get_bd_intf_ports pcie_ep_gt_ref_clk] [get_bd_intf_pins pcie_ep_ref_clk_buf/CLK_IN_D]
  connect_bd_intf_net -intf_net pcie_rc_gt_ref_clk_0 [get_bd_intf_ports pcie_rc_gt_ref_clk_0] [get_bd_intf_pins pcie_rc_ref_clk_buf_0/CLK_IN_D]
  connect_bd_intf_net -intf_net pcie_rc_gt_ref_clk_1 [get_bd_intf_ports pcie_rc_gt_ref_clk_1] [get_bd_intf_pins pcie_rc_ref_clk_buf_1/CLK_IN_D]
  connect_bd_intf_net -intf_net system_ila_0_TRIG_OUT [get_bd_intf_pins system_ila_0/TRIG_OUT] [get_bd_intf_pins system_ila_1/TRIG_IN]
  connect_bd_intf_net -intf_net u_ar_to_bd_pktizer_m_axis_h2c_byp_st [get_bd_intf_pins u_ar_to_bd_pktizer/m_axis_h2c_byp_st] [get_bd_intf_pins u_qdma_h2c_byp_ctrl/s_axis_h2c_byp_in]
  connect_bd_intf_net -intf_net u_aw_to_bd_pktizer_m_axis_h2c_byp_st [get_bd_intf_pins u_aw_to_bd_pktizer/m_axis_h2c_byp_st] [get_bd_intf_pins u_qdma_c2h_byp_ctrl/s_axis_c2h_byp_in]
  connect_bd_intf_net -intf_net u_axis_tdest_width_converter_m_axis [get_bd_intf_pins u_ar_to_bd_pktizer/s_axis_ar_req] [get_bd_intf_pins u_axis_tdest_width_converter/m_axis]
  connect_bd_intf_net -intf_net u_dbchecker_wrapper_m_axi_dbte [get_bd_intf_pins axi_ic_dbchecker/S00_AXI] [get_bd_intf_pins u_dbchecker_wrapper/m_axi_dbte]
  connect_bd_intf_net -intf_net u_dbchecker_wrapper_m_axi_io_rx [get_bd_intf_pins axi_ic_dbchecker/S01_AXI] [get_bd_intf_pins u_dbchecker_wrapper/m_axi_io_rx]
  connect_bd_intf_net -intf_net u_qdma_ep_axis_wrapper_m_axis_h2c [get_bd_intf_pins axis_ic_qdma_h2c/S00_AXIS] [get_bd_intf_pins u_qdma_ep_axis_wrapper/m_axis_h2c]
  connect_bd_intf_net -intf_net u_w_data_connector_m_axis [get_bd_intf_pins axis_ic_qdma_c2h_data/S00_AXIS] [get_bd_intf_pins u_w_data_connector/m_axis]
  connect_bd_intf_net -intf_net xdma_rp_0_M_AXI_B [get_bd_intf_pins axi_ic_pcie_rc_dma/S00_AXI] [get_bd_intf_pins xdma_rp_0/M_AXI_B]
connect_bd_intf_net -intf_net [get_bd_intf_nets xdma_rp_0_M_AXI_B] [get_bd_intf_pins system_ila_0/SLOT_0_AXI] [get_bd_intf_pins xdma_rp_0/M_AXI_B]
  connect_bd_intf_net -intf_net xdma_rp_1_M_AXI_B [get_bd_intf_pins axi_ic_pcie_rc_dma/S01_AXI] [get_bd_intf_pins xdma_rp_1/M_AXI_B]
  connect_bd_intf_net -intf_net zynq_mpsoc_M_AXI_HPM0_FPD [get_bd_intf_pins axi_ic_pcie_rc_bar/S00_AXI] [get_bd_intf_pins zynq_mpsoc/M_AXI_HPM0_FPD]
  connect_bd_intf_net -intf_net zynq_mpsoc_M_AXI_HPM0_LPD [get_bd_intf_pins axi_ic_pcie_rc_mmio/S00_AXI] [get_bd_intf_pins zynq_mpsoc/M_AXI_HPM0_LPD]
  connect_bd_intf_net -intf_net zynq_mpsoc_M_AXI_HPM1_FPD [get_bd_intf_pins axi_ic_mcdma_mmio/S00_AXI] [get_bd_intf_pins zynq_mpsoc/M_AXI_HPM1_FPD]

  # Create port connections
  connect_bd_net -net M00_AXIS_tready_1 [get_bd_pins axis_ic_h2c_req_in/M00_AXIS_tready] [get_bd_pins u_axis_ic_connector0/s_axis_ic_tready]
  connect_bd_net -net M00_AXIS_tready_2 [get_bd_pins axis_ic_qdma_c2h_data/M00_AXIS_tready] [get_bd_pins u_qdma_ep_axis_wrapper/s_axis_c2h_tready]
  connect_bd_net -net M01_AXIS_tready_1 [get_bd_pins axis_ic_h2c_req_in/M01_AXIS_tready] [get_bd_pins u_axis_ic_connector1/s_axis_ic_tready]
  connect_bd_net -net M02_AXIS_tready_1 [get_bd_pins axis_ic_h2c_req_in/M02_AXIS_tready] [get_bd_pins u_axis_ic_connector2/s_axis_ic_tready]
  connect_bd_net -net M03_AXIS_tready_1 [get_bd_pins axis_ic_h2c_req_in/M03_AXIS_tready] [get_bd_pins u_axis_ic_connector3/s_axis_ic_tready]
  connect_bd_net -net M04_AXIS_tready_1 [get_bd_pins axis_ic_h2c_req_in/M04_AXIS_tready] [get_bd_pins u_axis_ic_connector4/s_axis_ic_tready]
  connect_bd_net -net M05_AXIS_tready_1 [get_bd_pins axis_ic_h2c_req_in/M05_AXIS_tready] [get_bd_pins u_axis_ic_connector5/s_axis_ic_tready]
  connect_bd_net -net axi_gpio_pfch_tag_gpio2_io_o [get_bd_pins axi_gpio_pfch_tag/gpio2_io_o] [get_bd_pins u_qdma_c2h_byp_ctrl/pfch_tag_msb]
  connect_bd_net -net axi_gpio_pfch_tag_gpio_io_o [get_bd_pins axi_gpio_pfch_tag/gpio_io_o] [get_bd_pins u_qdma_c2h_byp_ctrl/pfch_tag_lsb]
  connect_bd_net -net axi_mcdma_intr_concat_dout [get_bd_pins axi_mcdma_intr/intr] [get_bd_pins axi_mcdma_intr_concat/dout]
  connect_bd_net -net axi_mcdma_intr_irq [get_bd_pins axi_mcdma_intr/irq] [get_bd_pins concat_intr/In6]
  connect_bd_net -net axi_nvme_qe_dma_0_mm2s_ch1_introut [get_bd_pins axi_nvme_qe_dma_0/mm2s_ch1_introut] [get_bd_pins axi_nvme_qe_dma_intr_concat_0/In0]
  connect_bd_net -net axi_nvme_qe_dma_0_mm2s_ch2_introut [get_bd_pins axi_nvme_qe_dma_0/mm2s_ch2_introut] [get_bd_pins axi_nvme_qe_dma_intr_concat_0/In1]
  connect_bd_net -net axi_nvme_qe_dma_0_mm2s_ch3_introut [get_bd_pins axi_nvme_qe_dma_0/mm2s_ch3_introut] [get_bd_pins axi_nvme_qe_dma_intr_concat_0/In2]
  connect_bd_net -net axi_nvme_qe_dma_0_mm2s_ch4_introut [get_bd_pins axi_nvme_qe_dma_0/mm2s_ch4_introut] [get_bd_pins axi_nvme_qe_dma_intr_concat_0/In3]
  connect_bd_net -net axi_nvme_qe_dma_0_s2mm_ch1_introut [get_bd_pins axi_nvme_qe_dma_0/s2mm_ch1_introut] [get_bd_pins axi_nvme_qe_dma_intr_concat_0/In4]
  connect_bd_net -net axi_nvme_qe_dma_0_s2mm_ch2_introut [get_bd_pins axi_nvme_qe_dma_0/s2mm_ch2_introut] [get_bd_pins axi_nvme_qe_dma_intr_concat_0/In5]
  connect_bd_net -net axi_nvme_qe_dma_0_s2mm_ch3_introut [get_bd_pins axi_nvme_qe_dma_0/s2mm_ch3_introut] [get_bd_pins axi_nvme_qe_dma_intr_concat_0/In6]
  connect_bd_net -net axi_nvme_qe_dma_0_s2mm_ch4_introut [get_bd_pins axi_nvme_qe_dma_0/s2mm_ch4_introut] [get_bd_pins axi_nvme_qe_dma_intr_concat_0/In7]
  connect_bd_net -net axi_nvme_qe_dma_intc_0_irq [get_bd_pins axi_mcdma_intr_concat/In0] [get_bd_pins axi_nvme_qe_dma_intc_0/irq]
  connect_bd_net -net axi_nvme_qe_dma_intr_concat_0_dout [get_bd_pins axi_nvme_qe_dma_intc_0/intr] [get_bd_pins axi_nvme_qe_dma_intr_concat_0/dout]
  connect_bd_net -net axis_ic_h2c_req_in_M00_AXIS_tvalid [get_bd_pins axis_ic_h2c_req_in/M00_AXIS_tvalid] [get_bd_pins u_axis_ic_connector0/s_axis_ic_tvalid]
  connect_bd_net -net axis_ic_h2c_req_in_M01_AXIS_tvalid [get_bd_pins axis_ic_h2c_req_in/M01_AXIS_tvalid] [get_bd_pins u_axis_ic_connector1/s_axis_ic_tvalid]
  connect_bd_net -net axis_ic_h2c_req_in_M02_AXIS_tlast [get_bd_pins axis_ic_h2c_req_in/M02_AXIS_tlast] [get_bd_pins u_axis_ic_connector2/s_axis_ic_tlast]
  connect_bd_net -net axis_ic_h2c_req_in_M02_AXIS_tvalid [get_bd_pins axis_ic_h2c_req_in/M02_AXIS_tvalid] [get_bd_pins u_axis_ic_connector2/s_axis_ic_tvalid]
  connect_bd_net -net axis_ic_h2c_req_in_M03_AXIS_tlast [get_bd_pins axis_ic_h2c_req_in/M03_AXIS_tlast] [get_bd_pins u_axis_ic_connector3/s_axis_ic_tlast]
  connect_bd_net -net axis_ic_h2c_req_in_M03_AXIS_tvalid [get_bd_pins axis_ic_h2c_req_in/M03_AXIS_tvalid] [get_bd_pins u_axis_ic_connector3/s_axis_ic_tvalid]
  connect_bd_net -net axis_ic_h2c_req_in_M04_AXIS_tlast [get_bd_pins axis_ic_h2c_req_in/M04_AXIS_tlast] [get_bd_pins u_axis_ic_connector4/s_axis_ic_tlast]
  connect_bd_net -net axis_ic_h2c_req_in_M04_AXIS_tvalid [get_bd_pins axis_ic_h2c_req_in/M04_AXIS_tvalid] [get_bd_pins u_axis_ic_connector4/s_axis_ic_tvalid]
  connect_bd_net -net axis_ic_h2c_req_in_M05_AXIS_tlast [get_bd_pins axis_ic_h2c_req_in/M05_AXIS_tlast] [get_bd_pins u_axis_ic_connector5/s_axis_ic_tlast]
  connect_bd_net -net axis_ic_h2c_req_in_M05_AXIS_tvalid [get_bd_pins axis_ic_h2c_req_in/M05_AXIS_tvalid] [get_bd_pins u_axis_ic_connector5/s_axis_ic_tvalid]
  connect_bd_net -net axis_ic_qdma_c2h_data_M00_AXIS_tvalid [get_bd_pins axis_ic_qdma_c2h_data/M00_AXIS_tvalid] [get_bd_pins u_qdma_ep_axis_wrapper/s_axis_c2h_tvalid]
  connect_bd_net -net axis_ic_qdma_h2c_M00_AXIS_tdest [get_bd_pins axis_ic_qdma_h2c/M00_AXIS_tdest] [get_bd_pins qid_slice_to_tdest/Din]
  connect_bd_net -net axis_ic_qdma_h2c_S00_AXIS_tready [get_bd_pins axis_ic_qdma_h2c/S00_AXIS_tready] [get_bd_pins u_axis_tvalid_gating/s_axis_h2c_tready] [get_bd_pins u_qdma_ep_axis_wrapper/m_axis_h2c_tready]
  connect_bd_net -net concat_intr_dout [get_bd_pins concat_intr/dout] [get_bd_pins zynq_mpsoc/pl_ps_irq0]
  connect_bd_net -net const_axcache_dout [get_bd_pins axi_ic_mcdma/S00_AXI_arcache] [get_bd_pins axi_ic_mcdma/S00_AXI_awcache] [get_bd_pins axi_ic_pcie_rc_dma/S00_AXI_arcache] [get_bd_pins axi_ic_pcie_rc_dma/S00_AXI_awcache] [get_bd_pins axi_ic_pcie_rc_dma/S01_AXI_arcache] [get_bd_pins axi_ic_pcie_rc_dma/S01_AXI_awcache] [get_bd_pins const_axcache/dout]
  connect_bd_net -net const_axprot_dout [get_bd_pins axi_ic_mcdma/S00_AXI_arprot] [get_bd_pins axi_ic_mcdma/S00_AXI_awprot] [get_bd_pins axi_ic_pcie_rc_dma/S00_AXI_arprot] [get_bd_pins axi_ic_pcie_rc_dma/S00_AXI_awprot] [get_bd_pins axi_ic_pcie_rc_dma/S01_AXI_arprot] [get_bd_pins axi_ic_pcie_rc_dma/S01_AXI_awprot] [get_bd_pins const_axprot/dout]
  connect_bd_net -net const_vcc_dout [get_bd_pins const_vcc/dout] [get_bd_pins pcie_rp_0_sync_reset/dcm_locked] [get_bd_pins pcie_rp_1_sync_reset/dcm_locked]
  connect_bd_net -net pcie_axi_clk [get_bd_pins axi_ic_pcie_rc_bar/M00_ACLK] [get_bd_pins axi_ic_pcie_rc_dma/S00_ACLK] [get_bd_pins axi_ic_pcie_rc_mmio/M00_ACLK] [get_bd_pins system_ila_0/clk] [get_bd_pins xdma_rp_0/axi_aclk]
  connect_bd_net -net pcie_axi_clk1 [get_bd_pins axi_ic_pcie_rc_bar/M01_ACLK] [get_bd_pins axi_ic_pcie_rc_dma/S01_ACLK] [get_bd_pins axi_ic_pcie_rc_mmio/M01_ACLK] [get_bd_pins xdma_rp_1/axi_aclk]
  connect_bd_net -net pcie_ep_perstn_1 [get_bd_ports pcie_ep_perstn] [get_bd_pins u_qdma_ep/sys_rst_n]
  connect_bd_net -net pcie_ep_rxn_1 [get_bd_ports pcie_ep_rxn] [get_bd_pins u_qdma_ep/pcie_ep_rxn]
  connect_bd_net -net pcie_ep_rxp_1 [get_bd_ports pcie_ep_rxp] [get_bd_pins u_qdma_ep/pcie_ep_rxp]
  connect_bd_net -net pcie_ep_sys_clk [get_bd_pins pcie_ep_ref_clk_buf/IBUF_DS_ODIV2] [get_bd_pins u_qdma_ep/sys_clk]
  connect_bd_net -net pcie_ep_sys_clk_gt [get_bd_pins pcie_ep_ref_clk_buf/IBUF_OUT] [get_bd_pins u_qdma_ep/sys_clk_gt]
  connect_bd_net -net pcie_rc_dcm_locked_gen_Res [get_bd_pins pcie_rc_dcm_locked_gen/Res] [get_bd_pins pcie_rc_sync_reset/dcm_locked]
  connect_bd_net -net pcie_rc_ref_clk_0 [get_bd_pins pcie_rc_ref_clk_buf_0/IBUF_DS_ODIV2] [get_bd_pins xdma_rp_0/sys_clk]
  connect_bd_net -net pcie_rc_ref_clk_1 [get_bd_pins pcie_rc_ref_clk_buf_1/IBUF_DS_ODIV2] [get_bd_pins xdma_rp_1/sys_clk]
  connect_bd_net -net pcie_rc_sync_reset_interconnect_aresetn [get_bd_pins axi_ic_dbchecker/ARESETN] [get_bd_pins axi_ic_mcdma/ARESETN] [get_bd_pins axi_ic_mcdma_mmio/ARESETN] [get_bd_pins axi_ic_nvme_qe_dma/ARESETN] [get_bd_pins axi_ic_nvme_qe_dma_mmio/ARESETN] [get_bd_pins axi_ic_pcie_rc_bar/ARESETN] [get_bd_pins axi_ic_pcie_rc_dma/ARESETN] [get_bd_pins axi_ic_pcie_rc_mmio/ARESETN] [get_bd_pins axis_ic_qdma_c2h/ARESETN] [get_bd_pins axis_ic_qdma_h2c/ARESETN] [get_bd_pins pcie_rc_sync_reset/interconnect_aresetn]
  connect_bd_net -net pcie_rc_sync_reset_peripheral_aresetn [get_bd_pins axi_gpio_0/s_axi_aresetn] [get_bd_pins axi_gpio_1/s_axi_aresetn] [get_bd_pins axi_gpio_byp/s_axi_aresetn] [get_bd_pins axi_gpio_pfch_tag/s_axi_aresetn] [get_bd_pins axi_ic_dbchecker/M00_ARESETN] [get_bd_pins axi_ic_dbchecker/S00_ARESETN] [get_bd_pins axi_ic_dbchecker/S01_ARESETN] [get_bd_pins axi_ic_mcdma/M00_ARESETN] [get_bd_pins axi_ic_mcdma/S00_ARESETN] [get_bd_pins axi_ic_mcdma_mmio/M00_ARESETN] [get_bd_pins axi_ic_mcdma_mmio/M01_ARESETN] [get_bd_pins axi_ic_mcdma_mmio/M02_ARESETN] [get_bd_pins axi_ic_mcdma_mmio/M03_ARESETN] [get_bd_pins axi_ic_mcdma_mmio/M04_ARESETN] [get_bd_pins axi_ic_mcdma_mmio/M05_ARESETN] [get_bd_pins axi_ic_mcdma_mmio/S00_ARESETN] [get_bd_pins axi_ic_nvme_qe_dma/M00_ARESETN] [get_bd_pins axi_ic_nvme_qe_dma/S00_ARESETN] [get_bd_pins axi_ic_nvme_qe_dma/S01_ARESETN] [get_bd_pins axi_ic_nvme_qe_dma/S02_ARESETN] [get_bd_pins axi_ic_nvme_qe_dma/S03_ARESETN] [get_bd_pins axi_ic_nvme_qe_dma/S04_ARESETN] [get_bd_pins axi_ic_nvme_qe_dma/S05_ARESETN] [get_bd_pins axi_ic_nvme_qe_dma/S06_ARESETN] [get_bd_pins axi_ic_nvme_qe_dma/S07_ARESETN] [get_bd_pins axi_ic_nvme_qe_dma_mmio/M00_ARESETN] [get_bd_pins axi_ic_nvme_qe_dma_mmio/M01_ARESETN] [get_bd_pins axi_ic_nvme_qe_dma_mmio/M02_ARESETN] [get_bd_pins axi_ic_nvme_qe_dma_mmio/M03_ARESETN] [get_bd_pins axi_ic_nvme_qe_dma_mmio/M04_ARESETN] [get_bd_pins axi_ic_nvme_qe_dma_mmio/M05_ARESETN] [get_bd_pins axi_ic_nvme_qe_dma_mmio/M06_ARESETN] [get_bd_pins axi_ic_nvme_qe_dma_mmio/M07_ARESETN] [get_bd_pins axi_ic_nvme_qe_dma_mmio/S00_ARESETN] [get_bd_pins axi_ic_pcie_rc_bar/S00_ARESETN] [get_bd_pins axi_ic_pcie_rc_dma/M00_ARESETN] [get_bd_pins axi_ic_pcie_rc_dma/S00_ARESETN] [get_bd_pins axi_ic_pcie_rc_dma/S01_ARESETN] [get_bd_pins axi_ic_pcie_rc_mmio/S00_ARESETN] [get_bd_pins axi_mcdma_intr/s_axi_aresetn] [get_bd_pins axi_nvme_qe_dma_0/axi_resetn] [get_bd_pins axi_nvme_qe_dma_intc_0/s_axi_aresetn] [get_bd_pins axis_ic_qdma_c2h/S00_AXIS_ARESETN] [get_bd_pins axis_ic_qdma_h2c/M00_AXIS_ARESETN] [get_bd_pins pcie_rc_sync_reset/peripheral_aresetn] [get_bd_pins system_ila_0/resetn] [get_bd_pins system_ila_1/resetn]
  connect_bd_net -net pcie_rc_sync_reset_peripheral_reset [get_bd_pins axi_ic_pcie_rc_mmio/M02_ARESETN] [get_bd_pins pcie_rc_sync_reset/peripheral_reset] [get_bd_pins u_dbchecker_wrapper/reset]
  connect_bd_net -net pcie_rc_sys_clk_0 [get_bd_pins pcie_rc_ref_clk_buf_0/IBUF_OUT] [get_bd_pins xdma_rp_0/sys_clk_gt]
  connect_bd_net -net pcie_rc_sys_clk_1 [get_bd_pins pcie_rc_ref_clk_buf_1/IBUF_OUT] [get_bd_pins xdma_rp_1/sys_clk_gt]
  connect_bd_net -net pcie_rp_0_axi_aresetn [get_bd_pins axi_ic_pcie_rc_bar/M00_ARESETN] [get_bd_pins xdma_rp_0/axi_aresetn]
  connect_bd_net -net pcie_rp_0_axi_ctl_aresetn [get_bd_pins axi_ic_pcie_rc_mmio/M00_ARESETN] [get_bd_pins pcie_rp_0_sync_reset/ext_reset_in] [get_bd_pins xdma_rp_0/axi_ctl_aresetn]
  connect_bd_net -net pcie_rp_0_sync_reset_peripheral_aresetn [get_bd_ports pcie_rc_perstn_0] [get_bd_pins pcie_rc_dcm_locked_gen/Op1] [get_bd_pins pcie_rp_0_sync_reset/peripheral_aresetn]
  connect_bd_net -net pcie_rp_1_axi_aresetn [get_bd_pins axi_ic_pcie_rc_bar/M01_ARESETN] [get_bd_pins xdma_rp_1/axi_aresetn]
  connect_bd_net -net pcie_rp_1_axi_ctl_aresetn [get_bd_pins axi_ic_pcie_rc_mmio/M01_ARESETN] [get_bd_pins pcie_rp_1_sync_reset/ext_reset_in] [get_bd_pins xdma_rp_1/axi_ctl_aresetn]
  connect_bd_net -net pcie_rp_1_sync_reset_peripheral_aresetn [get_bd_ports pcie_rc_perstn_1] [get_bd_pins pcie_rc_dcm_locked_gen/Op2] [get_bd_pins pcie_rp_1_sync_reset/peripheral_aresetn]
  connect_bd_net -net pcie_rp_rxn_0_1 [get_bd_ports pcie_rp_rxn_0] [get_bd_pins xdma_rp_0/pci_exp_rxn]
  connect_bd_net -net pcie_rp_rxn_1_1 [get_bd_ports pcie_rp_rxn_1] [get_bd_pins xdma_rp_1/pci_exp_rxn]
  connect_bd_net -net pcie_rp_rxp_0_1 [get_bd_ports pcie_rp_rxp_0] [get_bd_pins xdma_rp_0/pci_exp_rxp]
  connect_bd_net -net pcie_rp_rxp_1_1 [get_bd_ports pcie_rp_rxp_1] [get_bd_pins xdma_rp_1/pci_exp_rxp]
  connect_bd_net -net pl_clk1_out [get_bd_pins axi_gpio_0/s_axi_aclk] [get_bd_pins axi_gpio_1/s_axi_aclk] [get_bd_pins axi_gpio_byp/s_axi_aclk] [get_bd_pins axi_gpio_pfch_tag/s_axi_aclk] [get_bd_pins axi_ic_dbchecker/ACLK] [get_bd_pins axi_ic_dbchecker/M00_ACLK] [get_bd_pins axi_ic_dbchecker/S00_ACLK] [get_bd_pins axi_ic_dbchecker/S01_ACLK] [get_bd_pins axi_ic_mcdma/ACLK] [get_bd_pins axi_ic_mcdma/M00_ACLK] [get_bd_pins axi_ic_mcdma/S00_ACLK] [get_bd_pins axi_ic_mcdma_mmio/ACLK] [get_bd_pins axi_ic_mcdma_mmio/M00_ACLK] [get_bd_pins axi_ic_mcdma_mmio/M01_ACLK] [get_bd_pins axi_ic_mcdma_mmio/M02_ACLK] [get_bd_pins axi_ic_mcdma_mmio/M03_ACLK] [get_bd_pins axi_ic_mcdma_mmio/M04_ACLK] [get_bd_pins axi_ic_mcdma_mmio/M05_ACLK] [get_bd_pins axi_ic_mcdma_mmio/S00_ACLK] [get_bd_pins axi_ic_nvme_qe_dma/ACLK] [get_bd_pins axi_ic_nvme_qe_dma/M00_ACLK] [get_bd_pins axi_ic_nvme_qe_dma/S00_ACLK] [get_bd_pins axi_ic_nvme_qe_dma/S01_ACLK] [get_bd_pins axi_ic_nvme_qe_dma/S02_ACLK] [get_bd_pins axi_ic_nvme_qe_dma/S03_ACLK] [get_bd_pins axi_ic_nvme_qe_dma/S04_ACLK] [get_bd_pins axi_ic_nvme_qe_dma/S05_ACLK] [get_bd_pins axi_ic_nvme_qe_dma/S06_ACLK] [get_bd_pins axi_ic_nvme_qe_dma/S07_ACLK] [get_bd_pins axi_ic_nvme_qe_dma_mmio/ACLK] [get_bd_pins axi_ic_nvme_qe_dma_mmio/M00_ACLK] [get_bd_pins axi_ic_nvme_qe_dma_mmio/M01_ACLK] [get_bd_pins axi_ic_nvme_qe_dma_mmio/M02_ACLK] [get_bd_pins axi_ic_nvme_qe_dma_mmio/M03_ACLK] [get_bd_pins axi_ic_nvme_qe_dma_mmio/M04_ACLK] [get_bd_pins axi_ic_nvme_qe_dma_mmio/M05_ACLK] [get_bd_pins axi_ic_nvme_qe_dma_mmio/M06_ACLK] [get_bd_pins axi_ic_nvme_qe_dma_mmio/M07_ACLK] [get_bd_pins axi_ic_nvme_qe_dma_mmio/S00_ACLK] [get_bd_pins axi_ic_pcie_rc_bar/ACLK] [get_bd_pins axi_ic_pcie_rc_bar/S00_ACLK] [get_bd_pins axi_ic_pcie_rc_dma/ACLK] [get_bd_pins axi_ic_pcie_rc_dma/M00_ACLK] [get_bd_pins axi_ic_pcie_rc_mmio/ACLK] [get_bd_pins axi_ic_pcie_rc_mmio/M02_ACLK] [get_bd_pins axi_ic_pcie_rc_mmio/S00_ACLK] [get_bd_pins axi_mcdma_intr/s_axi_aclk] [get_bd_pins axi_nvme_qe_dma_0/m_axi_mm2s_aclk] [get_bd_pins axi_nvme_qe_dma_0/m_axi_s2mm_aclk] [get_bd_pins axi_nvme_qe_dma_0/m_axi_sg_aclk] [get_bd_pins axi_nvme_qe_dma_0/s_axi_lite_aclk] [get_bd_pins axi_nvme_qe_dma_intc_0/s_axi_aclk] [get_bd_pins axis_ic_qdma_c2h/ACLK] [get_bd_pins axis_ic_qdma_c2h/M01_AXIS_ACLK] [get_bd_pins axis_ic_qdma_c2h/S00_AXIS_ACLK] [get_bd_pins axis_ic_qdma_h2c/ACLK] [get_bd_pins axis_ic_qdma_h2c/M00_AXIS_ACLK] [get_bd_pins pcie_rc_sync_reset/slowest_sync_clk] [get_bd_pins pcie_rp_0_sync_reset/slowest_sync_clk] [get_bd_pins pcie_rp_1_sync_reset/slowest_sync_clk] [get_bd_pins system_ila_1/clk] [get_bd_pins u_dbchecker_wrapper/clock] [get_bd_pins zynq_mpsoc/maxihpm0_fpd_aclk] [get_bd_pins zynq_mpsoc/maxihpm0_lpd_aclk] [get_bd_pins zynq_mpsoc/maxihpm1_fpd_aclk] [get_bd_pins zynq_mpsoc/pl_clk1] [get_bd_pins zynq_mpsoc/saxihp0_fpd_aclk] [get_bd_pins zynq_mpsoc/saxihp1_fpd_aclk] [get_bd_pins zynq_mpsoc/saxihp2_fpd_aclk] [get_bd_pins zynq_mpsoc/saxihp3_fpd_aclk] [get_bd_pins zynq_mpsoc/saxihpc0_fpd_aclk] [get_bd_pins zynq_mpsoc/saxihpc1_fpd_aclk]
  connect_bd_net -net pl_resetn0 [get_bd_pins pcie_rc_sync_reset/ext_reset_in] [get_bd_pins xdma_rp_0/sys_rst_n] [get_bd_pins xdma_rp_1/sys_rst_n] [get_bd_pins zynq_mpsoc/pl_resetn0]
  connect_bd_net -net qid_slice_to_tdest_Dout [get_bd_pins axi_nvme_qe_dma_0/s_axis_s2mm_tdest] [get_bd_pins qid_slice_to_tdest/Dout]
  connect_bd_net -net u_aw_to_bd_pktizer_s_axis_ar_req_tready [get_bd_pins packet_counter_6/sig] [get_bd_pins u_aw_to_bd_pktizer/s_axis_ar_req_tready]
  connect_bd_net -net u_axis_ic_connector0_tlast [get_bd_pins u_axis_ic_connector0/tlast] [get_bd_pins u_axis_tvalid_gating/m_axis_ic_in_tlast0]
  connect_bd_net -net u_axis_ic_connector0_tready [get_bd_pins u_axis_ic_connector0/tready] [get_bd_pins u_axis_tvalid_gating/m_axis_ic_in_tready0]
  connect_bd_net -net u_axis_ic_connector0_tvalid_in [get_bd_pins u_axis_ic_connector0/tvalid_in] [get_bd_pins u_axis_tvalid_gating/m_axis_ic_in_tvalid0]
  connect_bd_net -net u_axis_ic_connector1_tlast [get_bd_pins u_axis_ic_connector1/tlast] [get_bd_pins u_axis_tvalid_gating/m_axis_ic_in_tlast1]
  connect_bd_net -net u_axis_ic_connector1_tready [get_bd_pins u_axis_ic_connector1/tready] [get_bd_pins u_axis_tvalid_gating/m_axis_ic_in_tready1]
  connect_bd_net -net u_axis_ic_connector1_tvalid_in [get_bd_pins u_axis_ic_connector1/tvalid_in] [get_bd_pins u_axis_tvalid_gating/m_axis_ic_in_tvalid1]
  connect_bd_net -net u_axis_ic_connector2_tlast [get_bd_pins u_axis_ic_connector2/tlast] [get_bd_pins u_axis_tvalid_gating/m_axis_ic_in_tlast2]
  connect_bd_net -net u_axis_ic_connector2_tready [get_bd_pins u_axis_ic_connector2/tready] [get_bd_pins u_axis_tvalid_gating/m_axis_ic_in_tready2]
  connect_bd_net -net u_axis_ic_connector2_tvalid_in [get_bd_pins u_axis_ic_connector2/tvalid_in] [get_bd_pins u_axis_tvalid_gating/m_axis_ic_in_tvalid2]
  connect_bd_net -net u_axis_ic_connector3_tlast [get_bd_pins u_axis_ic_connector3/tlast] [get_bd_pins u_axis_tvalid_gating/m_axis_ic_in_tlast3]
  connect_bd_net -net u_axis_ic_connector3_tready [get_bd_pins u_axis_ic_connector3/tready] [get_bd_pins u_axis_tvalid_gating/m_axis_ic_in_tready3]
  connect_bd_net -net u_axis_ic_connector3_tvalid_in [get_bd_pins u_axis_ic_connector3/tvalid_in] [get_bd_pins u_axis_tvalid_gating/m_axis_ic_in_tvalid3]
  connect_bd_net -net u_axis_ic_connector4_tlast [get_bd_pins u_axis_ic_connector4/tlast] [get_bd_pins u_axis_tvalid_gating/m_axis_ic_in_tlast4]
  connect_bd_net -net u_axis_ic_connector4_tready [get_bd_pins u_axis_ic_connector4/tready] [get_bd_pins u_axis_tvalid_gating/m_axis_ic_in_tready4]
  connect_bd_net -net u_axis_ic_connector4_tvalid_in [get_bd_pins u_axis_ic_connector4/tvalid_in] [get_bd_pins u_axis_tvalid_gating/m_axis_ic_in_tvalid4]
  connect_bd_net -net u_axis_ic_connector5_tlast [get_bd_pins u_axis_ic_connector5/tlast] [get_bd_pins u_axis_tvalid_gating/m_axis_ic_in_tlast5]
  connect_bd_net -net u_axis_ic_connector5_tready [get_bd_pins u_axis_ic_connector5/tready] [get_bd_pins u_axis_tvalid_gating/m_axis_ic_in_tready5]
  connect_bd_net -net u_axis_ic_connector5_tvalid_in [get_bd_pins u_axis_ic_connector5/tvalid_in] [get_bd_pins u_axis_tvalid_gating/m_axis_ic_in_tvalid5]
  connect_bd_net -net u_axis_ic_connector6_tlast [get_bd_pins u_axis_ic_connector6/tlast] [get_bd_pins u_axis_tvalid_gating/m_axis_ic_in_tlast6]
  connect_bd_net -net u_axis_ic_connector6_tready [get_bd_pins u_axis_ic_connector6/tready] [get_bd_pins u_axis_tvalid_gating/m_axis_ic_in_tready6]
  connect_bd_net -net u_axis_ic_connector6_tvalid_in [get_bd_pins u_axis_ic_connector6/tvalid_in] [get_bd_pins u_axis_tvalid_gating/m_axis_ic_in_tvalid6]
  connect_bd_net -net u_axis_ic_connector7_tlast [get_bd_pins u_axis_ic_connector7/tlast] [get_bd_pins u_axis_tvalid_gating/m_axis_ic_in_tlast7]
  connect_bd_net -net u_axis_ic_connector7_tready [get_bd_pins u_axis_ic_connector7/tready] [get_bd_pins u_axis_tvalid_gating/m_axis_ic_in_tready7]
  connect_bd_net -net u_axis_ic_connector7_tvalid_in [get_bd_pins u_axis_ic_connector7/tvalid_in] [get_bd_pins u_axis_tvalid_gating/m_axis_ic_in_tvalid7]
  connect_bd_net -net u_axis_tvalid_gating_ar_req_gating0 [get_bd_pins u_axis_ic_connector0/ar_req_gating] [get_bd_pins u_axis_tvalid_gating/ar_req_gating0]
  connect_bd_net -net u_axis_tvalid_gating_ar_req_gating1 [get_bd_pins u_axis_ic_connector1/ar_req_gating] [get_bd_pins u_axis_tvalid_gating/ar_req_gating1]
  connect_bd_net -net u_axis_tvalid_gating_ar_req_gating2 [get_bd_pins u_axis_ic_connector2/ar_req_gating] [get_bd_pins u_axis_tvalid_gating/ar_req_gating2]
  connect_bd_net -net u_axis_tvalid_gating_ar_req_gating3 [get_bd_pins u_axis_ic_connector3/ar_req_gating] [get_bd_pins u_axis_tvalid_gating/ar_req_gating3]
  connect_bd_net -net u_axis_tvalid_gating_ar_req_gating4 [get_bd_pins u_axis_ic_connector4/ar_req_gating] [get_bd_pins u_axis_tvalid_gating/ar_req_gating4]
  connect_bd_net -net u_axis_tvalid_gating_ar_req_gating5 [get_bd_pins u_axis_ic_connector5/ar_req_gating] [get_bd_pins u_axis_tvalid_gating/ar_req_gating5]
  connect_bd_net -net u_axis_tvalid_gating_ar_req_gating6 [get_bd_pins u_axis_ic_connector6/ar_req_gating] [get_bd_pins u_axis_tvalid_gating/ar_req_gating6]
  connect_bd_net -net u_axis_tvalid_gating_ar_req_gating7 [get_bd_pins u_axis_ic_connector7/ar_req_gating] [get_bd_pins u_axis_tvalid_gating/ar_req_gating7]
  connect_bd_net -net u_cmpt_fifo_dout [get_bd_pins u_cmpt_fifo/dout] [get_bd_pins u_qdma_ep_axis_wrapper/cmpt_fifo_dout]
  connect_bd_net -net u_cmpt_fifo_empty [get_bd_pins u_cmpt_fifo/empty] [get_bd_pins u_qdma_ep_axis_wrapper/cmpt_fifo_empty]
  connect_bd_net -net u_cmpt_fifo_full [get_bd_pins u_cmpt_fifo/full] [get_bd_pins u_qdma_ep_axis_wrapper/cmpt_fifo_full]
  connect_bd_net -net u_crdt_fifo_dout [get_bd_pins u_crdt_fifo/dout] [get_bd_pins u_credit_manager/crdt_fifo_dout]
  connect_bd_net -net u_crdt_fifo_empty [get_bd_pins u_crdt_fifo/empty] [get_bd_pins u_credit_manager/crdt_fifo_empty]
  connect_bd_net -net u_crdt_fifo_full [get_bd_pins u_crdt_fifo/full] [get_bd_pins u_credit_manager/crdt_fifo_full]
  connect_bd_net -net u_credit_manager_crdt_fifo_din [get_bd_pins u_crdt_fifo/din] [get_bd_pins u_credit_manager/crdt_fifo_din]
  connect_bd_net -net u_credit_manager_crdt_fifo_rd_en [get_bd_pins u_crdt_fifo/rd_en] [get_bd_pins u_credit_manager/crdt_fifo_rd_en]
  connect_bd_net -net u_credit_manager_crdt_fifo_wr_en [get_bd_pins u_crdt_fifo/wr_en] [get_bd_pins u_credit_manager/crdt_fifo_wr_en]
  connect_bd_net -net u_credit_manager_dsc_crdt_in_0_crdt [get_bd_pins u_credit_manager/dsc_crdt_in_0_crdt] [get_bd_pins u_qdma_ep/dsc_crdt_in_0_crdt]
  connect_bd_net -net u_credit_manager_dsc_crdt_in_0_dir [get_bd_pins u_credit_manager/dsc_crdt_in_0_dir] [get_bd_pins u_qdma_ep/dsc_crdt_in_0_dir]
  connect_bd_net -net u_credit_manager_dsc_crdt_in_0_fence [get_bd_pins u_credit_manager/dsc_crdt_in_0_fence] [get_bd_pins u_qdma_ep/dsc_crdt_in_0_fence]
  connect_bd_net -net u_credit_manager_dsc_crdt_in_0_qid [get_bd_pins u_credit_manager/dsc_crdt_in_0_qid] [get_bd_pins u_qdma_ep/dsc_crdt_in_0_qid]
  connect_bd_net -net u_credit_manager_dsc_crdt_in_0_vld [get_bd_pins u_credit_manager/dsc_crdt_in_0_vld] [get_bd_pins u_qdma_ep/dsc_crdt_in_0_valid]
  connect_bd_net -net u_credit_manager_tm_dsc_sts_0_rdy [get_bd_pins u_credit_manager/tm_dsc_sts_0_rdy] [get_bd_pins u_qdma_ep/tm_dsc_sts_0_rdy]
  connect_bd_net -net u_credit_manager_total_crdt [get_bd_pins axi_gpio_byp/gpio2_io_i] [get_bd_pins u_credit_manager/total_crdt]
  connect_bd_net -net u_qdma_c2h_byp_ctrl_byp_out_count_lsb [get_bd_pins axi_gpio_byp/gpio_io_i] [get_bd_pins u_qdma_c2h_byp_ctrl/byp_out_count_lsb]
  connect_bd_net -net u_qdma_c2h_byp_ctrl_c2h_byp_in_st_0_addr [get_bd_pins u_qdma_c2h_byp_ctrl/c2h_byp_in_st_0_addr] [get_bd_pins u_qdma_ep/c2h_byp_in_st_0_addr]
  connect_bd_net -net u_qdma_c2h_byp_ctrl_c2h_byp_in_st_0_error [get_bd_pins u_qdma_c2h_byp_ctrl/c2h_byp_in_st_0_error] [get_bd_pins u_qdma_ep/c2h_byp_in_st_0_error]
  connect_bd_net -net u_qdma_c2h_byp_ctrl_c2h_byp_in_st_0_func [get_bd_pins u_qdma_c2h_byp_ctrl/c2h_byp_in_st_0_func] [get_bd_pins u_qdma_ep/c2h_byp_in_st_0_func]
  connect_bd_net -net u_qdma_c2h_byp_ctrl_c2h_byp_in_st_0_pfch_tag [get_bd_pins u_qdma_c2h_byp_ctrl/c2h_byp_in_st_0_pfch_tag] [get_bd_pins u_qdma_ep/c2h_byp_in_st_0_pfch_tag]
  connect_bd_net -net u_qdma_c2h_byp_ctrl_c2h_byp_in_st_0_port_id [get_bd_pins u_qdma_c2h_byp_ctrl/c2h_byp_in_st_0_port_id] [get_bd_pins u_qdma_ep/c2h_byp_in_st_0_port_id]
  connect_bd_net -net u_qdma_c2h_byp_ctrl_c2h_byp_in_st_0_qid [get_bd_pins u_qdma_c2h_byp_ctrl/c2h_byp_in_st_0_qid] [get_bd_pins u_qdma_ep/c2h_byp_in_st_0_qid]
  connect_bd_net -net u_qdma_c2h_byp_ctrl_c2h_byp_in_st_0_valid [get_bd_pins u_qdma_c2h_byp_ctrl/c2h_byp_in_st_0_valid] [get_bd_pins u_qdma_ep/c2h_byp_in_st_0_valid]
  connect_bd_net -net u_qdma_c2h_byp_ctrl_c2h_byp_out_0_ready [get_bd_pins u_qdma_c2h_byp_ctrl/c2h_byp_out_0_ready] [get_bd_pins u_qdma_ep/c2h_byp_out_0_ready]
  connect_bd_net -net u_qdma_ep_axi_aclk [get_bd_pins axis_dwidth_converter_r/aclk] [get_bd_pins axis_ic_h2c_req_in/ACLK] [get_bd_pins axis_ic_h2c_req_in/M00_AXIS_ACLK] [get_bd_pins axis_ic_h2c_req_in/M01_AXIS_ACLK] [get_bd_pins axis_ic_h2c_req_in/M02_AXIS_ACLK] [get_bd_pins axis_ic_h2c_req_in/M03_AXIS_ACLK] [get_bd_pins axis_ic_h2c_req_in/M04_AXIS_ACLK] [get_bd_pins axis_ic_h2c_req_in/M05_AXIS_ACLK] [get_bd_pins axis_ic_h2c_req_in/M06_AXIS_ACLK] [get_bd_pins axis_ic_h2c_req_in/M07_AXIS_ACLK] [get_bd_pins axis_ic_h2c_req_in/S00_AXIS_ACLK] [get_bd_pins axis_ic_h2c_req_out/ACLK] [get_bd_pins axis_ic_h2c_req_out/M00_AXIS_ACLK] [get_bd_pins axis_ic_h2c_req_out/S00_AXIS_ACLK] [get_bd_pins axis_ic_h2c_req_out/S01_AXIS_ACLK] [get_bd_pins axis_ic_h2c_req_out/S02_AXIS_ACLK] [get_bd_pins axis_ic_h2c_req_out/S03_AXIS_ACLK] [get_bd_pins axis_ic_h2c_req_out/S04_AXIS_ACLK] [get_bd_pins axis_ic_h2c_req_out/S05_AXIS_ACLK] [get_bd_pins axis_ic_h2c_req_out/S06_AXIS_ACLK] [get_bd_pins axis_ic_h2c_req_out/S07_AXIS_ACLK] [get_bd_pins axis_ic_qdma_c2h/M00_AXIS_ACLK] [get_bd_pins axis_ic_qdma_c2h_data/ACLK] [get_bd_pins axis_ic_qdma_c2h_data/M00_AXIS_ACLK] [get_bd_pins axis_ic_qdma_c2h_data/S00_AXIS_ACLK] [get_bd_pins axis_ic_qdma_c2h_data/S01_AXIS_ACLK] [get_bd_pins axis_ic_qdma_h2c/M01_AXIS_ACLK] [get_bd_pins axis_ic_qdma_h2c/S00_AXIS_ACLK] [get_bd_pins axis_ic_qdma_h2c/S01_AXIS_ACLK] [get_bd_pins axis_ic_qdma_h2c/S02_AXIS_ACLK] [get_bd_pins packet_counter_6/clk] [get_bd_pins packet_counter_7/clk] [get_bd_pins u_axis_tvalid_gating/s_axib_aclk] [get_bd_pins u_cmpt_fifo/clk] [get_bd_pins u_crdt_fifo/clk] [get_bd_pins u_credit_manager/axi_aclk] [get_bd_pins u_qdma_c2h_byp_ctrl/axi_aclk] [get_bd_pins u_qdma_ep/axi_aclk] [get_bd_pins u_qdma_ep_axis_wrapper/axi_aclk] [get_bd_pins u_qdma_h2c_byp_ctrl/axi_aclk]
  connect_bd_net -net u_qdma_ep_axi_aresetn [get_bd_pins axis_dwidth_converter_r/aresetn] [get_bd_pins axis_ic_h2c_req_in/ARESETN] [get_bd_pins axis_ic_h2c_req_in/M00_AXIS_ARESETN] [get_bd_pins axis_ic_h2c_req_in/M01_AXIS_ARESETN] [get_bd_pins axis_ic_h2c_req_in/M02_AXIS_ARESETN] [get_bd_pins axis_ic_h2c_req_in/M03_AXIS_ARESETN] [get_bd_pins axis_ic_h2c_req_in/M04_AXIS_ARESETN] [get_bd_pins axis_ic_h2c_req_in/M05_AXIS_ARESETN] [get_bd_pins axis_ic_h2c_req_in/M06_AXIS_ARESETN] [get_bd_pins axis_ic_h2c_req_in/M07_AXIS_ARESETN] [get_bd_pins axis_ic_h2c_req_in/S00_AXIS_ARESETN] [get_bd_pins axis_ic_h2c_req_out/ARESETN] [get_bd_pins axis_ic_h2c_req_out/M00_AXIS_ARESETN] [get_bd_pins axis_ic_h2c_req_out/S00_AXIS_ARESETN] [get_bd_pins axis_ic_h2c_req_out/S01_AXIS_ARESETN] [get_bd_pins axis_ic_h2c_req_out/S02_AXIS_ARESETN] [get_bd_pins axis_ic_h2c_req_out/S03_AXIS_ARESETN] [get_bd_pins axis_ic_h2c_req_out/S04_AXIS_ARESETN] [get_bd_pins axis_ic_h2c_req_out/S05_AXIS_ARESETN] [get_bd_pins axis_ic_h2c_req_out/S06_AXIS_ARESETN] [get_bd_pins axis_ic_h2c_req_out/S07_AXIS_ARESETN] [get_bd_pins axis_ic_qdma_c2h/M00_AXIS_ARESETN] [get_bd_pins axis_ic_qdma_c2h_data/ARESETN] [get_bd_pins axis_ic_qdma_c2h_data/M00_AXIS_ARESETN] [get_bd_pins axis_ic_qdma_c2h_data/S00_AXIS_ARESETN] [get_bd_pins axis_ic_qdma_c2h_data/S01_AXIS_ARESETN] [get_bd_pins axis_ic_qdma_h2c/M01_AXIS_ARESETN] [get_bd_pins axis_ic_qdma_h2c/S00_AXIS_ARESETN] [get_bd_pins axis_ic_qdma_h2c/S01_AXIS_ARESETN] [get_bd_pins axis_ic_qdma_h2c/S02_AXIS_ARESETN] [get_bd_pins packet_counter_6/resetn] [get_bd_pins packet_counter_7/resetn] [get_bd_pins u_axis_tvalid_gating/s_axib_aresetn] [get_bd_pins u_cmpt_fifo/resetn] [get_bd_pins u_crdt_fifo/resetn] [get_bd_pins u_credit_manager/axi_aresetn] [get_bd_pins u_qdma_c2h_byp_ctrl/axi_aresetn] [get_bd_pins u_qdma_ep/axi_aresetn] [get_bd_pins u_qdma_ep_axis_wrapper/axi_aresetn] [get_bd_pins u_qdma_h2c_byp_ctrl/axi_aresetn]
  connect_bd_net -net u_qdma_ep_axis_wrapper_cmpt_fifo_din [get_bd_pins u_cmpt_fifo/din] [get_bd_pins u_qdma_ep_axis_wrapper/cmpt_fifo_din]
  connect_bd_net -net u_qdma_ep_axis_wrapper_cmpt_fifo_rd_en [get_bd_pins u_cmpt_fifo/rd_en] [get_bd_pins u_qdma_ep_axis_wrapper/cmpt_fifo_rd_en]
  connect_bd_net -net u_qdma_ep_axis_wrapper_cmpt_fifo_wr_en [get_bd_pins u_cmpt_fifo/wr_en] [get_bd_pins u_qdma_ep_axis_wrapper/cmpt_fifo_wr_en]
  connect_bd_net -net u_qdma_ep_axis_wrapper_h2c_is_data_queue [get_bd_pins u_axis_tvalid_gating/h2c_is_data_queue] [get_bd_pins u_qdma_ep_axis_wrapper/h2c_is_data_queue]
  connect_bd_net -net u_qdma_ep_axis_wrapper_m_axis_c2h_0_ctrl_has_cmpt [get_bd_pins u_qdma_ep/s_axis_c2h_0_ctrl_has_cmpt] [get_bd_pins u_qdma_ep_axis_wrapper/m_axis_c2h_0_ctrl_has_cmpt]
  connect_bd_net -net u_qdma_ep_axis_wrapper_m_axis_c2h_0_ctrl_len [get_bd_pins u_qdma_ep/s_axis_c2h_0_ctrl_len] [get_bd_pins u_qdma_ep_axis_wrapper/m_axis_c2h_0_ctrl_len]
  connect_bd_net -net u_qdma_ep_axis_wrapper_m_axis_c2h_0_ctrl_marker [get_bd_pins u_qdma_ep/s_axis_c2h_0_ctrl_marker] [get_bd_pins u_qdma_ep_axis_wrapper/m_axis_c2h_0_ctrl_marker]
  connect_bd_net -net u_qdma_ep_axis_wrapper_m_axis_c2h_0_ctrl_port_id [get_bd_pins u_qdma_ep/s_axis_c2h_0_ctrl_port_id] [get_bd_pins u_qdma_ep_axis_wrapper/m_axis_c2h_0_ctrl_port_id]
  connect_bd_net -net u_qdma_ep_axis_wrapper_m_axis_c2h_0_ctrl_qid [get_bd_pins u_qdma_ep/s_axis_c2h_0_ctrl_qid] [get_bd_pins u_qdma_ep_axis_wrapper/m_axis_c2h_0_ctrl_qid]
  connect_bd_net -net u_qdma_ep_axis_wrapper_m_axis_c2h_0_ecc [get_bd_pins u_qdma_ep/s_axis_c2h_0_ecc] [get_bd_pins u_qdma_ep_axis_wrapper/m_axis_c2h_0_ecc]
  connect_bd_net -net u_qdma_ep_axis_wrapper_m_axis_c2h_0_mty [get_bd_pins u_qdma_ep/s_axis_c2h_0_mty] [get_bd_pins u_qdma_ep_axis_wrapper/m_axis_c2h_0_mty]
  connect_bd_net -net u_qdma_ep_axis_wrapper_m_axis_c2h_0_tcrc [get_bd_pins u_qdma_ep/s_axis_c2h_0_tcrc] [get_bd_pins u_qdma_ep_axis_wrapper/m_axis_c2h_0_tcrc]
  connect_bd_net -net u_qdma_ep_axis_wrapper_m_axis_c2h_0_tdata [get_bd_pins u_qdma_ep/s_axis_c2h_0_tdata] [get_bd_pins u_qdma_ep_axis_wrapper/m_axis_c2h_0_tdata]
  connect_bd_net -net u_qdma_ep_axis_wrapper_m_axis_c2h_0_tlast [get_bd_pins u_qdma_ep/s_axis_c2h_0_tlast] [get_bd_pins u_qdma_ep_axis_wrapper/m_axis_c2h_0_tlast]
  connect_bd_net -net u_qdma_ep_axis_wrapper_m_axis_c2h_0_tvalid [get_bd_pins u_qdma_ep/s_axis_c2h_0_tvalid] [get_bd_pins u_qdma_ep_axis_wrapper/m_axis_c2h_0_tvalid]
  connect_bd_net -net u_qdma_ep_axis_wrapper_m_axis_c2h_cmpt_ctrl_cmpt_type [get_bd_pins u_qdma_ep/s_axis_c2h_cmpt_0_cmpt_type] [get_bd_pins u_qdma_ep_axis_wrapper/m_axis_c2h_cmpt_ctrl_cmpt_type]
  connect_bd_net -net u_qdma_ep_axis_wrapper_m_axis_c2h_cmpt_ctrl_marker [get_bd_pins u_qdma_ep/s_axis_c2h_cmpt_0_marker] [get_bd_pins u_qdma_ep_axis_wrapper/m_axis_c2h_cmpt_ctrl_marker]
  connect_bd_net -net u_qdma_ep_axis_wrapper_m_axis_c2h_cmpt_ctrl_qid [get_bd_pins u_qdma_ep/s_axis_c2h_cmpt_0_qid] [get_bd_pins u_qdma_ep_axis_wrapper/m_axis_c2h_cmpt_ctrl_qid]
  connect_bd_net -net u_qdma_ep_axis_wrapper_m_axis_c2h_cmpt_ctrl_user_trig [get_bd_pins u_qdma_ep/s_axis_c2h_cmpt_0_user_trig] [get_bd_pins u_qdma_ep_axis_wrapper/m_axis_c2h_cmpt_ctrl_user_trig]
  connect_bd_net -net u_qdma_ep_axis_wrapper_m_axis_c2h_cmpt_ctrl_wait_pld_pkt_id [get_bd_pins u_qdma_ep/s_axis_c2h_cmpt_0_wait_pld_pkt_id] [get_bd_pins u_qdma_ep_axis_wrapper/m_axis_c2h_cmpt_ctrl_wait_pld_pkt_id]
  connect_bd_net -net u_qdma_ep_axis_wrapper_m_axis_c2h_cmpt_dpar [get_bd_pins u_qdma_ep/s_axis_c2h_cmpt_0_dpar] [get_bd_pins u_qdma_ep_axis_wrapper/m_axis_c2h_cmpt_dpar]
  connect_bd_net -net u_qdma_ep_axis_wrapper_m_axis_c2h_cmpt_size [get_bd_pins u_qdma_ep/s_axis_c2h_cmpt_0_size] [get_bd_pins u_qdma_ep_axis_wrapper/m_axis_c2h_cmpt_size]
  connect_bd_net -net u_qdma_ep_axis_wrapper_m_axis_c2h_cmpt_tdata [get_bd_pins u_qdma_ep/s_axis_c2h_cmpt_0_data] [get_bd_pins u_qdma_ep_axis_wrapper/m_axis_c2h_cmpt_tdata]
  connect_bd_net -net u_qdma_ep_axis_wrapper_m_axis_c2h_cmpt_tvalid [get_bd_pins u_qdma_ep/s_axis_c2h_cmpt_0_tvalid] [get_bd_pins u_qdma_ep_axis_wrapper/m_axis_c2h_cmpt_tvalid]
  connect_bd_net -net u_qdma_ep_axis_wrapper_m_axis_h2c_tlast [get_bd_pins u_axis_tvalid_gating/s_axis_h2c_tlast] [get_bd_pins u_qdma_ep_axis_wrapper/m_axis_h2c_tlast]
  connect_bd_net -net u_qdma_ep_axis_wrapper_m_axis_h2c_tuser [get_bd_pins u_axis_tvalid_gating/s_axis_h2c_tuser] [get_bd_pins u_qdma_ep_axis_wrapper/m_axis_h2c_tuser]
  connect_bd_net -net u_qdma_ep_axis_wrapper_m_axis_h2c_tvalid [get_bd_pins axis_ic_qdma_h2c/S00_AXIS_tvalid] [get_bd_pins u_axis_tvalid_gating/s_axis_h2c_tvalid] [get_bd_pins u_qdma_ep_axis_wrapper/m_axis_h2c_tvalid]
  connect_bd_net -net u_qdma_ep_axis_wrapper_s_axis_h2c_0_tready [get_bd_pins u_qdma_ep/m_axis_h2c_0_tready] [get_bd_pins u_qdma_ep_axis_wrapper/s_axis_h2c_0_tready]
  connect_bd_net -net u_qdma_ep_c2h_byp_in_st_0_ready [get_bd_pins u_qdma_c2h_byp_ctrl/c2h_byp_in_st_0_ready] [get_bd_pins u_qdma_ep/c2h_byp_in_st_0_ready]
  connect_bd_net -net u_qdma_ep_c2h_byp_out_0_cidx [get_bd_pins u_qdma_c2h_byp_ctrl/c2h_byp_out_0_cidx] [get_bd_pins u_qdma_ep/c2h_byp_out_0_cidx]
  connect_bd_net -net u_qdma_ep_c2h_byp_out_0_dsc [get_bd_pins u_qdma_c2h_byp_ctrl/c2h_byp_out_0_dsc] [get_bd_pins u_qdma_ep/c2h_byp_out_0_dsc]
  connect_bd_net -net u_qdma_ep_c2h_byp_out_0_dsc_sz [get_bd_pins u_qdma_c2h_byp_ctrl/c2h_byp_out_0_dsc_sz] [get_bd_pins u_qdma_ep/c2h_byp_out_0_dsc_sz]
  connect_bd_net -net u_qdma_ep_c2h_byp_out_0_error [get_bd_pins u_qdma_c2h_byp_ctrl/c2h_byp_out_0_error] [get_bd_pins u_qdma_ep/c2h_byp_out_0_error]
  connect_bd_net -net u_qdma_ep_c2h_byp_out_0_fmt [get_bd_pins u_qdma_c2h_byp_ctrl/c2h_byp_out_0_fmt] [get_bd_pins u_qdma_ep/c2h_byp_out_0_fmt]
  connect_bd_net -net u_qdma_ep_c2h_byp_out_0_func [get_bd_pins u_qdma_c2h_byp_ctrl/c2h_byp_out_0_func] [get_bd_pins u_qdma_ep/c2h_byp_out_0_func]
  connect_bd_net -net u_qdma_ep_c2h_byp_out_0_pfch_tag [get_bd_pins u_qdma_c2h_byp_ctrl/c2h_byp_out_0_pfch_tag] [get_bd_pins u_qdma_ep/c2h_byp_out_0_pfch_tag]
  connect_bd_net -net u_qdma_ep_c2h_byp_out_0_port_id [get_bd_pins u_qdma_c2h_byp_ctrl/c2h_byp_out_0_port_id] [get_bd_pins u_qdma_ep/c2h_byp_out_0_port_id]
  connect_bd_net -net u_qdma_ep_c2h_byp_out_0_qid [get_bd_pins u_qdma_c2h_byp_ctrl/c2h_byp_out_0_qid] [get_bd_pins u_qdma_ep/c2h_byp_out_0_qid]
  connect_bd_net -net u_qdma_ep_c2h_byp_out_0_st_mm [get_bd_pins u_qdma_c2h_byp_ctrl/c2h_byp_out_0_st_mm] [get_bd_pins u_qdma_ep/c2h_byp_out_0_st_mm]
  connect_bd_net -net u_qdma_ep_c2h_byp_out_0_valid [get_bd_pins u_qdma_c2h_byp_ctrl/c2h_byp_out_0_valid] [get_bd_pins u_qdma_ep/c2h_byp_out_0_valid]
  connect_bd_net -net u_qdma_ep_dsc_crdt_in_0_rdy [get_bd_pins u_credit_manager/dsc_crdt_in_0_rdy] [get_bd_pins u_qdma_ep/dsc_crdt_in_0_rdy]
  connect_bd_net -net u_qdma_ep_h2c_byp_in_st_0_ready [get_bd_pins u_qdma_ep/h2c_byp_in_st_0_ready] [get_bd_pins u_qdma_h2c_byp_ctrl/h2c_byp_in_st_0_ready]
  connect_bd_net -net u_qdma_ep_h2c_byp_out_0_cidx [get_bd_pins u_qdma_ep/h2c_byp_out_0_cidx] [get_bd_pins u_qdma_h2c_byp_ctrl/h2c_byp_out_0_cidx]
  connect_bd_net -net u_qdma_ep_h2c_byp_out_0_dsc [get_bd_pins u_qdma_ep/h2c_byp_out_0_dsc] [get_bd_pins u_qdma_h2c_byp_ctrl/h2c_byp_out_0_dsc]
  connect_bd_net -net u_qdma_ep_h2c_byp_out_0_dsc_sz [get_bd_pins u_qdma_ep/h2c_byp_out_0_dsc_sz] [get_bd_pins u_qdma_h2c_byp_ctrl/h2c_byp_out_0_dsc_sz]
  connect_bd_net -net u_qdma_ep_h2c_byp_out_0_error [get_bd_pins u_qdma_ep/h2c_byp_out_0_error] [get_bd_pins u_qdma_h2c_byp_ctrl/h2c_byp_out_0_error]
  connect_bd_net -net u_qdma_ep_h2c_byp_out_0_fmt [get_bd_pins u_qdma_ep/h2c_byp_out_0_fmt] [get_bd_pins u_qdma_h2c_byp_ctrl/h2c_byp_out_0_fmt]
  connect_bd_net -net u_qdma_ep_h2c_byp_out_0_func [get_bd_pins u_qdma_ep/h2c_byp_out_0_func] [get_bd_pins u_qdma_h2c_byp_ctrl/h2c_byp_out_0_func]
  connect_bd_net -net u_qdma_ep_h2c_byp_out_0_port_id [get_bd_pins u_qdma_ep/h2c_byp_out_0_port_id] [get_bd_pins u_qdma_h2c_byp_ctrl/h2c_byp_out_0_port_id]
  connect_bd_net -net u_qdma_ep_h2c_byp_out_0_qid [get_bd_pins u_qdma_ep/h2c_byp_out_0_qid] [get_bd_pins u_qdma_h2c_byp_ctrl/h2c_byp_out_0_qid]
  connect_bd_net -net u_qdma_ep_h2c_byp_out_0_st_mm [get_bd_pins u_qdma_ep/h2c_byp_out_0_st_mm] [get_bd_pins u_qdma_h2c_byp_ctrl/h2c_byp_out_0_st_mm]
  connect_bd_net -net u_qdma_ep_h2c_byp_out_0_valid [get_bd_pins u_qdma_ep/h2c_byp_out_0_valid] [get_bd_pins u_qdma_h2c_byp_ctrl/h2c_byp_out_0_valid]
  connect_bd_net -net u_qdma_ep_m_axis_h2c_0_err [get_bd_pins u_qdma_ep/m_axis_h2c_0_err] [get_bd_pins u_qdma_ep_axis_wrapper/s_axis_h2c_0_err]
  connect_bd_net -net u_qdma_ep_m_axis_h2c_0_mdata [get_bd_pins u_qdma_ep/m_axis_h2c_0_mdata] [get_bd_pins u_qdma_ep_axis_wrapper/s_axis_h2c_0_mdata]
  connect_bd_net -net u_qdma_ep_m_axis_h2c_0_mty [get_bd_pins u_qdma_ep/m_axis_h2c_0_mty] [get_bd_pins u_qdma_ep_axis_wrapper/s_axis_h2c_0_mty]
  connect_bd_net -net u_qdma_ep_m_axis_h2c_0_port_id [get_bd_pins u_qdma_ep/m_axis_h2c_0_port_id] [get_bd_pins u_qdma_ep_axis_wrapper/s_axis_h2c_0_port_id]
  connect_bd_net -net u_qdma_ep_m_axis_h2c_0_qid [get_bd_pins u_qdma_ep/m_axis_h2c_0_qid] [get_bd_pins u_qdma_ep_axis_wrapper/s_axis_h2c_0_qid]
  connect_bd_net -net u_qdma_ep_m_axis_h2c_0_tcrc [get_bd_pins u_qdma_ep/m_axis_h2c_0_tcrc] [get_bd_pins u_qdma_ep_axis_wrapper/s_axis_h2c_0_tcrc]
  connect_bd_net -net u_qdma_ep_m_axis_h2c_0_tdata [get_bd_pins u_qdma_ep/m_axis_h2c_0_tdata] [get_bd_pins u_qdma_ep_axis_wrapper/s_axis_h2c_0_tdata]
  connect_bd_net -net u_qdma_ep_m_axis_h2c_0_tlast [get_bd_pins u_qdma_ep/m_axis_h2c_0_tlast] [get_bd_pins u_qdma_ep_axis_wrapper/s_axis_h2c_0_tlast]
  connect_bd_net -net u_qdma_ep_m_axis_h2c_0_tvalid [get_bd_pins u_qdma_ep/m_axis_h2c_0_tvalid] [get_bd_pins u_qdma_ep_axis_wrapper/s_axis_h2c_0_tvalid]
  connect_bd_net -net u_qdma_ep_m_axis_h2c_0_zero_byte [get_bd_pins u_qdma_ep/m_axis_h2c_0_zero_byte] [get_bd_pins u_qdma_ep_axis_wrapper/s_axis_h2c_0_zero_byte]
  connect_bd_net -net u_qdma_ep_pcie_ep_txn [get_bd_ports pcie_ep_txn] [get_bd_pins u_qdma_ep/pcie_ep_txn]
  connect_bd_net -net u_qdma_ep_pcie_ep_txp [get_bd_ports pcie_ep_txp] [get_bd_pins u_qdma_ep/pcie_ep_txp]
  connect_bd_net -net u_qdma_ep_s_axis_c2h_0_tready [get_bd_pins u_qdma_ep/s_axis_c2h_0_tready] [get_bd_pins u_qdma_ep_axis_wrapper/m_axis_c2h_0_tready]
  connect_bd_net -net u_qdma_ep_s_axis_c2h_cmpt_0_tready [get_bd_pins u_qdma_ep/s_axis_c2h_cmpt_0_tready] [get_bd_pins u_qdma_ep_axis_wrapper/m_axis_c2h_cmpt_tready]
  connect_bd_net -net u_qdma_ep_tm_dsc_sts_0_avl [get_bd_pins u_credit_manager/tm_dsc_sts_0_avl] [get_bd_pins u_qdma_ep/tm_dsc_sts_0_avl]
  connect_bd_net -net u_qdma_ep_tm_dsc_sts_0_byp [get_bd_pins u_credit_manager/tm_dsc_sts_0_byp] [get_bd_pins u_qdma_ep/tm_dsc_sts_0_byp]
  connect_bd_net -net u_qdma_ep_tm_dsc_sts_0_dir [get_bd_pins u_credit_manager/tm_dsc_sts_0_dir] [get_bd_pins u_qdma_ep/tm_dsc_sts_0_dir]
  connect_bd_net -net u_qdma_ep_tm_dsc_sts_0_error [get_bd_pins u_credit_manager/tm_dsc_sts_0_error] [get_bd_pins u_qdma_ep/tm_dsc_sts_0_error]
  connect_bd_net -net u_qdma_ep_tm_dsc_sts_0_irq_arm [get_bd_pins u_credit_manager/tm_dsc_sts_0_irq_arm] [get_bd_pins u_qdma_ep/tm_dsc_sts_0_irq_arm]
  connect_bd_net -net u_qdma_ep_tm_dsc_sts_0_mm [get_bd_pins u_credit_manager/tm_dsc_sts_0_mm] [get_bd_pins u_qdma_ep/tm_dsc_sts_0_mm]
  connect_bd_net -net u_qdma_ep_tm_dsc_sts_0_pidx [get_bd_pins u_credit_manager/tm_dsc_sts_0_pidx] [get_bd_pins u_qdma_ep/tm_dsc_sts_0_pidx]
  connect_bd_net -net u_qdma_ep_tm_dsc_sts_0_port_id [get_bd_pins u_credit_manager/tm_dsc_sts_0_port_id] [get_bd_pins u_qdma_ep/tm_dsc_sts_0_port_id]
  connect_bd_net -net u_qdma_ep_tm_dsc_sts_0_qen [get_bd_pins u_credit_manager/tm_dsc_sts_0_qen] [get_bd_pins u_qdma_ep/tm_dsc_sts_0_qen]
  connect_bd_net -net u_qdma_ep_tm_dsc_sts_0_qid [get_bd_pins u_credit_manager/tm_dsc_sts_0_qid] [get_bd_pins u_qdma_ep/tm_dsc_sts_0_qid]
  connect_bd_net -net u_qdma_ep_tm_dsc_sts_0_qinv [get_bd_pins u_credit_manager/tm_dsc_sts_0_qinv] [get_bd_pins u_qdma_ep/tm_dsc_sts_0_qinv]
  connect_bd_net -net u_qdma_ep_tm_dsc_sts_0_valid [get_bd_pins u_credit_manager/tm_dsc_sts_0_vld] [get_bd_pins u_qdma_ep/tm_dsc_sts_0_valid]
  connect_bd_net -net u_qdma_h2c_byp_ctrl_h2c_byp_in_st_0_addr [get_bd_pins u_qdma_ep/h2c_byp_in_st_0_addr] [get_bd_pins u_qdma_h2c_byp_ctrl/h2c_byp_in_st_0_addr]
  connect_bd_net -net u_qdma_h2c_byp_ctrl_h2c_byp_in_st_0_cidx [get_bd_pins u_qdma_ep/h2c_byp_in_st_0_cidx] [get_bd_pins u_qdma_h2c_byp_ctrl/h2c_byp_in_st_0_cidx]
  connect_bd_net -net u_qdma_h2c_byp_ctrl_h2c_byp_in_st_0_eop [get_bd_pins u_qdma_ep/h2c_byp_in_st_0_eop] [get_bd_pins u_qdma_h2c_byp_ctrl/h2c_byp_in_st_0_eop]
  connect_bd_net -net u_qdma_h2c_byp_ctrl_h2c_byp_in_st_0_error [get_bd_pins u_qdma_ep/h2c_byp_in_st_0_error] [get_bd_pins u_qdma_h2c_byp_ctrl/h2c_byp_in_st_0_error]
  connect_bd_net -net u_qdma_h2c_byp_ctrl_h2c_byp_in_st_0_func [get_bd_pins u_qdma_ep/h2c_byp_in_st_0_func] [get_bd_pins u_qdma_h2c_byp_ctrl/h2c_byp_in_st_0_func]
  connect_bd_net -net u_qdma_h2c_byp_ctrl_h2c_byp_in_st_0_len [get_bd_pins u_qdma_ep/h2c_byp_in_st_0_len] [get_bd_pins u_qdma_h2c_byp_ctrl/h2c_byp_in_st_0_len]
  connect_bd_net -net u_qdma_h2c_byp_ctrl_h2c_byp_in_st_0_mrkr_req [get_bd_pins u_qdma_ep/h2c_byp_in_st_0_mrkr_req] [get_bd_pins u_qdma_h2c_byp_ctrl/h2c_byp_in_st_0_mrkr_req]
  connect_bd_net -net u_qdma_h2c_byp_ctrl_h2c_byp_in_st_0_no_dma [get_bd_pins u_qdma_ep/h2c_byp_in_st_0_no_dma] [get_bd_pins u_qdma_h2c_byp_ctrl/h2c_byp_in_st_0_no_dma]
  connect_bd_net -net u_qdma_h2c_byp_ctrl_h2c_byp_in_st_0_port_id [get_bd_pins u_qdma_ep/h2c_byp_in_st_0_port_id] [get_bd_pins u_qdma_h2c_byp_ctrl/h2c_byp_in_st_0_port_id]
  connect_bd_net -net u_qdma_h2c_byp_ctrl_h2c_byp_in_st_0_qid [get_bd_pins u_qdma_ep/h2c_byp_in_st_0_qid] [get_bd_pins u_qdma_h2c_byp_ctrl/h2c_byp_in_st_0_qid]
  connect_bd_net -net u_qdma_h2c_byp_ctrl_h2c_byp_in_st_0_sdi [get_bd_pins u_qdma_ep/h2c_byp_in_st_0_sdi] [get_bd_pins u_qdma_h2c_byp_ctrl/h2c_byp_in_st_0_sdi]
  connect_bd_net -net u_qdma_h2c_byp_ctrl_h2c_byp_in_st_0_sop [get_bd_pins u_qdma_ep/h2c_byp_in_st_0_sop] [get_bd_pins u_qdma_h2c_byp_ctrl/h2c_byp_in_st_0_sop]
  connect_bd_net -net u_qdma_h2c_byp_ctrl_h2c_byp_in_st_0_valid [get_bd_pins u_qdma_ep/h2c_byp_in_st_0_valid] [get_bd_pins u_qdma_h2c_byp_ctrl/h2c_byp_in_st_0_valid]
  connect_bd_net -net u_qdma_h2c_byp_ctrl_h2c_byp_out_0_ready [get_bd_pins u_qdma_ep/h2c_byp_out_0_ready] [get_bd_pins u_qdma_h2c_byp_ctrl/h2c_byp_out_0_ready]
  connect_bd_net -net xdma_rp_0_interrupt_out [get_bd_pins concat_intr/In0] [get_bd_pins xdma_rp_0/interrupt_out]
  connect_bd_net -net xdma_rp_0_interrupt_out_msi_vec0to31 [get_bd_pins concat_intr/In1] [get_bd_pins xdma_rp_0/interrupt_out_msi_vec0to31]
  connect_bd_net -net xdma_rp_0_interrupt_out_msi_vec32to63 [get_bd_pins concat_intr/In2] [get_bd_pins xdma_rp_0/interrupt_out_msi_vec32to63]
  connect_bd_net -net xdma_rp_0_pci_exp_txn [get_bd_ports pcie_rp_txn_0] [get_bd_pins xdma_rp_0/pci_exp_txn]
  connect_bd_net -net xdma_rp_0_pci_exp_txp [get_bd_ports pcie_rp_txp_0] [get_bd_pins xdma_rp_0/pci_exp_txp]
  connect_bd_net -net xdma_rp_1_interrupt_out [get_bd_pins concat_intr/In3] [get_bd_pins xdma_rp_1/interrupt_out]
  connect_bd_net -net xdma_rp_1_interrupt_out_msi_vec0to31 [get_bd_pins concat_intr/In4] [get_bd_pins xdma_rp_1/interrupt_out_msi_vec0to31]
  connect_bd_net -net xdma_rp_1_interrupt_out_msi_vec32to63 [get_bd_pins concat_intr/In5] [get_bd_pins xdma_rp_1/interrupt_out_msi_vec32to63]
  connect_bd_net -net xdma_rp_1_pci_exp_txn [get_bd_ports pcie_rp_txn_1] [get_bd_pins xdma_rp_1/pci_exp_txn]
  connect_bd_net -net xdma_rp_1_pci_exp_txp [get_bd_ports pcie_rp_txp_1] [get_bd_pins xdma_rp_1/pci_exp_txp]

  # Create address segments
  assign_bd_address -offset 0x000800000000 -range 0x000400000000 -target_address_space [get_bd_addr_spaces axi_nvme_qe_dma_0/Data_SG] [get_bd_addr_segs zynq_mpsoc/SAXIGP1/HPC1_DDR_HIGH] -force
  assign_bd_address -offset 0x000800000000 -range 0x000400000000 -target_address_space [get_bd_addr_spaces axi_nvme_qe_dma_0/Data_MM2S] [get_bd_addr_segs zynq_mpsoc/SAXIGP1/HPC1_DDR_HIGH] -force
  assign_bd_address -offset 0x000800000000 -range 0x000400000000 -target_address_space [get_bd_addr_spaces axi_nvme_qe_dma_0/Data_S2MM] [get_bd_addr_segs zynq_mpsoc/SAXIGP1/HPC1_DDR_HIGH] -force
  assign_bd_address -offset 0x00000000 -range 0x80000000 -target_address_space [get_bd_addr_spaces axi_nvme_qe_dma_0/Data_SG] [get_bd_addr_segs zynq_mpsoc/SAXIGP1/HPC1_DDR_LOW] -force
  assign_bd_address -offset 0x00000000 -range 0x80000000 -target_address_space [get_bd_addr_spaces axi_nvme_qe_dma_0/Data_MM2S] [get_bd_addr_segs zynq_mpsoc/SAXIGP1/HPC1_DDR_LOW] -force
  assign_bd_address -offset 0x00000000 -range 0x80000000 -target_address_space [get_bd_addr_spaces axi_nvme_qe_dma_0/Data_S2MM] [get_bd_addr_segs zynq_mpsoc/SAXIGP1/HPC1_DDR_LOW] -force
  assign_bd_address -offset 0x000800000000 -range 0x000400000000 -target_address_space [get_bd_addr_spaces u_dbchecker_wrapper/m_axi_dbte] [get_bd_addr_segs zynq_mpsoc/SAXIGP0/HPC0_DDR_HIGH] -force
  assign_bd_address -offset 0x000800000000 -range 0x000400000000 -target_address_space [get_bd_addr_spaces u_dbchecker_wrapper/m_axi_io_rx] [get_bd_addr_segs zynq_mpsoc/SAXIGP0/HPC0_DDR_HIGH] -force
  assign_bd_address -offset 0x00000000 -range 0x80000000 -target_address_space [get_bd_addr_spaces u_dbchecker_wrapper/m_axi_dbte] [get_bd_addr_segs zynq_mpsoc/SAXIGP0/HPC0_DDR_LOW] -force
  assign_bd_address -offset 0x00000000 -range 0x80000000 -target_address_space [get_bd_addr_spaces u_dbchecker_wrapper/m_axi_io_rx] [get_bd_addr_segs zynq_mpsoc/SAXIGP0/HPC0_DDR_LOW] -force
  assign_bd_address -offset 0x00000000 -range 0x00010000000000000000 -target_address_space [get_bd_addr_spaces xdma_rp_0/M_AXI_B] [get_bd_addr_segs u_dbchecker_wrapper/s_axi_io_rx/reg0] -force
  assign_bd_address -offset 0x00000000 -range 0x00010000000000000000 -target_address_space [get_bd_addr_spaces xdma_rp_1/M_AXI_B] [get_bd_addr_segs u_dbchecker_wrapper/s_axi_io_rx/reg0] -force
  assign_bd_address -offset 0xB0010000 -range 0x00010000 -target_address_space [get_bd_addr_spaces zynq_mpsoc/Data] [get_bd_addr_segs axi_gpio_0/S_AXI/Reg] -force
  assign_bd_address -offset 0xB0020000 -range 0x00010000 -target_address_space [get_bd_addr_spaces zynq_mpsoc/Data] [get_bd_addr_segs axi_gpio_1/S_AXI/Reg] -force
  assign_bd_address -offset 0xB0040000 -range 0x00010000 -target_address_space [get_bd_addr_spaces zynq_mpsoc/Data] [get_bd_addr_segs axi_gpio_byp/S_AXI/Reg] -force
  assign_bd_address -offset 0xB0030000 -range 0x00010000 -target_address_space [get_bd_addr_spaces zynq_mpsoc/Data] [get_bd_addr_segs axi_gpio_pfch_tag/S_AXI/Reg] -force
  assign_bd_address -offset 0xB1001000 -range 0x00001000 -target_address_space [get_bd_addr_spaces zynq_mpsoc/Data] [get_bd_addr_segs axi_mcdma_intr/S_AXI/Reg] -force
  assign_bd_address -offset 0xB0000000 -range 0x00010000 -target_address_space [get_bd_addr_spaces zynq_mpsoc/Data] [get_bd_addr_segs axi_nvme_qe_dma_0/S_AXI_LITE/Reg] -force
  assign_bd_address -offset 0xB1000000 -range 0x00001000 -target_address_space [get_bd_addr_spaces zynq_mpsoc/Data] [get_bd_addr_segs axi_nvme_qe_dma_intc_0/S_AXI/Reg] -force
  assign_bd_address -offset 0x81000000 -range 0x00800000 -target_address_space [get_bd_addr_spaces zynq_mpsoc/Data] [get_bd_addr_segs u_dbchecker_wrapper/s_axil_ctrl/reg0] -force
  assign_bd_address -offset 0xA0000000 -range 0x01000000 -target_address_space [get_bd_addr_spaces zynq_mpsoc/Data] [get_bd_addr_segs xdma_rp_0/S_AXI_B/BAR0] -force
  assign_bd_address -offset 0x80000000 -range 0x00800000 -target_address_space [get_bd_addr_spaces zynq_mpsoc/Data] [get_bd_addr_segs xdma_rp_0/S_AXI_LITE/CTL0] -force
  assign_bd_address -offset 0xA1000000 -range 0x01000000 -target_address_space [get_bd_addr_spaces zynq_mpsoc/Data] [get_bd_addr_segs xdma_rp_1/S_AXI_B/BAR0] -force
  assign_bd_address -offset 0x80800000 -range 0x00800000 -target_address_space [get_bd_addr_spaces zynq_mpsoc/Data] [get_bd_addr_segs xdma_rp_1/S_AXI_LITE/CTL0] -force


  # Restore current instance
  current_bd_instance $oldCurInst

  validate_bd_design
  save_bd_design
}
# End of create_root_design()


##################################################################
# MAIN FLOW
##################################################################

create_root_design ""


