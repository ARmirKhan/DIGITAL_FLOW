global_lint_waivers =

$(call declare-mod, common_funcs)
$(call add,ihdr,common_funcs, $(sop_base)/rtl/common_funcs.vh)
$(call add,idir,common_funcs, $(sop_base)/rtl)
$(call add,mhdl_incdir,common_funcs,$(sop_base)/rtl)

.PHONY: mapi/show_cell_wrapper_mods
mapi/show_cell_wrapper_mods : 
	@echo "----------------------------------------"
	@echo "    Cell wrapper mods "
	@echo "----------------------------------------"
	@echo $(strip $(CELL_WRAPPER_MODS)) | sed -r -e 's/ /\n/g' | sort
	@echo "  "
