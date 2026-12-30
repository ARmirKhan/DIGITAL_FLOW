mhdlc ?= mhdlc

# mhdl Unbrella Target Name (utn) to avoid
# global target name space pollution.
mhdl_utn ?= mhdl

# mhdl_opt    ?= $(subst :, ,$(RTL_SOP_MHDLC_OPT))
# mhdl_fmt    ?= -verilog
# mhdl_sfx    ?= v
# mhdl_rtldir ?= $(if $(strip $(RTL_SOP_MHDLC_OUTPUT)),$(strip $(RTL_SOP_MHDLC_OUTPUT)),../rtl)
# mhdl_incdir ?= $(subst :, ,$(RTL_SOP_MHDLC_INCDIR))
# mhdl_mbase  ?= $(if $(strip $(RTL_SOP_MHDLC_MB_PATH)),$(strip $(RTL_SOP_MHDLC_MB_PATH)),$(error RTL_SOP_MHDLC_MB_PATH must be sepcified)) 
# mhdl_ibase  ?= $(subst :, ,$(RTL_SOP_MHDLC_IB_PATH))
# #format = -verilog 
# #suffix = v

mhdl_dust = $(postpp_dir_file) gmon.out mhdlc.log *~


__ALL_MHDL_TOPS__ :=
__ALL_MHDL_MODULES__ := 


.PHONY : $(mhdl_utn) 
$(mhdl_utn) : 
	@echo "mhdl modules:"
	@echo $(foreach m,$(sort $(__ALL_MHDL_MODULES__)),$(mhdl_utn)/$m) | sed -r -e 's/ /\n/g' | sed -r -e 's/^/  /g'
	@echo ""

# list_tops : 
# 	@echo "Tops:"
# 	@echo $(foreach m,$(__ALL_MHDL_TOPS__),$(mhdl_utn)/$m) | sed -r -e 's/ /\n/g' | sed -r -e 's/^/  /g'
# 	@echo ""

define add-mhdl-top
$$(if $$(strip $$(findstring $1,$$(__ALL_MHDL_MODULES__))),\
      $$(eval __ALL_MHDL_TOPS__ := $(__ALL_MHDL_TOPS__) $(basename $(notdir $1))),\
      $$(error '$1' is not a existing mhdl module))
endef

.PHONY : mhdl/depend

# $1: mhdlc command lint options
# $2: mhdl path-files
define single-mhdl-file-rule
$$(eval __ALL_MHDL_MODULES__ := $(__ALL_MHDL_MODULES__) $(basename $(notdir $2)))
.PHONY : $(mhdl_utn)/$(basename $(notdir $2))
$(mhdl_utn)/$(basename $(notdir $2)) : $(strip $2)
	$(if $(bsub_enable),bsub -Is $(if $(bsub_queue),-q $(bsub_queue)) $(if $(keep_mhdl_log),-oo $(basename $(notdir $2)).mhdllog)) $(mhdlc) $1 $$<
endef

# $1: module name, from which mhdlc options are extracted
# $2: list of mhdl path-files
define batch-mhdl-file-rule
$(eval MHDLC_OPT_FLAT :=  $(mhdlc_opt)							\
	                  -mb $(call shallow-get,mhdl_mb_path,$1)			\
                          -o $(call shallow-get,mhdl_output,$1)				\
                          $(call shallow-nonempty-get,mhdl_format,$1,-verilog)		\
                          $(call shallow-get,mhdl_opt,$1)				\
	                  $(call get,mhdl_global_opt,$1)				\
                          $(foreach d,$(call get,mhdl_ib_path mhdl_output,$1),-ib $d)	\
                          $(foreach d,$(call get,mhdl_incdir,$1),-I $d))
$(foreach f,$2,$(eval $(call single-mhdl-file-rule,$(MHDLC_OPT_FLAT),$(f))))
endef

# $1: dependent mhdl file base name, e.g., n2core_128_16
define chain-extra-mhdl-depend
$(MAKECMDGOALS) : mhdl/$1
endef

# $1: module, from which mhdl options are extracted
define populate-mhdl-rules
$(call batch-mhdl-file-rule,$1,$(shell find $(call shallow-get,mhdl_mb_path,$1) -type f -name "*.mhdl"))
$(foreach d,$(call shallow-get,mhdl_depend,$1),$(eval $(call chain-extra-mhdl-depend,$d)))
endef
