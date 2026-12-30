core_version += 50p
core_basedir = $(PROJECT_HOME)/design/filelist

all_flow_cfg += asic_syn
all_flow_cfg += asic_dv
all_flow_cfg += fpga
all_flow_cfg += emu

stdcell_use_lib ?= 1
comcell_for_fpga ?= 0
comcell_for_emu ?= 0
sram_for_fpga ?= 0
sram_for_emu ?= 0

ifeq ($(flow_cfg),asic_syn)
stdcell_use_lib = 1
endif

ifeq ($(flow_cfg),asic_dv)
stdcell_use_lib = 0
endif

ifeq ($(flow_cfg),fpga)
stdcell_use_lib = 0
comcell_for_fpga = 1
sram_for_fpga = 1
endif

ifeq ($(flow_cfg),emu)
stdcell_use_lib = 0
comcell_for_emu = 1
sram_for_emu = 1
endif
