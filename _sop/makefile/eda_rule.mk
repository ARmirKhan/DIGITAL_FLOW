ifneq ($(filter syn,$(MAKECMDGOALS)),)
.PHONY : syn
$(eval $(call synthesis,$(module)))
$(if $(etm_syn_flow),$(eval $(call ptshell-rule,$(module))))
endif

ifneq ($(filter dc_elab,$(MAKECMDGOALS)),)
.PHONY : dc_elab
$(eval $(call dc-elab,$(module)))
endif

ifneq ($(filter vg_stat,$(MAKECMDGOALS)),)
.PHONY : vg_stat
$(eval $(call vg-stat,$(module)))
endif

ifneq ($(filter gtech,$(MAKECMDGOALS)),)
.PHONY : gtech
$(eval $(call gtech-synthesis,$(module)))
endif

ifneq ($(filter fm,$(MAKECMDGOALS)),)
.PHONY : fm 
$(eval $(call fm-rule,$(ref),$(ref_type),$(imp),$(imp_type)))
endif

ifneq ($(filter synfm,$(MAKECMDGOALS)),)
.PHONY : fm synfm
synfm : fm
$(foreach m,$(call dedup,								\
                   $(module)								\
                   $(if $(skip_sub),,$(call clo-for-dc-get-all-synsub,$(module)))),	\
          $(eval $(call fm-rule,$m,hrtl,$m,synnl)))
endif

ifneq ($(filter sg_lint,$(MAKECMDGOALS)),)
.PHONY : sg_lint
$(eval $(call sg-lint,$(module)))
endif

ifneq ($(filter sg_cdc,$(MAKECMDGOALS)),)
.PHONY : sg_cdc
$(eval $(call sg-cdc,$(module)))
endif

ifneq ($(filter vc_lp,$(MAKECMDGOALS)),)
.PHONY : vc_lp
$(eval $(call vc-lp,$(module)))
endif

ifneq ($(filter vc_lint vc_lint/clean,$(MAKECMDGOALS)),)
.PHONY : vc_lint vc_lint/clean
$(eval $(call vc-lint,$(module)))
endif

ifneq ($(filter vc_cdc vc_cdc/clean,$(MAKECMDGOALS)),)
.PHONY : vc_cdc vc_cdc/clean
$(eval $(call vc-cdc,$(module)))
endif

ifneq ($(filter vc_rdc vc_rdc/clean,$(MAKECMDGOALS)),)
.PHONY : vc_rdc vc_rdc/clean
$(eval $(call vc-rdc,$(module)))
endif

ifneq ($(filter etools_syn etools_syn/clean,$(MAKECMDGOALS)),)
.PHONY : etools_syn etools_syn/clean
$(eval $(call etools-syn,$(module)))
endif

ifneq ($(filter ptshell,$(MAKECMDGOALS)),)
.PHONY : ptshell
$(foreach m,$(module),$(eval $(call ptshell-rule,$m)))
endif

ifneq ($(filter ptgca,$(MAKECMDGOALS)),)
.PHONY : ptgca
$(foreach m,$(module),$(eval $(call ptgca-rule,$m)))
endif

ifneq ($(filter draw_synblk,$(MAKECMDGOALS)),)
.PHONY : draw_synblk
$(foreach m,$(module),$(eval $(call draw-synblk,$m)))
endif

ifneq ($(filter draw_mod,$(MAKECMDGOALS)),)
.PHONY : draw_mod
$(foreach m,$(module),$(eval $(call draw-mod,$m)))
endif

ifneq ($(filter vericom,$(MAKECMDGOALS)),)
.PHONY : vericom
$(foreach m,$(module),$(eval $(call run-vericom,$m)))
endif

ifneq ($(filter vcs,$(MAKECMDGOALS)),)
.PHONY : vcs
$(foreach m,$(module),$(eval $(call run-vcs-compile,$m)))
endif

ifneq ($(filter vc_fca,$(MAKECMDGOALS)),)
.PHONY : vc_fca
$(foreach m,$(module),$(eval $(call run-vc_fca-compile,$m)))
endif

ifneq ($(filter vlogan vlogan/clean,$(MAKECMDGOALS)),)
.PHONY : vlogan vlogan/clean
$(foreach m,$(module),$(eval $(call run-vlogan,$m)))
endif


ifneq ($(filter vlogan_elab vlogan_elab/clean,$(MAKECMDGOALS)),)
.PHONY : vlogan_elab vlogan_elab/clean
$(foreach m,$(module),$(eval $(call run-vlogan-elab,$m)))
endif

ifneq ($(filter create_dv_filelist,$(MAKECMDGOALS)),)
$(foreach m,$(module),$(eval $(call create-dv-filelist-rule,$m)))
endif

ifneq ($(filter create_fpga_filelist,$(MAKECMDGOALS)),)
$(foreach m,$(module),$(eval $(call create-fpga-filelist-rule,$m)))
endif

ifneq ($(filter create_emu_filelist,$(MAKECMDGOALS)),)
$(foreach m,$(module),$(eval $(call create-emu-filelist-rule,$m)))
endif

ifneq ($(filter create_vcs_filelist,$(MAKECMDGOALS)),)
$(foreach m,$(module),$(eval $(call create-vcs-filelist-rule,$m)))
endif

ifneq ($(filter create_syn_filelist,$(MAKECMDGOALS)),)
.PHONY : create_syn_filelist
$(foreach m,$(module),$(eval $(call create-vcs-filelist-for-syn-rule,$m)))
endif

ifneq ($(filter create_vcs_filelist_for_syn,$(MAKECMDGOALS)),)
.PHONY : create_vcs_filelist_for_syn
$(foreach m,$(module),$(eval $(call create-vcs-filelist-for-syn-rule,$m)))
endif


ifneq ($(filter encrypt_rtl,$(MAKECMDGOALS)),)
.PHONY : encrypt_rtl
$(foreach m,$(module),$(eval $(call encrypt-rtl-with-vcs,$m,$(output_dir))))
endif

ifneq ($(filter synenc_rtl,$(MAKECMDGOALS)),)
.PHONY : synenc_rtl
$(foreach m,$(module),$(eval $(call encrypt-rtl-with-synenc,$m,synenc_$m)))
endif

ifneq ($(filter quartus_syn,$(MAKECMDGOALS)),)
.PHONY : quartus_syn
$(foreach m,$(module),$(eval $(call quartus-syn,$m)))
endif

ifneq ($(filter vivado/%,$(MAKECMDGOALS)),)
$(eval $(call vivado-build,$(module)))
endif


ifneq ($(filter core_export,$(MAKECMDGOALS)),)
.PHONY : core_export
$(eval $(call core-export,$(module),$(core_vendor),$(core_library),$(core_version),$(core_basedir)))
endif

ifneq ($(filter create_tcl_filelist,$(MAKECMDGOALS)),)
$(eval $(call create-tcl-filelist-rule,$(module),$(filelist)))
endif

ifneq ($(filter list_memory,$(MAKECMDGOALS)),)
.PHONY : list_memory
$(eval $(call list-memory,$(module)))
endif

ifneq ($(filter display_memory_hierarchy,$(MAKECMDGOALS)),)
.PHONY : display_memory_hierarchy
$(eval $(call display-memory-hierarchy,$(module)))
endif

ifneq ($(filter run_rsync,$(MAKECMDGOALS)),)
.PHONY : run_rsync
$(eval $(call run-rsync,$(src),$(dst),$(user),$(opt)))
endif


ifneq ($(filter mhdl/%,$(MAKECMDGOALS)),)
$(eval $(call populate-mhdl-rules,$(module)))
endif

ifneq ($(filter lib_to_db,$(MAKECMDGOALS)),)
$(eval $(call lib-to-db,$(liberty_base_dir)))
endif

ifneq ($(filter lib_to_gz,$(MAKECMDGOALS)),)
$(eval $(call lib-to-gz,$(liberty_base_dir)))
endif

ifneq ($(filter sg_check,$(MAKECMDGOALS)),)
.PHONY : sg_check
$(eval $(call sg-check,$(module)))
endif

ifneq ($(filter signoff_release,$(MAKECMDGOALS)),)
.PHONY : signoff_release
$(eval $(call signoff-release,$(module)))
endif
