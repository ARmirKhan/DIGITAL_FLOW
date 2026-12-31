################################################################################
# Samsung Foundry SF4 / LN04LPP
################################################################################

samsf4_std_home = /foundry/Samsung_4nm/LN04LPP/IPFE/STD


################################################################################
# Process
################################################################################

$(call declare-mod,samsf4)
$(call add,fab_process,samsf4,SAMSUNG_SF4)
$(call add,macro,samsf4,SAMSUNG_SF4)
$(call add,lib_name_pattern,samsf4,ln04lpp_sc_.*)

################################################################################
# PVT
################################################################################

samsf4_sc_pvt_flk         = sspg_nominal_max_0p6750v_m40c
samsf4_sc_pvt_mbslk       = sspg_nominal_max_0p6750v_m40c
samsf4_sc_pvt_pbk         = sspg_nominal_max_0p6750v_m40c
samsf4_sc_pvt_pmk         = sspg_nominal_max_0p6750v_m40c
samsf4_sc_pvt_drlk        = sspg_nominal_max_0p6750v_m40c
samsf4_sc_pvt_elk         = sspg_nominal_max_0p6750v_m40c
samsf4_sc_pvt_jitterdecap = sspg_nominal_max_0p6750v_m40c
samsf4_sc_pvt_cdk         = sspg_sigrcmaxdperplus_max_0p6750v_m40c

################################################################################
# Vt Pattern
#
# NOTE:
# Current framework already supports rvt_lib_pattern, lvt_lib_pattern,
# slvt_lib_pattern and ulvt_lib_pattern.
#
################################################################################

#$(call add,hvt_lib_pattern,samsf4,.*_hvt_.*)
$(call add,rvt_lib_pattern,samsf4,.*_rvt_.*)
$(call add,lvt_lib_pattern,samsf4,.*_lvt_.*)
$(call add,slvt_lib_pattern,samsf4,.*_slvt_.*)
$(call add,ulvt_lib_pattern,samsf4,.*_ulvt_.*)


################################################################################
# Architecture
################################################################################

samsf4_all_arch = s6p25t s7p94t
samsf4_arch_dir_s6p25t = S6P25T
samsf4_arch_dir_s7p94t = S7P94T
samsf4_cpp_s6p25t = c54
samsf4_cpp_s7p94t = c60
samsf4_cell_height_s6p25t = 200
samsf4_cell_height_s7p94t = 254


################################################################################
# Power-aware Verilog Model
#
# with_pg = 0:
#     xxx.v
#
# with_pg = 1:
#     xxx_pwr_aware.v
################################################################################

with_pg ?= 0
ifeq ($(with_pg),0)
samsf4_pwr =
else ifeq ($(with_pg),1)
samsf4_pwr = _pwr_aware
else
$(error Bad value '$(with_pg)' for with_pg, choose from 0 or 1)
endif


################################################################################
# Library Type
#
# Logical type name is used internally in this Makefile.
# lib_token is the actual Samsung library naming field.
################################################################################

samsf4_all_type = \
    cdk \
    drlk \
    elk \
    flk \
    jitterdecap \
    mbslk \
    pbk \
    pmk

samsf4_logic_type = \
    flk \
    mbslk \
    pbk

samsf4_lowpower_type = \
    pmk \
    drlk

samsf4_special_type = \
    cdk \
    elk \
    jitterdecap

################################################################################
# Samsung Library Token
################################################################################

samsf4_lib_token_flk         = flk
samsf4_lib_token_mbslk       = mbslk
samsf4_lib_token_pbk         = pbk
samsf4_lib_token_pmk         = pmk
samsf4_lib_token_drlk        = drlk
samsf4_lib_token_elk         = elk
samsf4_lib_token_jitterdecap = jitterdecap
samsf4_lib_token_cdk         = cdk12m3mx2fx7dx

################################################################################
# Legal Vt by Library
#
# Samsung LN04LPP Library Naming Convention
################################################################################

samsf4_cdk_vt         = lvt slvt
samsf4_drlk_vt        = rvt lvtrvt slvtrvt
samsf4_elk_vt         = rvt lvt slvt
samsf4_flk_vt         = rvt lvt slvt ulvt
samsf4_mbslk_vt       = rvt lvt slvt
samsf4_pbk_vt         = rvt lvt slvt
samsf4_pmk_vt         = rvt lvt slvt
samsf4_jitterdecap_vt = lvt slvt

################################################################################
# CPP + Gate Length Suffix
#
# IMPORTANT:
#
# Do not globally assume that every Samsung library uses:
#
#     CPP + L04
#     CPP + L06
#
# Samsung defines different legal suffixes for some library families.
#
# Normal libraries:
#
#     S6P25T : C54L04 / C54L06
#     S7P94T : C60L04 / C60L06
#
# DRLK:
#
#     C54L04L06 / C60L04L06
#
# JITTERDECAP:
#
#     C54L04L06 + C54L06
#     C60L04L06 + C60L06
#
# S6P25T special-library suffixes should finally be checked against the
# installed S6P25T MODEL directory.
################################################################################


#------------------------------------------------------------------------------
# S6P25T
#------------------------------------------------------------------------------

samsf4_suffix_s6p25t_flk         = c54l04 c54l06
samsf4_suffix_s6p25t_mbslk       = c54l04 c54l06
samsf4_suffix_s6p25t_pbk         = c54l04 c54l06
samsf4_suffix_s6p25t_pmk         = c54l04 c54l06
samsf4_suffix_s6p25t_drlk        = c54l04l06
samsf4_suffix_s6p25t_elk         = c54l04 c54l06
samsf4_suffix_s6p25t_jitterdecap = c54l04l06 c54l06
samsf4_suffix_s6p25t_cdk         = c54l04 c54l06

#------------------------------------------------------------------------------
# S7P94T
#------------------------------------------------------------------------------

samsf4_suffix_s7p94t_flk         = c60l04 c60l06
samsf4_suffix_s7p94t_mbslk       = c60l04 c60l06
samsf4_suffix_s7p94t_pbk         = c60l04 c60l06
samsf4_suffix_s7p94t_pmk         = c60l04 c60l06
samsf4_suffix_s7p94t_drlk        = c60l04l06
samsf4_suffix_s7p94t_elk         = c60l04 c60l06
samsf4_suffix_s7p94t_jitterdecap = c60l04l06 c60l06
samsf4_suffix_s7p94t_cdk         = c60l04 c60l06

################################################################################
# Liberty Filename Extension
# *.lib/db_ccs_tn_lvf means liberty file with
# nldm + ccs + lvf(delay/transition/hold/setup)
################################################################################

liberty_suffix = ccs_tn_lvf

################################################################################
# Library Lists
################################################################################

samsf4_flk_lib         =
samsf4_mbslk_lib       =
samsf4_pbk_lib         =
samsf4_pmk_lib         =
samsf4_drlk_lib        =
samsf4_elk_lib         =
samsf4_jitterdecap_lib =
samsf4_cdk_lib         =

################################################################################
# Optional File Check
#
# 0 : no check
# 1 : warn when generated MODEL file does not exist
################################################################################

samsf4_check_model ?= 1

################################################################################
# Register One Library
#
# Arguments:
#
#   $(1) : type
#   $(2) : architecture
#   $(3) : Vt
#   $(4) : CPP/Lg suffix
#
# Example:
#
#   $(call samsf4_lib_register,flk,s6p25t,ulvt,c54l04)
#
# Generates:
#
#   ln04lpp_sc_s6p25t_flk_ulvt_c54l04
#
# and automatically:
#
#   1. declare-mod
#   2. add mod
#   3. add Verilog model
#   4. append to samsf4_flk_lib
################################################################################

define samsf4_lib_register
$(eval _type     := $(1))
$(eval _arch     := $(2))
$(eval _vt       := $(3))
$(eval _suffix   := $(4))

$(eval _token    := $(samsf4_lib_token_$(_type)))
$(eval _arch_dir := $(samsf4_arch_dir_$(_arch)))
$(eval _lib	 := ln04lpp_sc_$(_arch)_$(_token)_$(_vt)_$(_suffix))
$(eval _vfile	 := $(samsf4_std_home)/$(_arch_dir)/MODEL/$(_token)/$(_lib)$(samsf4_pwr).v)
$(eval _dbfile	 := $(samsf4_std_home)/$(_arch_dir)/LIBERTY/$(_token)/$(_lib)_$(samsf4_sc_pvt_$(_type)).db_$(liberty_suffix))

$(if $(filter 1,$(samsf4_check_model)),\
    $(if $(wildcard $(_vfile)),,\
        $(warning Samsung SF4 MODEL does not exist: $(_vfile))))

$(if $(filter 1,$(samsf4_check_model)),\
    $(if $(wildcard $(_dbfile)),,\
        $(warning Samsung SF4 LIBERTY does not exist: $(_dbfile))))

$(call declare-mod,$(_lib))
$(call add,mod,$(_lib),samsf4)
$(call add,vfile,$(_lib),$(_vfile))
$(call add,lklib,$(_lib),$(_dbfile))
$(eval samsf4_$(_type)_lib += $(_lib))
$(call add,tech_cell_wrapper_stem,$(_lib),cell_wrapper_samsf4_$(_arch))
endef

################################################################################
# Generate All Samsung SF4 Libraries
#
# This single line replaces all previous individual FLK/MBSLK/PBK/... foreach
# blocks.
################################################################################

$(foreach type,$(samsf4_all_type),\
  $(foreach arch,$(samsf4_all_arch),\
    $(foreach vt,$(samsf4_$(type)_vt),\
      $(foreach suffix,$(samsf4_suffix_$(arch)_$(type)),\
        $(eval $(call samsf4_lib_register,\
          $(type),\
          $(arch),\
          $(vt),\
          $(suffix)))\
      )\
    )\
  )\
)

################################################################################
# Build Group Library Lists Automatically
################################################################################

samsf4_logic_lib = \
    $(foreach type,$(samsf4_logic_type),$(samsf4_$(type)_lib))

samsf4_lowpower_lib = \
    $(foreach type,$(samsf4_lowpower_type),$(samsf4_$(type)_lib))

samsf4_special_lib = \
    $(foreach type,$(samsf4_special_type),$(samsf4_$(type)_lib))

################################################################################
# All Library List
################################################################################

samsf4_all_lib = \
    $(foreach type,$(samsf4_all_type),$(samsf4_$(type)_lib))

################################################################################
# DC Synthesis
#
# Normal synthesis:
#
#   FLK
#   MBSLK
#   PBK
#
# PMK / DRLK should normally be introduced by low-power / UPF flow.
################################################################################

#$(foreach type,$(samsf4_all_type),\
#       $(eval DCSYN_STDCELL_MODS += $(samsf4_$(type)_lib)) \
#)
DCSYN_STDCELL_MODS += $(samsf4_logic_lib)

################################################################################
# Optional Full Library Groups
################################################################################

SAMSUNG_SF4_LOGIC_MODS    += $(samsf4_logic_lib)
SAMSUNG_SF4_LOWPOWER_MODS += $(samsf4_lowpower_lib)
SAMSUNG_SF4_SPECIAL_MODS  += $(samsf4_special_lib)
SAMSUNG_SF4_ALL_MODS      += $(samsf4_all_lib)

################################################################################
# Physical-only Library
#
# FLKP / PMKP
#
# These should preferably be handled by the P&R configuration because they
# normally do not need functional Verilog models for ordinary DC synthesis.
################################################################################

samsf4_physical_type = flkp pmkp
samsf4_flkp_vt = rvt lvt slvt ulvt
samsf4_pmkp_vt = rvt lvt slvt

# Do not add them through samsf4_add_one_lib unless corresponding MODEL files
# actually exist and are required by the flow.

################################################################################
# Show One Library Type
#
# Automatically creates:
#
#   mapi/show_stdcell_lib/samsf4/flk
#   mapi/show_stdcell_lib/samsf4/mbslk
#   mapi/show_stdcell_lib/samsf4/pbk
#   ...
################################################################################

define samsf4_make_show_target

.PHONY: mapi/show_stdcell_lib/samsf4/$(1)

mapi/show_stdcell_lib/samsf4/$(1):
	@echo "================================================================"
	@echo " Samsung SF4 / LN04LPP - $(1)"
	@echo "================================================================"
	@echo $$(strip $$(samsf4_$(1)_lib)) | sed -r -e 's/ /\n/g' | sort
	@echo ""

endef


################################################################################
# Generate Show Targets
################################################################################

$(foreach type,$(samsf4_all_type),\
  $(eval $(call samsf4_make_show_target,$(type)))\
)


################################################################################
# Show All
################################################################################

.PHONY: mapi/show_stdcell_lib/samsf4

mapi/show_stdcell_lib: mapi/show_stdcell_lib/samsf4


mapi/show_stdcell_lib/samsf4:
	@echo "================================================================"
	@echo " Samsung SF4 / LN04LPP Standard Cell Libraries"
	@echo "================================================================"
	@echo "Architecture : $(samsf4_all_arch)"
	@echo "with_pg      : $(with_pg)"
	@echo ""
	@$(foreach type,$(samsf4_all_type),\
	    echo "[$(type)]"; \
	    echo "$(strip $(samsf4_$(type)_lib))" | sed -r -e 's/ /\n/g' | sort; \
	    echo ""; \
	)
	@echo "================================================================"


################################################################################
# Show / Check MODEL Paths
################################################################################

.PHONY: mapi/show_stdcell_path/samsf4

mapi/show_stdcell_path/samsf4:
	@echo "================================================================"
	@echo " Samsung SF4 / LN04LPP MODEL Paths"
	@echo "================================================================"
	@$(foreach type,$(samsf4_all_type),\
	    $(foreach arch,$(samsf4_all_arch),\
	      $(foreach vt,$(samsf4_$(type)_vt),\
	        $(foreach suffix,$(samsf4_suffix_$(arch)_$(type)),\
	          path="$(samsf4_std_home)/$(samsf4_arch_dir_$(arch))/MODEL/$(samsf4_lib_token_$(type))/ln04lpp_sc_$(arch)_$(samsf4_lib_token_$(type))_$(vt)_$(suffix)$(samsf4_pwr).v"; \
	          echo "$$path"; \
	          if [ ! -e "$$path" ]; then \
	            echo "ERROR: file does not exist: $$path"; \
	            exit 1; \
	          fi; \
	        )\
	      )\
	    )\
	)
	@echo "================================================================"
	@echo " All Samsung SF4 MODEL paths exist."
	@echo "================================================================"
