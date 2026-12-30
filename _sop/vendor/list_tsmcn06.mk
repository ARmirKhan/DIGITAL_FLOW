#tsmcn06_home_pre = /foundry/TSMC6nm/STD_CELL/release
#tsmcn06_home_mid = /0F45001_20210318/TSMCHOME/digital/Front_End
tsmcn06_home_pre = /foundry/TSMC_6nm/std/tsmc
tsmcn06_home_mid = 

power=
ifeq ($(power),)
tsmcn06_sc_pvt  = ssgnp_0p675v_0c_cworst_CCworst_T_ccs
tsmcn06_lvl_pvt = 
tsmcn06_mem_pvt = ssgnp_0p765v_0c_cworst_CCworst_T_ccs
tsmcn06_io_pvt  = 
tsmcn06_iso_pvt = 
tsmcn06_phy_pvt = 
tsmcn06_pmc_pvt =

else
$(error Error:Bad value '$(power)' for power, choose from (min, typical, max))
endif

$(call declare-mod,tsmcn06)
$(call add,fab_process,tsmcn06,TSMCN06)
$(call add,macro,tsmcn06,TSMCN06)
$(call add,lib_name_pattern,tsmcn06,tcbn06.*)
$(call add,hvt_lib_pattern,tsmcn06,.*ulvt.*)
$(call add,svt_lib_pattern,tsmcn06,.*svt.*)
$(call add,lvt_lib_pattern,tsmcn06,.*lvt.*)

#type: base, lvl, mb, pm
#
#vt: svt, lvt, lvtll, ulvt, ulvtll, elvt
#
#cell height: 210, 280
#
#
#
#
$(call declare-mod,TSMCN06_PG)
ifeq ($(with_pg),1)
$(call add,macro,TSMCN06_PG,TSMC_PWR_AWARE)
tsmcn06_pwr = _pwr
endif

tsmcn06_stdcell_lib = 
#use base & h240
all_type = base
all_cell_height = 240l11p57cpd 
all_vt = svt lvt ulvt

$(foreach ch,$(all_cell_height), \
	$(foreach vt,$(all_vt), \
		$(foreach type,$(all_type), \
			$(call declare-mod,tcbn06_bwph$(ch)_$(type)_$(vt)) \
			$(call add,mod,tcbn06_bwph$(ch)_$(type)_$(vt),tsmcn06) \
			$(call add,vfile,tcbn06_bwph$(ch)_$(type)_$(vt),$(tsmcn06_home_pre)/tcbn06_bwph$(ch)_$(type)_$(vt)_110b$(tsmcn06_home_mid)/verilog/tcbn06_bwph$(ch)_$(type)_$(vt)_110a/tcbn06_bwph$(ch)_$(type)_$(vt)$(tsmcn06_pwr).v) \
			$(call add,lklib,tcbn06_bwph$(ch)_$(type)_$(vt),$(tsmcn06_home_pre)/tcbn06_bwph$(ch)_$(type)_$(vt)_110b$(tsmcn06_home_mid)/timing_power_noise/CCS/tcbn06_bwph$(ch)_$(type)_$(vt)_110b/tcbn06_bwph$(ch)_$(type)_$(vt)$(tsmcn06_sc_pvt).db) \
			$(eval tsmc_n06_stdcell_lib += tcbn06_bwph$(ch)_$(type)_$(vt)) \
			$(call add,tech_cell_wrapper_stem,tcbn06_bwph$(ch)_$(type)_$(vt),cell_wrapper_tsmcn06_240) \
		) \
	) \
)

power=
ifeq ($(power),)
tsmcn06_sc_pvt  = ssgnp_0p675v_0c_cworst_CCworst_T_hm_lvf_p_ccs
tsmcn06_lvl_pvt = 
tsmcn06_mem_pvt = 
tsmcn06_io_pvt  = 
tsmcn06_iso_pvt = 
tsmcn06_phy_pvt = 
tsmcn06_pmc_pvt =

else
$(error Error:Bad value '$(power)' for power, choose from (min, typical, max))
endif
tsmcn06_stdcell_lib = 
#use base & h240
all_type = base
all_cell_height = 300l11p64pd
all_vt = svt lvt ulvt

$(foreach ch,$(all_cell_height), \
	$(foreach vt,$(all_vt), \
		$(foreach type,$(all_type), \
			$(call declare-mod,tcbn06_bwph$(ch)_$(type)_$(vt)) \
			$(call add,mod,tcbn06_bwph$(ch)_$(type)_$(vt),tsmcn06) \
			$(call add,vfile,tcbn06_bwph$(ch)_$(type)_$(vt),$(tsmcn06_home_pre)/tcbn06_bwph$(ch)_$(type)_$(vt)_110a$(tsmcn06_home_mid)/verilog/tcbn06_bwph$(ch)_$(type)_$(vt)_110a/tcbn06_bwph$(ch)_$(type)_$(vt)$(tsmcn06_pwr).v) \
			$(call add,lklib,tcbn06_bwph$(ch)_$(type)_$(vt),$(tsmcn06_home_pre)/tcbn06_bwph$(ch)_$(type)_$(vt)_110a$(tsmcn06_home_mid)/LVF/CCS/tcbn06_bwph$(ch)_$(type)_$(vt)_110a/tcbn06_bwph$(ch)_$(type)_$(vt)$(tsmcn06_sc_pvt).db) \
			$(eval tsmc_n06_stdcell_lib += tcbn06_bwph$(ch)_$(type)_$(vt)) \
			$(call add,tech_cell_wrapper_stem,tcbn06_bwph$(ch)_$(type)_$(vt),cell_wrapper_tsmcn06_300) \
		) \
	) \
)

####
#io library
####
#TBD
####

DCSYN_STDCELL_MODS += $(tsmc_n06_stdcell_lib)

.PHONY: mapi/show_stdcell_lib/tsmc_n06
mapi/show_stdcell_lib : mapi/show_stdcell_lib/tsmc_n06
mapi/show_stdcell_lib/tsmc_n06 :
	@echo "----------------------------------------"
	@echo "    TSMC N06 stdcell mods "
	@echo "----------------------------------------"
	@echo $(strip $(tsmc_n06_stdcell_lib)) | sed -r -e 's/ /\n/g' | sort
	@echo "  "
