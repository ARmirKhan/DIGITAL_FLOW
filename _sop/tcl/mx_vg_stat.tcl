set flatten_sdc 1
set ::IS_SYN 0

ude_check_fab_process

lappend check_error_list LINT-0

ude_read_design vg
link
ude_set_default_threshold_voltage_groups
check_design > rpt/check_design.mapped.rpt

# exec mkdir -p $env(PROJECT_SRC)/deliver/netlist
# exec cp rslt/$MODULE_NAME.mapped.vg $env(PROJECT_SRC)/deliver/netlist

if {$SRC_SDC == {}} {
    puts "No sdc for $MODULE_NAME"
} elseif {$COMPILE_STYLE == "quick" } {
    puts "Skip check_timing for link only module: $MODULE_NAME"
} else {
    source -e -v $SDC_TCL
    ude_check_error
    # if { [file exists $MODULE_NAME.ptg.sdc] } {
    #     exec mkdir -p $env(PROJECT_SRC)/deliver/cons
    #     exec cp $MODULE_NAME.ptg.flatten.sdc $env(PROJECT_SRC)/deliver/cons/
    # }

    puts "Check timing..."
    redirect -tee -file rpt/check_timing.mapped.rpt {check_timing} 
    ude_all_registers
}


# ude_set_dtso_cells
# exec mkdir -p $env(PROJECT_SRC)/deliver/cell
# if { [sizeof_collection $SIZE_ONLY_CELL] } {
#     exec cp rpt/size_only_cell.list $env(PROJECT_SRC)/deliver/cell/$MODULE_NAME.so.list
# }

# if { [sizeof_collection $DONT_TOUCH_CELL] } { 
#     exec cp rpt/dont_touch_cell.list $env(PROJECT_SRC)/deliver/cell/$MODULE_NAME.dt.list
# }


# set fh [open $::env(PROJECT_SRC)/deliver/cell/$MODULE_NAME.syner.list w]
# foreach_in_collection c [get_cells -hierarchical -filter "ref_name =~ *ali_syncr_2*"] { 
#     puts $fh [get_object_name $c]
# }
# close $fh


report_threshold_voltage_group > rpt/report_threshold_voltage_group.rpt

report_qor > rpt/qor_vg_stat.rpt

redirect -f rpt/report_area_flattern.rpt {report_area -physical -nosplit -hierarchy}

set all_mems [ude_get_all_mem_inst]
puts [get_object_name $all_mems]
#redirect -file rpt/memory_instance.rpt {puts "# All memory instances"}
redirect -file rpt/memory_instance.rpt {puts ""}
foreach_in_collection m $all_mems {
    set mem_name [get_object_name $m]
    redirect -append -file rpt/memory_instance.rpt {puts $mem_name}
}

# exec mkdir -p $env(PROJECT_SRC)/deliver/memory

# if { [sizeof_collection $all_mems] } { 
#     exec cp rpt/memory_instance.rpt $env(PROJECT_SRC)/deliver/memory/$MODULE_NAME.mem.list
# }

if { [info procs dc_callback_post_vgstat] != {} } {
    echo "Call dc_callback_post_vgstat from $SOPFLOW_CALLBACK"
    dc_callback_post_vgstat
} else {
    puts "No dc_callback_post_vgstat define, skip this callback"
}

ude_check_error

exit
