set_app_var enable_page_mode false

# Add this setting as required by Carrie
set timing_input_port_default_clock true

ude_read_design

if { [info procs ptshell_callback_pre_sdc] != {} }  {
    puts "Call ptshell_callback_pre_sdc from $SOPFLOW_CALLBACK"
    ptshell_callback_pre_sdc
} else {
    puts "No ptshell_callback_pre_sdc defined, skip this callback"
}

if {$FLAT_PT_FLOW != {}} {
    # Use catch to avoid exception return value when nothing is greped
    catch {exec egrep "synopsys_program_name|set_ideal_network|sizeonly|set_dont_touch|set_uncertainty" $FLAT_SDC_LIST > rpt/check_no_allow_syntax.rpt}
    redirect -tee -file rpt/read_sdc.log {source -v -echo $FLAT_SDC_LIST}
} else {
    # Use catch to avoid exception return value when nothing is greped
    catch {exec egrep "synopsys_program_name|set_ideal_network|sizeonly|set_dont_touch|set_uncertainty" $SDC_LIST > rpt/check_no_allow_syntax.rpt}
    redirect -tee -file rpt/read_sdc.log {source -v -echo $SDC_LIST}
}

# # This command is added as required by Carrie Hu
# This command is removed because it will make non-ideal on
# DC inserted CG 
# set_propagated_clock [all_clocks]


# if { $FLAT_PT_FLOW == {} && $USE_MIDEND_VG == {}} {
#     # non-flat PT flow, need to source max_delay
#     source -v -echo $ABS_MAX_DELAY_SDC
# }

# TongChips TODO if { $WITHOUT_IDEAL == {} } {
# TongChips TODO     ude_load_dc_ideal_network    
# TongChips TODO }

if { [info procs ptshell_callback_post_sdc] != {} }  {
    puts "Call ptshell_callback_post_sdc from $SOPFLOW_CALLBACK"
    ptshell_callback_post_sdc
} else {
    puts "No ptshell_callback_post_sdc defined, skip this callback"
}

ude_report_all_memory

ude_disbale_all_armrf2p_timing_check

redirect -tee -file rpt/report_clock_hierarchy.rpt {report_clock_hierarchy}

redirect -file rpt/report_clock.rpt {report_clock}
redirect -file rpt/report_clock_uncertainty.rpt {report_clock -skew}

redirect -file rpt/report_disabled_timing.rpt {report_disable_timing}
redirect -file rpt/check_timing.rpt {check_timing -v}
redirect -file rpt/check_timing_clock_crossing.log {check_timing -override_defaults clock_crossing -verbose}

redirect -file rpt/report_constraint.rpt {report_constraints -all_violator}
redirect -file rpt/report_min_period.rpt {report_min_period -all_violator}
redirect -file rpt/report_min_pulse_width.rpt {report_min_pulse_width -all_violator}

check_generated_master_clk

# report_timing
report_timing \
    -delay_type max \
    -path_type full_clock_expanded \
    -nets \
    -transition_time \
    -capacitance \
    -derate \
    > rpt/timing.max.overall.rpt

report_timing \
    -delay_type min \
    -path_type full \
    -nets \
    -slack_lesser_than 0.000 \
    -max_paths 200 \
    -crosstalk_delta \
    -derate \
    > rpt/timing.min.overall.rpt

if {$IS_SYNVG != 1} {
    report_timing \
        -delay_type min \
        -path_type full_clock_expanded \
        -nets \
        -transition_time \
        -capacitance \
        -derate \
        > rpt/timing.min.overall.rpt
}

#if {$IS_TOP != 1} {
#  group_path -name in2reg  -from [all_inputs]
#  group_path -name reg2out -to [all_outputs]
#  group_path -name in2out  -from [all_inputs] -to [all_outputs]
#}

# foreach_in_collection g [get_path_groups] {
#     set g_name [string map {/ . [ _ ] _} [get_object_name $g]]

#     report_timing \
#         -delay_type max \
#         -max_paths 10 \
#         -group $g_name \
#         -path_type full_clock_expanded \
#         -nets \
#         -transition_time \
#         -capacitance \
#         -derate \
#         > rpt/timing.$g_name.rpt

#     if {$IS_SYNVG != 1} {
#         report_timing \
#             -delay_type min \
#             -max_paths 10 \
#             -group $g_name \
#             -path_type full_clock_expanded \
#             -nets \
#             -transition_time \
#             -capacitance \
#             -derate \
#             >> rpt/timing.$g_name.rpt
#     }
# }

if { [info procs ptshell_callback_extra_timing_check] != {} }  {
    puts "Call ptshell_callback_extra_timing_check from $SOPFLOW_CALLBACK"
    ptshell_callback_extra_timing_check
} else {
    puts "No ptshell_callback_extra_timing_check defined, skip this callback"
}

#ude_set_clock_group_sanity_check

write_sdc -nosplit rslt/${MODULE_NAME}.pt.func.sdc

extract_model -output $MODULE_NAME -format {db lib}

set_app_var enable_page_mode true

save_session -include libraries rslt/${MODULE_NAME}.session

ude_check_error

exit
