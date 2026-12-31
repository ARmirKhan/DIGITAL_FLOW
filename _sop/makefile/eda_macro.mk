$(call assert-mapi-version,2)

types += mod

types += module_name design_name

types += macro # RTL macro, that will be used in synthesis, TB macro should in vcsopt
types += rtl # RTL files
types += sim # simulation model source
types += secip # encrypted IP source code
types += phdr  # positional header files, they will be placed before RTL files
types += pphdr # post positional header files, e.g., undef.vh, they will be placed after RTL files
types += ihdr  # included header files, they will not be in RTL file list,
               # but will be in dependency list for triggering re-compile
types += idir  # include directory list, will be formatted according to tools' syntax
types += sdc   # constraint
types += tcl_sdc   # Tcl format constraint
types += hier_sdc   # Hierarchical SDC format constraint
types += flat_sdc   # Flattern SDC format constraint
types += upf	# original upf
types += prime_upf	# prime upf written by DC
types += ydir  # -y directory list, will be formatted with -y 
types += vfile # -v file list

types += cell_wrapper # boolean value, non-nil mean the module uses cell_wrapper

types += stub
types += sopflow_callback

types += mhdl_mb_path
types += mhdl_ib_path
types += mhdl_output
types += mhdl_format
types += mhdl_opt
types += mhdl_global_opt	
types += mhdl_incdir
types += mhdl_depend

types += synblk prblk lintblk cdcblk etmblk
types += istop isencrypted ismemory ismemorywrap
types += isstdcell
types += subblk_wrap vivado_synblk synplify_edfblk
types += dcmaxcore

# path for saving core_file
# All contents are relative from core_path
types += core_path 

# vendor:lib:module:version
types += core_name 

# filename without path
types += core_file

types += fab_process
types += tech_file
types += map_file
types += tluplus_max_file

types += dcsyn_stdcell_mod

types += liberty
types += lklib # db format
types += tglib # db format
types += prlib # db format
types += mkway
types += symblib # 
types += mem_name_pattern
types += lib_name_pattern
types += hvt_lib_pattern
types += rvt_lib_pattern
types += lvt_lib_pattern
types += slvt_lib_pattern
types += ulvt_lib_pattern

types += use_dw_lib

types += hvt_ratio
types += rvt_ratio
types += lvt_ratio
types += slvt_ratio
types += ulvt_ratio

types += libcell_pattern
types += dt_cell_pattern
types += so_cell_pattern
types += dt_pin_pattern
types += dt_net_pattern

types += operation_condition
types += critical_range

types += sgdc seedsgdc sdc2sgdc comsgdc common_sgdc
types += lp_check_stage
types += lp_check_point			
types += common_lp_waiver lp_waiver lp_merged_waiver
types += common_lint_waiver lint_waiver
types += common_cdc_waiver cdc_waiver flat_cdc_waiver
types += common_rdc_waiver rdc_waiver flat_rdc_waiver
types += lint_core_num
types += lint_setting
types += vcst_sdc
types += flat_vcst_sdc

types += vloganopt	   # extra vlogan compilation option required by the design
types += vcsopt		   # extra vcs compilation option required by the design
types += simvopt	   # extra simv options required by the design

# vcs compile options that ONLY take effect at core.vcs_opt
types += dvsim_vcsopt
types += synopsys_sim_setup

types += write_vg_before_link
types += ude_check_floating_input
types += ude_check_floating_output
types += ude_compile_style
types += force_mux_mapping
types += force_mux_infer
types += multibit
types += paramvalue
types += usesynccell
types += array_mux_percentage
types += dc_keep_hierarchy
types += synvg synddc fm_synvg fm_synddc
types += prvg fm_prvg
types += svf ddc mapped_vg
types += dc_script_after_link
types += dc_script_pre_compile
types += skip_timing_group_rpt

types += etm

types += extsynblk
types += extsynddc
types += extsynvg
types += ext_read_style

types += snps_ts12_hp_run # will tune dont_touch list to achieve higher Freq
types += snps_ts12_esh_ratio # limit the SNPS TS12 ESH (12T) cell usage

types += stdcell # stdcell lib mod name, will be used by DC synthesis
types += channel_height
types += tech_cell_wrapper # concrete cell_wrapper mod name associcated with technology library
types += tech_cell_wrapper_stem # concrete cell_wrapper mod name associcated with technology library
types += path_group_per_clk

types += qrsh_dc_mem_free			\
         qrsh_pt_mem_free			\
         qrsh_fm_mem_free			\
         qrsh_sg_mem_free

types += pt_sdc_check				\
         pt_addon_check

types += ptpx_fsdb				\
	 ptpx_strippath				\
         ptpx_sdc ptpx_parastic

types += min_sdf max_sdf			\
         sdf_1 sdf_2 sdf_3 sdf_4		\
         sdf_5 sdf_6 sdf_7 sdf_8		\
         sdf_9 sdf_10

types += fm_timeout_limit			\
	 fm_blackbox

# When an RTL module has parameters and is instantiated multiple
# times, design names in netlist are uniqufied with parameter suffixes. 
types += fm_ref_use_rtl

types += dcp xci mif xdc ucf edf stub		\
         vivadoopt-part				\
         vivadoopt-board			\
         vivadoopt-synth_design			\
         vivadoopt-ooc-synth_design		\
         vivadoopt-opt_design			\
         vivadoopt-place_design			\
         vivadoopt-route_design			\
         vivadoopt-phys_opt_design		\
         vivadoopt-tcl_proc			\
         vivadoopt-rsync_merge_file		\
         topxdc oocxdc

types += quartus_family
types += quartus_device
types += quartus_virtual_pin
types += quartus_xdc

types += quartus_opt_mode
# choose from following values: 
# BALANCED
#
# HIGH PERFORMANCE EFFORT
# HIGH PERFORMANCE EFFORT WITH MAXIMUM PLACEMENT EFFORT
# SUPERIOR PERFORMANCE
# SUPERIOR PERFORMANCE WITH MAXIMUM PLACEMENT EFFORT
#
# AGGRESSIVE AREA
#
# HIGH PLACEMENT ROUTABILITY EFFORT
# HIGH PACKING ROUTABILITY EFFORT
# OPTIMIZE NETLIST FOR ROUTABILITY
#
# HIGH POWER EFFORT
# AGGRESSIVE POWER
#
# AGGRESSIVE COMPILE TIME

types += easic_device
types += easic_package

types += libcell_pattern
types += dt_cell_pattern
types += so_cell_pattern
types += dt_pin_pattern
types += dt_net_pattern

types += operation_condition
types += critical_range

types += sgdc seedsgdc sdc2sgdc comsgdc common_sgdc
types += lp_check_stage
types += lp_check_point			
types += common_lp_waiver lp_waiver lp_merged_waiver
types += common_lint_waiver lint_waiver
types += common_cdc_waiver cdc_waiver flat_cdc_waiver
types += common_rdc_waiver rdc_waiver flat_rdc_waiver
types += lint_core_num
types += lint_setting
types += vcst_sdc
types += flat_vcst_sdc

types += vloganopt	   # extra vlogan compilation option required by the design
types += vcsopt		   # extra vcs compilation option required by the design
types += simvopt	   # extra simv options required by the design

# vcs compile options that ONLY take effect at core.vcs_opt
types += dvsim_vcsopt
types += synopsys_sim_setup

types += write_vg_before_link
types += ude_check_floating_input
types += ude_check_floating_output
types += ude_compile_style
types += force_mux_mapping
types += force_mux_infer
types += multibit
types += paramvalue
types += usesynccell
types += array_mux_percentage
types += dc_keep_hierarchy
types += synvg synddc fm_synvg fm_synddc
types += prvg fm_prvg
types += svf ddc mapped_vg
types += dc_script_after_link
types += dc_script_pre_compile
types += skip_timing_group_rpt

types += etm

types += extsynblk
types += extsynddc
types += extsynvg
types += ext_read_style

types += snps_ts12_hp_run # will tune dont_touch list to achieve higher Freq
types += snps_ts12_esh_ratio # limit the SNPS TS12 ESH (12T) cell usage

types += stdcell # stdcell lib mod name, will be used by DC synthesis
types += channel_height
types += tech_cell_wrapper # concrete cell_wrapper mod name associcated with technology library
types += tech_cell_wrapper_stem # concrete cell_wrapper mod name associcated with technology library
types += path_group_per_clk

types += qrsh_dc_mem_free			\
         qrsh_pt_mem_free			\
         qrsh_fm_mem_free			\
         qrsh_sg_mem_free

types += pt_sdc_check				\
         pt_addon_check

types += ptpx_fsdb				\
	 ptpx_strippath				\
         ptpx_sdc ptpx_parastic

types += min_sdf max_sdf			\
         sdf_1 sdf_2 sdf_3 sdf_4		\
         sdf_5 sdf_6 sdf_7 sdf_8		\
         sdf_9 sdf_10

types += fm_timeout_limit			\
	 fm_blackbox

# When an RTL module has parameters and is instantiated multiple
# times, design names in netlist are uniqufied with parameter suffixes. 
types += fm_ref_use_rtl

types += dcp xci mif xdc ucf edf stub		\
         vivadoopt-part				\
         vivadoopt-board			\
         vivadoopt-synth_design			\
         vivadoopt-ooc-synth_design		\
         vivadoopt-opt_design			\
         vivadoopt-place_design			\
         vivadoopt-route_design			\
         vivadoopt-phys_opt_design		\
         vivadoopt-tcl_proc			\
         vivadoopt-rsync_merge_file		\
         topxdc oocxdc

types += quartus_family
types += quartus_device
types += quartus_virtual_pin
types += quartus_xdc

types += quartus_opt_mode
# choose from following values: 
# BALANCED
#
# HIGH PERFORMANCE EFFORT
# HIGH PERFORMANCE EFFORT WITH MAXIMUM PLACEMENT EFFORT
# SUPERIOR PERFORMANCE
# SUPERIOR PERFORMANCE WITH MAXIMUM PLACEMENT EFFORT
#
# AGGRESSIVE AREA
#
# HIGH PLACEMENT ROUTABILITY EFFORT
# HIGH PACKING ROUTABILITY EFFORT
# OPTIMIZE NETLIST FOR ROUTABILITY
#
# HIGH POWER EFFORT
# AGGRESSIVE POWER
#
# AGGRESSIVE COMPILE TIME

types += easic_device
types += easic_package

types += bsub_cpu
types += bsub_mem 
types += bsub_queue
types += bsub_resource ptg_dblk

types += sim_so_lib

$(call mapi-setup,$(types))

mkdir = mkdir -p

default_bsub_resource = select[mem>5] rusage[mem=5]

dot_T=pdf

types += bsub_mem 
types += bsub_queue
types += bsub_resource ptg_dblk

types += sim_so_lib

$(call mapi-setup,$(types))

mkdir = mkdir -p

default_bsub_resource = select[mem>5] rusage[mem=5]

dot_T=pdf

run_eda_py=$(sop_base)/bin/run_eda.py

# flow_cfg = 
# flow_use_git_branch = 

define get-head-commit-8digit
$(shell cd $(PROJECT_HOME) && git rev-parse HEAD | sed -r -e 's/(\w{8}).*/\1/')
endef

define get-date-8digit
$(shell date +%Y%m%d)
endef

timestamp := $(shell date +%Y%m%d_%H%M)

define get-current-git-branch
$(strip $(shell cd $(PROJECT_HOME) ; git rev-parse --abbrev-ref HEAD))
endef

define get-current-git-commit-date
$(strip $(shell cd $(PROJECT_HOME) ; git log -1 --format="%cs"))
endef

define get-current-git-commit-hash
$(strip $(shell cd $(PROJECT_HOME) ; git log -1 --format="%cs-%h"))
endef

define build-folder-name
$(strip $(if $(build_folder),$(build_folder)/))
endef

define get-current-cfg
$(if $(strip $(flow_cfg)),$(strip $(flow_cfg)),signoff)
endef

$(if $(filter signoff $(all_flow_cfg),$(flow_cfg)),				\
      $(if $(call string-eq,soprun_verobse,1),$(info Use cfg:$(flow_cfg))),	\
      $(info ----------------------------------------)				\
      $(foreach i,$(sort $(all_flow_cfg)),$(info $i))				\
      $(info ----------------------------------------)				\
      $(error invalid flow_cfg name:'$(flow_cfg)', select from above ones))

SIGNOFF := $(PROJECT_BUILD)/$(call build-folder-name)$(call get-current-cfg)

define clo-for-vcs-file
$(if $(strip $(use_synvg)),$(call get,phdr synvg sim,$1),	\
$(if $(strip $(use_prvg)),$(call get,phdr prvg sim,$1),	\
     $(call get,phdr sim secip rtl pphdr,$1)))
endef

define clo-for-vcs-opt-incdir
$(foreach d,$(call get,idir,$1) $(if $(call get,use_dw_lib,$1),$(DC_HOME)/dw/sim_ver),+incdir+$d)
endef

define clo-for-vcs-opt-ydir
$(foreach d,$(call get,ydir,$1) $(if $(call get,use_dw_lib,$1),$(DC_HOME)/dw/sim_ver $(DC_HOME)/dw/syn_ver),-y $d) +libext+.v +libext+.V +libext+.sv +libext+.SV
endef

define clo-for-vcs-opt-macro
$(foreach m,$(call get,macro,$1),+define+$m)
endef

define clo-for-vcs-opt-vfile
$(foreach f,$(call get,vfile,$1),-v $f) +libext+.v
endef

define clo-for-vcs-opt
$(call get,vcsopt,$1)				\
$(call clo-for-vcs-opt-incdir,$1)		\
$(call clo-for-vcs-opt-ydir,$1)			\
$(call clo-for-vcs-opt-macro,$1)		\
$(call clo-for-vcs-opt-vfile,$1)
endef

define clo-for-vcs-all-depend-file
$(call get,ihdr phdr rtl sim,$1)
endef

define get-all-vclp-sub
$(foreach m,$(call shallow-get,mod,$1), \
	$(if $(call shallow-get,synblk,$m),$m,$(call get-all-vclp-sub,$m)))
endef

define clo-for-vclp-all-depend-file
$(if $(filter netlist pgnetlist,$(lp_check_stage)), \
	$(call get,ihdr,$1) \
	$(call clo-for-dc-get-single-synvg,$1) \
	$(call clo-for-dc-get-single-prime-upf,$1), \
	$(if $(filter rtl,$(lp_check_stage)),$(call get,upf rtl ihdr,$1),$(call get,upf,$1)))
endef

define clo-for-dc-get-single-prime-upf
$(call shallow-nonempty-get,prime_upf,$1,$(syn_base)/$1/rslt/$(call shallow-nonempty-get,module_name,$1,$1).upf)
endef

define clo-for-dc-get-direct-synsub
$(foreach m,$(call shallow-get,,$1,exclude_self),	\
   $(if $(call shallow-get,synblk,$m),			\
        $m,						\
        $(call clo-for-dc-get-direct-synsub,$m)))
endef

define clo-for-dc-get-all-synsub
$(call qget, ,$1,synblk, ,exclude_self)
endef

define clo-for-dc-get-all-etm-synsub
$(strip							\
  $(foreach m,$(call qget, ,$1,synblk, ,exclude_self),	\
          $(if $(call shallow-get,etmblk,$m),$m)))
endef

define clo-for-dc-get-all-non-etm-synsub
$(strip							\
  $(foreach m,$(call qget, ,$1,synblk, ,exclude_self),	\
          $(if $(call shallow-get,etmblk,$m),,$m)))
endef

define clo-for-dc-get-single-etm-lib
$(call shallow-nonempty-get,etm,$1,$(ptshell_base)/$1/$1_lib.db)
endef

define clo-for-dc-all-rtlsrc-with-ihdr
$(call shallow-get,phdr ihdr rtl pphdr,$(call clo-for-dc-get-rtlsub,$1) $1)
endef

define clo-for-dc-get-rtlsub
$(call dedup,						\
   $(foreach m,$(call shallow-get,mod,$1),		\
       $(if $(call qualify-container,$m,,synblk),	\
            $(call clo-for-dc-get-rtlsub,$m) $m)))
endef

define clo-for-dc-all-rtlsrc
$(call shallow-get,phdr rtl pphdr,$(call shallow-get,tech_cell_wrapper,$1) $(call clo-for-dc-get-rtlsub,$1) $1)
endef

define clo-for-dc-get-single-synvg
$(call shallow-nonempty-get,synvg,$1,$(syn_base)/$1/rslt/$(call shallow-nonempty-get,module_name,$1,$1).mapped.vg)
endef

define clo-for-dc-get-single-synddc
$(call shallow-nonempty-get,synddc,$1,$(syn_base)/$1/rslt/$1.mapped.ddc)
endef

define clo-for-dc-get-rtl-macro
$(call shallow-get,macro,$(call clo-for-dc-get-rtlsub,$1) $1)
endef

define clo-for-dc-get-flow-macro
$(call dedup,								\
$(if $(call shallow-get,tech_cell_wrapper,$1),				\
     $(call get,macro,$(call shallow-get,tech_cell_wrapper,$1)))	\
$(if $(call shallow-get,stdcell,$1),					\
     $(call get,macro,$(call shallow-get,stdcell,$1))))
endef

define clo-for-dc-get-flow-idir
$(call dedup,							\
$(if $(call shallow-get,tech_cell_wrapper,$1),			\
     $(call get,idir,$(call shallow-get,tech_cell_wrapper,$1)))	\
$(if $(call shallow-get,stdcell,$1),				\
     $(call get,idir,$(call shallow-get,stdcell,$1))))
endef

define check-dcsyn-stdcell-lib
$(if $(DCSYN_STDCELL_MODS),,$(error DCSYN_STDCELL_MODS must be specified)) 							\
$(if $(call shallow-get,stdcell,$1),													\
     $(if $(filter $(DCSYN_STDCELL_MODS),$(call shallow-get,stdcell,$1)),,								\
          $(warning Invalid stdcell lib name: '$(call shallow-get,stdcell,$1)', choose one from 'soprun mapi/show_stdcell_lib')),	\
     $(if $(strict_stdcell_mode),													\
          $(error No stdcell specified for '$1', choose one from 'soprun mapi/show_stdcell_lib'),					\
          $(if $(DEFAULT_STDCELL_LIB),													\
               $(info No stdcell specified for synblk '$1', use default: $(DEFAULT_STDCELL_LIB))					\
               $(call add,stdcell,$1,$(DEFAULT_STDCELL_LIB)),										\
               $(warning No stdcell specified for '$1', choose one from 'soprun mapi/show_stdcell_lib'))))
endef

define check-cell-wrapper
$(if $(call shallow-get,cell_wrapper,$(call clo-for-dc-get-rtlsub,$1) $1),										\
     $(if $(call shallow-get,tech_cell_wrapper,$1),$(info $1 use $(call shallow-get,tech_cell_wrapper,$1)),						\
          $(if $(call shallow-get,stdcell,$1),														\
               $(if $(verbose_check_cell_wrapper),													\
                    $(info $1: Auto-set tech_cell_wrapper from stdcell on $1: $(call get,tech_cell_wrapper_stem,$(call shallow-get,stdcell,$1))))	\
               $(if $(call get,tech_cell_wrapper_stem,$(call shallow-get,stdcell,$1)),									\
                    $(call add,mod,$1,$(call get,tech_cell_wrapper_stem,$(call shallow-get,stdcell,$1))_rtl)						\
                    $(call add,tech_cell_wrapper,$1,$(call get,tech_cell_wrapper_stem,$(call shallow-get,stdcell,$1))_syn),				\
                    $(error No tech_cell_wrapper_stem on stdcell '$(call shallow-get,stdcell,$1)' on '$1')),						\
																			\
               $(if $(strip $2),															\
                    $(info WARNING: $1: non-synblk, set $(2) as tech_cell_wrapper)									\
                    $(shell sleep 3)															\
                    $(call add,mod,$1,$(strip $2)_rtl)													\
                    $(call add,tech_cell_wrapper,$1,$(strip $2)_syn),											\
																			\
                    $(info WARNING: $1: non-synblk, default use $(DEFAULT_TECH_CELL_WRAPPER) as tech_cell_wrapper)					\
                    $(shell sleep 3)															\
                    $(call add,mod,$1,$(DEFAULT_TECH_CELL_WRAPPER)_rtl)											\
                    $(call add,tech_cell_wrapper,$1,$(DEFAULT_TECH_CELL_WRAPPER)_syn)))))
endef

define clo-for-sg-all-src
$(call get,phdr ihdr rtl pphdr,$1)
endef

define clo-for-sg-get-gateslib
$(foreach m,$(call get,lklib,$1 $(call shallow-get,stdcell,$1)),	\
          $(addsuffix $(call get-liberty-file-extension),$(basename $m)))
endef

define get-liberty-file-extension
$(if $(filter alimocsh-%,$(HOSTNAME)),.lib.gz,		\
     $(if $(filter osr-ic%,$(HOSTNAME)),.lib,lib))
endef

define get-liberty-from-db
$(if $(shell if [[ -e $1.lib ]]; then echo $1.lib; fi),$1.lib, 			\
     $(if $(shell if [[ -e $1.lib.gz ]]; then echo $1.lib.gz; fi),$1.lib.gz,	\
          $(error No lib found for $1.db)))
endef

define clo-for-sg-get-all-encrypted-mod
$(strip $(foreach m,$(call get,mod,$1) $1,$(if $(call shallow-get,isencrypted,$m),$m)))
endef

define clo-for-sg-src-file
$(strip $(call dedup,                                                                           \
$(foreach m,$(call get,mod,$1) $1,                                                              \
   $(if $(call shallow-get,isencrypted,$m), ,                                                   \
        $(call shallow-get,phdr,$m) $(call shallow-get,rtl,$m) $(call shallow-get,pphdr,$m)))   \
))
endef

define clo-for-sg-encrypted-file
$(strip											\
 $(foreach m,$(call clo-for-sg-get-all-encrypted-mod,$1) $1,				\
   $(if $(call shallow-get,isencrypted,$m),$(SIGNOFF)/gtech/$m/rslt/$m.gtech.vg)))
endef

define clo-for-sg-file
$(call clo-for-sg-encrypted-file,$1) $(call clo-for-sg-src-file,$1)
endef

define clo-for-sg-nonetm-sub
$(call dedup,						\
   $(foreach m,$(call shallow-get,mod,$1),		\
       $(if $(call qualify-container,$m,,etmblk),	\
            $(call clo-for-sg-nonetm-sub,$m) $m)))
endef

define clo-for-sg-get-rtl
$(call shallow-get,phdr rtl pphdr,						\
   $(call shallow-get,tech_cell_wrapper,$1)					\
   $(if $(etm_syn_flow),$(call clo-for-sg-nonetm-sub,$1),$(call get,,$1))	\
   $1)
endef

define clo-for-fm-get-syn-imp-ddc
$(foreach m,$(call clo-for-dc-get-all-synsub,$1) $1,	\
    $(call shallow-nonempty-get,fm_synddc,$m,		\
           $(call shallow-nonempty-get,synddc,$m,	\
                  $(syn_base)/$m/rslt/$m.mapped.ddc)))
endef

define clo-for-fm-get-syn-imp-vg
$(foreach m,$(call clo-for-dc-get-all-synsub,$1) $1,	\
    $(call shallow-nonempty-get,fm_synvg,$m,		\
           $(call shallow-nonempty-get,synvg,$m,	\
                  $(syn_base)/$m/rslt/$m.mapped.vg)))
endef

define clo-for-fm-get-pr-vg
$(foreach m,$(call clo-for-dc-get-all-synsub,$1),				\
    $(call shallow-nonempty-get,fm_prvg,$m,$(call shallow-get,prvg,$m)))
endef

define clo-for-fm-hier-ddc
$(call clo-for-fm-hier-nl,$1,ddc)
endef

define clo-for-fm-hier-vg
$(call clo-for-fm-hier-nl,$1,vg)
endef

# $1 module
# $2 type: vg or ddc
define clo-for-fm-hier-nl
$(call dedup,										\
$(foreach m,$(call shallow-get,mod,$1),							\
   $(if $(call clo-for-fm-is-pure-synblk,$m),						\
        $(foreach s,$(call qget, ,$m,synblk),						\
           $(call shallow-nonempty-get,fm_syn$2,$s,$(call shallow-get,syn$2,$s))),	\
           $(call clo-for-fm-hier-nl,$m,$2))))
endef

define clo-for-fm-is-pure-synblk
$(and $(call shallow-get,synblk,$1),				\
      $(call not,$(call shallow-get,fm_ref_use_rtl,$1)))
endef

define clo-for-fm-hier-rtl
$(call dedup,										     \
  $(call get,phdr rtl pphdr,$(call shallow-get,stdcell tech_cell_wrapper,$1))		     \
  $(foreach m,$(call shallow-get,mod,$1),						     \
      $(if $(call not,$(call clo-for-fm-is-pure-synblk,$m)),$(call clo-for-fm-hier-rtl,$m))) \
  $(call shallow-get,phdr rtl pphdr,$1))
endef

define clo-for-fm-all-rtl
$(call get,phdr rtl pphdr,$(call shallow-get,stdcell tech_cell_wrapper,$1) $1)
endef

define clo-for-fm-all-ddc
$(call clo-for-fm-all-nl,$1,ddc)
endef

define clo-for-fm-all-vg
$(call clo-for-fm-all-nl,$1,vg)
endef

define clo-for-fm-all-nl
$(call get,syn$2,$1)
endef

define clo-for-fm-sub-prvg
$(strip $(foreach m,$(call qget, ,$1,prblk,,exclude_self),			\
    $(call shallow-nonempty-get,fm_prvg,$m,$(call shallow-get,prvg,$m))))
endef

define clo-for-fm-all-prvg
$(call clo-for-fm-sub-prvg,$1)						\
$(call shallow-nonempty-get,fm_prvg,$1,$(call shallow-get,prvg,$1))
endef

define clo-for-fm-get-blackbox
$(call dedup,$(call get,fm_blackbox,$1) $(call get,fm_blackbox,$1))
endef

define clo-derive-fm-blackblox-from-synsub
$(foreach m,$(call clo-for-dc-get-all-synsub,$1),	\
            $(if $(call shallow-get,module_name,$m),	\
                 $(call shallow-get,module_name,$m)*,	\
                 $m))
endef

define clo-for-ptg-get-all-non-dblk
$(call dedup,							\
   $(foreach m,$(call shallow-get,mod,$1),			\
       $(if $(call qualify-container,$m,,ptg_dblk),		\
            $(call clo-for-ptg-get-all-non-dblk,$m) $m)))
endef

define clo-for-ptg-get-all-dblk
$(call qget,,$1,ptg_dblk,,exclude_self)
endef

define create-ptg-d-filelist
$(foreach m,$(call clo-for-ptg-get-all-non-dblk,$1) $1,	\
          $(call shallow-get,phdr rtl pphdr,$m))
endef

define create-ptg-d-macro
$(call shallow-get,macro,$(call clo-for-ptg-get-all-non-dblk,$1) $1)
endef

define create-ptg-d-incdir
$(call shallow-get,idir,$(call clo-for-ptg-get-all-non-dblk,$1) $1)
endef

define get-module_name
$(call shallow-nonempty-get,module_name,$1,$1)
endef

define create-dir-rule
$(if $(__flow_debug__),$(info $0,$1,$2))
$1/.dir_flag : FORCE
	@$(if $2,$(foreach d,$2, if [[ ! -d $1/$d ]]; then $(mkdir) $1/$d; touch $$@; fi;),if [[ ! -d $1 ]]; then $(mkdir) $1; touch $$@; fi;)
	@if [[ ! -e $$@ ]]; then touch $$@; fi
endef

define overwrite-file-rule
$1 : $1.new
	@if [[ ! -e $$@ || "`diff $$< $$@`" != "" ]]; then	\
           if [[ -e $$@ ]]; then mv $$@ $$@.prev; fi;		\
           mv $$< $$@;						\
           echo $$@ updated;					\
         else							\
           rm $$<;						\
        fi

endef

bsub_mode  = interactive
#bsub_proj  = m-m1
bsub_queue = normal
bsub_cpu ?= 1
bsub_mem ?= 10
other_args = 

define makefile-var-to-run-eda-opt
$(if $(bsub_enable), \
     -lsf \
     -n $(call shallow-nonempty-get,bsub_cpu,$1,$(if $(strip $(syn_cores)),$(syn_cores),$(bsub_cpu))) \
     -R "rusage[mem=$(call shallow-nonempty-get,bsub_mem,$1,$(bsub_mem))]" \
     $(if $(call shallow-get,bsub_queue,$1),-q $(call shallow-get,bsub_queue,$1), \
          $(if $(bsub_queue),-q $(bsub_queue))) \
     --bsub-mode $(bsub_mode) \
     $(if $(bsub_interactive_mode),--bsub-mode interactive)) \
         $(if $(strip $(no_session_log)),--no-session-log)
endef

define sanity-stdcell-mod-check
$(if $(call shallow-get,tech_cell_wrapper_stem,$1),,		\
     $(error stdcell mod '$1' has no 'tech_cell_wrapper_stem'))
endef

define sanity-single-sopflow-callback
$(if $(word 2,$(call shallow-get,sopflow_callback,$1)),							\
     $(error '$1' has more than one sopflow_callback files: $(call shallow-get,sopflow_callback,$1)))

endef

FORCE :

ifeq ($(ptg_flow),1)
syn_base = syn_$(timestamp)
else
syn_base = $(SIGNOFF)/syn
endif

compile_style = compile_ultra

synopsys_setup_tcl = $(sop_base)/tcl/synopsys_setup.tcl

# Used in PTG flow
setup_tcl = $(sop_base)/tcl/synopsys_dc_proc.tcl	\
            $(sop_base)/tcl/dc_syn_part1.tcl
vg_statistic_tcl = $(sop_base)/tcl/vg_statistic.tcl

# Used in MX flow
mx_dc_tcl      = $(sop_base)/tcl/mx_dc.tcl
mx_vg_stat_tcl = $(sop_base)/tcl/mx_vg_stat.tcl
mx_dc_setting  = $(sop_base)/tcl/synopsys_dc_proc.tcl	\
                 $(sop_base)/tcl/mx_dc_settings.tcl	\
                 $(sop_base)/tcl/ude_sdc_proc.tcl	\
                 $(project_dc_tcl)

ude_sdc_proc   = $(sop_base)/tcl/ude_sdc_proc.tcl
proc_qor_tcl   = $(sop_base)/tcl/proc_qor.tcl

no_auto_max_delay ?= 1

ifeq ($(use_dcnxt),1)
dc_shell = dcnxt_shell
else
dc_shell = dc_shell
endif

run_dc = $(sop_base)/bin/run_dc.sh

define synthesis
$(foreach m,									\
    $(call dedup,$1 $(if $(skip_sub),,$(call clo-for-dc-get-all-synsub,$1))),	\
    $(call mx-mapped-ddc-rule,$m,$(strip $(skip_sub))))

endef

define synthesis-rtlsrc-sha1sum
$(if $(__flow_debug__),$(info $0,$1))

$(syn_base)/$1/.$1.rtl.changeset : $(syn_base)/$1/.dir_flag			\
                                   $$(call clo-for-dc-all-rtlsrc-with-ihdr,$1)
	@mkdir -p $$(@D)/.changeset
	@rm -f $$(@D)/.changeset/rtl.sha1sum.new
	@$$(call split-cmd,sha1sum , $$^, >> $$(@D)/.changeset/rtl.sha1sum.new;)
	@if [[ "`diff -N $$(@D)/.changeset/rtl.sha1sum $$(@D)/.changeset/rtl.sha1sum.new`" != "" ]]; then	\
              mv $$(@D)/.changeset/rtl.sha1sum.new $$(@D)/.changeset/rtl.sha1sum;				\
              echo diff in $$(@D)/.changeset/rtl.sha1sum.new > $$@;						\
        fi
	@if [[ ! -e $$@ ]]; then  echo create $$@ > $$@; fi

endef

define mx-mapped-ddc-rule
$(if $(__flow_debug__),$(info $0,$1,$2))
.PHONY : syn/$1
syn : syn/$1
syn/$1 : $(if $(and $(etm_syn_flow),$(call shallow-get,etmblk,$1)),	\
              $(ptshell_base)/$1/$(call get-module_name,$1)_lib.db,	\
              $(syn_base)/$1/rslt/$(call get-module_name,$1).mapped.vg)	\
         $(if $(no_vg_stat),,vg_stat)

$(if $(no_vg_stat),,$(call mx-vg-statistic-rule,$1))

$(call check-cell-wrapper,$1)
$(if $(no_auto_cell_wrapper),,$(call check-dcsyn-stdcell-lib,$1))
$(call create-dir-rule,$(syn_base)/$1,rpt rslt log)
$(call mx-synthesis-sdc-rule,$1)
$(call mx-synopsys_dc_setup-rule,$1)
$(call synthesis-rtlsrc-sha1sum,$1)

$(syn_base)/$1/rslt/$(call get-module_name,$1).func.sdc : $(syn_base)/$1/rslt/$(call get-module_name,$1).mapped.vg

$(syn_base)/$1/rslt/$(call get-module_name,$1).mapped.vg : $(mx_dc_tcl)			\
                                    $(syn_base)/$1/.synopsys_dc.setup						\
                                    $(syn_base)/$1/rslt/$1.sdc.tcl						\
				    $(syn_base)/$1/.$1.rtl.changeset						\
			            $$(call shallow-get,sopflow_callback,$1)						\
			            $$(call shallow-get,upf,$1)							\
			            $$(call get,lklib tglib,$1)							\
                                    $(if $2,,$(foreach m,$(if $(etm_syn_flow),					\
                                                              $(call clo-for-dc-get-all-non-etm-synsub,$1),	\
                                                              $(call clo-for-dc-get-all-synsub,$1)),		\
                                                       $(call clo-for-dc-get-single-synvg,$m)))			\
                                    $(if $(etm_syn_flow),							\
                                         $(foreach m,$(call clo-for-dc-get-all-etm-synsub,$1),			\
                                                   $(call clo-for-dc-get-single-etm-lib,$m)))

	@echo synthesize: $1
	@echo $$(info $$@ : $$?)
	@cat $(syn_base)/$1/.$1.rtl.changeset
	@$(if $(preview_run),echo "[Synthesis Pending]" >> $(syn_base)/$1/log/compile.log)
	$(run_eda_py)					\
            $(call makefile-var-to-run-eda-opt,$1)	\
            --flow-name dc_syn				\
            --module-name $1				\
            --dc-shell $(dc_shell)			\
            $(if $(topographical_mode),--topo)		\
            --directory $(syn_base)/$1			\
            --log $$(@D)/../log/compile.log		\
            --tcl-script $$<

endef

define mx-synthesis-sdc-rule
$(if $(__flow_debug__),$(info $0,$1))
$(call overwrite-file-rule,$(syn_base)/$1/rslt/$1.sdc.tcl)

$(syn_base)/$1/rslt/$1.sdc.tcl.new : $(call shallow-get,sdc,$1) $(syn_base)/$1/.dir_flag
	@rm -f $$@
	@touch $$@
	@$(foreach f,$(call shallow-get,sdc,$1),echo "#cat $f" >> $$@; cat $f>>$$@; echo "" >> $$@;)

endef

define mx-synopsys_dc_setup-rule
$(call overwrite-file-rule,$(syn_base)/$1/.synopsys_dc.setup)

$(syn_base)/$1/.synopsys_dc.setup.new : $(syn_base)/$1/.dir_flag $(mx_dc_setting) $(synopsys_setup_tcl) FORCE
	@rm -f $$@
	@echo "set exit_delete_filename_log_file false" >> $$@

	@echo "" >> $$@
	@echo "set IS_SYN {1}" >> $$@
	@echo "set SDC_DEBUG_EN {$(sdc_debug_en)}" >> $$@
	@echo "set NO_AUTO_MAX_DELAY {$(no_auto_max_delay)}" >> $$@
	@echo "set NOT_EXIT {$(not_exit)}" >> $$@
	@echo "set PATH_GROUP_PER_CLK {$$(call shallow-get,path_group_per_clk,$1)}" >> $$@
	@echo "set ENABLE_SET_DATA_CHECK {$(enable_set_data_check)}" >> $$@
	@echo "set ETM_SYN_FLOW {$(etm_syn_flow)}" >> $$@
	@echo "set FAB_PROCESS {$$(call get,fab_process,$(call shallow-get,stdcell,$1))}" >> $$@
	@echo 'set OPERATION_CONDITION {$$(call get,operation_condition,$1)}' >> $$@
	@echo 'set SKIP_TIMING_GROUP_RPT {$(call shallow-get,skip_timing_group_rpt,$1)}' >> $$@
	@echo 'set SKIP_PHYSICAL_LIB {$(skip_physical_lib)}' >> $$@
	@echo 'set TECH_FILE {$$(call get,tech_file,$1)}' >> $$@
	@echo 'set MAP_FILE {$$(call get,map_file,$1)}' >> $$@
	@echo 'set TLUPLUS_MAX_FILE {$$(call get,tluplus_max_file,$1)}' >> $$@
	@echo 'set SYN_BASE {$(syn_base)}' >> $$@
	@echo 'set DC_ELAB_ONLY {$2}' >> $$@
	@echo 'set WRITE_VG_BEFORE_LINK {$$(call shallow-get,write_vg_before_link,$1)}' >> $$@
	@echo "# module specific settings" >> $$@
	@echo 'set MODULE_NAME $$(call shallow-nonempty-get,module_name,$1,$1)' >> $$@
	@echo 'set DESIGN_NAME $$(call shallow-nonempty-get,design_name,$1,$(call shallow-nonempty-get,module_name,$1,$1))' >> $$@
#	@echo 'set MACRO {$$(call get,macro,$1)}' >> $$@
	@echo 'set MACRO {$(call clo-for-dc-get-rtl-macro,$1) $(call clo-for-dc-get-flow-macro,$1)}' >> $$@
	@echo 'set SRC_SDC {$$(call shallow-get,sdc,$1)}' >> $$@
	@echo 'set SDC_TCL rslt/$1.sdc.tcl' >> $$@
	@echo 'set IS_TOP {$$(call shallow-get,istop,$1)}' >> $$@
	@echo 'set LIB_NAME_PATTERN {$$(call get,lib_name_pattern,$(call shallow-get,stdcell,$1))}' >> $$@
	@echo 'set HVT_LIB_PATTERN {$$(call get,hvt_lib_pattern,$(call shallow-get,stdcell,$1))}' >> $$@
	@echo 'set RVT_LIB_PATTERN {$$(call get,rvt_lib_pattern,$(call shallow-get,stdcell,$1))}' >> $$@
	@echo 'set LVT_LIB_PATTERN {$$(call get,lvt_lib_pattern,$(call shallow-get,stdcell,$1))}' >> $$@
	@echo 'set SLVT_LIB_PATTERN {$$(call get,slvt_lib_pattern,$(call shallow-get,stdcell,$1))}' >> $$@
	@echo 'set ULVT_LIB_PATTERN {$$(call get,ulvt_lib_pattern,$(call shallow-get,stdcell,$1))}' >> $$@
	@echo 'set MEM_NAME_PATTERN {$$(call get,mem_name_pattern,$(call shallow-get,stdcell,$1))}' >> $$@
	@echo 'set SO_CELL_PATTERN {$$(call get,so_cell_pattern,$(call shallow-get,stdcell,$1) $1)}' >> $$@
	@echo 'set DT_CELL_PATTERN {$$(call get,dt_cell_pattern,$(call shallow-get,stdcell,$1) $1)}' >> $$@
	@echo 'set DT_PIN_PATTERN  {$$(call get,dt_pin_pattern,$1)}' >> $$@
	@echo 'set DT_NET_PATTERN  {$$(call get,dt_net_pattern,$1)}' >> $$@
	@echo 'set CRITICAL_RANGE {$$(call get,critical_range,$1)}' >> $$@
	@echo 'set PARAMVALUE {$$(call shallow-get,paramvalue,$1)}' >> $$@
	@echo 'set USESYNCCELL {$$(call shallow-get,usesynccell,$1)}' >> $$@
	@echo 'set CHECK_FLOATING_INPUT {$$(call shallow-get,ude_check_floating_input,$1)}' >> $$@
	@echo 'set CHECK_FLOATING_OUTPUT {$$(call shallow-get,ude_check_floating_output,$1)}' >> $$@
	@echo 'set MAX_CORE $(call shallow-nonempty-get,dcmaxcore,$1,$(if $(strip $(syn_cores)),$(syn_cores),16))' >> $$@
	@echo 'set COMPILE_STYLE {$$(call shallow-nonempty-get,ude_compile_style,$1,$(compile_style))}' >> $$@
	@echo 'set FORCE_MUX_MAPPING {$$(call shallow-get,force_mux_mapping,$1)}' >> $$@
	@echo 'set MULTIBIT {$$(call shallow-get,multibit,$1)}' >> $$@
	@echo 'set FORCE_MUX_INFER {$$(call shallow-get,force_mux_infer,$1)}' >> $$@
	@echo 'set ARRAY_MUX_PERCENTAGE {$$(call shallow-get,array_mux_percentage,$1)}' >> $$@
	@echo 'set SOPFLOW_CALLBACK {$$(call shallow-get,sopflow_callback,$1)}' >> $$@
	@echo 'set DC_SCRIPT_AFTER_LINK {$$(call shallow-get,dc_script_after_link,$1)}' >> $$@
	@echo 'set DC_SCRIPT_PRE_COMPILE {$$(call shallow-get,dc_script_pre_compile,$1)}' >> $$@
	@echo 'set DC_KEEP_HIERARCHY {$$(call shallow-nonempty-get,dc_keep_hierarchy,$1,1)}' >> $$@
	@echo 'set HVT_RATIO {$$(call shallow-get,hvt_ratio,$1)}' >> $$@
	@echo 'set RVT_RATIO {$$(call shallow-get,rvt_ratio,$1)}' >> $$@
	@echo 'set LVT_RATIO {$$(call shallow-get,lvt_ratio,$1)}' >> $$@
	@echo 'set SLVT_RATIO {$$(call shallow-get,slvt_ratio,$1)}' >> $$@
	@echo 'set ULVT_RATIO {$$(call shallow-get,ulvt_ratio,$1)}' >> $$@
	@echo 'set SNPS_TS12_HP_RUN {$$(call shallow-get,snps_ts12_hp_run,$1)}' >> $$@
	@echo 'set SNPS_TS12_ESH_RATIO {$$(call shallow-get,snps_ts12_esh_ratio,$1)}' >> $$@

	@echo "" >> $$@
	@echo 'set SUB_MODULES {$(call clo-for-dc-get-all-synsub,$1)}' >> $$@
	@echo 'set ETM_SUB_MODULES {$(call clo-for-dc-get-all-etm-synsub,$1)}' >> $$@
	@echo 'set NON_ETM_SUB_MODULES {$(call clo-for-dc-get-all-non-etm-synsub,$1)}' >> $$@
	@echo 'set EXTSUB_MODULES {$(call clo-for-dc-get-all-extsynsub,$1)}' >> $$@
	@echo 'array set EXTSUB_READ_STYLE {}' >> $$@
	@$(foreach m,$(call clo-for-dc-get-all-extsynsub,$1),							\
           echo 'set EXTSUB_READ_STYLE($m) $(call shallow-nonempty-get,ext_read_style,$m,full_ddc)' >> $$@)

	@echo "" >> $$@
	@echo set_app_var mw_reference_library {} >> $$@
	@$$(call split-cmd,echo lappend mw_reference_library,$$(call get,mkway,$1),>> $$@;)

	@echo "" >> $$@
	@echo set_app_var search_path {} >> $$@
	@$$(call split-cmd,echo lappend search_path,							\
                                $(call shallow-get,idir ydir,$(call shallow-get,tech_cell_wrapper,$1)	\
                                $(call clo-for-dc-get-rtlsub,$1) $1),>> $$@;)
	@$$(call split-cmd,echo lappend search_path,$$(call dedup,$$(dir $$(call get,upf,$1))),>> $$@;)


	@echo "" >> $$@
	@echo set_app_var link_library {} >> $$@
	@$$(call split-cmd,										\
                 echo lappend link_library,								\
                    $(call get,lklib,$(call shallow-get,tech_cell_wrapper,$1))				\
                    $(if $(etm_syn_flow),$(call shallow-get,lklib,$(call clo-for-dc-get-rtlsub,$1) $1),	\
                                         $(call get,lklib,$1))						\
                    $(if $(etm_syn_flow),$(foreach m,$(call clo-for-dc-get-all-etm-synsub,$1),		\
                                                   $(call clo-for-dc-get-single-etm-lib,$m))),		\
                 >> $$@;)

	@echo "" >> $$@
	@echo set_app_var target_library {} >> $$@
	@$$(call split-cmd,						\
                 echo lappend target_library,				\
                 $(realpath $(call get,lklib,$(call shallow-get,stdcell,$1))),	\
                 >> $$@;)

	@echo "" >> $$@
	@echo 'set symbol_library {}' >> $$@
	@$$(call split-cmd,										\
                 echo lappend symbol_library,								\
                 $$(call dedup,$$(call get,symblib,$(call shallow-get,tech_cell_wrapper stdcell,$1))),	\
                 >> $$@)

	@echo "" >> $$@
	@echo 'set UPF_LIST {}' >> $$@
	@$(if $(enable_upf),$(foreach f,$(call shallow-get,upf,$1),echo lappend UPF_LIST $f >> $$@;))

	@echo "" >> $$@
	@echo 'set RTL_LIST {}' >> $$@
	@$$(call split-cmd,				\
                 echo lappend RTL_LIST,			\
                 $$(call clo-for-dc-all-rtlsrc,$1),	\
                 >> $$@;)

	@echo "" >> $$@
	@$(foreach f,$(mx_dc_setting) $(call shallow-get,sopflow_callback,$1),echo '#==$f' >> $$@;cat $f >> $$@;echo -e "\n\n" >> $$@;)


	@echo "" >> $$@
	@echo "source $(proc_qor_tcl)" >> $$@

	@echo "" >> $$@
	@echo "#== $(synopsys_setup_tcl)" >> $$@
	@cat $(synopsys_setup_tcl) >> $$@

endef

define vg-stat
$(foreach m,$1,$(call mx-vg-statistic-rule,$m))
endef

define mx-vg-statistic-rule
$(if $(__flow_debug__),$(info $0,$1))

vg_stat : $(syn_base)/$1/rpt/report_area.rpt

$(syn_base)/$1/rpt/report_area.rpt : $(mx_vg_stat_tcl)					\
                                     $(call clo-for-dc-get-single-synvg,$1,)
	$(run_eda_py)				\
            $(call makefile-var-to-run-eda-opt,$1)	\
            --flow-name dc_vgstat		\
            --module-name $1			\
            --dc-shell $(dc_shell)		\
            --directory $(syn_base)/$1		\
            --log $$(@D)/../log/vgstat.log	\
            --tcl-script $$<

endef

define vg-statistic-rule
$(if $(__flow_debug__),$(info vg-statistic-rule,$1,$2))

vg_stat : $(syn_base)/$1/rpt/report_area.rpt

$(syn_base)/$1/rpt/report_area.rpt : $(call shallow-get,synvg,$1)
	@echo $$@ : $$?
	@cd $(syn_base)/$1; $(dc_shell) -64bit -topo -f $(if $(ptg_flow),$(vg_statistic_tcl),$(mx_vg_stat_tcl)) $(if $(dc_verbose), | tee, >) log/vg_stat.log

endef

define gtech-synthesis
$(foreach m,$(call dedup,$1),$(call gtech-syn-internal,$m))
endef

define gtech-syn-internal
$(if $(__flow_debug__),$(info $0,$1,$2))

gtech : $(syn_base)/$1/rslt/$1.mapped.ddc 

$(call create-dir-rule,$(syn_base)/$1,rpt rslt log)
$(call mx-synthesis-sdc-rule,$1)
$(call gtech-synopsys_dc_setup-rule,$1)

$(syn_base)/$1/rslt/$1.mapped.ddc : $(mx_dc_tcl)						\
                                    $(syn_base)/$1/.synopsys_dc.setup				\
                                    $(syn_base)/$1/$1.sdc.tcl				\
			            $$(call shallow-get,sopflow_callback,$1)				\
			            $$(call get,lklib,$1)					\
                                    $(call get, phdr ihdr rtl pphdr,$1)

	@echo GTECH: $1
	@echo "$$@ : $$?"
	@$(if $(preview_run),echo "[Synthesis Pending]" >> $(syn_base)/$1/log/compile.log)
	$(run_dc)									\
             $(syn_base)								\
             "$$(call shallow-nonempty-get,bsub_resource,$1,$(default_bsub_resource))"	\
             $$(call shallow-nonempty-get,module_name,$1,$1)				\
             $(dc_shell)								\
	     $(mx_dc_tcl)								\
	     log/compile.log								\
             $(dc_verbose))


endef

define gtech-synopsys_dc_setup-rule
$(call overwrite-file-rule,$(syn_base)/$1/.synopsys_dc.setup)

$(syn_base)/$1/.synopsys_dc.setup.new : $(syn_base)/$1/.dir_flag $(mx_dc_setting) $(synopsys_setup_tcl) FORCE
	@rm -f $$@
	@echo "set exit_delete_filename_log_file false" >> $$@

	@echo "" >> $$@
	@echo "set FAB_PROCESS {$$(call get,fab_process,$1)}" >> $$@
	@echo 'set OPERATION_CONDITION {$$(call get,operation_condition,$1)}' >> $$@
	@echo 'set TECH_FILE {$$(call get,tech_file,$1)}' >> $$@
	@echo 'set MAP_FILE {$$(call get,map_file,$1)}' >> $$@
	@echo 'set TLUPLUS_MAX_FILE {$$(call get,tluplus_max_file,$1)}' >> $$@
	@echo "# module specific settings" >> $$@
	@echo 'set MODULE $$(call shallow-nonempty-get,module_name,$1,$1)' >> $$@
	@echo 'set DESIGN_NAME $$(call shallow-nonempty-get,design_name,$1,$1)' >> $$@
	@echo 'set COMPILE_STYLE {no_ultra}' >> $$@
	@echo 'set SRC_SDC {$$(call shallow-get,sdc,$1)}' >> $$@
	@echo 'set SDC_TCL $1.sdc.tcl' >> $$@
	@echo 'set IS_TOP {$$(call shallow-get,istop,$1)}' >> $$@
	@echo 'set LIBCELL_PATTERN {$$(call get,libcell_pattern,$1)}' >> $$@
	@echo 'set DT_LIBCELL_PATTERN {$$(call get,dt_libcell_pattern,$1)}' >> $$@
	@echo 'set EXTRA_SO_CELL_PATTERN {$$(call get,extra_so_cell_pattern,$1)}' >> $$@
	@echo 'set EXTRA_DT_CELL_PATTERN {$$(call get,extra_dt_cell_pattern,$1)}' >> $$@
	@echo 'set MEM_NAME_PATTERN {$$(call get,mem_name_pattern,$1)}' >> $$@
	@echo 'set HVT_LIB_PATTERN {$$(call get,hvt_lib_pattern,$1)}' >> $$@
	@echo 'set RVT_LIB_PATTERN {$$(call get,rvt_lib_pattern,$1)}' >> $$@
	@echo 'set LVT_LIB_PATTERN {$$(call get,lvt_lib_pattern,$1)}' >> $$@
	@echo 'set SLVT_LIB_PATTERN {$$(call get,slvt_lib_pattern,$1)}' >> $$@
	@echo 'set ULVT_LIB_PATTERN {$$(call get,ulvt_lib_pattern,$1)}' >> $$@
	@echo 'set CRITICAL_RANGE {$$(call get,critical_range,$1)}' >> $$@
	@echo 'set MACRO {$$(call get,macro,$1)}' >> $$@
	@echo 'set PARAMVALUE {$$(call shallow-get,paramvalue,$1)}' >> $$@
	@echo 'set USESYNCCELL {$$(call shallow-get,usesynccell,$1)}' >> $$@
	@echo 'set CHECK_FLOATING_INPUT {$$(call shallow-get,ude_check_floating_input,$1)}' >> $$@
	@echo 'set CHECK_FLOATING_OUTPUT {$$(call shallow-get,ude_check_floating_output,$1)}' >> $$@
	@echo 'set MAX_CORE $(call shallow-nonempty-get,dcmaxcore,$1,$(if $(strip $(syn_cores)),$(syn_cores),16))' >> $$@
	@echo 'set FORCE_MUX_MAPPING {$$(call shallow-get,force_mux_mapping,$1)}' >> $$@
	@echo 'set MULTIBIT {$$(call shallow-get,multibit,$1)}' >> $$@
	@echo 'set FORCE_MUX_INFER {$$(call shallow-get,force_mux_infer,$1)}' >> $$@
	@echo 'set ARRAY_MUX_PERCENTAGE {$$(call shallow-get,array_mux_percentage,$1)}' >> $$@
	@echo 'set SOPFLOW_CALLBACK {$$(call shallow-get,sopflow_callback,$1)}' >> $$@
	@echo 'set DC_KEEP_HIERARCHY {$$(call shallow-nonempty-get,dc_keep_hierarchy,$1,1)}' >> $$@
	@echo 'set HVT_RATIO {$$(call shallow-nonempty-get,hvt_ratio,$1,0)}' >> $$@
	@echo 'set RVT_RATIO {$$(call shallow-nonempty-get,rvt_ratio,$1,0)}' >> $$@
	@echo 'set LVT_RATIO {$$(call shallow-nonempty-get,lvt_ratio,$1,0)}' >> $$@
	@echo 'set SLVT_RATIO {$$(call shallow-nonempty-get,slvt_ratio,$1,0)}' >> $$@
	@echo 'set ULVT_RATIO {$$(call shallow-nonempty-get,ulvt_ratio,$1,0)}' >> $$@

	@echo "" >> $$@
	@echo 'set SUB_MODULES {}' >> $$@
	@echo 'set EXTSUB_MODULES {}' >> $$@
	@echo 'set EXTSUB_READ_STYLE {}' >> $$@

	@echo "" >> $$@
	@echo set_app_var mw_reference_library {} >> $$@
	@$$(call split-cmd,echo lappend mw_reference_library,$$(call get,mkway,$1),>> $$@;)

	@echo "" >> $$@
	@echo set_app_var search_path {} >> $$@
	@$$(call split-cmd,echo lappend search_path,$$(call get,idir ydir,$1),>> $$@;)


	@echo "" >> $$@
	@echo set_app_var link_library {} >> $$@
	@$$(call split-cmd,echo lappend link_library,$$(call get,lklib,$1),>> $$@;)

	@echo "" >> $$@
	@echo set_app_var target_library {gtech.db} >> $$@

	@echo 'set symbol_library {}' >> $$@
	@$$(call split-cmd,echo lappend symbol_library,			\
                           $$(call dedup,$$(call get,symblib,$1)),	\
                           >> $$@)

	@echo "" >> $$@
	@echo 'set UPF_LIST {}' >> $$@
	@$$(foreach f,$$(call get,upf,$1),echo lappend UPF_LIST $f >> $$@;)

	@echo "" >> $$@
	@echo 'set RTL_LIST {}' >> $$@
	@$$(call split-cmd,				\
                 echo lappend RTL_LIST,			\
                 $$(call get,phdr rtl pphdr,$1),	\
                 >> $$@;)

	@echo "" >> $$@
	@$(foreach f,$(mx_dc_setting) $(call shallow-get,sopflow_callback,$1),echo '#==$f' >> $$@;cat $f >> $$@;echo -e "\n\n" >> $$@;)


	@echo "" >> $$@
	@echo "#== $(synopsys_setup_tcl)" >> $$@
	@cat $(synopsys_setup_tcl) >> $$@

endef

define dc-elab
$(foreach m,$(call dedup,$1),$(call dc-elab-internal,$m))
endef

define dc-elab-internal
$(if $(__flow_debug__),$(info $0,$1,$2))

dc_elab : $(syn_base)/$1/rslt/$(call shallow-nonempty-get,design_name,$1,$1).unmapped.ddc

$(call create-dir-rule,$(syn_base)/$1,rpt rslt log)
$(call mx-synthesis-sdc-rule,$1)
$(call mx-synopsys_dc_setup-rule,$1,dc_elab_only)
$(call synthesis-rtlsrc-sha1sum,$1)

$(syn_base)/$1/rslt/$(call shallow-nonempty-get,design_name,$1,$1).unmapped.ddc : $(mx_dc_tcl)	\
                                    $(syn_base)/$1/.synopsys_dc.setup				\
                                    $(syn_base)/$1/$1.sdc.tcl					\
				    $(syn_base)/$1/.$1.rtl.changeset				\
			            $$(call shallow-get,sopflow_callback,$1)				\
			            $$(call shallow-get,upf,$1)					\
			            $$(call get,lklib tglib,$1)					\
                                    $(if $2,,$(foreach m,$(call clo-for-dc-get-all-synsub,$1),	\
                                             $(call shallow-get,synvg,$m)))

	@echo DC elaborate: $1
	@echo "$$@ : $$?\n`cat $(syn_base)/$1/.$1.rtl.changeset`" 
	@$(if $(preview_run),echo "[Synthesis Pending]" >> $(syn_base)/$1/log/compile.log)
	$(run_eda_py)				\
            $(call makefile-var-to-run-eda-opt,$1)	\
            --flow-name dc_syn			\
            --module-name $1			\
            --dc-shell $(dc_shell)		\
            --directory $(syn_base)/$1		\
            --log $$(@D)/../log/compile.log	\
            --tcl-script $$<

endef

vc_base=$(SIGNOFF)/vc_static
synopsys_vcst_proc_tcl=$(sop_base)/tcl/synopsys_vcst_proc.tcl
vc_lp_tcl=$(sop_base)/tcl/vc_lp.tcl
vc_lp_restart_tcl=$(sop_base)/tcl/vc_lp_restart.tcl		
vc_lint_tcl=$(sop_base)/tcl/vc_lint.tcl
vc_cdc_tcl=$(sop_base)/tcl/vc_cdc.tcl
vc_rdc_tcl=$(sop_base)/tcl/vc_rdc.tcl
vc_cdc_rdc_setting=$(sop_base)/tcl/vc_cdc_rdc_setting.tcl

hierarchical_flow ?= 1
batch_mode=1
vc_static_allow_warning=1

use_sam_flow=0
ifneq ($(filter vc_lp,$(MAKECMDGOALS)),)
ifneq ($(filter netlist pgnetlist,$(lp_check_stage)),)
ifeq ($(hierarchical_flow),1)
use_sam_flow=1
endif
else
hierarchical_flow = 0
endif
endif

define synopsys_vcst_setup-rule
$(call overwrite-file-rule,$(vc_base)/$2/.synopsys_vcst.setup)
$(vc_base)/$2/.synopsys_vcst.setup.new : $(vc_base)/$2/.dir_flag FORCE										\
                                         $(call get,lklib,$(call get,tech_cell_wrapper stdcell,$1))						\
                                         $(if $(etm_syn_flow),$(call shallow-get,lklib,$(call clo-for-dc-get-rtlsub,$1) $1), )			\
                                         $(call get,lklib,$1)											\
                                         $(if $(etm_syn_flow),											\
	                                      $(foreach m,$(call clo-for-dc-get-all-etm-synsub,$1),$(call clo-for-dc-get-single-etm-lib,$m)))
	@rm -f $$@
	@echo set IS_CDC_CHECK {1} >> $$@
	@echo set IS_SYN {1} >> $$@
	@echo set MODULE_NAME $2 >> $$@
	@echo set SDC_DEBUG_EN {$(sdc_debug_en)} >> $$@
	@echo set ENABLE_SET_DATA_CHECK {$(enable_set_data_check)} >> $$@
	@echo set FLATTEN {1} >> $$@
	@echo set PROJECT_HOME {$(PROJECT_HOME)} >> $$@
	@echo set USE_DW_LIB {$(call get,use_dw_lib,$1)} >> $$@
	@echo set DW_LIB_PATH {$(vc_base)/dw_lib} >> $$@
	@echo set DC_HOME {$(DC_HOME)} >> $$@
	@echo set CHECK_STAGE {$(lp_check_stage)} >> $$@
	@echo set CHECK_POINT {$(lp_check_point)} >> $$@
	@echo set ETM_SYN_FLOW {$(etm_syn_flow)} >> $$@
	@echo set IS_ETMBLK {$(call shallow-get,etmblk,$1)} >> $$@
	@echo set SUB_ETM_MODULES {$(foreach m,$(call clo-for-dc-get-all-etm-synsub,$1),$(call get-module_name,$m))} >> $$@
	@echo set SUB_NON_ETM_MODULES {$(foreach m,$(call clo-for-dc-get-all-non-etm-synsub,$1),$(call get-module_name,$m))} >> $$@
	@echo set ENABLE_WAIVER_MERGE {$(enable_waiver_merge)} >> $$@
	@echo set SUB_LP_WAIVERS {$(foreach m,$(call get-all-vclp-sub,$1),$(call shallow-get,lp_waiver,$m) $(call shallow-get,lp_merged_waiver,$m))} >> $$@
	@echo set LINT_CORE_NUM {$(call shallow-nonempty-get,lint_core_num,$1,8)} >> $$@
	@echo set SUB_LINT_MODULES {$(foreach m,$(call qget,,$1,lint_waiver,,exclude_self),$(call get-module_name,$m))} >> $$@
	@echo set SUB_CDC_MODULES {$(foreach m,$(call qget,,$1,cdc_waiver,,exclude_self),$(call get-module_name,$m))} >> $$@
	@echo set SUB_RDC_MODULES {$(foreach m,$(call qget,,$1,rdc_waiver,,exclude_self),$(call get-module_name,$m))} >> $$@
	@echo set SUB_SYN_MODULES {$(foreach m,$(call get-all-vclp-sub,$1),$(call get-module_name,$m))} >> $$@
	@echo set COMMON_LP_WAIVERS {$(call get,common_lp_waiver,$1)} >> $$@
	@echo set LP_WAIVERS {$(call shallow-get,lp_waiver,$1)} >> $$@	
	@echo set GLOBAL_LINT_WAIVERS {$(global_lint_waivers)} >> $$@
	@echo set COMMON_LINT_WAIVERS {$(call get,common_lint_waiver,$1)} >> $$@
	@echo set LINT_WAIVERS {$(call shallow-get,lint_waiver,$1)} >> $$@
	@echo set COMMON_CDC_WAIVERS {$(call get,common_cdc_waiver,$1)} >> $$@
	@echo set COMMON_RDC_WAIVERS {$(call get,common_rdc_waiver,$1)} >> $$@

ifeq ($(etm_syn_flow),1)
	@echo set CDC_WAIVERS {$(call shallow-get,cdc_waiver,$1 $(call clo-for-sg-nonetm-sub,$1))} >> $$@
	@echo set RDC_WAIVERS {$(call shallow-get,rdc_waiver,$1 $(call clo-for-sg-nonetm-sub,$1))} >> $$@
else
	@echo set CDC_WAIVERS {$(if $(call shallow-get,flat_cdc_waiver,$1),$(call shallow-get,flat_cdc_waiver,$1),$(call get,cdc_waiver,$1))} >> $$@
	@echo set RDC_WAIVERS {$(if $(call shallow-get,flat_rdc_waiver,$1),$(call shallow-get,flat_rdc_waiver,$1),$(call get,rdc_waiver,$1))} >> $$@
endif

	@echo set HIERARCHICAL_FLOW {$(hierarchical_flow)}  >> $$@
	@echo set COMMON_SETTING {$(vc_common_setting)}  >> $$@
	@echo set LP_SETTING {$(vc_lp_setting)}  >> $$@	
ifeq ($(lint_blackbox),yes)
	@echo set LINT_SETTING {$(call get,lint_setting,$1)} >> $$@
else
	@echo set LINT_SETTING {$(lint_setting)} >> $$@
endif
	@echo set CDC_RDC_SETTING {$(vc_cdc_rdc_setting)}  >> $$@
	@echo set SDC {$(if $(call shallow-get,vcst_sdc,$1),$(call shallow-get,vcst_sdc,$1),$(call shallow-get,sdc,$1))} >> $$@
#	@echo set FLAT_SDC {$(call shallow-get,flat_sdc,$1)} >> $$@
	@echo set SGDC {$(call shallow-get,sgdc,$1)} >> $$@
	@echo set COMMON_SGDC {$(call get,common_sgdc,$1)} >> $$@
	@echo set BATCH_MODE {$(batch_mode)} >> $$@
	@echo set search_path {} >> $$@
	@echo set SOPFLOW_CALLBACK {$$(call shallow-get,sopflow_callback,$1)} >> $$@
	@echo set TOP_SYNVG {$(call clo-for-dc-get-single-synvg,$1)} >> $$@
	@echo set SYNVG_LIST {} >> $$@
	@$$(call split-cmd,							\
                 echo lappend SYNVG_LIST,					\
	         $(foreach m,$(if $(filter $(use_sam_flow),1),				\
                                  $(call get-all-vclp-sub,$1),	\
                                  $(call qget,,$1,synblk,,exclude_self)),	\
                              $(call clo-for-dc-get-single-synvg,$m)),		\
	         >> $$@;)
	@$$(call split-cmd,echo lappend search_path,$$(call get,idir,$1),>> $$@;)
	@$(if $(filter netlist pgnetlist,$(lp_check_stage)),$$(call split-cmd,echo lappend search_path,$$(call dedup,$$(dir $$(call get,prime_upf,$1))),>> $$@;))
	@$(if $(filter upf rtl netlist pgnetlist,$(lp_check_stage)),$$(call split-cmd,echo lappend search_path,$$(call dedup,$$(dir $$(call get,upf,$1))),>> $$@;))
	@$(if $(filter netlist pgnetlist,$(lp_check_stage)),echo lappend search_path $(PROJECT_HOME)/upf/upf_wrapper >> $$@)

	@echo set link_library {} >> $$@
	@$$(call split-cmd,										\
                 echo lappend link_library,								\
                   $(call get,lklib,$(call get,tech_cell_wrapper stdcell,$1))			\
                   $(if $(etm_syn_flow),$(call shallow-get,lklib,$(call clo-for-dc-get-rtlsub,$1) $1), )\
                   $(call get,lklib,$1)						\
                   $(if $(etm_syn_flow),								\
	                $(foreach m,$(call clo-for-dc-get-all-etm-synsub,$1),				\
                                    $(call clo-for-dc-get-single-etm-lib,$m)))	         		\
                   $(if $(etm_syn_flow),$(call shallow-get,lklib,$(call clo-for-dc-get-all-etm-synsub,$1) $1)),	\
	         >> $$@;)
	@$(foreach f,$(call shallow-get,sopflow_callback,$1),echo '#==$f' >> $$@;cat $f >> $$@;echo -e "\n\n" >> $$@;)

	@echo '' >> $$@
	@echo '#== $(synopsys_vcst_proc_tcl)' >> $$@
	@cat $(synopsys_vcst_proc_tcl) >> $$@

endef

define vcst-filelist-rule
$(call overwrite-file-rule,$(vc_base)/$2/vlog.filelist)
$(vc_base)/$2/vlog.filelist.new: $(vc_base)/$2/.dir_flag FORCE
	@rm -f $$@
	@echo -kdb >> $$@
	@echo +lint=PCWM >> $$@
	@echo +lint=TFIPC-L >> $$@
	@$(foreach d,$(call get,idir,$1) $(call clo-for-vcs-get-flow-idir,$1),echo '+incdir+$d' >> $$@;)
	@$(foreach d,$(call get,macro,$1) $(call clo-for-dc-get-flow-macro,$1),echo '+define+$d' >> $$@;)
	@echo '$(call clo-for-vcs-opt-ydir,$1)' >> $$@
	@$(if $(use_mda),echo '+define+USE_MDA' >> $$@)
	@$$(call split-cmd,echo ,$(if $(strip $(use_synvg)),$(call get,phdr synvg,$1),$(if $(strip $(use_prvg)),$(call get,phdr prvg,$1),$(call get,phdr rtl pphdr,$1))),>> $$@;)
endef

define vc-lp
$(foreach m,$(if $(skip_sub),$1,$(call dedup,$(call qget,,$1,synblk) $1)),	\
          $(call vc-lp-rule,$m,$(call shallow-nonempty-get,module_name,$m,$m),$(or $(skip_sub), $(filter $(use_sam_flow),0))))
endef

define vc-lp-rule
.PHONY : vc_lp/$2 vc_lp/clean/$2
vc_lp : vc_lp/$2
vc_lp/$2 : $(vc_base)/$2/.lp_pass
vc_lp/clean : vc_lp/clean/$2

$(if $(no_auto_cell_wrapper),,$(call check-dcsyn-stdcell-lib,$1))
$(if $(no_auto_cell_wrapper),,$(call check-cell-wrapper,$1))


$(vc_base)/$2/.lp_pass :   $(vc_lp_tcl)							\
                           $(vc_lp_restart_tcl)						\
	                   	$(vc_base)/$2/.lp_pre_sam_pass			\
						$(vc_base)/$2/.synopsys_vcst.setup				\
                           $(vc_base)/$2/vlog.filelist					\
                           $(if $(call get,use_dw_lib,$1),$(vc_base)/.dw_lib.done)	\
                           $(call clo-for-sg-all-src,$1)				\
                           $(vc_common_setting)						\
	                   $(call get,common_lp_waiver,$1)				\
					   $(if $(filter netlist,$(lp_check_stage)),$(if $3,,$(foreach m,$(call qget,,$1,synblk,,exclude_self),$(vc_base)/$m/rslt/$m/$m/verilog/$m_SNPS_VCSTATIC_INM_abstract))) \
	                   $(call shallow-get,lp_waiver,$1)				\
			   $(call clo-for-vclp-all-depend-file,$1)			\
                           $(vc_base)/$2/.dir_flag

	@$(if $(check_flow_result),,rm -f $$@)
	@$(if $(check_flow_result),,echo $$@ : $$?)
	@$(run_eda_py)							\
            $(call makefile-var-to-run-eda-opt,$1)			\
            $(if $(check_flow_result),--check-result)			\
            --flow-name vc_lp						\
            --module-name $2						\
            --directory $(vc_base)/$2					\
            --log $$(@D)/log/vc_lp.log					\
            --tcl-script $$<						\
	    	$(if $(filter $(use_sam_flow),0),$(if $(filter lp,$(lp_check_point)),,--vc_lp_restart_tcl $(vc_lp_tcl)+$(vc_lp_restart_tcl))) \
			--	\
			$(if $(filter $(use_sam_flow),0),-x "set SAM_FLOW 0",-x "set SAM_FLOW 1")
	@$(if $(filter $(use_sam_flow),0),,cp $(vc_base)/$2/rpt/report_lp.rpt $(vc_base)/$2/rpt/sam_report_lp.rpt)
	@$(if $(filter $(use_sam_flow),0),,mv $(vc_base)/$2/rpt/report_lp_before.rpt $(vc_base)/$2/rpt/report_lp.rpt)
	@$(if $(filter $(use_sam_flow),0),,if [ ! -e .lp_pre_sam_pass ] && [ -e $$@ ]; then rm $$@; fi)



ifeq ($(use_sam_flow),0)
$(vc_base)/$2/.lp_pre_sam_pass:
	@echo '[Info]: Run in flatten mode'


else
$(vc_base)/$2/rslt/$2/$2/verilog/$2_SNPS_VCSTATIC_INM_abstract : $(vc_base)/$2/.lp_pass
$(vc_base)/$2/.lp_pre_sam_pass :   $(vc_lp_tcl)							\
                           $(vc_lp_restart_tcl)						\
						$(vc_base)/$2/.synopsys_vcst.setup				\
                           $(vc_base)/$2/vlog.filelist					\
                           $(if $(call get,use_dw_lib,$1),$(vc_base)/.dw_lib.done)	\
                           $(call clo-for-sg-all-src,$1)				\
                           $(vc_common_setting)						\
	                   $(call get,common_lp_waiver,$1)				\
					   $(if $(filter netlist,$(lp_check_stage)),$(if $3,,$(foreach m,$(call qget,,$1,synblk,,exclude_self),$(vc_base)/$m/rslt/$m/$m/verilog/$m_SNPS_VCSTATIC_INM_abstract))) \
	                   $(call shallow-get,lp_waiver,$1)				\
			   $(call clo-for-vclp-all-depend-file,$1)			\
                           $(vc_base)/$2/.dir_flag

	@echo '[Info]: Run the check before abstracting SAM model'
	@$(if $(check_flow_result),,rm -f $$@)
	@$(if $(check_flow_result),,echo $$@ : $$?)
	@$(run_eda_py)							\
			$(call makefile-var-to-run-eda-opt,$1)			\
            $(if $(check_flow_result),--check-result)			\
            --flow-name vc_lp						\
            --module-name $2						\
            --directory $(vc_base)/$2					\
            --log $$(@D)/log/vc_lp.log					\
            --tcl-script $$<						\
	    	$(if $(filter lp,$(lp_check_point)),,--vc_lp_restart_tcl $(vc_lp_tcl)+$(vc_lp_restart_tcl)) \
			--vc_lp_check_flow pre_sam \
			--	\
			-x "set SAM_FLOW 0"
	@mv $(vc_base)/$2/rpt/report_lp.rpt $(vc_base)/$2/rpt/report_lp_before.rpt

endif

$(call synopsys_vcst_setup-rule,$1,$2)

$(call vcst-filelist-rule,$1,$2)

$(call create-dir-rule,$(vc_base)/$2,rpt rslt log)

vc_lp/clean/$2 : FORCE
	@rm -f $(vc_base)/$2/.lp_pass
endef

define vc-lint
$(foreach m,$(if $(skip_sub),$1,$(call dedup,$(call qget,,$1,lint_waiver) $1)),	\
          $(call vc-lint-rule,$m,$(call shallow-nonempty-get,module_name,$m,$m)))
endef

define vc-lint-rule
.PHONY : vc_lint/$2 vc_lint/clean/$2
vc_lint : vc_lint/$2
vc_lint/$2 : $(vc_base)/$2/.lint_pass
vc_lint/clean : vc_lint/clean/$2

$(if $(no_auto_cell_wrapper),,$(call check-dcsyn-stdcell-lib,$1))
$(if $(no_auto_cell_wrapper),,$(call check-cell-wrapper,$1))

$(vc_base)/$2/.lint_pass : $(vc_lint_tcl)						\
                           $(vc_base)/$2/.synopsys_vcst.setup				\
                           $(vc_base)/$2/vlog.filelist					\
                           $(if $(call get,use_dw_lib,$1),$(vc_base)/.dw_lib.done)	\
                           $(call clo-for-sg-all-src,$1)				\
                           $(vc_common_setting)						\
	                   $(call get,common_lint_waiver,$1)				\
	                   $(call shallow-get,lint_waiver,$1)				\
                           $(vc_base)/$2/.dir_flag

	@$(if $(check_flow_result),,rm -f $$@)
	@$(if $(check_flow_result),,echo $$@ : $$?)
	@$(run_eda_py)							\
            $(call makefile-var-to-run-eda-opt,$1)				\
            $(if $(check_flow_result),--check-result)			\
            --flow-name vc_lint						\
            --module-name $2						\
            --directory $(vc_base)/$2					\
            --log $$(@D)/log/vc_lint.log				\
            --tcl-script $$<

$(call synopsys_vcst_setup-rule,$1,$2)

$(call vcst-filelist-rule,$1,$2)

$(call create-dir-rule,$(vc_base)/$2,rpt rslt log)

vc_lint/clean/$2 : FORCE
	@rm -f $(vc_base)/$2/.lint_pass
endef

define vc-cdc
$(foreach m,$(if $(skip_sub),$1,$(call dedup,$(call qget,,$1,cdc_waiver) $1)),	\
          $(call vc-cdc-rule,$m,$(call shallow-nonempty-get,module_name,$m,$m)))
endef

define vc-cdc-rule
.PHONY : vc_cdc/$2 vc_cdc/clean/$2
vc_cdc : vc_cdc/$2
vc_cdc/$2 : $(vc_base)/$2/.cdc_pass
vc_cdc/clean : vc_cdc/clean/$2

$(if $(no_auto_cell_wrapper),,$(call check-dcsyn-stdcell-lib,$1))
$(if $(no_auto_cell_wrapper),,$(call check-cell-wrapper,$1))


ifeq ($(etm_syn_flow),1)

$(vc_base)/$2/.cdc_pass :			\
             $(vc_cdc_tcl)						\
             $(vc_base)/$2/.synopsys_vcst.setup				\
             $(vc_base)/$2/vlog.filelist				\
             $(if $(call get,use_dw_lib,$1),$(vc_base)/.dw_lib.done)	\
             $(call clo-for-sg-all-src,$1)				\
             $(vc_common_setting)					\
             $(vc_cdc_rdc_setting)					\
             $(call shallow-get,common_cdc_waiver,$1)			\
             $(call shallow-get,cdc_waiver,$1 $(call clo-for-sg-nonetm-sub,$1))

	@$(if $(check_flow_result),,rm -f $$@)
	@$(if $(check_flow_result),,echo $$@ : $$?)
	$(run_eda_py)					\
            $(call makefile-var-to-run-eda-opt,$1)	\
            $(if $(check_flow_result),--check-result)	\
            --flow-name vc_cdc				\
            --module-name $2				\
            --directory $(vc_base)/$2			\
            --log $(vc_base)/$2/log/vc_cdc.log		\
            --tcl-script $$<
else
ifeq ($(hierarchical_flow),1)

$(vc_base)/$2/.cdc_pass : $(vc_base)/$2/rslt/$2/abstract_module_info.xml

$(vc_base)/$2/rslt/$2/abstract_module_info.xml :			\
             $(vc_cdc_tcl)						\
             $(vc_base)/$2/.synopsys_vcst.setup				\
             $(vc_base)/$2/vlog.filelist				\
             $(if $(call get,use_dw_lib,$1),$(vc_base)/.dw_lib.done)	\
             $(call clo-for-sg-all-src,$1)				\
             $(vc_common_setting)					\
             $(vc_cdc_rdc_setting)					\
             $(call shallow-get,common_cdc_waiver,$1)			\
             $(call shallow-get,cdc_waiver,$1)				\
             $(foreach m,$(call qget,,$1,cdc_waiver,,exclude_self),	\
                       $(vc_base)/$m/rslt/$m/abstract_module_info.xml)

	@$(if $(check_flow_result),,rm -f $$@)
	@$(if $(check_flow_result),,echo $$@ : $$?)
	$(run_eda_py)					\
            $(call makefile-var-to-run-eda-opt,$1)	\
            $(if $(check_flow_result),--check-result)	\
            --flow-name vc_cdc				\
            --module-name $2				\
            --hierarchical_flow				\
            --directory $(vc_base)/$2			\
            --log $(vc_base)/$2/log/vc_cdc.log		\
            --tcl-script $$< 

else
$(vc_base)/$2/.cdc_pass : 						\
             $(vc_cdc_tcl)						\
             $(vc_base)/$2/.synopsys_vcst.setup				\
             $(vc_base)/$2/vlog.filelist				\
             $(if $(call get,use_dw_lib,$1),$(vc_base)/.dw_lib.done)	\
             $(call clo-for-sg-all-src,$1)				\
             $(vc_common_setting)					\
             $(vc_cdc_rdc_setting)					\
             $(call shallow-get,common_cdc_waiver,$1)			\
             $(call get,cdc_waiver,$1)

	@$(if $(check_flow_result),,rm -f $$@)
	@$(if $(check_flow_result),,echo $$@ : $$?)
	@$(run_eda_py)					\
            $(call makefile-var-to-run-eda-opt,$1)	\
            $(if $(check_flow_result),--check-result)	\
            --flow-name vc_cdc				\
            --module-name $2				\
            --directory $(vc_base)/$2			\
            --log $$(@D)/log/vc_cdc.log			\
            --tcl-script $$< 

endif
endif

$(call synopsys_vcst_setup-rule,$1,$2)

$(call vcst-filelist-rule,$1,$2)

$(call create-dir-rule,$(vc_base)/$2,rpt rslt log)

vc_cdc/clean/$2 : FORCE
	@rm -f $(vc_base)/$2/.cdc_pass
endef

define vc-rdc
$(foreach m,$(if $(skip_sub),$1,$(call dedup,$(call qget,,$1,rdc_waiver) $1)),	\
          $(call vc-rdc-rule,$m,$(call shallow-nonempty-get,module_name,$m,$m)))
endef

define vc-rdc-rule
.PHONY : vc_rdc/$2 vc_rdc/clean/$2
vc_rdc : vc_rdc/$2
vc_rdc/$2 : $(vc_base)/$2/.rdc_pass
vc_rdc/clean : vc_rdc/clean/$2

$(if $(no_auto_cell_wrapper),,$(call check-dcsyn-stdcell-lib,$1))
$(if $(no_auto_cell_wrapper),,$(call check-cell-wrapper,$1))

$(vc_base)/$2/.rdc_pass : $(vc_rdc_tcl)							\
                          $(vc_base)/$2/.synopsys_vcst.setup				\
                          $(vc_base)/$2/vlog.filelist					\
                          $(if $(call get,use_dw_lib,$1),$(vc_base)/.dw_lib.done)	\
                          $(call clo-for-sg-all-src,$1)					\
                          $(vc_common_setting)						\
                          $(vc_cdc_rdc_setting)						\
                          $(call shallow-get,common_rdc_waiver,$1)			\
                          $(call shallow-get,rdc_waiver,$1)

	@$(if $(check_flow_result),,rm -f $$@)
	@$(if $(check_flow_result),,echo $$@ : $$?)
	@$(run_eda_py)							\
            $(call makefile-var-to-run-eda-opt,$1)				\
            $(if $(check_flow_result),--check-result)			\
            --flow-name vc_rdc						\
            --module-name $2						\
            --directory $(vc_base)/$2					\
            --log $$(@D)/log/vc_rdc.log					\
            --tcl-script $$< 


$(call synopsys_vcst_setup-rule,$1,$2)

$(call vcst-filelist-rule,$1,$2)

$(call create-dir-rule,$(vc_base)/$2,rpt rslt log)

vc_rdc/clean/$2 : FORCE
	@rm -f $(vc_base)/$2/.rdc_pass
endef

define dw-lib-rule
$(vc_base)/.dw_lib.done : $(vc_base)/dw_lib_cmd.tcl
	@mkdir -p $$(@D)
	$(run_eda_py)					\
              $(call makefile-var-to-run-eda-opt,$1)	\
              --flow-name vc_dwlib			\
              --module-name dw_analyze			\
              --directory $$(@D)			\
              --tcl-script $$<				\
              --log=$(vc_base)/vc_dwlib_build.log

$(call overwrite-file-rule,$(vc_base)/dw_lib_cmd.tcl)

$(vc_base)/dw_lib_cmd.tcl.new : FORCE
	@$(mkdir) $$(@D)
	@rm -f $$@
	@echo '# Analyze dw_lib for $(shell which vc_static_shell)' >> $$@
	@echo 'dw_analyze -dwroot $(DC_HOME) dw_lib' >> $$@
	@echo 'quit' >> $$@
endef

# Enable dw-lib-rule by defualt
$(eval $(call dw-lib-rule))

define run-vc_fca-compile
$(call set-cell-wrapper-mod,$1)

vc_fca: $(SIGNOFF)/vc_fca/$1/$1.unr.el
$(SIGNOFF)/vc_fca/$1/$1.unr.el : $(SIGNOFF)/vc_fca/$1/vcs_filelist $(SIGNOFF)/vc_fca/$1/run.tcl \
							  $(call clo-for-vcs-all-depend-file,$1)
	@$(run_eda_py)	\
		$(call makefile-var-to-run-eda-opt)	\
              --flow-name vc_fca				\
              --module-name $(call shallow-nonempty-get,module_name,$1,$1)	\
              --directory $$(@D)						\
              --log vcfca.log							

$(call gen-vc_fca-filelist,$1)

$(call overwrite-file-rule,$(SIGNOFF)/vc_fca/$1/run.tcl)
$(SIGNOFF)/vc_fca/$1/run.tcl.new : FORCE
	@rm -f $$@
	@echo set_fml_appmode COV >>$$@
	@echo set_fml_var fml_cov_gen_trace on >>$$@
	@echo set_fml_var fml_cov_tgl_input_port on >>$$@
	@echo set_fml_var fml_cov_enable_int_unr on >>$$@
	@echo set_fml_var fml_max_time 240H >>$$@
	@echo set_fml_var fml_max_mem 64GB >>$$@
	@echo set design $1 >>$$@
	@echo read_file -top $1 -format sverilog \
    	-vcs {-f $(SIGNOFF)/vc_fca/$1/vcs_filelist} -cov line+fsm_state+fsm_trans+cond+tgl >>$$@
	@echo analyze -format sverilog \
    	-vcs {-f $(SIGNOFF)/vc_fca/$1/vcs_filelist} >>$$@
	@echo check_fv -block >>$$@
	@echo report_fv -list > $(SIGNOFF)/vc_fca/$1/results.txt >>$$@
	@echo save_covdb -name cov -status covered -overwrite >>$$@
	@echo save_cov_exclusion -file $1.unr.el >>$$@
	@echo save_session -session batch_results.session >>$$@


endef

define gen-vc_fca-filelist
$(call check-dcsyn-stdcell-lib,$1)
$(call check-cell-wrapper,$1)


$(SIGNOFF)/vc_fca/$1/vcs_filelist.new : FORCE
	@rm -f $$@
	@mkdir -p $$(@D)
	@$$(call split-cmd,echo ,									\
                 $(call clo-for-vcs-opt,$(call shallow-get,stdcell tech_cell_wrapper,$1) $1)		\
                 $(call clo-for-vcs-file,$(call shallow-get,stdcell tech_cell_wrapper,$1) $1), >> $$@;)

$(call overwrite-file-rule,$(SIGNOFF)/vc_fca/$1/vcs_filelist)
endef

sg_base=$(SIGNOFF)/sg
sg_project_common=$(sop_base)/tcl/sg_project_common.tcl

define sg-check
$(foreach m,$(if $(skip_sub),$1,$(call dedup,$(call qget,,$1,etmblk) $1)),	\
    $(call sg-check-rule,$m,$(call shallow-nonempty-get,module_name,$m,$m)))
endef

#sg_goals=constraints/sdc_audit,constraints/sdc_check,constraints/sdc_redundancy,constraints/sdc_exception_struct,txv_verification/fp_mcp_verification

sg_goal_opt = 

enable_sg_sdc_goal=1
#0,sdc_audit,sdc_check,sdc_exception_struct,sdc_redundancy,fp_mcp_verification
#1,sdc_audit
#2,sdc_check
#3,sdc_exception_struct
#4,sdc_redundancy
#5,fp_mcp_verification
enable_sg_sdc_num=0
ifeq ($(enable_sg_sdc_goal),1)
sg_goal_opt += --enable-sg-sdc-goal --enable-sg-sdc-num=$(enable_sg_sdc_num)
endif

enable_sg_cdc_goal=0
ifeq ($(enable_sg_cdc_goal),1)
sg_goal_opt += --enable-sg-cdc-goal
endif

enable_sg_dft_goal=0
ifeq ($(enable_sg_dft_goal),1)
sg_goal_opt += --enable-sg-dft-goal
endif

define sg-check-rule
$(call create-dir-rule,$(sg_base)/$2,rpt rslt log)

# @echo 'bsub -Is spyglass -project $$< -batch -goal "$(sg_goals)"' > sg_sdc.cmd
# cd $$(@D) && bsub -Is spyglass -project $$< -batch -goal "$(sg_goals)" | tee log/sg.log

sg_check : $(sg_base)/$2/.sg_pass
$(sg_base)/$2/.sg_pass : $(sg_base)/$2/$2.prj $(sg_base)/$2/$2.sgdc $(sg_base)/$2/$2.post.sdc $(sg_project_common) \
	                     $(call clo-for-sg-get-rtl,$1)
	@$(run_eda_py)					\
            $(call makefile-var-to-run-eda-opt,$1)	\
            $(if $(check_flow_result),--check-result)	\
            --flow-name sg_check			\
            --module-name $2				\
            --directory $(sg_base)/$2			\
            --log $$(@D)/log/sg.log			\
            --tcl-script $$<				\
            $(sg_goal_opt)


$(call overwrite-file-rule,$(sg_base)/$2/$2.prj)
$(sg_base)/$2/$2.prj.new : $(sg_base)/$2/.dir_flag FORCE
	@rm -f $$@
	@echo set_option define {$(call clo-for-dc-get-rtl-macro,$1) $(call clo-for-dc-get-flow-macro,$1) SG_CHECK} >> $$@
	@$$(call split-cmd,echo set_option incdir ,														\
                                $(if $(etm_syn_flow),$(call shallow-get,idir ydir,$(call shallow-get,tech_cell_wrapper,$1) $(call clo-for-dc-get-rtlsub,$1)),	\
                                     $(call get,idir ydir,$1)),>> $$@;)
	@$$(call split-cmd,										\
                 echo read_file -type gateslibdb ,							\
                    $(call get,lklib,$(call shallow-get,tech_cell_wrapper,$1))				\
                    $(if $(etm_syn_flow),$(call shallow-get,lklib,$(call clo-for-dc-get-rtlsub,$1) $1),	\
                                         $(call get,lklib,$1))						\
                    $(if $(etm_syn_flow),$(foreach m,$(call clo-for-dc-get-all-etm-synsub,$1),		\
                                                   $(call clo-for-dc-get-single-etm-lib,$m))),		\
                 >> $$@;)

	@$$(call split-cmd,				\
                 echo read_file -type hdl,		\
                 $$(call clo-for-sg-get-rtl,$1),	\
                 >> $$@;)

	@echo read_sdc_data -top $1 $(sg_base)/$2/$2.post.sdc >> $$@
	@echo read_file -type sgdc $2.sgdc  >> $$@
	@echo read_file -type waiver $(sop_base)/rtl/sg_check/common_waiver.awl >> $$@

	@echo set_option top $2 >> $$@

	@echo " " >> $$@
	@echo "#== $(sg_project_common)" >> $$@
	@cat $(sg_project_common) >> $$@

$(call overwrite-file-rule,$(sg_base)/$2/$2.sgdc)
$(sg_base)/$2/$2.sgdc.new : $(sg_base)/$2/.dir_flag FORCE
	@rm -f $$@
	@echo current_design $2 >> $$@

$(call overwrite-file-rule,$(sg_base)/$2/$2.post.sdc)
$(sg_base)/$2/$2.post.sdc.new : $(sg_base)/$2/.dir_flag FORCE
	@rm -f $$@
	@echo set IS_SG_CHECK 1 >> $$@
	@echo source $(call shallow-get,sdc,$1) >> $$@

endef

ptshell_base = $(SIGNOFF)/ptshell
sdc_check_tcl = $(sop_base)/tcl/sdc_check.tcl
gca_check_tcl = $(sop_base)/tcl/gca_check.tcl
cons_param_tcl = $(sop_base)/tcl/cons_param.tcl
synopsys_pt_proc_tcl = $(sop_base)/tcl/synopsys_pt_proc.tcl

pt_exit_on_error ?= 0

run_ptchk = $(sop_base)/bin/run_ptchk.sh

define ptgca-rule
$(foreach m,$(call dedup,$(if $(skip_sub),,$(call qget,,$1,synblk,,exclude_self)) $1), \
            $(call ptgca-rule-internal,$m,$(call shallow-nonempty-get,module_name,$m,$m)))
endef

ptgca_base = $(SIGNOFF)/ptgca

define ptgca-rule-internal
$(if $(__flow_debug__),$(info $0,$1))
.PHONY : $1_ptgca
ptgca : $1_ptgca
$1_ptgca : $(ptgca_base)/$1/rslt/$1.session

$(if $(no_auto_cell_wrapper),,$(call check-dcsyn-stdcell-lib,$1))
$(if $(no_auto_cell_wrapper),,$(call check-cell-wrapper,$1))

$(ptgca_base)/$1/rslt/$1.session: $(gca_check_tcl)  								\
					  $(ptgca_base)/$1/.synopsys_gca.setup					\
					  $(ptgca_base)/$1/$$(call shallow-nonempty-get,module_name,$1,$1).pt.sdc	\
					  $(call get,lklib,$1)							\
					  $(if $(is_prvg),$(call shallow-get,synvg,$1),$(call shallow-get,prvg,$1))
	     @echo "$$@ : $$?"
	     $(run_eda_py)					\
		   $(call makefile-var-to-run-eda-opt,$1)	\
		   --flow-name ptgca				\
		   --module-name $2				\
		   --directory $(ptgca_base)/$1			\
		   --tcl-script $$<				\
                   --log $$(@D)/../log/ptgca.log

$(call synopsys_ptgca_setup-rule,ptgca,$1)
$(call create-dir-rule,$(ptgca_base)/$1,rpt rslt log)

.PHONY : $1_ptgca_clean
$2_ptgca_clean :
	     $(rm) $(ptgca_base)/$1
endef

define synopsys_ptgca_setup-rule
$(call overwrite-file-rule,$(SIGNOFF)/$1/$2/$$(call shallow-nonempty-get,module_name,$2,$2).pt.sdc)

ifeq ($(flat_pt_flow),1)
$(SIGNOFF)/$1/$2/$$(call shallow-nonempty-get,module_name,$2,$2).pt.sdc.new : $(SIGNOFF)/$1/$2/.dir_flag						\
   $(if $(call shallow-get,flat_sdc,$2),$(call shallow-get,flat_sdc,$2),$(syn_base)/$2/rslt/$(call shallow-nonempty-get,module_name,$2,$2).func.sdc)
	@cat $$(wordlist 2,$$(words $$^),$$^) > $$@
else
$(SIGNOFF)/$1/$2/$$(call shallow-nonempty-get,module_name,$2,$2).pt.sdc.new : $(SIGNOFF)/$1/$2/.dir_flag $(call shallow-get,sdc,$2)
	@cat $$(wordlist 2,$$(words $$^),$$^) > $$@
endif

$(call overwrite-file-rule,$(SIGNOFF)/$1/$2/.synopsys_gca.setup)

$(SIGNOFF)/$1/$2/.synopsys_gca.setup.new : $(SIGNOFF)/$1/$2/.dir_flag
	@echo "set IS_PT {1}" >> $$@
	@echo "set SDC_DEBUG_EN {$(sdc_debug_en)}" >> $$@
	@echo "set NO_AUTO_MAX_DELAY {$(no_auto_max_delay)}" >> $$@
	@echo "set ENABLE_SET_DATA_CHECK {$(enable_set_data_check)}" >> $$@
	@echo "set FAB_PROCESS {$$(call get,fab_process,$2)}" >> $$@
	@echo 'set MODULE {$$(call shallow-nonempty-get,module_name,$2,$2)}' >> $$@
	@echo 'set MODULE_NAME {$$(call shallow-nonempty-get,module_name,$2,$2)}' >> $$@
	@echo "set FLAT_PT_FLOW {$(flat_pt_flow)}" >> $$@
	@echo "set WITHOUT_IDEAL {$(without_ideal)}" >> $$@
	@echo 'set SOPFLOW_CALLBACK {$(call shallow-get,sopflow_callback,$2)}' >> $$@
	@echo 'set ANALYSIS_MODE {$(ptpx_mode)}' >> $$@
	@echo 'set GEN_FSDB {$(ptpx_genfsdb)}' >> $$@
	@echo 'set FSDB {$(ptpx_fsdb)}' >> $$@
	@echo 'set TIME_WINDOW {$(ptpx_time_window)}' >> $$@
	@echo 'set PARASTIC {$$(call shallow-get,ptpx_parastic,$2)}' >> $$@
	@echo 'set STRIP_PATH {$$(call shallow-get,ptpx_strippath,$2)}' >> $$@
	@echo 'set PT_ADDON_CHECK {$$(call shallow-get,pt_addon_check,$2)}' >> $$@
	@echo 'set SDC_LIST {$$(call shallow-nonempty-get,module_name,$2,$2).pt.sdc}' >> $$@
	@echo 'set ABS_MAX_DELAY_SDC {$(syn_base)/$2/rslt/$2.set_max_delay.sdc}' >> $$@
	@echo 'set DC_IDEAL_NETS_LIST {$(if $(use_midend_vg),$(PROJECT_BUILD)/backend/syn/$2/con/$2.set_ideal_network.tcl,$(syn_base)/$2/rslt/$$(call shallow-nonempty-get,module_name,$2,$2).set_ideal_network.tcl)}' >> $$@
	@echo 'set SYNVG_LIST {}' >> $$@
	@$$(call split-cmd,							\
                 echo lappend SYNVG_LIST,					\
	         $(foreach m,$(if $(etm_syn_flow),				\
                                  $(call clo-for-dc-get-all-non-etm-synsub,$2),	\
                                  $(call clo-for-dc-get-all-synsub,$2)),	\
                              $(call clo-for-dc-get-single-synvg,$m))		\
                 $(call clo-for-dc-get-single-synvg,$2),			\
	         >> $$@;)
	@echo 'set PRVG_LIST {$(call get,prvg,$2)}' >> $$@
	@echo 'set IS_PRVG {$(is_prvg)}' >> $$@
	@echo 'set MIN_SDF_FILE {$$(call shallow-get,min_sdf,$2)}' >> $$@
	@echo 'set MAX_SDF_FILE {$$(call shallow-get,max_sdf,$2)}' >> $$@
	@echo 'set IS_ALCHIP_NL {$(filter al_netlist%,$2)}' >> $$@
	@echo 'set MEM_NAME_PATTERN {$$(call get,mem_name_pattern,$2)}' >> $$@
	@echo 'set IS_TOP {$$(call shallow-get,istop,$2)}' >> $$@
	@echo 'set_app_var link_path {*}' >> $$@
	@$$(call split-cmd,										\
                 echo lappend link_path,								\
                 $(realpath 										\
                    $(call get,lklib,$(call get,tech_cell_wrapper stdcell,$2))			\
                    $(if $(etm_syn_flow),$(call shallow-get,lklib,$(call clo-for-dc-get-rtlsub,$2) $2),	\
                                         $(call get,lklib,$2))						\
                    $(if $(etm_syn_flow),								\
	                 $(foreach m,$(call clo-for-dc-get-all-etm-synsub,$2),				\
                                     $(call clo-for-dc-get-single-etm-lib,$m)))),			\
	         >> $$@;)


	@echo '' >> $$@
	@echo '#== $(synopsys_pt_proc_tcl)' >> $$@
	@cat $(synopsys_pt_proc_tcl) >> $$@

	@echo '' >> $$@
	@echo '#== $(synopsys_setup_tcl)' >> $$@
	@cat $(synopsys_setup_tcl) >> $$@
endef

define ptshell-rule 
$(foreach m,$(call dedup,$(if $(skip_sub),,$(call qget,,$1,synblk,,exclude_self)) $1), \
            $(call ptshell-rule-internal,$m$(if $(power),__$(power)),$m))
endef

define ptshell-rule-internal
$(if $(__flow_debug__),$(info $0,$1,$2))
.PHONY : ptshell/$2
ptshell : ptshell/$2
ptshell/$2 : $(ptshell_base)/$2/$(call shallow-nonempty-get,module_name,$2,$2)_lib.db

$(if $(no_auto_cell_wrapper),,$(call check-dcsyn-stdcell-lib,$1))
$(if $(no_auto_cell_wrapper),,$(call check-cell-wrapper,$1))

$(ptshell_base)/$2/$(call shallow-nonempty-get,module_name,$2,$2)_lib.db:						\
            $(sdc_check_tcl)												\
            $(ptshell_base)/$1/.synopsys_pt.setup									\
            $(if $(is_synvg),$(call shallow-get,synvg,$2),$(call shallow-get,prvg,$2))					\
            $(call get,lklib,$2)											\
            $(call clo-for-dc-get-single-synvg,$2)									\
            $(if $(etm_syn_flow),											\
	         $(foreach m,$(call clo-for-dc-get-all-etm-synsub,$2),$(call clo-for-dc-get-single-etm-lib,$m))		\
                 $(foreach m,$(call clo-for-dc-get-all-non-etm-synsub,$2),$(call clo-for-dc-get-single-synvg,$m)),	\
                 $(foreach m,$(call clo-for-dc-get-all-synsub,$2),$(call clo-for-dc-get-single-synvg,$m)))

	@echo "$$@ : $$?"
	@$(run_eda_py)					\
	   $(call makefile-var-to-run-eda-opt,$2)	\
	   --flow-name ptshell				\
	   --module-name $2				\
	   --directory $(ptshell_base)/$1		\
	   --tcl-script $$<				\
	   $(if $(etm_syn_flow),--allow-pt-error)	\
           --log $$(@D)/log/ptshell.log

$(call synopsys_pt_setup-rule,$1,$2,ptshell)
$(call create-dir-rule,$(ptshell_base)/$1,rpt rslt log)

.PHONY : ptshell_clean/$2
ptshell_clean/$2 :
	$(rm) $(ptshell_base)/$1
endef

define synopsys_pt_setup-rule
$(call overwrite-file-rule,$(SIGNOFF)/$3/$1/$$(call shallow-nonempty-get,module_name,$2,$2).pt.sdc)


ifeq ($(flat_pt_flow),1)
$(SIGNOFF)/$3/$1/$$(call shallow-nonempty-get,module_name,$2,$2).pt.sdc.new : $(SIGNOFF)/$3/$1/.dir_flag						\
     $(if $(call shallow-get,flat_sdc,$2),$(call shallow-get,flat_sdc,$2),$(syn_base)/$2/rslt/$(call shallow-nonempty-get,module_name,$2,$2).func.sdc)
	cat $$(wordlist 2,$$(words $$^),$$^) > $$@
else
$(SIGNOFF)/$3/$1/$$(call shallow-nonempty-get,module_name,$2,$2).pt.sdc.new : $(SIGNOFF)/$3/$1/.dir_flag $(call shallow-get,sdc,$2)
	cat $$(wordlist 2,$$(words $$^),$$^)  > $$@
endif

$(call overwrite-file-rule,$(SIGNOFF)/$3/$1/.synopsys_pt.setup)

$(SIGNOFF)/$3/$1/.synopsys_pt.setup.new : $(SIGNOFF)/$3/$1/.dir_flag
	@echo "set PT_EXIT_ON_ERROR {$(pt_exit_on_error)}" >> $$@
	@echo "set IS_PT {1}" >> $$@
	@echo "set NO_AUTO_MAX_DELAY {$(no_auto_max_delay)}" >> $$@
	@echo "set SDC_DEBUG_EN {$(sdc_debug_en)}" >> $$@
	@echo "set ENABLE_SET_DATA_CHECK {$(enable_set_data_check)}" >> $$@
	@echo "set FAB_PROCESS {$$(call get,fab_process,$2)}" >> $$@
	@echo 'set ETM_SYN_FLOW {$(etm_syn_flow)}' >> $$@
	@echo 'set IS_ETMBLK {$(call shallow-get,etmblk,$2)}' >> $$@
	@echo 'set MODULE {$$(call shallow-nonempty-get,module_name,$2,$2)}' >> $$@
	@echo 'set MODULE_NAME {$$(call shallow-nonempty-get,module_name,$2,$2)}' >> $$@
	@echo "set FLAT_PT_FLOW {$(flat_pt_flow)}" >> $$@
	@echo "set WITHOUT_IDEAL {$(without_ideal)}" >> $$@
	@echo 'set SOPFLOW_CALLBACK {$(call shallow-get,sopflow_callback,$2)}' >> $$@
	@echo 'set ANALYSIS_MODE {$(ptpx_mode)}' >> $$@
	@echo 'set GEN_FSDB {$(ptpx_genfsdb)}' >> $$@
	@echo 'set FSDB {$(ptpx_fsdb)}' >> $$@
	@echo 'set TIME_WINDOW {$(ptpx_time_window)}' >> $$@
	@echo 'set PARASTIC {$$(call shallow-get,ptpx_parastic,$2)}' >> $$@
	@echo 'set STRIP_PATH {$$(call shallow-get,ptpx_strippath,$2)}' >> $$@
	@echo 'set PT_ADDON_CHECK {$$(call shallow-get,pt_addon_check,$2)}' >> $$@
	@echo 'set SDC_LIST {$$(call shallow-get,sdc,$2)}' >> $$@
	@echo 'set FLAT_SDC_LIST {$$(call shallow-get,flat_sdc,$2)}' >> $$@
	@echo 'set ABS_MAX_DELAY_SDC {$(syn_base)/$2/rslt/$2.set_max_delay.hier.tcl}' >> $$@
	@echo 'set DC_IDEAL_NETS_LIST {$(PROJECT_BUILD)/backend/syn/$2/con/$2.set_ideal_network.tcl}' >> $$@
	@echo 'set USE_MIDEND_VG {$(use_midend_vg)}' >> $$@
	@echo 'set con_dir {$(PROJECT_BUILD)/backend/syn/$(call shallow-nonempty-get,module_name,$2,$2)/con}' >> $$@
	@echo 'set top_name {$(call shallow-nonempty-get,module_name,$2,$2)}' >> $$@

	@echo 'set SYNVG_LIST {}' >> $$@
	@$$(call split-cmd,							\
                 echo lappend SYNVG_LIST,					\
	         $(foreach m,$(if $(etm_syn_flow),				\
                                  $(call clo-for-dc-get-all-non-etm-synsub,$2),	\
                                  $(call clo-for-dc-get-all-synsub,$2)),	\
                              $(call clo-for-dc-get-single-synvg,$m))		\
                 $(call clo-for-dc-get-single-synvg,$2),			\
	         >> $$@;)

	@echo 'set PRVG_LIST {$(call get,prvg,$2)}' >> $$@
	@echo 'set MIN_SDF_FILE {$$(call shallow-get,min_sdf,$2)}' >> $$@
	@echo 'set MAX_SDF_FILE {$$(call shallow-get,max_sdf,$2)}' >> $$@
	@echo 'set IS_ALCHIP_NL {$(filter al_netlist%,$2)}' >> $$@

	@echo 'set_app_var link_library {}' >> $$@
	@$$(call split-cmd,										\
                 echo lappend link_library,								\
                 $(realpath										\
                   $(call get,lklib,$(call get,tech_cell_wrapper stdcell,$2))			\
                   $(if $(etm_syn_flow),$(call shallow-get,lklib,$(call clo-for-dc-get-rtlsub,$2) $2),	\
                                        $(call get,lklib,$2))						\
                   $(if $(etm_syn_flow),								\
	                $(foreach m,$(call clo-for-dc-get-all-etm-synsub,$1),				\
                                    $(call clo-for-dc-get-single-etm-lib,$m)))),			\
	         >> $$@;)

	@echo 'set_app_var target_library {}' >> $$@
	@$$(call split-cmd,			\
                 echo lappend target_library,	\
	         $$(call get,lklib,$(call shallow-get,stdcell,$2)),		\
	         >> $$@;)

	@echo 'set IS_SYNVG $(if $is_synvg,1,0)' >> $$@
	@echo 'set MEM_NAME_PATTERN {$$(call get,mem_name_pattern,$2)}' >> $$@
	@echo 'set IS_TOP {$$(call shallow-get,istop,$2)}' >> $$@

	@echo '' >> $$@
	@echo 'set PTPX_CALLBACK {$$(call shallow-get,sopflow_callback,$2)}' >> $$@
	@$$(if $$(call shallow-get,sopflow_callback,$2), echo '#== $$(call shallow-get,sopflow_callback,$2) >> $$@'; cat $$(call shallow-get,sopflow_callback,$2) >> $$@)

	@echo '' >> $$@
	@echo '#== $(synopsys_pt_proc_tcl)' >> $$@
	@cat $(synopsys_pt_proc_tcl) >> $$@

	@echo '' >> $$@
	@echo '#== $(synopsys_setup_tcl)' >> $$@
	@cat $(synopsys_setup_tcl) >> $$@
endef

synopsys_fm_proc_tcl = $(sop_base)/tcl/synopsys_fm_proc.tcl
fm_tcl               = $(sop_base)/tcl/fm.tcl
run_fm               = $(sop_base)/bin/run_fm.sh
fm_base = $(SIGNOFF)/fm

define fm-rule
$(call single-fm-rule,$(strip $1).$(strip $2)__VS__$(strip $3).$(strip $4),$(strip $1),$(strip $2),$(strip $3),$(strip $4))

endef

define single-fm-rule
$(if $(__flow_debug__),$(info single-fm-rule,$1,$2,$3,$4,$5))
.PHONY: fm/$1
fm : fm/$1
fm/$1: $(fm_base)/$1/rslt/compare_pass

$(if $(no_auto_cell_wrapper),,$(call check-dcsyn-stdcell-lib,$2))
$(if $(no_auto_cell_wrapper),,$(call check-dcsyn-stdcell-lib,$4))
$(if $(no_auto_cell_wrapper),,$(call check-cell-wrapper,$2))
$(if $(no_auto_cell_wrapper),,$(call check-cell-wrapper,$4))

$(fm_base)/$1/rslt/compare_pass : $(fm_base)/$1/.synopsys_fm.setup						\
                                 $(fm_tcl)										\
                                 $(if $(filter rtl,$3),$(call clo-for-fm-all-rtl,$2))					\
                                 $(if $(filter hrtl,$3),$(call clo-for-fm-hier-rtl,$2)					\
                                                        $(if $(fm_use_vg),$(call clo-for-fm-hier-vg,$2),		\
                                                                          $(call clo-for-fm-hier-ddc,$2)))		\
                                 $(if $(filter synnl,$3),$(if $(fm_use_vg),$(call clo-for-fm-get-syn-imp-vg,$2),	\
                                                                           $(call clo-for-fm-get-syn-imp-ddc,$2)))	\
                                 $(if $(filter prnl,$3),$(call clo-for-fm-all-prvg,$2))					\
                                 $(call shallow-get,sopflow_callback,$2)							\
                                 $(if $(filter rtl,$5),$(call clo-for-fm-all-rtl,$4))					\
                                 $(if $(filter hrtl,$5),$(call clo-for-fm-hier-rtl,$4)					\
                                                        $(if $(fm_use_vg),$(call clo-for-fm-hier-vg,$4),		\
                                                                          $(call clo-for-fm-hier-ddc,$4)))		\
                                 $(if $(filter synnl,$5),$(if $(fm_use_vg),$(call clo-for-fm-get-syn-imp-vg,$4),	\
                                                                           $(call clo-for-fm-get-syn-imp-ddc,$4)))	\
                                 $(if $(filter prnl,$5),$(call clo-for-fm-all-prvg,$4))					\
                                 $(call shallow-get,sopflow_callback,$4)							\
                                 $(call shallow-get,svf,$4)
	@echo fv: $1
	@rm -f $$@
	@$(run_eda_py)					\
                 $(call makefile-var-to-run-eda-opt,$4)	\
                 --module-name $2			\
                 --flow-name fm				\
                 --directory $(fm_base)/$1		\
                 --tcl-script $(fm_tcl)


$(call overwrite-file-rule,$(fm_base)/$1/.synopsys_fm.setup)

$(fm_base)/$1/.synopsys_fm.setup.new : $(fm_base)/$1/.dir_flag 
	@rm -rf $$@
	@echo "# common/aggregated setup" >> $$@
	@echo 'set DEBUG_FV_ON_FAILURE {$(debug_fv_on_failure)}' >> $$@
	@echo 'set FM_USE_VG {$(fm_use_vg)}' >> $$@
	@echo set_app_var search_path {} >> $$@

	@echo 'set link_library {}' >> $$@
	@$$(call split-cmd,echo lappend link_library,			\
                           $$(realpath $$(call get,lklib,$$(call shallow-get,stdcell tech_cell_wrapper,$2 $4) $2 $4)),	\
                           >> $$@;)

	@echo 'set target_library {}' >> $$@
	@$$(call split-cmd,echo lappend target_library,				\
                           $$(realpath $$(call get,tglib prlib,$2 $4)),	\
                           >> $$@)

	@echo 'set symbol_library {}' >> $$@
	@$$(call split-cmd,echo lappend symbol_library,			\
                           $$(call get,symblib,$2 $4), \
                           >> $$@)


	@echo 'set BLACK_BOX {$$(call dedup,$$(call get,fm_blackbox,$2 $4))}' >> $$@

	@echo "" >> $$@
	@echo "# ==== Ref setup" >> $$@
	@echo 'set REF_DESIGN $(call shallow-nonempty-get,design_name,$2,$(call shallow-nonempty-get,module_name,$2,$2))' >> $$@
	@echo 'set REF_MODULE $(call shallow-nonempty-get,module_name,$2,$2)' >> $$@
	@echo 'set REF_PARAMETER {$$(call shallow-get,paramvalue,$2)}' >> $$@
	@echo 'set REF_SEARCH_PATH {}' >> $$@
	@$$(call split-cmd,echo lappend REF_SEARCH_PATH,	\
                           $$(call get,idir,$$(call shallow-get,stdcell tech_cell_wrapper,$2) $2),	\
                           >> $$@)
	@echo 'set SOPFLOW_CALLBACK {$$(call shallow-get,sopflow_callback,$2)}' >> $$@
	@$$(if $$(call shallow-get,sopflow_callback,$2),echo "#--- $$(call shallow-get,sopflow_callback,$2)" >> $$@; cat $$(call shallow-get,sopflow_callback,$2) >> $$@)

	@echo 'set REF_TYPE {$3}' >> $$@
	@echo 'set REF_FM_TIMEOUT_LIMIT {$$(call shallow-get,fm_timeout_limit,$2)}' >> $$@
	@echo 'set REF_MACRO {WX_FORMALITY $$(call clo-for-dc-get-rtl-macro,$2) $$(call clo-for-dc-get-flow-macro,$2)}' >> $$@
	@echo 'set REF_SUB_MACRO {$(foreach m,$(call clo-for-dc-get-all-synsub,$2),$(call clo-for-dc-get-rtl-macro,$m) $(call clo-for-dc-get-flow-macro,$m))}' >> $$@
	@echo "" >> $$@
	@echo "set REF_RTL {}" >> $$@
	@$$(call split-cmd,echo lappend REF_RTL,					\
                           $(if $(filter rtl,$3),$$(call clo-for-fm-all-rtl,$2)),	\
                           >> $$@)

	@echo "" >> $$@
	@echo "set REF_HRTL {}" >> $$@
	@$$(call split-cmd,echo lappend REF_HRTL,					\
                           $(if $(filter hrtl,$3),$$(call clo-for-fm-hier-rtl,$2)),	\
                           >> $$@)

	@echo "" >> $$@
	@echo "set REF_HSYNVG {}" >> $$@
	@$$(call split-cmd,echo lappend REF_HSYNVG,							\
                           $(if $(and $(filter hrtl,$3), $(fm_use_vg)),$$(call clo-for-fm-hier-vg,$2)),	\
                           >> $$@)

	@echo "" >> $$@
	@echo "set REF_HSYNDDC {}" >> $$@
	@$$(call split-cmd,echo lappend REF_HSYNDDC,					\
                           $(if $(filter hrtl,$3),$$(call clo-for-fm-hier-ddc,$2)),	\
                           >> $$@)

	@echo "" >> $$@
	@echo "set REF_SYNVG {}" >> $$@
	@$$(call split-cmd,echo lappend REF_SYNVG,								\
                           $(if $(and $(filter synnl,$3), $(fm_use_vg)),$$(call clo-for-fm-get-syn-imp-vg,$2)),	\
                           >> $$@)

	@echo "" >> $$@
	@echo "set REF_SYNDDC {}" >> $$@
	@$$(call split-cmd,echo lappend REF_SYNDDC,						\
                           $(if $(filter synnl,$3),$$(call clo-for-fm-get-syn-imp-ddc,$2)),	\
                           >> $$@)

	@echo "" >> $$@
	@echo "set REF_PRVG {}" >> $$@
	@$$(call split-cmd,echo lappend REF_PRVG,					\
                           $(if $(filter prnl,$3),$$(call clo-for-fm-all-prvg,$2)),	\
                           >> $$@)


	@echo "" >> $$@
	@echo "# ==== Imp setup" >> $$@
	@echo 'set IMP_DESIGN $(call shallow-nonempty-get,design_name,$4,$(call shallow-nonempty-get,module_name,$4,$4))' >> $$@
	@echo 'set IMP_MODULE $(call shallow-nonempty-get,module_name,$4,$4)' >> $$@
	@echo 'set SVF_LIST {$$(call shallow-get,svf,$4)}' >> $$@
	@echo 'set IMP_PARAMETER {$$(call shallow-get,paramvalue,$4)}' >> $$@
	@echo 'set IMP_SEARCH_PATH {}' >> $$@
	@$$(call split-cmd,echo lappend IMP_SEARCH_PATH,	\
                           $$(call get,idir,$$(call shallow-get,stdcell tech_cell_wrapper,$4) $4),	\
                           >> $$@)
	@echo 'set SOPFLOW_CALLBACK {$$(call shallow-get,sopflow_callback,$4)}' >> $$@
	@$$(if $$(call shallow-get,sopflow_callback,$4),echo "#--- $$(call shallow-get,sopflow_callback,$4)" >> $$@; cat $$(call shallow-get,sopflow_callback,$4) >> $$@)

	@echo 'set IMP_TYPE {$5}' >> $$@
	@echo 'set IMP_FM_TIMEOUT_LIMIT {$$(call shallow-get,fm_timeout_limit,$4)}' >> $$@
	@echo 'set IMP_MACRO {WX_FORMALITY  $$(call clo-for-dc-get-rtl-macro,$4) $$(call clo-for-dc-get-flow-macro,$4)}' >> $$@
	@echo 'set IMP_SUB_MACRO {$(foreach m,$(call clo-for-dc-get-all-synsub,$4),$(call clo-for-dc-get-rtl-macro,$m) $(call clo-for-dc-get-flow-macro,$m))}' >> $$@

	@echo "" >> $$@
	@echo "set IMP_RTL {}" >> $$@
	@$$(call split-cmd,echo lappend IMP_RTL,					\
                           $(if $(filter rtl,$5),$$(call clo-for-fm-all-rtl,$4)),	\
                           >> $$@)

	@echo "" >> $$@
	@echo "set IMP_HRTL {}" >> $$@
	@$$(call split-cmd,echo lappend IMP_HRTL,					\
                           $(if $(filter hrtl,$5),$$(call clo-for-fm-hier-rtl,$4)),	\
                           >> $$@)

	@echo "" >> $$@
	@echo "set IMP_HSYNVG {}" >> $$@
	@$$(call split-cmd,echo lappend IMP_HSYNVG,								\
                           $(if $(and $(filter hrtl,$5), $(fm_use_vg)),$$(call clo-for-fm-hier-vg,$4)),	\
                           >> $$@)

	@echo "" >> $$@
	@echo "set IMP_HSYNDDC {}" >> $$@
	@$$(call split-cmd,echo lappend IMP_HSYNDDC,					\
                           $(if $(filter hrtl,$5),$$(call clo-for-fm-hier-ddc,$4)),	\
                           >> $$@)

	@echo "" >> $$@
	@echo "set IMP_SYNVG {}" >> $$@
	@$$(call split-cmd,echo lappend IMP_SYNVG,								\
                           $(if $(and $(filter synnl,$5), $(fm_use_vg)),$$(call clo-for-fm-get-syn-imp-vg,$4)),	\
                           >> $$@)

	@echo "" >> $$@
	@echo "set IMP_SYNDDC {}" >> $$@
	@$$(call split-cmd,echo lappend IMP_SYNDDC,						\
                           $(if $(filter synnl,$5),$$(call clo-for-fm-get-syn-imp-ddc,$4)),	\
                           >> $$@)

	@echo "" >> $$@
	@echo "set IMP_PRVG {}" >> $$@
	@$$(call split-cmd,echo lappend IMP_PRVG,					\
                           $(if $(filter prnl,$5),$$(call clo-for-fm-all-prvg,$4)),	\
                           >> $$@)

	@echo "" >> $$@
	@echo "#== $(synopsys_fm_proc_tcl)" >> $$@
	@cat $(synopsys_fm_proc_tcl) >> $$@

	@echo "" >> $$@
	@echo "#== $(synopsys_setup_tcl)" >> $$@
	@cat $(synopsys_setup_tcl) >> $$@



$(call create-dir-rule,$(fm_base)/$1,rpt rslt log)

$1_fm_clean:
	$(rm) $(fm_base)/$1
endef

quartus_base = $(SIGNOFF)/quartus
quartus_sh_flow_tcl=$(sop_base)/tcl/quartus_sh_flow.tcl

define quartus-syn
$(foreach m,$1,											\
          $(call quartus-syn-internal,$m,$(call shallow-nonempty-get,module_name,$m,$m)))
endef

define quartus-syn-internal
quartus_syn : quartus_syn/$1

$(if $(no_auto_cell_wrapper),,$(call check-dcsyn-stdcell-lib,$1))
$(if $(no_auto_cell_wrapper),,$(call check-cell-wrapper,$1))

quartus_syn/$1 : $(quartus_base)/$1/$2.sof

$(quartus_base)/$1/$2.sof : $(quartus_base)/$1/$2.fit.rpt
	@$(run_eda_py)					\
              $(call makefile-var-to-run-eda-opt,$1)	\
              --flow-name quartus			\
              --module-name $2				\
              --directory $$(@D)			\
              --quartus-exe quartus_sh			\
              --					\
              --flow finalize $2

$(quartus_base)/$1/$2.fit.rpt : $(quartus_base)/$1/resynthesis/$2.root_partition.vqm
	@$(run_eda_py)					\
              $(call makefile-var-to-run-eda-opt,$1)	\
              --flow-name quartus			\
              --module-name $2				\
              --directory $$(@D)			\
              --quartus-exe quartus_sh			\
              --					\
              --flow implement $2 -resume

$(quartus_base)/$1/resynthesis/$2.root_partition.vqm : $(quartus_base)/$1/$2.qsf			\
                                                       $(call get,ihdr phdr rtl pphdr quartus_xdc,$1)
	@$(run_eda_py)					\
              $(call makefile-var-to-run-eda-opt,$1)	\
              --flow-name quartus			\
              --module-name $2				\
              --directory $$(<D)			\
              --quartus-exe quartus_syn			\
              --					\
              $2

	@$(run_eda_py)					\
              $(call makefile-var-to-run-eda-opt,$1)	\
              --flow-name quartus			\
              --module-name $2				\
              --directory $$(<D)			\
              --quartus-exe quartus_eda			\
              --					\
              --resynthesis=on				\
              --exclude_sub_partitions			\
              $2



$(quartus_base)/$1/$2.qsf : $(quartus_sh_flow_tcl) $(quartus_base)/$1/setup.tcl
	@$(run_eda_py)					\
              $(call makefile-var-to-run-eda-opt,$1)	\
              --flow-name quartus			\
              --module-name $2				\
              --directory $$(@D)			\
              --quartus-exe quartus_sh			\
              --					\
              -t $$<


$(call quartus-setup-file-rule,$1,$2)

endef

define quartus-setup-file-rule
$(call overwrite-file-rule,$(quartus_base)/$1/setup.tcl)

$(quartus_base)/$1/setup.tcl.new : $(quartus_base)/$1/.dir_flag
	@rm -rf $$@
	@echo set MODULE_NAME $2 >> $$@
	@echo set REVISION {$2} >> $$@
	@echo set FAMILY {$(call get,quartus_family,$1)} >> $$@
	@echo set DEVICE {$(call get,quartus_device,$1)} >> $$@
	@echo set VIRUTAL_PIN $(call shallow-nonempty-get,quartus_virtual_pin,$1,1) >> $$@
	@echo set MIF {$(call get,mif,$1)} >> $$@
	@echo set XDC {$(call shallow-get,quartus_xdc,$1)} >> $$@
	@echo set SEARCH_PATH {} >> $$@
	@echo set QUARTUS_OPT_MODE {$(call shallow-nonempty-get,quartus_opt_mode,$1,BALANCED)} >> $$@
	@$(call split-cmd,@echo lappend SEARCH_PATH,$(call get,idir,$1),>>$$@)

	@echo set MACRO {$(call get,macro,$(call shallow-get,stdcell tech_cell_wrapper,$1) $1)} >> $$@
	@echo "lappend MACRO DEV_INFO=32'h$(call get-head-commit-8digit)" >> $$@
	@echo "lappend MACRO DEV_VER=32'h$(call get-date-8digit)" >> $$@
	@echo set RTL_LIST {} >> $$@
	$(call split-cmd,@echo lappend RTL_LIST,$(call get,rtl,$1),>>$$@)

$(call create-dir-rule,$(quartus_base)/$1,rpt rslt log)

endef

vivado_synimp_proc = $(sop_base)/tcl/vivado_synimp_proc.tcl
vivado_syn_tcl     = $(sop_base)/tcl/vivado_syn.tcl
vivado_imp_tcl     = $(sop_base)/tcl/vivado_imp.tcl

vivado_base = $(if $(vivado_build_tag),				\
                   $(SIGNOFF)/vivado/$(vivado_build_tag),	\
                   $(SIGNOFF)/vivado)
# If 'vivado_hardcopy' is defined, entire project is copied 
# vivado_hardcopy = 

iteration_cnt = 1
incremental = 

# $1: module name
define clo-for-vivado-all-synblk
$(call dedup,							\
  $(foreach m,$(call shallow-get,mod,$1),			\
              $(if $(call shallow-get,vivado_synblk,$m),	\
                   $m,						\
                   $(call clo-for-vivado-all-synblk,$m))))
endef

# $1: module name
define clo-for-vivado-all-edfblk
$(call qget,,$1,synplify_edfblk,,)
endef


define clo-for-vivado-all-nonsynblk
$(call dedup,									\
  $(foreach m,$(call shallow-get,mod,$1),					\
              $(if $(call shallow-get,vivado_synblk synplify_edfblk,$m),,	\
                   $(call clo-for-vivado-all-nonsynblk,$m) $m))			\
  $(if $(call shallow-get,vivado_synblk synplify_edfblk,$1),,$1))
endef

define clo-for-vivado-all-src
$(call dedup,							\
       $(foreach m,$(call clo-for-vivado-all-nonsynblk,$1),	\
                 $(call shallow-get,ihdr phdr rtl pphdr,$m)))
endef

# $1: module name
# $2: with/without $(PROJECT_TEST) prefix
define clo-for-vivado-get-syndcp
$(call shallow-nonempty-get,dcp,$1,					\
       $(if $2,								\
            $(vivado_base)/$1/syn.dcp,	\
            $(vivado_base)/$1/syn.dcp))
endef

# $1: module name
# edf will contain all sub-modules, so we will get edf layer by layer
define clo-for-vivado-get-synedf
$(call dedup,							\
  $(foreach m,$(call shallow-get,mod,$1),			\
              $(if $(call shallow-get,synplify_edfblk,$m),	\
                   $(call shallow-nonempty-get,edf,$m),		\
                   $(call clo-for-vivado-get-synedf,$m))))
endef

# $1: module name
# edf will contain all sub-modules, so we will get edf layer by layer
define clo-for-vivado-get-synstub
$(call dedup,							\
  $(foreach m,$(call shallow-get,mod,$1),			\
              $(if $(call shallow-get,synplify_edfblk,$m),	\
                   $(call shallow-nonempty-get,stub,$m),		\
                   $(call clo-for-vivado-get-synstub,$m))))
endef
# $1: module name
define clo-for-vivado-get-edf-dependstub
$(subst .xci,_stub.v,$(call get,xci,$(call clo-for-vivado-all-edfblk,$1)))
endef

# If dcp has specified for a synsub, no compilation is needed.
# Otherwise, recursively check the synsub
# $1: module name
# $2: with $(PROJECT_TEST) prefix
define clo-for-vivado-depend-syndcp
$(foreach m,$(call clo-for-vivado-all-synblk,$1),$(call clo-for-vivado-get-syndcp,$m,$2))
endef

define vivado-build
.PHONY : vivado/syn vivado/imp
$(foreach m,$(call dedup,$(call qget,,$1,vivado_synblk,,exclude_self) $1),$(call vivado-rule,$m))
endef



define vivado-rule
.PHONY : vivado/imp vivado/syn

$(call vivado-setup-tcl,$1)
$(call vivado-synthesis,$1)
$(call vivado-implement,$1)
$(call create-dir-rule,$(vivado_base)/$1,syn imp rpt rslt log)
endef

define vivado-implement
.PHONY : vivado/imp/$1
vivado/imp : vivado/imp/$1
$(info vivado-implement,$1)
vivado/imp/$1 : vivado/syn/$1 $(vivado_base)/$1/imp.dcp
$(vivado_base)/$1/imp.dcp : $(vivado_imp_tcl)				\
                            $(vivado_base)/$1/setup.tcl			\
                            $(call clo-for-vivado-get-syndcp,$1)
#	@echo $$@ : $$?
	@echo 'vivado -verbose -mode $(if $(debug),gui,batch) -source $$< -jou imp.jou -log imp.log' > $$(@D)/imp.tcsh
	cd $$(@D) && source imp.tcsh

endef

define vivado-synthesis
.PHONY : vivado/syn/$1 
vivado/syn : vivado/syn/$1
$(info vivado-synthesis,$1)
vivado/syn/$1 : $(call shallow-nonempty-get,dcp,$1,$(vivado_base)/$1/syn.dcp)
$(vivado_base)/$1/syn.dcp : $(vivado_syn_tcl)			\
                                       $(vivado_base)/$1/setup.tcl	\
                                       $(call clo-for-vivado-depend-syndcp,$1)	\
                                       $(call clo-for-vivado-get-synedf,$1)	\
                                       $(call clo-for-vivado-get-synstub,$1)	\
                                       $(call clo-for-vivado-get-edf-dependstub,$1)	\
                                       $(call clo-for-vivado-all-src,$1)
#	@echo $$@ : $$?
	@echo 'vivado -verbose -mode batch -source $$< -jou syn.jou -log syn.log' > $$(@D)/syn.tcsh
	cd $$(@D) && source syn.tcsh

endef

define vivado-setup-tcl
$(info vivado-setup-tcl,$1)
$(call overwrite-file-rule,$(vivado_base)/$1/setup.tcl)
$(vivado_base)/$1/setup.tcl.new : FORCE $(vivado_base)/$1/.dir_flag
	@rm -f $$@
	@echo set part $(call get,vivadoopt-part,$1) >> $$@
	@echo set top $(call shallow-nonempty-get,module_name,$1,$1) >> $$@
	@echo set is_top {$(call shallow-get,istop,$1)} >> $$@
	@echo set incdir {$(foreach d,$(call get,idir,$1),-include_dirs $d)} >> $$@
	@echo set macro {$(foreach m,$(call get,macro,$1),-verilog_define $m)} >> $$@
	@echo set iteration_cnt $(iteration_cnt)  >> $$@
	@echo set synth_design_opt {$(call get,vivadoopt-synth_design,$1)} >> $$@
	@echo set ooc_synth_design_opt {$(if $(call shallow-get,istop,$1),,$(call get,vivadoopt-ooc-synth_design,$1))} >> $$@
	@echo set opt_design_opt  {$(call get,vivadoopt-opt_design,$1)} >> $$@
	@echo set place_design_opt  {$(call get,vivadoopt-place_design,$1)} >> $$@
	@echo set route_design_opt  {$(call get,vivadoopt-route_design,$1)} >> $$@
	@echo set phys_opt_design_opt  {$(call get,vivadoopt-phys_opt_design,$1)} >> $$@
	@echo set incremental {$(strip $(incremental))} >> $$@
	@echo set debug {$(debug)} >> $$@

	@echo set top_syn_dcp $(call clo-for-vivado-get-syndcp,$1,with_project_test) >> $$@

	@echo set ihdr_list {} >> $$@
#	$(call split-cmd,echo lappend ihdr_list,$(call get,ihdr,$1),>> $$@;)

	@echo set phdr_list {} >> $$@
	@$$(call split-cmd,echo lappend phdr_list,$(call shallow-get,phdr,$(call clo-for-vivado-all-nonsynblk,$1) $1),>> $$@;)

	@echo set edf_list {} >> $$@
	@$$(call split-cmd,echo lappend edf_list,$(call clo-for-vivado-get-synedf,$1),>> $$@;)

	@echo set stub_list {} >> $$@
	@$$(call split-cmd,echo lappend stub_list,$(call clo-for-vivado-get-synstub,$1),>> $$@;)

	@$$(call split-cmd,echo lappend stub_list,$(call clo-for-vivado-get-edf-dependstub,$1),>> $$@;)

	@echo set rtl_list {} >> $$@
	@$$(call split-cmd,echo lappend rtl_list,$(call shallow-get,rtl,$(call clo-for-vivado-all-nonsynblk,$1) $1),>> $$@;)

	@echo set xci_list {} >> $$@
	@$$(call split-cmd,echo lappend xci_list,$(call shallow-get,xci,$(call clo-for-vivado-all-nonsynblk,$1) $1),>> $$@;)
	@$$(call split-cmd,echo lappend xci_list,$(call get,xci,$(call clo-for-vivado-all-edfblk,$1)),>> $$@;)



	@echo set sub_dcp_list {} >> $$@
	@$$(call split-cmd,echo lappend sub_dcp_list,$(call clo-for-vivado-depend-syndcp,$1,with_prefix),>> $$@;)

	@echo set xdc_list {} >> $$@
	@$$(call split-cmd,echo lappend xdc_list,$(call shallow-get,xdc,$1),>> $$@;)

	@echo set oocxdc_list {} >> $$@
	@$$(call split-cmd,echo lappend oocxdc_list,$(call shallow-get,oocxdc,$1),>> $$@;)

	@echo '# == vivado tcl proc' >> $$@
	@cat $(vivado_synimp_proc) >> $$@

endef



define vivado-copy
.PHONY : vivado/copy/$1 vivado/dir/$1
vivado/copy/$1 : vivado/dir/$1 $(vivado_base)/$1/project

$(vivado_base)/$1/project: $(vivado_base)/$1/$(if $(strip $(vivado_hardcopy)),hardcopy,softcopy)
	@ln -s $$(<F) $$@

$(vivado_base)/$1/hardcopy :
	@if [ -e $$@ ]; then mv $$@ $$@.orig; fi
	@mkdir -p $$@
	@rsync -aW $$(foreach f,$$(call get,vivadoopt-rsync_merge_file,$1),--filter '. $$f') $(PROJECT_SRC)/ $$@/

$(vivado_base)/$1/softcopy :
	@if [ -e $$@ ]; then mv $$@ $$@.orig; fi
	@mkdir -p $$(@D)
	@ln -s $(PROJECT_SRC) $$@

vivado/dir/$1: $(vivado_base)/$1

$(vivado_base)/$1 :
	@mkdir -p $$@

endef



.PHONY : vivado/ipdcp
define vivado-ip-syn-rule
.PHONY : vivado/ipdcp/$$(notdir $$(basename $1))
vivado/ipdcp : vivado/ipdcp/$$(notdir $$(basename $1))
$1 :; # Empty recipe to stop implicit rule searching
vivado/ipdcp/$$(notdir $$(basename $1)) : $(addsuffix .dcp,$(basename $1))
$(addsuffix .dcp,$(basename $1)) : $1
	mkdir -p dcp_build/$$(notdir $$(basename $1))
	echo "read_ip $1" > dcp_build/$$(notdir $$(basename $1))/syn.tcl
	echo "synth_ip -force [get_files $1]" >> dcp_build/$$(notdir $$(basename $1))/syn.tcl
	vivado -mode batch -source dcp_build/$$(notdir $$(basename $1))/syn.tcl -tempDir dcp_build/$$(notdir $$(basename $1)) -nojou -log dcp_build/$$(notdir $$(basename $1))/syn.log

endef


# $1: target in 'skeng_config/gzip_single_file/pass' style
# $2: source mif dir-file name
define copy-mif-rule
$1 : $(dir $1)/$(notdir $2)
$(dir $1)/$(notdir $2) : $2
	cp $$< $$@
endef

path-replace = $(subst $1,$$$$\PROJ_ROOT,$2)

define create-dv-filelist-rule
create_dv_filelist : $(PROJECT_HOME)/design/filelist/$1_dv_filelist
$(info generated in $(PROJECT_HOME)/design/filelist/$1_dv_filelist)
$(if $(no_auto_cell_wrapper),,$(call check-dcsyn-stdcell-lib,$1))
$(if $(no_auto_cell_wrapper),,$(call check-cell-wrapper,$1))

$(PROJECT_HOME)/design/filelist/$1_dv_filelist : FORCE
	@rm -f $$@
	@$$(call split-cmd,echo,									\
                 $(call path-replace,$(PROJECT_HOME),$(call clo-for-vcs-opt,$(call shallow-get,stdcell tech_cell_wrapper,$1) $1))		\
                 $(call path-replace,$(PROJECT_HOME),$(call clo-for-vcs-file,$(call shallow-get,stdcell tech_cell_wrapper,$1) $1)),>> $$@)
endef

define create-fpga-filelist-rule
create_fpga_filelist : $(PROJECT_HOME)/design/filelist/$1_fpga_filelist
$(info generated in $(PROJECT_HOME)/design/filelist/$1_fpga_filelist)
$(if $(no_auto_cell_wrapper),,$(call check-dcsyn-stdcell-lib,$1))
$(if $(no_auto_cell_wrapper),,$(call check-cell-wrapper,$1))

$(PROJECT_HOME)/design/filelist/$1_fpga_filelist : FORCE
	@rm -f $$@
	@$$(call split-cmd,echo,									\
                 $(call path-replace,$(PROJECT_HOME),$(call clo-for-vcs-opt,$(call shallow-get,stdcell tech_cell_wrapper,$1) $1))		\
                 $(call path-replace,$(PROJECT_HOME),$(call clo-for-vcs-file,$(call shallow-get,stdcell tech_cell_wrapper,$1) $1)),>> $$@)
endef

define create-emu-filelist-rule
create_emu_filelist : $(PROJECT_HOME)/design/filelist/$1_emu_filelist
$(info generated in $(PROJECT_HOME)/design/filelist/$1_emu_filelist)
$(if $(no_auto_cell_wrapper),,$(call check-dcsyn-stdcell-lib,$1))
$(if $(no_auto_cell_wrapper),,$(call check-cell-wrapper,$1))

$(PROJECT_HOME)/design/filelist/$1_emu_filelist : FORCE
	@rm -f $$@
	@$$(call split-cmd,echo,									\
                 $(call path-replace,$(PROJECT_HOME),$(call clo-for-vcs-opt,$(call shallow-get,stdcell tech_cell_wrapper,$1) $1))		\
                 $(call path-replace,$(PROJECT_HOME),$(call clo-for-vcs-file,$(call shallow-get,stdcell tech_cell_wrapper,$1) $1)),>> $$@)
endef

.PHONY : create_vcs_filelist
define create-vcs-filelist-rule
create_vcs_filelist : $(PROJECT_HOME)/design/filelist/$1_vlogan_filelist $(PROJECT_HOME)/design/filelist/$1_vhdlan_filelist
$(if $(no_auto_cell_wrapper),,$(call check-dcsyn-stdcell-lib,$1))
$(if $(no_auto_cell_wrapper),,$(call check-cell-wrapper,$1))
$(info generated in $(PROJECT_HOME)/design/filelist/$1_vlogan_filelist)

$(PROJECT_HOME)/design/filelist/$1_vlogan_filelist : FORCE
	@rm -f $$@
	@$$(call split-cmd,echo,									\
                 $(call clo-for-vcs-opt,$(call shallow-get,stdcell tech_cell_wrapper,$1) $1)		\
                 $(call clo-for-vcs-file,$(call shallow-get,stdcell tech_cell_wrapper,$1) $1),>> $$@)

$(PROJECT_HOME)/design/filelist/$1_vhdlan_filelist : FORCE
	@rm -f $$@
	$$(call split-cmd,echo,$(call clo-for-vcs-vhdl-opt,$1) $(call clo-for-vcs-vhdl-file,$1),>> $$@)

endef

syn-path-replace = $(subst $1,$$$$\PROJECT_HOME,$2)

define create-vcs-filelist-for-syn-rule
.PHONY : create_vcs_filelist_for_syn/$1
create_syn_filelist : create_vcs_filelist_for_syn/$1
create_vcs_filelist_for_syn : create_vcs_filelist_for_syn/$1
create_vcs_filelist_for_syn/$1 : $(PROJECT_HOME)/design/filelist/$1_vcs_filelist_for_syn $(PROJECT_HOME)/design/filelist/$1_vhdlan_filelist_for_syn

$(if $(no_auto_cell_wrapper),,$(call check-dcsyn-stdcell-lib,$1))
$(if $(no_auto_cell_wrapper),,$(call check-cell-wrapper,$1))
$(info generated in $(PROJECT_HOME)/design/filelist/$1_vcs_filelist_for_syn)

$(PROJECT_HOME)/design/filelist/$1_vcs_filelist_for_syn : FORCE
	@rm -f $$@
	@$$(call split-cmd,echo,															\
                 $(call syn-path-replace,$(PROJECT_HOME),$(foreach m,$(call clo-for-dc-get-rtl-macro,$1) $(call clo-for-dc-get-flow-macro,$1),+define+$m))					\
                 $(call syn-path-replace,$(PROJECT_HOME),$(foreach d,$(call shallow-get,idir,$(call clo-for-dc-get-rtlsub,$1) $1) $(call clo-for-vcs-get-flow-idir,$1),+incdir+$d))		\
                 $(call syn-path-replace,$(PROJECT_HOME),$(if $(call shallow-get,stdcell tech_cell_wrapper,$1),$(call get,phdr rtl pphdr,$(call shallow-get,stdcell tech_cell_wrapper,$1))))	\
                 $(call syn-path-replace,$(PROJECT_HOME),$(call shallow-get,phdr rtl pphdr,$(call clo-for-dc-get-rtlsub,$1) $1)),>> $$@)

$(PROJECT_HOME)/design/filelist/$1_vhdlan_filelist_for_syn : FORCE
	@rm -f $$@
	@$$(call split-cmd,echo,$(call syn-path-replace,$(PROJECT_HOME),$(call clo-for-vcs-vhdl-opt,$1) $(call clo-for-vcs-vhdl-file,$1)),>> $$@)

endef

define encrypt-rtl-with-vcs
encrypt_rtl : $2/vcs.f
$2/vcs.f : $(SIGNOFF)/vericom/$1/vcs_filelist $(call get,ihdr phdr rtl,$1)
	@rm -f $$@
	@$(mkdir) $$(@D)
	@$(run_eda_py)								\
              $(call makefile-var-to-run-eda-opt,$1)				\
              --flow-name vcs							\
              --module-name $(call shallow-nonempty-get,module_name,$1,$1)	\
              --directory . 							\
              --log vcs_encrypt.log						\
              --vlog-filelist $$<						\
              --								\
              +auto2protect +autoincludeprotect +putprotect+$$(@D)

	@$(foreach m,$(call get,macro,$1),echo +define+$m >> $$@;)
	@$(call split-cmd,echo,$(addsuffix p,$(notdir $(call get,phdr rtl,$1))),>>$$@)

$(call gen-vcs-filelist,$1)

endef

define encrypt-rtl-with-synenc
.PHONY : synenc_rtl/$1
synenc_rtl : synenc_rtl/$1
synenc_rtl/$1 : $2 $(addprefix $2/,$(notdir $(call get,ihdr phdr rtl,$1 $(call shallow-get,stdcell tech_cell_wrapper,$1))))
	rm -f $2/macro_list.tcl
	echo set macro_list {$(call get,macro,$(call shallow-get,stdcell tech_cell_wrapper,$1) $1)} >> $2/macro_list.tcl
	rm -f $2/filelist
	$(call split-cmd,echo,$(notdir $(call get,phdr rtl pphdr,$(call shallow-get,stdcell tech_cell_wrapper,$1) $1)), >> $2/filelist)

$(foreach f,$(call get,ihdr phdr rtl,$(call shallow-get,stdcell tech_cell_wrapper,$1) $1),$(call single-synenc-rule,$f,$2))

$2 :
	$(mkdir) $$@
endef

define single-synenc-rule
$(addprefix $2/,$(notdir $1)) : $1
	@$(run_eda_py)				\
              $(call makefile-var-to-run-eda-opt)	\
              --flow-name custom		\
              --module-name synenc		\
              --no-session-log			\
              --directory .			\
              --				\
              $(DC_HOME)/linux64/syn/bin/synenc	\
              -r $(DC_HOME)			\
              -o $$@ $$< -enable_macro_report

endef

define clo-get-non-corefile-sub
$(call dedup,							\
  $(foreach m,$(call shallow-get,mod,$1),			\
            $(if $(and $(call qualify-container,$m,,core_path),	\
                      $(call qualify-container,$m,,core_file)),	\
                 $(call clo-get-non-corefile-sub,$m) $m)))
endef

define clo-get-corefile-sub
$(call dedup,							\
  $(foreach m,$(call shallow-get,mod,$1),			\
            $(if $(or $(call qualify-container,$m,core_path),	\
                      $(call qualify-container,$m,core_file)),	\
                 $m,						\
                 $(call clo-get-corefile-sub,$m))))
endef


define clo-get-all-corefile-sub
$(call dedup,								\
  $(foreach m,$(call shallow-get,mod,$1),				\
            $(if $(or $(call qualify-container,$m,core_path),		\
                      $(call qualify-container,$m,core_file)),$m)	\
                 $(call clo-get-all-corefile-sub,$m)))
endef


# $1: mod
# $2: project name
# $3: flow_cfg
# $4: core version
# core name should be: $2:$3:$1:4
# core file $1-$4.core
define clo-assign-core-name-and-file
$(if $(call shallow-get,core_path,$1),
            $(if $(call shallow-get,core_name,$1),$(error On '$1', core_path is mutually exclusive with core_name),
                                                  $(call add,core_name,$1,$2:$3:$1:$4))
            $(if $(call shallow-get,core_file,$1),$(error On '$1', core_path is mutually exclusive with core_file),
                                                  $(call add,core_file,$1,$1.$4.$3.core)),
     $(if $(call shallow-get,core_file,$1),
                 $(if $(call shallow-get,core_name,$1),,$(warning Automatically assign core_name: $2:$3:$1:0.0.0 to $1)
                                                        $(call add,core_name,$1,$2:$3:$1:0.0.0))))

endef

# # $1: mod
# # $2: project name
# # $3: flow_cfg
# # $4: core version
# # core name should be: $2:$3:$1:4
# # core file $1-$4.core
# define core-export
# $(foreach c,$(call dedup,$(call clo-get-all-corefile-sub,$1) $1),$(call clo-assign-core-name-and-file,$c,$2,$3,$4))
# $(foreach c,$(call dedup,$(call clo-get-all-corefile-sub,$1) $1),$(call core-export-internal,$c))
# endef

# $1: mod
# $2: project name
# $3: flow_cfg
# $4: core version
# $5: base directory
define core-export
$(foreach c,$1,$(call core-export-internal,$c,$(strip $2),$(strip $3),$(strip $4),$(strip $5)))
endef

define get-core-name
$(strip $2:$3:$1:$4)
endef

define get-core-file-name
$(strip $1.$4.core)
endef

define core-export-internal
$(if $(no_auto_cell_wrapper),,$(call check-dcsyn-stdcell-lib,$1))
$(if $(no_auto_cell_wrapper),,$(call check-cell-wrapper,$1))

core_export : $5/$(call get-core-file-name,$1,$2,$3,$4)
	sed -i -r -e 's#$(PROJECT_HOME)/dft#../dft#' $$<*

$5/$(call get-core-file-name,$1,$2,$3,$4) : FORCE
	@rm -f $$@
	@echo "CAPI=2:" >> $$@
	@echo "name : $(call get-core-name,$1,$2,$3,$4)" >> $$@
	@echo "filesets:" >> $$@
	@echo "  rtl_files:" >> $$@
	@echo "    files:" >> $$@
	$(call split-cmd,@echo "      - ",$(subst $5/,,$(call get,ihdr,$(call shallow-get,stdcell tech_cell_wrapper,$1) $1)),": {is_include_file : true}" >> $$@)
	$(call split-cmd,@echo "      - ",$(subst $5/,,$(call get,phdr sim vfile $(if $(strip $(use_synvg)),synvg,$(if $(strip $(use_prvg)),prvg,rtl pphdr)),$(call shallow-get,stdcell tech_cell_wrapper,$1) $1)), >> $$@)
	@echo "    file_type: systemVerilogSource" >> $$@

	@echo "targets:" >> $$@
	@echo "  default:" >> $$@
	@echo "    filesets: [rtl_files]" >> $$@

	@rm -f $$@.vcs_opt
	$(call split-cmd,@echo ,$(call get,vcsopt dvsim_vcsopt,$(call shallow-get,stdcell tech_cell_wrapper,$1) $1),>> $$@.vcs_opt)
	$(call split-cmd,@echo ,$(call clo-for-vcs-opt-ydir,$(call shallow-get,stdcell tech_cell_wrapper,$1) $1),>> $$@.vcs_opt)
	$(call split-cmd,@echo ,$(call clo-for-vcs-opt-macro,$(call shallow-get,stdcell tech_cell_wrapper,$1) $1),>> $$@.vcs_opt)
	$(if $(call get,use_dw_lib,$1),@echo +incdir+$(DC_HOME)/dw/sim_ver >> $$@.vcs_opt)

	@echo "$$@ and $(basename $$@).vcs_opt created!"
endef

#	@echo $(call get,vcsopt,$1) >> $$@.vcs_opt
#	@echo $(call clo-for-vcs-opt-macro,$1) >> $$@.vcs_opt

#	$(call split-cmd,@echo "      - ",$(subst $(call shallow-get,core_path,$1),,$(call shallow-get,ihdr,$1)),": {is_include_file : true}" >> $$@)
#	$(call split-cmd,@echo "      - ",$(subst $(call shallow-get,core_path,$1),,$(call shallow-get,phdr rtl phdr,$1)), >> $$@)
#	@$(if $(call qget,,$1,core_name,,exclude_self),echo "    depend:" >> $$@)

liberty_base_dir =
lib_suffix ?= lib
db_suffix  ?= db
lib_gz = 

define generate-libdb-filename
$(addsuffix .$(db_suffix),$(if $(lib_gz),$(basename $(basename $1)),$(basename $1)))
endef


lib_files := $(if $(liberty_base_dir),$(shell find $(liberty_base_dir) -type f -iname "*.$(lib_suffix)$(if $(lib_gz),.gz)"))

# db_files = $(call generate-libdb-filename,$(lib_files))



define lib-to-db
.PHONY : lib_to_db

$(foreach l,$(lib_files),$(eval $(call single-lc-rule,$l)))
endef

define single-lc-rule
lib_to_db : $(call generate-libdb-filename,$1)

$(call generate-libdb-filename,$1) : $(addsuffix .tcl,$1)
	bsub -q $(bsub_queue) $(if $(lib_to_db_debug),-oo $1.log) -K lc_shell -f $$<
	$(if $(lib_to_db_debug),,rm -f $$<)

$(addsuffix .tcl,$1) : $1
	@rm -f $$@
	@echo read_lib $1 >> $$@
	@echo write_lib -format db [get_object_name [get_lib]] -output $(call generate-libdb-filename,$1) >> $$@
	@echo exit >> $$@
endef

define lib-to-gz
.PHONY : lib_to_gz

$(foreach l,$(lib_files), $(call single-lib-gzip,$l))
endef

define single-lib-gzip
lib_to_gz : $(addsuffix .gz,$1)

$(addsuffix .gz,$1): $1
	gzip $1 --force

endef

.PHONY : create_tcl_filelist
define create-tcl-filelist-rule
$(if $2,,Error:Destination file must be specified)

$(if $(no_auto_cell_wrapper),,$(call check-dcsyn-stdcell-lib,$1))
$(if $(no_auto_cell_wrapper),,$(call check-cell-wrapper,$1))

create_tcl_filelist : $2
$2 : FORCE
	@mkdir -p $$(@D)
	@rm -f $$@
	@echo 'set top_name $(call shallow-nonempty-get,module_name,$1,$1)' >> $$@
	@echo '' >> $$@
	@echo 'set search_path {}' >> $$@
	$(call split-cmd,@echo lappend search_path,$(call get,idir,$(call shallow-get,stdcell tech_cell_wrapper,$1) $1),>>$$@)
	@echo '' >> $$@
	@echo 'set sub_modules {$(call clo-for-dc-get-all-synsub,$1)}' >> $$@
	@echo 'set rtl_list {}' >> $$@
	$(call split-cmd,@echo lappend rtl_list,$(call clo-for-dc-all-rtlsrc,$1),>> $$@)
	@echo 'set macro_list {$(call clo-for-dc-get-rtl-macro,$1) $(call clo-for-dc-get-flow-macro,$1)}' >> $$@
	@echo '' >> $$@
	@echo 'set link_lib {}' >> $$@
	$(call split-cmd,@echo lappend link_lib,$(call get,lklib,$(call shallow-get,stdcell tech_cell_wrapper,$1) $1),>>$$@)
	@echo '' >> $$@
	@echo 'set sdc_file {$(call shallow-get,sdc,$1)}' >> $$@
	@echo 'set lint_waiver {$(call shallow-get,lint_waiver,$1)}' >> $$@
	@echo 'set cdc_waiver {$(call shallow-get,cdc_waiver,$1)}' >> $$@
	@echo $$@ created
endef

define list-memory
$(foreach m,$(call dedup,$(module)),					\
            $(call add,vcsopt,$m,+define+LIST_MEMORY)			\
            $(call list-memory-internal,$m))
endef

define list-memory-internal
list_memory: $(SIGNOFF)/vericom/$1/$1_mem_list
$(SIGNOFF)/vericom/$1/$1.memory.list : $(SIGNOFF)/vericom/$1/simv
	$(if $(bsub_enable),bsub -Is) $$< > $$@

$(SIGNOFF)/vericom/$1/$1_mem_list: $(SIGNOFF)/vericom/$1/$1.memory.list
	@sed -n 's/^\[sram automation\]://p' $$< > $$@
	@echo "$$@ created!"

#$(call run-vcs-compile,$m)

endef

define display-memory-hierarchy
$(foreach m,$(call dedup,$(module)),					\
            $(call add,vcsopt,$m,+define+DISPLAY_MEM_HIERARCHY)		\
            $(if $(tongchips_memory_wrap_debug),				\
                 $(call add,vcsopt,$m,+define+HJ_MEMORY_WRAP_DEBUG))			
            $(call display-memory-internal,$m))
endef

define display-memory-internal
display_memory_hierarchy: $(SIGNOFF)/vericom/$1/$1.memory.hierarchy
$(SIGNOFF)/vericom/$1/$1.memory.hierarchy : $(SIGNOFF)/vericom/$1/simv
	$(if $(bsub_enable),bsub -Is) $$< > $$@

$(call run-vcs-compile,$m)

endef

define run-rsync
run_rsync: FORCE
	$(if $(strip $3),								\
             su $3 -c "rsync -arv --no-t --size-only $(if $(strip $4),$4)  $(abspath $1)/ $(abspath $2)/",	\
             rsync -arv --no-t --size-only $(if $(strip $4),$4)  $(abspath $1)/ $(abspath $2)/)
endef

define signoff-release
$(foreach m,$(if $(skip_sub),$(module),$(call qget,,$(module),synblk)),$(call signoff-release-internal,$m))
endef


define signoff-release-internal
$(info signoff-release-internal,$1)
.PHONY : signoff_release/$1
signoff_release : signoff_release/$1

$(call create-dir-rule,$(PROJECT_BUILD)/backend/syn/$1,scr con deliver)

$(call signoff-gen-memory-list,$1)	
signoff_release/$1 : signoff_release/memory/$1

$(call signoff-create-syn-filelist,$1)
signoff_release/$1 : signoff_release/syn_filelist/$1

$(call signoff-gen-report,$1)
signoff_release/$1 : $(PROJECT_BUILD)/backend/syn/$1/deliver/$1.org

endef

define signoff-gen-memory-list
.PHONY : signoff_release/memory/$1
signoff_release/memory/$1 : $(PROJECT_BUILD)/backend/syn/$1/scr/$1.memory.list

$(PROJECT_BUILD)/backend/syn/$1/scr/$1.memory.list : FORCE $(PROJECT_BUILD)/backend/syn/$1/.dir_flag
	@$(mkdir) $$(@D)
	@echo $(call shallow-qget,,$(call clo-for-dc-get-rtlsub,$1),ismemory) > $$@
	@echo $$@ created.
endef

define signoff-create-syn-filelist
.PHONY : signoff_release/syn_filelist/$1
signoff_release/syn_filelist/$1 : $(PROJECT_BUILD)/backend/syn/$1/scr/$1.rtl.vc

$(call create-vcs-filelist-for-syn-rule,$1)
$(PROJECT_BUILD)/backend/syn/$1/scr/$1.rtl.vc : FORCE $(PROJECT_BUILD)/backend/syn/$1/.dir_flag create_vcs_filelist_for_syn/$1
	@mv $1_vcs_filelist_for_syn $$@
	sed -i -r -e 's#$(PROJECT_HOME)#$$$${PROJECT_HOME}#' $$@
	@echo $$@ created. 
endef

define signoff-gen-report
.PHONY : signoff_release/report/$1
signoff_release/report/$1 : $(PROJECT_BUILD)/backend/syn/$1/deliver/$1.org

$(PROJECT_BUILD)/backend/syn/$1/deliver/$1.org : FORCE $(PROJECT_BUILD)/backend/syn/$1/.dir_flag
	@rm -f $$@
	@echo '#+title: Signoff Report for $1 ($(flow_cfg))' >> $$@

	@echo "* Submodules" >> $$@
	@$(foreach m,$(call qget,,$1,synblk,,exclude_self),echo "- $m" >> $$@;)
	@echo " " >> $$@

	@echo "* Filelist" >> $$@
	@echo "backend/syn/$1/scr/$1.rtl.vc" >> $$@
	@echo " "  >> $$@

	@echo "* Memory List" >> $$@
	@echo "backend/syn/$1/scr/$1.memory.list" >> $$@
	@echo " " >> $$@

	@echo "* SDC File" >> $$@
	@echo "$(call shallow-get,sdc,$1)" >> $$@
	@echo " " >> $$@


	@echo "* Lint Waiver" >> $$@
	@echo "** Global Lint Waivers" >> $$@
	@$(foreach f,$(global_lint_waivers),echo "- $f" >> $$@;)
	@echo " " >> $$@
	@echo "** Module Specific Lint Waivers" >> $$@
	@$(foreach f,$(call shallow-get,lint_waiver,$1),echo "- $f" >> $$@;)
	@echo " " >> $$@
	@echo "** Sub-lint modules will be waived" >> $$@
	@$(foreach m,$(call qget,,$1,lint_waiver,,exclude_self),echo "- $(call get-module_name,$m)" >> $$@;)
	@echo " " >> $$@

	@echo "* Hierarchical CDC/RDC Settings" >> $$@
	@echo "** VCST hierarchical SDC File" >> $$@
	@echo "$(call shallow-nonempty-get,vcst_sdc,$1,$(call shallow-get,sdc,$1))" >> $$@
	@echo " " >> $$@

	@echo "** Global CDC Waivers" >> $$@
	@$(foreach f,$(global_cdc_waivers),echo "- $f" >> $$@;)
	@echo " " >> $$@

	@echo "** Module Specific CDC Waivers" >> $$@
	@$(foreach f,$(call shallow-get,cdc_waiver,$1 $(call clo-for-sg-nonetm-sub,$1)),echo "- $f" >> $$@;)
	@echo " " >> $$@

	@echo "** Global RDC Waivers" >> $$@
	@echo " " >> $$@

	@$(foreach f,$(global_rdc_waivers),echo "- $f" >> $$@;)
	@echo "** Module Specific RDC Waivers" >> $$@
	@$(foreach f,$(call shallow-get,rdc_waiver,$1 $(call clo-for-sg-nonetm-sub,$1)),echo "- $f" >> $$@;)
	@echo " " >> $$@

	@echo "** ETM will be used for Submodules" >> $$@
	@$(foreach m,$(call qget,,$1,etmblk),echo "- $m" >> $$@;)
	@echo " " >> $$@

	@echo "* Flatten CDC/RDC Settings" >> $$@
	@echo "** VCST Flatten SDC File" >> $$@
	@echo "$(call shallow-nonempty-get,flat_vcst_sdc,$1,$(call shallow-nonempty-get,vcst_sdc,$1,$(call shallow-get,sdc,$1)))" >> $$@
	@echo " " >> $$@

	@echo "** Global CDC Waivers" >> $$@
	@$(foreach f,$(global_cdc_waivers),echo "- $f" >> $$@;)
	@echo " " >> $$@

	@echo "** Global RDC Waivers" >> $$@
	@$(foreach f,$(global_rdc_waivers),echo "- $f" >> $$@;)
	@echo " " >> $$@

	@echo "** Module Specific CDC Waivers" >> $$@
	@$(foreach f,$(call get,cdc_waiver,$1),echo "- $f" >> $$@;)
	@echo " " >> $$@

	@echo "** Module Specific RDC Waivers" >> $$@
	@$(foreach f,$(call get,rdc_waiver,$1),echo "- $f" >> $$@;)
	@echo " " >> $$@

	@echo "** Module Specific Faltten CDC Waivers" >> $$@
	@$(foreach f,$(call shallow-get,flat_cdc_waiver,$1),echo "- $f" >> $$@;)
	@echo " " >> $$@

	@echo "** Module Specific Faltten RDC Waivers" >> $$@
	@$(foreach f,$(call shallow-get,flat_rdc_waiver,$1),echo "- $f" >> $$@;)
	@echo " " >> $$@

	@sed -i -r -e 's#$(PROJECT_HOME)/##g' $$@
	@echo $$@ created. 
endef

define draw-synblk
$(call run-dot,draw_synblk,$1)
$(call gen-synblk-gv,$1)

endef

define draw-mod
$(call run-dot,draw_mod,$1)
$(call gen-mod-gv,$1)

endef

define run-dot
$1 : $(SIGNOFF)/$1/$2.gv
ifndef gen_gv_only
ifeq ($(dot_T),jpeg)
	dot -Tjpeg -O $$<
	gthumb $$<.jpeg &
endif
ifeq ($(dot_T),pdf)
	dot -Tpdf -O $$<
	evince $$<.pdf &
endif
endif

endef

define gen-synblk-gv
$(SIGNOFF)/draw_synblk/$1.gv : $(SIGNOFF)/draw_synblk/$1.gv.start $(SIGNOFF)/draw_synblk/$1.gv.body $(SIGNOFF)/draw_synblk/$1.gv.end
	@cat $$^ > $$@

$(call gen-gv-start,draw_synblk,$1)
$(call gen-gv-end,draw_synblk,$1)
$(call gen-gv-body-synblk,$1)

endef

define gen-mod-gv
$(SIGNOFF)/draw_mod/$1.gv : $(SIGNOFF)/draw_mod/$1.gv.start $(SIGNOFF)/draw_mod/$1.gv.body $(SIGNOFF)/draw_mod/$1.gv.end
	@cat $$^ > $$@

$(call gen-gv-start,draw_mod,$1)
$(call gen-gv-end,draw_mod,$1)
$(call gen-gv-body-mod,$1)

endef

define gen-gv-start
$(SIGNOFF)/$1/$2.gv.start ::
	@mkdir -p $$(@D)
	@echo "digraph x_$1 {"  > $$@
	@echo "  rankdir=BT" >> $$@
	@echo "  ratio=expand;" >> $$@
	@echo "  concentrate=true;" >> $$@
	@echo "  splines=spline;" >> $$@
	@echo "  nodesep=0.5;" >> $$@
	@echo "  ranksep=\"6 equally\";" >> $$@

endef

define gen-gv-end
$(SIGNOFF)/$1/$2.gv.end ::
	@mkdir -p $$(@D)
	@echo "}" > $$@

endef

define gen-gv-body-synblk
$(SIGNOFF)/draw_synblk/$1.gv.body :: 
	@mkdir -p $$(@D)
	@rm -f $$@
	@echo "$1;" >> $$@
	@$(foreach m,$(call clo-for-dc-get-all-synsub,$1) $1,												\
             $(if $(filter tsmc28hpc_plus_12t35p140,$(call get,mod,$m)),echo '$m [style=filled];' >> $$@;echo '$m [fillcolor=lightblue];' >> $$@;)	\
             $(if $(call shallow-get,ude_compile_style,$m),echo '$m [style=dotted];' >> $$@;)								\
             $(foreach s,$(call clo-for-dc-get-direct-synsub,$m),echo '"$s" -> "$m";' >> $$@ ;))

endef

define gen-gv-body-mod
$(SIGNOFF)/draw_mod/$1.gv.body :: 
	@mkdir -p $$(@D)
	@rm -f $$@
	@echo '$1;' >> $$@
	$(foreach m,$(call get,mod,$1) $1,									\
	$(if $(call shallow-get,synblk,$m),@echo '$m [style=filled];' >> $$@; $(__newline__)	)		\
	$(if $(call shallow-get,ude_compile_style,$m),@echo '$m [style=dotted];' >> $$@; $(__newline__)	)	\
        $(foreach s,$(call shallow-get,mod,$m),@echo '"$s" -> "$m";' >> $$@ ; $(__newline__)	))

endef

define run-vericom
vericom : $(SIGNOFF)/vericom/$1/$(call shallow-nonempty-get,module_name,$1,$1).lib++
$(SIGNOFF)/vericom/$1/$(call shallow-nonempty-get,module_name,$1,$1).lib++ : $(SIGNOFF)/vericom/$1/vcs_filelist	\
                                  $(if $(mapi_strong_dep_en),$(call clo-for-vcs-all-depend-file,$1))

	@echo $$@ : $$?
	@$(run_eda_py)								\
              $(call makefile-var-to-run-eda-opt)					\
              --flow-name vericom						\
              --module-name $(call shallow-nonempty-get,module_name,$1,$1)	\
              --directory $$(@D)						\
              $(if $(use_mda),--use-mda)					\
              --vlog-filelist $$<						\
              --								\
              $(other_args)
	@echo $$@ created

$(call gen-vcs-filelist,$1)
endef

error_count ?= 500
define run-vcs-compile

vcs : $(SIGNOFF)/vericom/$1/simv
$(SIGNOFF)/vericom/$1/simv : $(SIGNOFF)/vericom/$1/vcs_filelist		\
                             $(if $(mapi_strong_dep_en),$(call clo-for-vcs-all-depend-file,$1))

	@$(run_eda_py)								\
              $(call makefile-var-to-run-eda-opt)				\
              --flow-name vcs							\
              --module-name $(call shallow-nonempty-get,module_name,$1,$1)	\
              --directory $$(@D)						\
              --log vcs.log							\
              $(if $(use_mda),--use-mda)					\
              --vlog-filelist $$<						\
              --								\
              $(if $(pcwm_is_error),-error=PCWM,+lint=PCWM)			\
              +lint=TFIPC-L							\
              +lint=CAWM-L							\
              +lint=CAWM-R							\
              +notimingcheck							\
              +nospecify							\
              +warn=SV-NFIVC							\
              +warn=noUII-L							\
              +warn=noLCA_FEATURES_ENABLED					\
              -error=AOUP							\
              -error=IPDW							\
              -error=UPF_ISPND							\
              -error=IGPA							\
              -error=PCSRMIO							\
              -error=AOUP							\
              -error=ELW_UNBOUND						\
              -error=IUWI							\
              -error=INAV							\
              -error=OSVF-NPVIUFPI						\
              -error=DPIMI							\
              -error=IPDASP							\
              -error=CM-HIER-FNF						\
              -error=CWUC							\
              $(if $(vcs_opd_is_warning),,-error=OPD)				\
              -error=MATN							\
              -error=STASKW_NDTAZ1						\
              -error=TMPO							\
              $(if $(vcs_compile_without_top),,					\
                   -top $(call shallow-nonempty-get,module_name,$1,$1))		\
              -timescale=1ns/1ps						\
              +error+$(error_count)						\
              -debug_access+all							\
              -debug_region=cell+lib						\
              -debug_region+cell+encrypt					\
              -Xrawtokens=debug_macros					\
              $(if $(shell echo $(other_args) | grep -e '-Xman'),,-o $$@)	\
              -Mdir=csrc							\
              $(other_args)

$(call gen-vcs-filelist,$1)
endef

define run-vlogan
vlogan : $(SIGNOFF)/vericom/$1/.vlogan_done

$(SIGNOFF)/vericom/$1/.vlogan_done : $(SIGNOFF)/vericom/$1/vcs_filelist		\
                                     $(SIGNOFF)/vericom/$1/synopsys_sim.setup	\
                                     $(call get,synopsys_sim_setup,$1)		\
                                     $(call clo-for-vcs-all-depend-file,$1)
	@echo $$@ : $$?
	@rm -f $$@
	@$(run_eda_py)								\
              $(call makefile-var-to-run-eda-opt)					\
              --flow-name vlogan						\
              --module-name $(call shallow-nonempty-get,module_name,$1,$1)	\
              --directory $$(@D)						\
              --log vlogan.log							\
              $(if $(use_mda),--use-mda)					\
              --vlog-filelist $$<						\
              --								\
              +lint=PCWM							\
              +lint=TFIPC-L							\
              +lint=CDUB							\
              -timescale=1ns/1ps						\
              +error+$(error_count)						\
              -debug_access+all							\
              -debug_region+cell+encrypt					\
              $(other_args)

$(call overwrite-file-rule,$(SIGNOFF)/vericom/$1/synopsys_sim.setup)

$(SIGNOFF)/vericom/$1/synopsys_sim.setup.new : FORCE
	@rm -f $$@
	@$(foreach f,$(call get,synopsys_sim_setup,$1),echo 'OTHERS = $f' >> $$@;)
	@echo 'work > rtl_vlogan_lib' >> $$@
	@echo 'rtl_vlogan_lib : $$(@D)/rtl_vlogan_lib' >> $$@


$(call gen-vcs-filelist,$1)

.PHONY : vlogan/clean/$1
vlogan/clean : vlogan/clean/$1
vlogan/clean/$1 : 
	rm -rf $(SIGNOFF)/vericom/$1/.vlogan_done
	rm -rf $(SIGNOFF)/vericom/$1/rtl_vlogan_lib
	rm -rf $(SIGNOFF)/vericom/$1/vlogan.log
endef

define run-vlogan-elab
vlogan_elab : $(SIGNOFF)/vericom/$1/simv

$(SIGNOFF)/vericom/$1/simv : $(SIGNOFF)/vericom/$1/.vlogan_done
	@echo $$@ : $$? 
	@$(run_eda_py)								\
              $(call makefile-var-to-run-eda-opt)					\
              --flow-name vcs							\
              --module-name $(call shallow-nonempty-get,module_name,$1,$1)	\
              --directory $$(@D)						\
              --log vlogan_elab.log						\
              --								\
              rtl_vlogan_lib.$(call shallow-nonempty-get,module_name,$1,$1)	\
              -error=AOUP							\
              -error=PCWM-W							\
              -error=TFIPC-L							\
              -error=CDUB							\
              -timescale=1ns/1ps						\
              +error+$(error_count)						\
              -debug_access+all							\
              -debug_region+cell+encrypt					\
              $(other_args)

$(call run-vlogan,$1)

.PHONY : vlogan_elab/clean/$1
vlogan_elab/clean : vlogan_elab/clean/$1
vlogan_elab/clean/$1 : 
	rm -rf $(SIGNOFF)/vericom/$1/simv*
	rm -rf $(SIGNOFF)/vericom/$1/csrc*
endef

define gen-vcs-filelist

$(if $(no_auto_cell_wrapper),$(info $0: Skip-Auto-set stdcell $1),$(call check-dcsyn-stdcell-lib,$1))
$(if $(no_auto_cell_wrapper),$(info $0: Skip-Auto-set cell-wrapper $1),$(call check-cell-wrapper,$1))

$(SIGNOFF)/vericom/$1/vcs_filelist.new : FORCE
	@rm -f $$@
	@mkdir -p $$(@D)
	@$$(call split-cmd,echo ,									\
                 $(call clo-for-vcs-opt,$(call shallow-get,stdcell tech_cell_wrapper,$1) $1)		\
                 $(call clo-for-vcs-file,$(call shallow-get,stdcell tech_cell_wrapper,$1) $1), >> $$@;)

$(call overwrite-file-rule,$(SIGNOFF)/vericom/$1/vcs_filelist)
endef

define vericom-with-bsub
$(if $(bsub_enable),					\
     bsub $(bsub_mode)					\
          $(if $(bsub_proj),-P $(bsub_proj))		\
          -q $(bsub_queue)				\
          -R "rusage[mem=$(bsub_mem)G]"			\
          $(if $(build_log),-oo $$(@D)/vericom.log))	\
vericom
endef

define vcs-with-bsub
$(if $(bsub_enable),						\
         bsub $(bsub_mode)					\
              $(if $(bsub_proj),-P $(bsub_proj))		\
              -q $(bsub_queue)					\
              -R "rusage[mem=$(bsub_mem)G]"			\
              $(if $(build_log),-oo $$(@D)/vcs.log vcs,vcs -l $$(@D)/vcs.log),	\
     vcs -l $$(@D)/vcs.log)
endef

define simv-with-bsub
$(if $(bsub_enable),						\
         bsub $(bsub_mode)					\
              $(if $(bsub_proj),-P $(bsub_proj))		\
              -q $(bsub_queue)					\
              -R "rusage[mem=$(bsub_mem)G]"			\
              ./simv,  \
	./simv)
endef

define vlogan-with-bsub
$(if $(bsub_enable),						\
         bsub $(bsub_mode)					\
              $(if $(bsub_proj),-P $(bsub_proj))		\
              -q $(bsub_queue)					\
              -R "rusage[mem=$(bsub_mem)G]"			\
              $(if $(build_log),-oo $$(@D)/vlogan.log vlogan,vlogan -l $$(@D)/vlogan.log),	\
     vlogan -l $$(@D)/vlogan.log)
endef

.PHONY : signoff/get_all_syn_target
signoff/get_all_syn_target :
	@echo $(call clo-for-dc-get-all-synsub,$(module)) $(module)

.PHONY : mapi/all_synblk
mapi/all_synblk:
	@echo $(call qget,,$(module),synblk) | sed -e 's/ /\n/g' | sort

.PHONY : mapi/all_submod
mapi/all_submod:
	@echo $(call get,,$(module))
