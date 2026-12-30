ude_read_design full_ddc

source $env(PROJECT_SRC)/verif/common/UVE/signoff_flow/tcl/proc_path_groups.tcl

proc_path_groups_mapped

# recompile after applying false path
set_host_options -max_cores $::MAX_CORE
compile_ultra -inc

proc_remove_path_groups

write_file -hierarchy -format ddc     -output rslt/${MODULE}.autopg.mapped.ddc
write_file -hierarchy -format verilog -output rslt/${MODULE}.autopg.mapped.vg

exit
