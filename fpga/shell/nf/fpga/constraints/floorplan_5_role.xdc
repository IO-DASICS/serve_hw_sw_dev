# Create PBLOCK

## PR region
create_pblock pr_region_4
resize_pblock pr_region_4 -add CLOCKREGION_X2Y10:CLOCKREGION_X3Y10
set_property EXCLUDE_PLACEMENT true [get_pblocks pr_region_4]
set_property CONTAIN_ROUTING false [get_pblocks pr_region_4]
# Fix ranges of partition pins
set_property HD.PARTPIN_RANGE {SLICE_X41Y600:SLICE_X50Y659} \
    [get_pins mpsoc_i/accel_role_4/inst/axi_*] \
    [get_pins mpsoc_i/accel_role_4/inst/shell_to_role_intr] \
    [get_pins mpsoc_i/accel_role_4/inst/role_uart_*]

create_pblock pr_region_3
resize_pblock pr_region_3 -add CLOCKREGION_X2Y9:CLOCKREGION_X3Y9
set_property EXCLUDE_PLACEMENT true [get_pblocks pr_region_3]
set_property CONTAIN_ROUTING false [get_pblocks pr_region_3]
# Fix ranges of partition pins
set_property HD.PARTPIN_RANGE {SLICE_X41Y540:SLICE_X50Y599} \
    [get_pins mpsoc_i/accel_role_3/inst/axi_*] \
    [get_pins mpsoc_i/accel_role_3/inst/shell_to_role_intr] \
    [get_pins mpsoc_i/accel_role_3/inst/role_uart_*]

create_pblock pr_region_2
resize_pblock pr_region_2 -add CLOCKREGION_X2Y8:CLOCKREGION_X3Y8
set_property EXCLUDE_PLACEMENT true [get_pblocks pr_region_2]
set_property CONTAIN_ROUTING false [get_pblocks pr_region_2]
# Fix ranges of partition pins
set_property HD.PARTPIN_RANGE {SLICE_X41Y480:SLICE_X50Y539} \
    [get_pins mpsoc_i/accel_role_2/inst/axi_*] \
    [get_pins mpsoc_i/accel_role_2/inst/shell_to_role_intr] \
    [get_pins mpsoc_i/accel_role_2/inst/role_uart_*]

create_pblock pr_region_1
resize_pblock pr_region_1 -add CLOCKREGION_X2Y7:CLOCKREGION_X3Y7
set_property EXCLUDE_PLACEMENT true [get_pblocks pr_region_1]
set_property CONTAIN_ROUTING false [get_pblocks pr_region_1]
# Fix ranges of partition pins
set_property HD.PARTPIN_RANGE {SLICE_X41Y420:SLICE_X50Y479} \
    [get_pins mpsoc_i/accel_role_1/inst/axi_*] \
    [get_pins mpsoc_i/accel_role_1/inst/shell_to_role_intr] \
    [get_pins mpsoc_i/accel_role_1/inst/role_uart_*]

create_pblock pr_region_0
resize_pblock pr_region_0 -add CLOCKREGION_X2Y6:CLOCKREGION_X3Y6
set_property EXCLUDE_PLACEMENT true [get_pblocks pr_region_0]
set_property CONTAIN_ROUTING false [get_pblocks pr_region_0]
# Fix ranges of partition pins
set_property HD.PARTPIN_RANGE {SLICE_X41Y360:SLICE_X50Y419} \
    [get_pins mpsoc_i/accel_role_0/inst/axi_*] \
    [get_pins mpsoc_i/accel_role_0/inst/shell_to_role_intr] \
    [get_pins mpsoc_i/accel_role_0/inst/role_uart_*]

add_cells_to_pblock pr_region_0 \
    [get_cells [list mpsoc_i/accel_role_0/inst]] -clear_locs

add_cells_to_pblock pr_region_1 \
    [get_cells [list mpsoc_i/accel_role_1/inst]] -clear_locs

add_cells_to_pblock pr_region_2 \
    [get_cells [list mpsoc_i/accel_role_2/inst]] -clear_locs

add_cells_to_pblock pr_region_3 \
    [get_cells [list mpsoc_i/accel_role_3/inst]] -clear_locs

add_cells_to_pblock pr_region_4 \
    [get_cells [list mpsoc_i/accel_role_4/inst]] -clear_locs

### PBlock of PL DDR4 in SHELL
### CONTAINS front parts of clock region X2Y0-X2Y2 plus a DSP48 column
### including pl_sys_clk_rst
#create_pblock pb_shell_ddr
#resize_pblock pb_shell_ddr -add {SLICE_X41Y0:SLICE_X65Y179 \
#    RAMB18_X4Y0:RAMB18_X4Y71 \
#    RAMB36_X4Y0:RAMB36_X4Y35 \
#    DSP48E2_X6Y0:DSP48E2_X6Y71 \
#    BUFGCE_X0Y0:BUFGCE_X0Y71 \
#    HPIOBDIFFINBUF_X0Y0:HPIOBDIFFINBUF_X0Y71 \
#    MMCM_X0Y0:MMCM_X0Y2 \
#    PLL_X0Y0:PLL_X0Y5 \
#    RIU_OR_X0Y0:RIU_OR_X0Y11 \
#    BITSLICE_CONTROL_X0Y0:BITSLICE_CONTROL_X0Y23 \
#    BITSLICE_RX_TX_X0Y0:BITSLICE_RX_TX_X0Y155 \
#    BITSLICE_TX_X0Y0:BITSLICE_TX_X0Y23 \
#    IOB_X0Y0:IOB_X0Y155}
#add_cells_to_pblock pb_shell_ddr [get_cells [list \
#    mpsoc_i/pl_reset_gen \
#    mpsoc_i/ddr4_mig \
#    mpsoc_i/ddr4_mig_sys_clk_ibuf \
#    mpsoc_i/ddr4_mig_sys_clk_bufg \
#    mpsoc_i/ddr4_mig_sync_reset]] -clear_locs
#
### PBlock of PL PCIe RP #1 in SHELL
### CONTAINS clock region X3Y5 and part of SLICEs and RAM36 in clock region X2Y5
### PCIe core is in clock region X3Y4
#create_pblock pb_shell_pcie_rp1
#resize_pblock pb_shell_pcie_rp1 -add \
#   {SLICE_X70Y300:SLICE_X104Y359 \
#    RAMB18_X5Y120:RAMB18_X7Y143 \
#    RAMB36_X5Y60:RAMB36_X7Y71 \
#    PCIE40E4_X1Y2:PCIE40E4_X1Y2 \
#    BUFG_GT_X1Y120:BUFG_GT_X1Y143 \
#    GTHE4_COMMON_X0Y5:GTHE4_COMMON_X0Y5 \
#    GTHE4_CHANNEL_X0Y20:GTHE4_CHANNEL_X0Y23}
#add_cells_to_pblock pb_shell_pcie_rp1 [get_cells [list \
#    mpsoc_i/xdma_rp_1 \
#    mpsoc_i/pcie_rc_ref_clk_buf_1 \
#    mpsoc_i/pcie_rp_1_sync_reset \
#    mpsoc_i/xlconcat_rp_1_mmio_ar \
#    mpsoc_i/xlconcat_rp_1_mmio_aw]] -clear_locs
#
### PBlock of PL PCIe RP #0 in SHELL
### CONTAINS clock region X3Y4 and part of SLICEs and RAM36 in clock region X2Y4
### PCIe core is in clock region X2Y4
#create_pblock pb_shell_pcie_rp0
#resize_pblock pb_shell_pcie_rp0 -add \
#   {SLICE_X70Y240:SLICE_X104Y299 \
#    RAMB18_X5Y96:RAMB18_X7Y119 \
#    RAMB36_X5Y48:RAMB36_X7Y59 \
#    PCIE40E4_X1Y1:PCIE40E4_X1Y1 \
#    BUFG_GT_X1Y96:BUFG_GT_X1Y119 \
#    GTHE4_COMMON_X0Y4:GTHE4_COMMON_X0Y4 \
#    GTHE4_CHANNEL_X0Y16:GTHE4_CHANNEL_X0Y19}
#add_cells_to_pblock pb_shell_pcie_rp0 [get_cells [list \
#    mpsoc_i/xdma_rp_0 \
#    mpsoc_i/pcie_rc_ref_clk_buf_0 \
#    mpsoc_i/pcie_rp_0_sync_reset \
#    mpsoc_i/pcie_rc_dcm_locked_gen]] -clear_locs
#
### PBlock of PCIe BAR IC in SHELL
### locates beside PCIe RP #0 and PCIe RP #1 in clock region X2Y5 and X2Y4
#create_pblock pb_shell_pcie_bar
#resize_pblock pb_shell_pcie_bar -add {SLICE_X53Y240:SLICE_X60Y359}
#add_cells_to_pblock pb_shell_pcie_bar [get_cells [list \
#    mpsoc_i/axi_ic_pcie_rc_bar]] -clear_locs
#
### PBlock of PCIe DMA IC in SHELL
### locates beside PCIe RP #0 and PCIe RP #1 in clock region X2Y5 and X2Y4
#create_pblock pb_shell_pcie_dma
#resize_pblock pb_shell_pcie_dma -add {SLICE_X41Y240:SLICE_X50Y359 \
#    RAMB18_X4Y96:RAMB18_X4Y143 \
#    RAMB36_X4Y48:RAMB36_X4Y71}
#add_cells_to_pblock pb_shell_pcie_dma [get_cells [list \
#    mpsoc_i/axi_ic_pcie_rc_dma \
#    mpsoc_i/pcie_rc_sync_reset]] -clear_locs
#
### PBlock of AXI IC related to Zynq MPSoC
#create_pblock pb_shell_zynqmp
#resize_pblock pb_shell_zynqmp -add CLOCKREGION_X1Y0:CLOCKREGION_X1Y2
#set_property CONTAIN_ROUTING true [get_pblocks pb_shell_zynqmp]
#add_cells_to_pblock pb_shell_zynqmp [get_cells [list \
#    mpsoc_i/axi_ic_zynq_s_hp \
#    mpsoc_i/pl_clk_0_sync_reset \
#    mpsoc_i/pl_clk_2_sync_reset \
#    mpsoc_i/concat_intr]] -clear_locs
#
### PBlock of AXI ICs of Zynq MPSoC M_HPM_LPD interfaces
#create_pblock pb_shell_hpm_ic
#resize_pblock pb_shell_hpm_ic -add {SLICE_X66Y0:SLICE_X76Y179}
#set_property CONTAIN_ROUTING true [get_pblocks pb_shell_hpm_ic]
#add_cells_to_pblock pb_shell_hpm_ic [get_cells [list \
#    mpsoc_i/axi_ic_zynq_m_hpm ]] -clear_locs
#
### PBlock of PR decouplers and memory/MMIO AXI ICs for each ROLE in SHELL
#create_pblock pb_shell_to_role
#resize_pblock pb_shell_to_role -add CLOCKREGION_X0Y4:CLOCKREGION_X1Y10
#set_property CONTAIN_ROUTING true [get_pblocks pb_shell_to_role]
#add_cells_to_pblock pb_shell_to_role [get_cells [list \
#    mpsoc_i/axi_ic_role_to_mem \
#    mpsoc_i/axi_ic_role_to_shell \
#    mpsoc_i/uart_shell_* \
#    mpsoc_i/pr_decoupler_* \
#    mpsoc_i/axi_ic_shell_mmio \
#    mpsoc_i/axi_ic_shell_to_role_0 \
#    mpsoc_i/axi_ic_shell_to_role \
#    mpsoc_i/axi_bridge_role_mmio \
#    mpsoc_i/dfx_axi_shell_to_role_* \
#    mpsoc_i/dfx_axi_role_to_shell_* \
#    mpsoc_i/dfx_axi_role_to_mem_* \
#    mpsoc_i/axi_fw_role_to_mem_* \
#    mpsoc_i/shell_uart_concat_intr \
#    mpsoc_i/axi_uart_intc \
#    mpsoc_i/concat_intr_role_0]] -clear_locs
#
### PBlock of AXI bridges between SHELL components 
#create_pblock pb_shell_axi_bridge
#resize_pblock pb_shell_axi_bridge -add CLOCKREGION_X0Y3:CLOCKREGION_X1Y3
#resize_pblock pb_shell_axi_bridge -add {SLICE_X41Y180:SLICE_X104Y209 \
#    RAMB18_X4Y72:RAMB18_X7Y83 \
#    RAMB36_X4Y36:RAMB36_X7Y41}
#resize_pblock pb_shell_axi_bridge -add CLOCKREGION_X3Y2:CLOCKREGION_X3Y0
#set_property CONTAIN_ROUTING true [get_pblocks pb_shell_axi_bridge]
#add_cells_to_pblock pb_shell_axi_bridge [get_cells [list \
#    mpsoc_i/axi_bridge_data_plane \
#    mpsoc_i/axi_bridge_control_plane \
#    mpsoc_i/axi_bridge_shell_to_role_if \
#    mpsoc_i/axi_bridge_pcie_rc_bar_if]] -clear_locs
#
