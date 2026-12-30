if { [info exists abstraction_name] && [info exists abstraction_path] && ( [llength $abstraction_name] == [llength $abstraction_path] ) } {
    set index 0
    foreach abstraction_index $abstraction_name {
        # set_top_implementation_options -block_references $abstraction_index 
        # VG statistic should read full ddc
        set abstraction_index_path [lindex $abstraction_path $index]
        puts "$aliPDFMsgInfo: Load full subdesign netlist: $abstraction_index"
        read_ddc $abstraction_index_path/$abstraction_index.ddc
        incr index
    }
}

read_ddc $module_ddc
current_design $DESIGN_NAME

link

redirect -f rpt/report_area.rpt {report_area -physical -nosplit -hierarchy}

check_design > rpt/check_design.mapped.rpt

source -e -v $module_sdc

if { [shell_is_dcnxt_shell] }  {
    set_app_var sdc_runtime_analysis_enable true
    # redirect SDC checking to stdout
    set_app_var sdc_runtime_analysis_log_file log/sdc_runtime_check_timing.log
}

redirect -tee -file rpt/check_timing.mapped.rpt {check_timing -sdc_runtime} 
ude_all_registers


set all_mems [ude_get_all_mem_inst]
puts [get_object_name $all_mems]
#redirect -file rpt/memory_instance.rpt {puts "# All memory instances"}
redirect -file rpt/memory_instance.rpt {puts ""}
foreach_in_collection m $all_mems {
    set mem_name [get_object_name $m]
    redirect -append -file rpt/memory_instance.rpt {puts $mem_name}
}

ude_check_error

exit
