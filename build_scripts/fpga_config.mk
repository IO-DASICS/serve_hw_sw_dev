# Specification of Board, Chipset and Project
FPGA_BD ?= nf
FPGA_PRJ ?= mpsoc

# parsing target design
ifneq ($(FPGA_PRJ),shell)
TARGET_LOC := $(shell echo $(FPGA_PRJ) | awk -F ":" '{print $$1}')
TARGET_PRJ := $(shell echo $(FPGA_PRJ) | awk -F ":" '{print $$2}')
else
TARGET_LOC := 
TARGET_PRJ := shell
endif

TARGET_DESIGN := $(shell echo $(FPGA_VAL) | awk '{print $$1}')

FPGA_TARGET := $(TARGET_PRJ)_$(TARGET_DESIGN)_$(FPGA_BD)

# Potential list of boards using Zynq
ARMv7_BOARDS := pynq serve_d

ifneq ($(findstring $(FPGA_BD),$(ARMv7_BOARDS)),)
FPGA_ARCH := zynq
FPGA_PROC := ps7_cortexa9_0
else
FPGA_ARCH := zynqmp
FPGA_PROC := psu_cortexa53_0
endif

ifneq ($(wildcard $(abspath $(TARGET_LOC)/$(TARGET_PRJ)/$(TARGET_PRJ).mk)),)
include $(abspath $(TARGET_LOC)/$(TARGET_PRJ)/$(TARGET_PRJ).mk)
endif
