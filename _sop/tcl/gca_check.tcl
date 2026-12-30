gui_stop 

if {$::IS_PRVG != {} } {
    read_verilog $::PRVG_LIST
} else {
    read_verilog $::SYNVG_LIST
}

current_design $::MODULE_NAME
link_design

if { [info procs ptgca_callback_pre_sdc] != {} }  {
    puts "Call ptgca_callback_pre_sdc from $SOPFLOW_CALLBACK"
    ptgca_callback_pre_sdc
} else {
    puts "No ptgca_callback_pre_sdc defined, skip this callback"
}


foreach f $::SDC_LIST {
    source $f
}

# if { $FLAT_PT_FLOW == {} } {
#     # non-flat PT flow, need to source max_delay
#     source -v -echo $ABS_MAX_DELAY_SDC
# }

if { $WITHOUT_IDEAL == {} } {
    ude_load_dc_ideal_network    
}

if { [info procs ptgca_callback_post_sdc] != {} }  {
    puts "Call ptgca_callback_post_sdc from $SOPFLOW_CALLBACK"
    ptgca_callback_post_sdc
} else {
    puts "No ptgca_callback_post_sdc defined, skip this callback"
}


analyze_design

redirect -tee -file rpt/report_analysis_coverage.rpt {report_analysis_coverage -exclude_untested "constant_disabled case_disabled" -status_details untested}

save_session -include libraries rslt/$::MODULE_NAME.session

exit
