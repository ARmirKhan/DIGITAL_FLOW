# Basic VC Spyglass lint TCL file.

# Below feature need license: VC-CDC-ADV, VC-STATIC-CDC-DEBUG-ML
enable_rca_cluster -app lint

#### Setting app vars
#Settings to enable VC Spyglass Lint flow
set_app_var enable_lint true
set_app_var enable_lint_save true
# set_app_var enable_abstraction true
#set_app_var prefer_lib_over_rtl false
set_app_var prefer_lib_or_rtl_model rtl
set_app_var gen_for_loop_iterations 40960

set_app_var enable_nextgen_cdc true
set_app_var set_blackbox_mem_limit 4096
check_hdl_lib -all

configure_lint_tag -enable -tag W162  -goal lint_rtl
configure_lint_tag -enable -tag W163  -goal lint_rtl
configure_lint_tag -enable -tag W164a -goal lint_rtl
configure_lint_tag -enable -tag W164a_b -goal lint_rtl
configure_lint_tag -enable -tag W164a_b -goal lint_rtl
configure_lint_tag -enable -tag W164b -goal lint_rtl
configure_lint_tag -enable -tag W164c -goal lint_rtl
configure_lint_tag -enable -tag W287a -goal lint_rtl -severity error
configure_lint_tag -enable -tag W415  -goal lint_rtl -severity error
configure_lint_tag -enable -tag W415a  -goal lint_rtl -severity error
configure_lint_tag -enable -tag checkMultipleDrivers -goal lint_rtl -severity error
configure_lint_tag -enable -tag ConstantInput-ML -goal lint_rtl
#configure_lint_tag -enable -tag InoutPortConnectionSanity-ML -goal lint_rtl -severity error
configure_lint_tag -enable -tag UndrivenNet-ML -goal lint_rtl -severity error
configure_lint_tag -enable -tag UndrivenNUnloaded-ML -goal lint_rtl -severity error
configure_lint_tag -enable -tag UndrivenOutPort-ML -goal lint_rtl -severity error
configure_lint_tag -enable -tag UndrivenOutTermNLoaded-ML -goal lint_rtl -severity error
configure_lint_tag -enable -tag W362  -goal lint_rtl -severity error
#configure_lint_tag -enable -tag MEMBERWIDTHMISMATCH-ML  -goal lint_rtl -severity error
#
##temp rules add by diaojun
configure_lint_tag -enable -tag STARC05-1.3.1.7 -goal lint_rtl
configure_lint_tag -enable -tag STARC05-2.3.6.1 -goal lint_rtl
configure_lint_tag -enable -tag STARC05-2.8.4.1a -goal lint_rtl
configure_lint_tag -enable -tag STARC05-2.9.1.2e -goal lint_rtl
configure_lint_tag -enable -tag UnloadedInPort-ML -goal lint_rtl
configure_lint_tag -enable -tag W287C -goal lint_rtl
configure_lint_tag -enable -tag W438 -goal lint_rtl
configure_lint_tag -enable -tag W456 -goal lint_rtl
configure_lint_tag -enable -tag W494 -goal lint_rtl
configure_lint_tag -enable -tag W527 -goal lint_rtl
configure_lint_tag -enable -tag W551 -goal lint_rtl
configure_lint_tag -enable -tag W576 -goal lint_rtl
configure_lint_tag -enable -tag DuplicateCase-ML               -goal lint_rtl -severity error
configure_lint_tag -enable -tag ImplicitAlways-ML              -goal lint_rtl
configure_lint_tag -enable -tag RedundantLogicalOpInExpr-ML    -goal lint_rtl -severity error
configure_lint_tag -enable -tag RegisterStuckInResetState-ML   -goal lint_rtl -severity error
configure_lint_tag -enable -tag UnInitializedReset-ML          -goal lint_rtl -severity error
configure_lint_tag -enable -tag UnloadedOutTerm-ML             -goal lint_rtl



#configure_lint_tag_parameter -tag MEMBERWIDTHMISMATCH-ML -parameter use_lrm_width -value yes -goal lint_rtl
set lrm_list {STARC05-2.1.3.1 STARC05-2.10.3.2a W110 W116 W263 W362 W416 W164a W164a_b W164c W164b W486}
foreach element $lrm_list {
    configure_lint_tag_parameter -tag $element -parameter use_lrm_width -value yes -goal lint_rtl
}

set check_value_list {STARC05-2.10.3.2a W116 W164a_b W164b W362 W416 W164a}
foreach element $check_value_list {
    configure_lint_tag_parameter -tag $element -parameter CHECK_STATIC_VALUE -value yes -goal lint_rtl
}

configure_lint_tag_parameter -tag W164b -parameter strict        -value yes -goal lint_rtl

configure_lint_tag_parameter -tag W528 -parameter disable_signal_usage_report -value yes -goal lint_rtl
configure_lint_tag_parameter -tag W241 -parameter disable_signal_usage_report -value yes -goal lint_rtl
configure_lint_tag_parameter -tag W240 -parameter disable_signal_usage_report -value yes -goal lint_rtl
configure_lint_tag_parameter -tag W123 -parameter disable_signal_usage_report -value yes -goal lint_rtl
configure_lint_tag_parameter -tag W123 -parameter HANDLE_LARGE_BUS -value yes -goal lint_rtl
configure_lint_tag_parameter -tag W415a -parameter check_initialization_assignment -value yes -goal lint_rtl
configure_lint_tag_parameter -tag W415a -parameter ignore_multi_assign_in_forloop  -value yes -goal lint_rtl
configure_lint_tag_parameter -tag W415a -parameter ignore_reinitialization         -value yes -goal lint_rtl
configure_lint_tag_parameter -tag W415a -parameter ignore_if_case_statement -value yes -goal lint_rtl
configure_lint_tag_parameter -tag ConstantInput-ML -parameter allow_combo_logic_base -value yes -goal lint_rtl
configure_lint_tag_parameter -tag ConstantInput-ML -parameter strict -value yes -goal lint_rtl
configure_lint_tag_parameter -tag W362 -parameter CHECK_SIGN_EXTEND -value yes -goal lint_rtl
configure_lint_tag_parameter -tag W527 -parameter AVOID_SEQ_LOGIC -value yes -goal lint_rtl

configure_lint_setup -goal lint_rtl -j $LINT_CORE_NUM

if {$USE_DW_LIB != {}} {
   dw_analyze -dwroot $DC_HOME dw_lib
   set_app_var vsi_dwroot $::DW_LIB_PATH
}

#### Enabling/Disabling translated Spyglass rules
#source ./gen_rules.tcl

#### Reading and applying waive -ip/-du

#### Design read
#set_app_var analyze_skip_translate_body false

#### Set manual blackbox
foreach f $LINT_SETTING {
    puts "Apply lint setting: $f"
    source $f
}


#define_design_lib WORK -path ./spyglass/baseband_top/WORK/VCS 
analyze -format sverilog -vcs {-f vlog.filelist -timescale=1ns/1ps}

if { [info procs vclint_callback_post_analyze] != {} }  {
    puts "Call vclint_callback_post_analyze from $SOPFLOW_CALLBACK"
    vclint_callback_post_analyze
} else {
    puts "No vclint_callback_post_analyze defined, skip this callback"
}


elaborate $MODULE_NAME

#### Translated Spyglass SGDC

foreach m $SUB_LINT_MODULES {
    puts "Waive IP: $m"
    waive_lint -ip $m -add $m
}

foreach f $COMMON_SETTING {
    puts "Apply common setting: $f"
    source $f
}

foreach w $GLOBAL_LINT_WAIVERS {
    puts "Apply global waiver: $w"
    manage_waiver_file -add $w
}


foreach w $COMMON_LINT_WAIVERS {
    puts "Apply common waiver: $w"
    manage_waiver_file -add $w
}

foreach w $LINT_WAIVERS {
    puts "Apply lint waiver: $w"
    manage_waiver_file -add $w
}

#### Reading and applying spyglass message based waiver

#### Running checks in VC Lint
check_lint

# Performs RCA
execute_rootcause_analysis -app lint

# !! Doesn't work for Lint session
# create_lint_abstract_model
# write_abstract_model -path rslt/$MODULE_NAME
# 

#### Report Generation
#report_lint -limit 0 -verbose -include_waived -gen_empty -report {sg_moresimple sg_waiver sg_count} -filter {Goal==test_goal}
report_lint -limit 0 -verbose -include_waived -gen_empty -report {sg_moresimple sg_waiver sg_count} -file rpt/report_lint.rpt

report_lint -limit 0 -severity {error warning} -list -file rpt/report_lint.summary
report_lint -limit 0 -severity {error warning} -list -only_waived -file rpt/report_lint.waived

# # ----------------------------------------
# # within vc_static_shell: restart_session -session rslt/lint
# # at command line: vc_static_shell -restart rslt/lint -verdi
# checkpoint_session -full -session rslt/lint

# ----------------------------------------
# save_session style
# within vc_static_shell: restore_session -session rslt/lint
# at command line: vc_static_shell -x "restore_session -session rslt/session_lint"
save_session -session rslt/session_lint


if {$BATCH_MODE == 1} {
    quit
} else {
    view_activity
}
