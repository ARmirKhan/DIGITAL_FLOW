# Below feature need license: VC-CDC-ADV, VC-STATIC-CDC-DEBUG-ML
# Specify app name on which to apply clustering. NOTE: This feature is not in production for RDC.
# enable_rca_cluster -app RDC

set_app_var enable_rdc true
#set_app_var enable_abstraction true
#set_app_var prefer_lib_over_rtl false
#set_app_var prefer_lib_or_rtl_model rtl
set_app_var gen_for_loop_iterations 40960
configure_rdc_corrupt -report_rdc_on_cdc true

set_app_var use_design_x_as_0                    true
set_app_var enable_library_scan_in_design_read   true
##set_app_var cdc_dump_clkpath_case_analysis true
set_app_var eval_generated_clocks true
set_app_var analyze_skip_translate_body false

set_app_var enable_dc_naming_style true

set_app_var set_blackbox_mem_limit 4096
check_hdl_lib -all

if {$USE_DW_LIB != {}} {
   set_app_var vsi_dwroot $DW_LIB_PATH
}

#### Enabling/Disabling translated Spyglass rules
#source ./gen_rules.tcl

#### Reading and applying waive -ip/-du

#### Set manual blackbox

#define_design_lib WORK -path ./spyglass/baseband_top/WORK/VCS 
set hier_rpt_opt {}
if {$ETM_SYN_FLOW == {1} } {
    set_app_var prefer_lib_or_rtl_model lib
}
# if {$HIERARCHICAL_FLOW == {1} } {
#     set hier_rpt_opt {-hier_qor}
#     set_app_var enable_hierflow_compatible_reporting true
#     foreach m $SUB_CDC_MODULES {
#         set_abstract_model -module $m -path ../$m/rslt/$m
#     }
# } else {
#     set hier_rpt_opt {}
# }

analyze -format sverilog -vcs {-f vlog.filelist -timescale=1ns/1ps}

if { [info procs vcrdc_callback_post_analyze] != {} }  {
    puts "Call vcrdc_callback_post_analyze from $SOPFLOW_CALLBACK"
    vcrdc_callback_post_analyze
} else {
    puts "No vcrdc_callback_post_analyze define, skip this callback"
}

elaborate $MODULE_NAME

if { [info procs vcrdc_callback_post_elaborate] != {} }  {
    puts "Call vcrdc_callback_post_elaborate from $SOPFLOW_CALLBACK"
    vcrdc_callback_post_elaborate
} else {
    puts "No vcrdc_callback_post_elaborate define, skip this callback"
}

# RDC_SETTING should be collected in makefile
# All config_rdc_* commands
foreach f $COMMON_SETTING {
    puts "Apply common setting: $f"
    source $f
}

foreach f $CDC_RDC_SETTING {
    puts "Apply CDC/RDC setting: $f"
    source $f
}

if { [info procs vcrdc_callback_pre_sdc] != {} }  {
    puts "Call vcrdc_callback_pre_sdc from $SOPFLOW_CALLBACK"
    vcrdc_callback_pre_sdc
} else {
    puts "No vcrdc_callback_pre_sdc define, skip this callback"
}

# Read DC produced SDC
foreach f $SDC {
    puts "Read SDC: $f"
    source $f
}

if { [info procs vcrdc_callback_post_sdc] != {} }  {
    puts "Call vcrdc_callback_post_sdc from $SOPFLOW_CALLBACK"
    vcrdc_callback_post_sdc
} else {
    puts "No vcrdc_callback_post_sdc define, skip this callback"
}


# vc_static specific constraint
# create_reset, create_static
foreach f $SGDC {
    puts "Read SGDC: $f"
    source $f
}

if { [info procs vcrdc_callback_post_sgdc] != {} }  {
    puts "Call vcrdc_callback_post_sgdc from $SOPFLOW_CALLBACK"
    vcrdc_callback_post_sgdc
} else {
    puts "No vcrdc_callback_post_sgdc define, skip this callback"
}


# foreach m $SUB_RDC_MODULES {
#     puts "Waive IP: $m"
#     waive_rdc -ip $m -add $m
# }

foreach w $COMMON_RDC_WAIVERS {
    puts "Apply common waiver: $w"
    manage_waiver_file -add $w
}

foreach w $RDC_WAIVERS {
    puts "Apply waiver: $w"
    manage_waiver_file -add $w
}


foreach stage {setup corruption} {
    check_rdc -type $stage
    set cmd "report_rdc -stage $stage -verbose -limit 0 -file rpt/report_rdc.$stage.rpt $hier_rpt_opt"
    eval $cmd
}

report_rdc -limit 0 -severity {error warning} -list -file rpt/report_rdc.summary
report_rdc -limit 0 -severity {error warning} -list -only_waived -file rpt/report_rdc.waived


# # ----------------------------------------
# # within vc_static_shell: restart_session -session rslt/cdc
# # at command line: vc_static_shell -restart rslt/cdc -verdi
# checkpoint_session -full -session rslt/rdc

# ----------------------------------------
# save_session style
# within vc_static_shell: restore_session -session rslt/cdc
# at command line: vc_static_shell -x "restore_session -session rslt/session_rdc"
save_session -session rslt/session_rdc



if {$BATCH_MODE == 1} {
    quit
} else {
    view_activity
}
