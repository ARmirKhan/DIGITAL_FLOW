#enable gateslib change to slib by tools(To avoid blockbox ERROR)
set_option enable_gateslib_autocompile yes

set_option hdlin_translate_off_skip_text yes
set_option hdlin_synthesis_off_skip_text yes
set_option report_ip_waiver yes
set_option prefer_tech_lib yes
set_option extractDomainInfo true
set_option enableSV yes
set_option enableSV09 yes
set_option mthresh 819200
set_option define_cell_sim_depth 15
set_option sgsyn_loop_limit 20480000
set_option dw yes
set_option generate_consolidated_waiver_file yes
set_parameter use_hier_sep_slash yes

set_option projectwdir rslt

current_methodology $SPYGLASS_HOME/GuideWare/latest/block/rtl_handoff

current_goal constraints/sdc_audit
set_parameter tc_domain_mode STA
set_parameter pt yes

current_goal constraints/sdc_check
set_parameter tc_domain_mode STA
set_goal_option overloadrules Domain_Missing01+severity=Warning
set_parameter pt yes

current_goal constraints/sdc_redundancy
set_parameter num_falsepath_max '100'
set_parameter tc_fanout_limit '2000'
set_parameter tc_clock_fanout_limit '2000'
set_parameter tc_domain_mode STA
set_goal_option overloadrules Domain_Missing01+severity=Warning
set_goal_option overloadrules Clk_Gen21+severity=Error
set_parameter pt yes

current_goal constraints/sdc_exception_struct
set_parameter tc_domain_mode STA
set_goal_option overloadrules Domain_Missing01+severity=Warning
set_goal_option overloadrules SCG04+severity=Warning
set_goal_option overloadrules TE_Conflict01+severity=Error
set_parameter pt yes

current_goal cdc/cdc_verify_struct
set_parameter tc_domain_mode STA
set_parameter pt yes

current_goal txv_verification/fp_mcp_verification
set_parameter tc_domain_mode STA
set_parameter pt yes
set_goal_option addrules {Txv_Gen_Assert}
set_parameter txv_run_audit 1

define_goal dft_goal -policy {dft} {
    set_goal_option addrules {Clock_11 Async_07}
}
