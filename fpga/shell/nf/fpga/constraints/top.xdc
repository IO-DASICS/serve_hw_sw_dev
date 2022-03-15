#========================================================
# Vivado constraint file
# Based on Vivado 2019.1
# Author: Yisong Chang (changyisong@ict.ac.cn)
# Date: 02/01/2021
#========================================================

# PCIe RP #0 GT reference clock
create_clock -period 10.000 -name pcie_rc_ref_clk_0 -waveform {0.000 5.000} [get_ports pcie_rc_gt_ref_clk_0_clk_p]

set_property PACKAGE_PIN AA10 [get_ports {pcie_rc_gt_ref_clk_0_clk_p[0]}]

# PCIe RP #1 GT reference clock
create_clock -period 10.000 -name pcie_rc_ref_clk_1 -waveform {0.000 5.000} [get_ports pcie_rc_gt_ref_clk_1_clk_p]

set_property PACKAGE_PIN W10 [get_ports {pcie_rc_gt_ref_clk_1_clk_p[0]}]

# PL DDR reference clock
create_clock -period 10.000 -name ddr4_mig_sys_clk -waveform {0.000 5.000} [get_ports ddr4_mig_sys_clk_clk_p]

set_property IOSTANDARD DIFF_SSTL12 [get_ports ddr4_mig_sys_clk_clk_n]
set_property IOSTANDARD DIFF_SSTL12 [get_ports ddr4_mig_sys_clk_clk_p]

set_property PACKAGE_PIN AV21 [get_ports ddr4_mig_sys_clk_clk_n]
set_property PACKAGE_PIN AU21 [get_ports ddr4_mig_sys_clk_clk_p]

set_property CLOCK_DEDICATED_ROUTE BACKBONE [get_pins -hier -filter {NAME =~ */u_ddr4_infrastructure/gen_mmcme4.u_mmcme_adv_inst/CLKIN1}]

# PCIe RC GT physical location
set_property LOC GTHE4_CHANNEL_X0Y16 [get_cells -hierarchical -filter {NAME =~ *gen_channel_container[4].*gen_gthe4_channel_inst[3].GTHE4_CHANNEL_PRIM_INST}]
set_property LOC GTHE4_CHANNEL_X0Y17 [get_cells -hierarchical -filter {NAME =~ *gen_channel_container[4].*gen_gthe4_channel_inst[2].GTHE4_CHANNEL_PRIM_INST}]
set_property LOC GTHE4_CHANNEL_X0Y18 [get_cells -hierarchical -filter {NAME =~ *gen_channel_container[4].*gen_gthe4_channel_inst[1].GTHE4_CHANNEL_PRIM_INST}]
set_property LOC GTHE4_CHANNEL_X0Y19 [get_cells -hierarchical -filter {NAME =~ *gen_channel_container[4].*gen_gthe4_channel_inst[0].GTHE4_CHANNEL_PRIM_INST}]
set_property LOC GTHE4_CHANNEL_X0Y20 [get_cells -hierarchical -filter {NAME =~ *gen_channel_container[5].*gen_gthe4_channel_inst[3].GTHE4_CHANNEL_PRIM_INST}]
set_property LOC GTHE4_CHANNEL_X0Y21 [get_cells -hierarchical -filter {NAME =~ *gen_channel_container[5].*gen_gthe4_channel_inst[2].GTHE4_CHANNEL_PRIM_INST}]
set_property LOC GTHE4_CHANNEL_X0Y22 [get_cells -hierarchical -filter {NAME =~ *gen_channel_container[5].*gen_gthe4_channel_inst[1].GTHE4_CHANNEL_PRIM_INST}]
set_property LOC GTHE4_CHANNEL_X0Y23 [get_cells -hierarchical -filter {NAME =~ *gen_channel_container[5].*gen_gthe4_channel_inst[0].GTHE4_CHANNEL_PRIM_INST}]

# PCIe RP #0 perstn physical location
set_property PACKAGE_PIN D17 [get_ports pcie_rc_perstn_0]
set_property IOSTANDARD LVCMOS18 [get_ports pcie_rc_perstn_0]

# PCIe RP #1 perstn physical location
set_property PACKAGE_PIN E17 [get_ports pcie_rc_perstn_1]
set_property IOSTANDARD LVCMOS18 [get_ports pcie_rc_perstn_1]

# PL DDR4 calibration done LED
#set_property PACKAGE_PIN B11 [get_ports ddr4_mig_calib_done]
#set_property IOSTANDARD LVCMOS33 [get_ports ddr4_mig_calib_done]

# Timing exceptions
## ZynqMP PL CLK0 (125MHz, ARM MMIO clock) vs. PCIe RP0 user clk
set_clock_groups -name async_pl_clk0_pcie_rp0_user -asynchronous \
    -group [get_clocks clk_pl_0] \
    -group [get_clocks -filter {NAME =~ *gen_channel_container[4].*TXOUTCLK}]

## ZynqMP PL CLK0 (125MHz, ARM MMIO clock) vs. PCIe RP1 user clk
set_clock_groups -name async_pl_clk0_pcie_rp1_user -asynchronous \
    -group [get_clocks clk_pl_0] \
    -group [get_clocks -filter {NAME =~ *gen_channel_container[5].*TXOUTCLK}]

## ZynqMP PL CLK1 (250MHz, ARM PCIe clock) vs. PCIe RP0 user clk
set_clock_groups -name async_pl_clk1_pcie_rp0_user -asynchronous \
    -group [get_clocks clk_pl_1] \
    -group [get_clocks -filter {NAME =~ *gen_channel_container[4].*TXOUTCLK}]

## ZynqMP PL CLK1 (250MHz, ARM PCIe clock) vs. PCIe RP1 user clk
set_clock_groups -name async_pl_clk1_pcie_rp1_user -asynchronous \
    -group [get_clocks clk_pl_1] \
    -group [get_clocks -filter {NAME =~ *gen_channel_container[5].*TXOUTCLK}]

## ZynqMP DDR4 MIG ui_clk vs. PL CLK2 (100MHz, ROLE source clock)  
set_clock_groups -name async_ui_clk_pl_clk2 -asynchronous \
		-group [get_clocks mmcm_clkout0] \
		-group [get_clocks clk_pl_2]

## ZynqMP DDR4 MIG ui_clk vs. PL CLK1 (250MHz, HP port)  
set_clock_groups -name async_ui_clk_pl_clk1 -asynchronous \
		-group [get_clocks mmcm_clkout0] \
		-group [get_clocks clk_pl_1]

## ZynqMP PL CLK0 vs. PL CLK2  
set_clock_groups -name async_pl_clk0_pl_clk2 -asynchronous \
		-group [get_clocks clk_pl_0] \
		-group [get_clocks clk_pl_2]

## ZynqMP PL CLK1 vs. PL CLK2  
set_clock_groups -name async_pl_clk1_pl_clk2 -asynchronous \
		-group [get_clocks clk_pl_1] \
		-group [get_clocks clk_pl_2]
