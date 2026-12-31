sop_base=$(RTL_SOP_HOME)
bsub_enable = 1
# memory_home = $(MEMORY_BASE)/$(memory_vendor)
# fci_memory_home = /tongchips_lib/tsmc/cln05/arm/lib/fci
# fcirf_2p_version = r7p0_01eac0
# fcirf_sp_lvt_version = r7p0
# fcirf_sp_svt_version = r6p0
# fcisram_sp_version = r8p0
# xilinx_vivado = $(VIVADO_HOME)

include $(sop_base)/makefile/env.mk
-include $(PROJECT_BUILD)/local_env.mk

# flow_cfg list all variaables for tuning filelist
include $(sop_base)/makefile/flow_cfg.mk
all_flow_cfg ?= signoff
flow_cfg ?= signoff

include $(sop_base)/makefile/mapi.mk
include $(sop_base)/makefile/eda_macro.mk

# Vendor specific (stdcell, FPGA, etc) library and simulation models
include $(sop_base)/vendor/list_*.mk

## Memory Modules
#ifeq ($(naqu_emu),1)
#arm_mem_model_suffix=_emulation
#tsmc_mem_model_dir=/SYN
#tsmc_mem_model_suffix=_syn
#endif
#
#-include $(memory_home)/mem_func.mk
#-include $(memory_home)/mem_wrapper.mk
#-include $(memory_home)/mem_backdoor.mk


# RTL designs
#-include $(addsuffix /list_*.mk,$(subst :, ,$(RTL_SOP_FILELIST_PATH)))
FILELIST_DIRS = $(subst :, ,$(RTL_SOP_FILELIST_PATH))

FILELIST_ALL  = $(foreach dir,$(FILELIST_DIRS),$(wildcard $(dir)/list_*.mk))
FILELIST_L0   = $(foreach dir,$(FILELIST_DIRS),$(wildcard $(dir)/list_l0_*.mk))
FILELIST_L1   = $(foreach dir,$(FILELIST_DIRS),$(wildcard $(dir)/list_l1_*.mk))
FILELIST_L2   = $(foreach dir,$(FILELIST_DIRS),$(wildcard $(dir)/list_l2_*.mk))

FILELIST_BASE = $(filter-out $(FILELIST_L0) $(FILELIST_L1) $(FILELIST_L2),$(FILELIST_ALL))

-include $(FILELIST_BASE)
-include $(FILELIST_L0)
-include $(FILELIST_L1)
-include $(FILELIST_L2)


# EDA flow rules: vlogan_elab, syn, vc_lint, vc_cdc, etc
include $(sop_base)/makefile/mhdl_rule.mk
include $(sop_base)/makefile/eda_rule.mk

-include $(sop_base)/makefile/extra_rules.mk

