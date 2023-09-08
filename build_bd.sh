TARGET_BOARD=nf-pcie
SHELL_TYPE="nvme"

AR_BRIDGE_EN=0
R_BRIDGE_EN=0

export AR_BRIDGE_EN
export R_BRIDGE_EN

make -C fpga/shell/nf-pcie/vscode-op && \
make FPGA_PRJ=shell FPGA_BD=$TARGET_BOARD FPGA_ACT=dcp_gen FPGA_VAL="$SHELL_TYPE pcie_ep" vivado_prj && \
make FPGA_PRJ=shell FPGA_BD=$TARGET_BOARD FPGA_ACT=prj_gen FPGA_VAL="$SHELL_TYPE" vivado_prj
# make FPGA_PRJ=shell FPGA_BD=$TARGET_BOARD FPGA_ACT=run_syn FPGA_VAL="$SHELL_TYPE" vivado_prj && \
# make FPGA_PRJ=shell FPGA_BD=$TARGET_BOARD FPGA_ACT=bit_gen FPGA_VAL="$SHELL_TYPE" vivado_prj && \
# make FPGA_PRJ=shell FPGA_BD=$TARGET_BOARD FPGA_VAL="$SHELL_TYPE" WITH_BIT=y IO_CACHE_COHERENCE=y bootbin # boot.bin
