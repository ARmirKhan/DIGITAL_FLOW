read_verilog rslt/${MODULE}.autopg.mapped.vg

source $SDC_TCL

group_path -name input_to_reg    -from [all_inputs]
group_path -name reg_to_output   -to [all_outputs]
group_path -name input_to_output -from [all_inputs] -to [all_outputs]

set memory_in {}
foreach_in_collection m [get_cells -hier *tsmc_r?m*] {
    set memory_in [add_to_collection $memory_in [get_pins [get_object_name $m]/* -filter "pin_direction == in"]] 
}    

if {[sizeof_collection $memory_in] != 0} { 
     group_path -to $memory_in -name to_memory_in
}    

set memory_out {}
foreach_in_collection m [get_cells -hier *tsmc_r?m*] {
    set memory_out [add_to_collection $memory_out [get_pins [get_object_name $m]/* -filter "pin_direction == out"]] 
}    

if {[sizeof_collection $memory_out] != 0} { 
     group_path -through $memory_out -name from_memory_out
}    

update_timing

report_constraint -all_violator -max_delay -nosplit > $log_dir/.report_constraint.rpt

foreach_in_collection pg_col [get_path_groups *] {
  set pg [get_object_name $pg_col]

  if {[sizeof_collection [get_timing_path -group $pg]]} {
    # use perl to generate 'get_timing_paths' list from report_constraint.log
    # the paths included has specified path_group and slack range
    exec perl -s $env(PROJECT_SRC)/verif/common/UVE/signoff_flow/bin/report_constraint_post.pl -base_dir=$log_dir -group=$pg -nworst=$nworst

    if {[file exists $log_dir/group__$pg/.rpt_vio_path.tcl]} {
      source $log_dir/group__$pg/.rpt_vio_path.tcl
    }
  }
}

exit
