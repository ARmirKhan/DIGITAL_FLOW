set flatten_sdc 0

set dc_allow_rtl_pg true
set mv_upf_tracking false

exec mkdir -p $::env(PROJECT_BUILD)/backend/syn/$::MODULE_NAME/scr
exec mkdir -p $::env(PROJECT_BUILD)/backend/syn/$::MODULE_NAME/con/func_sdc
exec mkdir -p $::env(PROJECT_BUILD)/backend/syn/$::MODULE_NAME/con/special_list

# Script collected in soprun syn for MidEnd flow
set me_tcl_pre_analyze_tcl $::env(PROJECT_BUILD)/backend/syn/$::MODULE_NAME/scr/$::MODULE_NAME.tcl
set me_tcl_pre_compile_tcl $::env(PROJECT_BUILD)/backend/syn/$::MODULE_NAME/con/$::MODULE_NAME.DE.pre_compile.tcl


#####TongChips Specific # $local_max_delay_sdc_file is only generated for designer's reference, it will not be used by 'soprun syn' flow
#####TongChips Specific set local_abs_max_delay_sdc_file rslt/$::MODULE_NAME.abs.set_max_delay.sdc
#####TongChips Specific set local_max_delay_sdc_file rslt/$::MODULE_NAME.set_max_delay.sdc
#####TongChips Specific set release_max_delay_sdc_file $::env(PROJECT_BUILD)/backend/syn/$::MODULE_NAME/con/func_sdc/$::MODULE_NAME.set_max_delay.sdc
#####TongChips Specific 
#####TongChips Specific set local_set_dont_touch_tcl rslt/$::MODULE_NAME.set_dont_touch.tcl
#####TongChips Specific set release_set_dont_touch_tcl $::env(PROJECT_BUILD)/backend/syn/$::MODULE_NAME/con/$::MODULE_NAME.set_dont_touch.tcl
#####TongChips Specific 
#####TongChips Specific set local_set_size_only_tcl rslt/$::MODULE_NAME.set_size_only.tcl
#####TongChips Specific set release_set_size_only_tcl $::env(PROJECT_BUILD)/backend/syn/$::MODULE_NAME/con/$::MODULE_NAME.set_size_only.tcl
#####TongChips Specific 
#####TongChips Specific
set local_set_ideal_network_tcl rslt/$::MODULE_NAME.set_ideal_network.tcl
#####TongChips Specific
set release_set_ideal_network_tcl $::env(PROJECT_BUILD)/backend/syn/$::MODULE_NAME/con/$::MODULE_NAME.set_ideal_network.tcl
#####TongChips Specific 
#####TongChips Specific set local_dont_merge_list rslt/$::MODULE_NAME.dont_merge.list
#####TongChips Specific set release_dont_merge_list $::env(PROJECT_BUILD)/backend/syn/$::MODULE_NAME/con/$::MODULE_NAME.dont_merge.list
#####TongChips Specific 
#####TongChips Specific set local_skew_list rslt/$::MODULE_NAME.skew.self_ips.list
#####TongChips Specific set release_skew_list $::env(PROJECT_BUILD)/backend/syn/$::MODULE_NAME/con/special_list/$::MODULE_NAME.skew.self_ips.list
#####TongChips Specific 
#####TongChips Specific set local_clk_glitch_free_list rslt/$::MODULE_NAME.clk_glitch_free.list
#####TongChips Specific set release_clk_glitch_free_list $::env(PROJECT_BUILD)/backend/syn/$::MODULE_NAME/con/special_list/$::MODULE_NAME.clk_glitch_free.list


ude_collect_syn_callback

#ude_check_fab_process

ude_dc_set_pin_name

if { [info procs dc_callback_pre_analyze] != {} } {
    puts "Call dc_callback_pre_analyze from $SOPFLOW_CALLBACK"
    dc_callback_pre_analyze
    ude_check_error
} else {
    puts "No dc_callback_pre_analyze defined, skip this callback"
}

ude_analyze
ude_check_error

if { [info procs dc_callback_post_analyze] != {} } {
    puts "Call dc_callback_post_analyze from $SOPFLOW_CALLBACK"
    dc_callback_post_analyze
    ude_check_error
} else {
    puts "No dc_callback_post_analyze defined, skip this callback"
}

ude_elaborate
# Do NOT check_error here because elaborate could
# have error due to link failure, which will be fixed
# by dc_callback_post_elaborate. 
# ude_check_error

if { [info procs dc_callback_post_elaborate] != {} } {
    puts "Call dc_callback_post_elaborate from $SOPFLOW_CALLBACK"
    dc_callback_post_elaborate
    ude_check_error
} else {
    puts "No dc_callback_post_elaborate defined, skip this callback"
}

ude_link
set_wire_load_mode top

if {$DC_SCRIPT_AFTER_LINK != {}} {
    puts "Source $DC_SCRIPT_AFTER_LINK"
    source $DC_SCRIPT_AFTER_LINK
}

ude_check_error

if { [info procs dc_callback_post_link] != {} } {
    puts "Call dc_callback_post_link from $SOPFLOW_CALLBACK"
    dc_callback_post_link
    ude_check_error
} else {
    puts "No dc_callback_post_link defined, skip this callback"
}

if {$UPF_LIST != {} } {
    set auto_insert_level_shifters true
    set auto_insert_level_shifters_on_clocks all
    set upf_levshi_on_constraint_only true
    
    set mv_upf_strategy_in_inst_name true

    set upf_allow_refer_before_define true
    # set_app_var enable_golden_upf true
    set_app_var upf_create_implicit_supply_sets true

    set_app_var hdlin_enable_upf_compatible_naming true

    set_app_var mv_insert_level_shifters_on_ideal_nets all
    set mv_allow_ls_on_leaf_pin_boundary TRUE

    convert_pg -net_creation_style domain_dependent

    foreach f $UPF_LIST {
        puts "$f"
        set upf_name [file rootname [file tail $f]]
        # redirect -file ./log/load_upf_$upf_name.log {load_upf $f -strict_check true}
        redirect -file ./log/load_upf_$upf_name.log {load_upf $f}
    }
    
    if { [info procs dc_callback_load_upf] != {} } {
        puts "Call dc_callback_load_upf from $SOPFLOW_CALLBACK"
        dc_callback_load_upf
        ude_check_error
    } else {
        puts "No dc_callback_load_upf defined, skip this callback"
    }
    
    if {$SUB_MODULES != {}} {
        puts "Low Power Info would be passed from $SUB_MODULES"
        propagate_constraints -power_supply_data
    }

    ude_check_error

    foreach_in_collection suppNets [get_supply_nets] {
        echo "Supply net [get_object_name $suppNets]"
    }

    if { [info procs dc_callback_upf_set_voltage] != {} } {
        puts "Call dc_callback_upf_set_voltage from $SOPFLOW_CALLBACK"
        dc_callback_upf_set_voltage
        ude_check_error
    } else {
        puts "No dc_callback_upf_set_voltage defined, skip this callback"
    }
    
    redirect -tee -file rpt/check_upf.rpt {check_upf}
    redirect -tee -file rpt/report_power_domain.rpt {report_power_domain -hierarchy}
    redirect -tee -file rpt/report_pst.rpt {report_pst}
    redirect -tee -file rpt/report_power_switch.rpt {report_power_switch -verbose}
    redirect -tee -file rpt/report_supply_net.rpt {report_supply_net}
    redirect -tee -file rpt/analyze_mv_feasibility.rpt {analyze_mv_feasibility}


    insert_mv_cells -all
    ##
    # redirect -tee -file rpt/analyze_mv_feasibility.html {analyze_mv_feasibility -format html}
    
    uniquify -dont_skip_empty_designs

    redirect -tee -file ./rpt/check_mv_design.unmapped.rpt {check_mv_design -verbose}

    if {![check_mv_design -power_nets]} {
        puts "Error: One or more supply nets are missing a defined voltage"
        ude_exit
    }

    ude_check_error
}


# unmapped vg will of course contain unmapped components
# VO-12 should be disabled temporarily
suppress_message VO-12 
ude_write_vg unmap
unsuppress_message VO-12

#####TongChips Specific 
#####TongChips Specific ude_set_dtso_cells

ude_check_error

if {$IS_TOP != {} || $COMPILE_STYLE == "quick"} {
    puts "SDC is not source for top and wrapper modules"
    if {$SRC_SDC != {}} {
        source -v -e $SDC_TCL

        ude_vendor_specific_constraint
        ude_check_error
    }
} else {
    # $SDC_TCL might use some global variables without $:: qualifier
    puts "Working dir: [pwd]"
    puts "SDC file: $SDC_TCL"
    source -v -e $SDC_TCL

    ude_vendor_specific_constraint
    ude_check_error
}

update_timing
ude_check_error

ude_set_clock_uncertainty_for_dc
ude_set_timing_derate

#####TongChips Specific
ude_set_ideal_network

redirect -tee -file rpt/report_clock_hierarchy.rpt {report_clock_hierarchy}

# tongchips_set_abs_max_delay $local_abs_max_delay_sdc_file
# tongchips_set_afifo_max_delay $local_max_delay_sdc_file w $local_skew_list w $local_dont_merge_list w
# tongchips_set_value_deliver_max_delay $local_max_delay_sdc_file a $local_skew_list a $local_dont_merge_list a
# tongchips_set_value_deliver_1cycle_max_delay $local_max_delay_sdc_file a $local_skew_list a $local_dont_merge_list a
#####TongChips Specific 
#####TongChips Specific if {$::NO_AUTO_MAX_DELAY == 1} {
#####TongChips Specific     puts "NO_AUTO_MAX_DELAY set, skip automatic max_delay sourcing, but '$local_abs_max_delay_sdc_file' will always be generated, just like I will always love you..."
#####TongChips Specific } else {
#####TongChips Specific     exec touch $local_max_delay_sdc_file
#####TongChips Specific     source -e -v $local_max_delay_sdc_file
#####TongChips Specific }

#ude_check_design_timing unmap


if { $DC_ELAB_ONLY != {} } {
    exit
}

ude_select_library_cell

if { [info procs dc_callback_pre_compile] != {} } {
    puts "Call dc_callback_pre_compile from $SOPFLOW_CALLBACK"
    dc_callback_pre_compile
    ude_check_error
} else {
    puts "No dc_callback_pre_compile defined, skip this callback"
}

if { [info procs dc_callback_extra_optimzation] != {} } {
    puts "Call dc_callback_extra_optimzation from $SOPFLOW_CALLBACK"
    dc_callback_extra_optimzation
    ude_check_error
} else {
    puts "No dc_callback_extra_optimzation defined, skip this callback"
}


if {$DC_SCRIPT_PRE_COMPILE != {}} {
    puts "Source $DC_SCRIPT_PRE_COMPILE"
    source $DC_SCRIPT_PRE_COMPILE
}

ude_check_error
ude_compile



if { [info procs dc_callback_post_compile] != {} } {
    puts "Call dc_callback_post_compile from $SOPFLOW_CALLBACK"
    dc_callback_post_compile
    ude_check_error
} else {
    puts "No dc_callback_post_compile defined, skip this callback"
}

ude_write_vg mapped
ude_check_error


#####TongChips Specific puts "Collect glitch free mux instance"
#####TongChips Specific ude_get_glitch_free_mux_list
#####TongChips Specific 
#####TongChips Specific puts "re-generate dt/so after compilation"
#####TongChips Specific ude_set_dtso_cells
#####TongChips Specific 
#####TongChips Specific
puts "re-generate ideal after compilation"
#####TongChips Specific
ude_set_ideal_network
#####TongChips Specific 
#####TongChips Specific tongchips_set_abs_max_delay $local_abs_max_delay_sdc_file
#####TongChips Specific tongchips_set_afifo_max_delay $local_max_delay_sdc_file w $local_skew_list w $local_dont_merge_list w
#####TongChips Specific tongchips_set_value_deliver_max_delay $local_max_delay_sdc_file a $local_skew_list a $local_dont_merge_list a
#####TongChips Specific tongchips_set_value_deliver_1cycle_max_delay $local_max_delay_sdc_file a $local_skew_list a $local_dont_merge_list a

#####TongChips Specific # Append more dont_merge by auto-colllecting
#####TongChips Specific ude_get_dont_merge_list


# exec cp -f $local_max_delay_sdc_file $release_max_delay_sdc_file
#####TongChips Specific exec cp -f $local_set_dont_touch_tcl    $release_set_dont_touch_tcl
#####TongChips Specific exec cp -f $local_set_size_only_tcl     $release_set_size_only_tcl
#####TongChips Specific exec cp -f $local_set_ideal_network_tcl $release_set_ideal_network_tcl
#####TongChips Specific exec cp -f $local_dont_merge_list       $release_dont_merge_list
#####TongChips Specific exec cp -f $local_skew_list             $release_skew_list
#####TongChips Specific exec cp -f $local_clk_glitch_free_list  $release_clk_glitch_free_list



if {$UPF_LIST != {} } {
    # save_upf -supplemental rslt/${MODULE_NAME}.supp.upf -include_supply_exceptions
    save_upf rslt/${MODULE_NAME}.upf
    redirect -tee -file ./rpt/check_mv_design.mapped.rpt {check_mv_design -verbose}
}

ude_check_error
ude_check_design_timing mapped

ude_post_compile_report

write_script -no_annotated_check -no_annotated_delay -no_cg -format dctcl -output rslt/${MODULE_NAME}.dctcl

exec $env(PROJECT_HOME)/flow/_sop/bin/create_cell_statistics.sh rpt/report_reference.mapped.rpt
#####TongChips Specific exec cat rslt/$::MODULE_NAME.func.sdc $local_max_delay_sdc_file > rslt/$::MODULE_NAME.merged.sdc


exit
