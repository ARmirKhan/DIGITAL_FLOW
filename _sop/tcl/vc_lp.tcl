# Basic VC LP TCL file
source .synopsys_vcst.setup

# Below feature need license: VC-CDC-ADV, VC-STATIC-CDC-DEBUG-ML
enable_rca_cluster -app lp

## setting app vars
# search path and link library would be set in local .synopsys_vcst.setup
set_app_var enable_nearest_user_defined_obj true
# set_app_var enable_pst_from_pg_function true
set_app_var lp_enable_constant_propagation true
set_app_var ignore_tie_low_function_for_LS_checks true
set_app_var gen_for_loop_iterations 40960

# When design contains error, the session can still run
set_app_var enable_dirty_data true
# When UPF contains error, the session can still run
# set_app_var all_upf_error_proceed true
# When an error is reported during check, the session can still run
# set_app_var sh_continue_on_error true

## echo current check_stage and check_point
puts "check_stage is $CHECK_STAGE"
puts "check_point is $CHECK_POINT"

puts "Current module is $MODULE_NAME"
puts "Current flow is $SAM_FLOW"
## configuring message types
## read design
# checkpoint flow: lp -> design -> upf
# if check_point is design&upf then the design will not be read
puts "Perform design reading at [date]"
if {$CHECK_POINT == "lp" || $SAM_FLOW == 1} {
    if {$CHECK_STAGE == "rtl"} {
	set IS_RTL 1
        ## read design
        analyze -format sverilog -vcs {-f vlog.filelist -timescale=1ns/1ps}
        elaborate $MODULE_NAME
        # read_file -format sverilog -top $MODULE_NAME -vcs "-full64 -f vlog.filelist -timescale=1ns/1ps" -j 1

        if { [info procs vclp_callback_post_elaborate] != {} }  {
            puts "Call vclp_callback_post_elaborate from $SOPFLOW_CALLBACK"
            vclp_callback_post_elaborate
        } else {
            puts "No vclp_callback_post_elaborate defined, skip this callback"
        }

        # save checkpoint for Read Design
        puts "Info:save checkpoint for Read Design"
        checkpoint_session -session rslt/design/Session_ReadDesign

    } elseif {$CHECK_STAGE == "netlist" || $CHECK_STAGE == "pgnetlist" } {

        # set file_tail [expr [$CHECK_STAGE == "pgnetlist"] ? "pg.vg" : "vg" ]
        if {$CHECK_STAGE == "pgnetlist"} {
            set file_tail "pg.vg" 
        } else {
            set file_tail "vg"
        }

        ## for SAM flow
        if {$SAM_FLOW == 1} {
            puts "Info:enable SAM flow abstraction setting"
            configure_lp_abstract_model
            create_lp_abstract_model -stage netlist
        }
        
        ## for SAM flow check
        if {$HIERARCHICAL_FLOW == 1} {
            foreach m $SUB_SYN_MODULES {
                puts "Info:Read sub-level sam model: $m"
                ## SAM module is saved in local path
                set_abstract_model -app lp -format text -modules_list $m -path ../$m/rslt/$m
                read_file -format verilog -netlist ../$m/rslt/$m/$m/verilog/${m}_SNPS_VCSTATIC_INM_abstract.v
            }
        } else {
            # foreach m $SUB_SYN_MODULES {
            #     puts "Info:Read sub-level netlist in recursion"
            #     read_file -format verilog -netlist ../../syn/$m/rslt/${m}.mapped.${file_tail}
            # }
            foreach sub_vg $SYNVG_LIST {
                read_file -format verilog -netlist $sub_vg
            }
        }

        # read_file -format verilog -top ${MODULE_NAME} -netlist ../../syn/${MODULE_NAME}/rslt/${MODULE_NAME}.mapped.${file_tail}
        read_file -format verilog -top ${MODULE_NAME} -netlist $TOP_SYNVG
        # save checkpoint for Read Design
        if {$SAM_FLOW == 0} {
            puts "Info:save checkpoint for Read UPF"
            checkpoint_session -session rslt/design/Session_ReadDesign
        }

    }
    puts "read sedign done!"
}

configure_lp_tag -disable -tag PSW_BUF_NOINST
configure_lp_tag -enable -tag LS_STRATEGY_NOCROSS
configure_lp_tag -enable -tag UPF_SPASUPPLY_VOLTAGE
configure_lp_tag -enable -tag LS_STRATEGY_MISSING
configure_lp_tag -enable -tag LS_INST*
configure_lp_tag -enable -tag LS_STRATMISSING_NOBOUNDARY
## This tag to check mismatch with volt in UPF and voltmap defined in lib
# configure_lp_tag -enable -tag UPF_VOLTMAP_INCONSISTENT

## read upf
# if the check_point is upf then the upf will not be read
puts "Perform UPF loading at [date]"
if {$CHECK_POINT != "upf"} {
    if {$CHECK_STAGE == "upf"} {
        # read upf in DIUC mode
        puts "VC_LP will work in DIUC mode"
        read_upf $MODULE_NAME.upf -no_design -j 0
    } elseif {$CHECK_STAGE == "rtl"} {
        # read upf
        puts "Original UPF $MODULE_NAME.upf would be read"
        read_upf $MODULE_NAME.upf -j 0
    } elseif {$CHECK_STAGE == "netlist" || $CHECK_STAGE == "pgnetlist" } {
        # read upf and supp upf written by DC
        
        # for dc flow
        #puts "Info:DC UPF ${MODULE_NAME}.upf would be read"
        #read_upf  ../../syn/${MODULE_NAME}/rslt/${MODULE_NAME}.upf -j 0
        # for prime flow
        puts "Info:Prime UPF wrapper ${MODULE_NAME}.wrap.upf would be read"
        read_upf  ${MODULE_NAME}.wrap.upf -j 0

        ## for golden flow
        # read_upf ${MODULE_NAME}.upf -j 0
    } else {
        read_upf $MODULE_NAME.upf -j 0
    }
    
    # save checkpoint for Read UPF
    checkpoint_session -session rslt/upf/Session_ReadUPF
}


## add waiver
### if sub blk has waiver the waiver should be merged to upper
set CURRENT_DIR [pwd]
puts "Current Workspace is $CURRENT_DIR"
set LP_MERGE_WAIVER "${CURRENT_DIR}/${MODULE_NAME}.merged_waiver.tcl"

## as the merged waiver is add after original file, it should be cleaned
file delete -force $LP_MERGE_WAIVER

if {$ENABLE_WAIVER_MERGE != ""} {
    puts "Merged waiver would be generated as $LP_MERGE_WAIVER"
    foreach m $SUB_LP_WAIVERS {
        ## for handmade waiver pattern
        regexp {(.*).waiver.tcl} $m full_name mod_name
        if {![info exists full_name]} {
            ## for merged waiver pattern
            regexp {(.*).merged_waiver.tcl} $m full_name mod_name
            puts "Find merged waiver $m"
        } else {
            puts "Find handmade waiver $m"
        }

        set mod_name [file tail $mod_name]
        puts "Waived modules: $mod_name"
        migrate_waivers $m $LP_MERGE_WAIVER -module $mod_name -apply -append
    }
}

foreach w $COMMON_LP_WAIVERS {
    puts "Apply lp waiver: $w"
    manage_waiver_file -add $w
}


foreach w $LP_WAIVERS {
    puts "Apply lp waiver: $w"
    manage_waiver_file -add $w
}

report_pst_state -only_invalid
# analyze_pg_function -upf

## check error
puts "Info:Current Check-Stage is $CHECK_STAGE"
puts "Perform LP check at [date]"
if {$CHECK_STAGE == "upf"} {
    check_lp -stage upf -j 0
} elseif {$CHECK_STAGE == "rtl"} {
    check_lp -stage {upf design} -j 0
} elseif {$CHECK_STAGE == "netlist"} {
    check_lp -stage {upf design} -j 0
} elseif {$CHECK_STAGE == "pgnetlist"} {
    check_lp -stage {upf design pg} -j 0
} else {
    quit
}

## config message and gen report
# enables all compression types
# compress_lp -enable_all

# report all related pst
# report_system_pst -loop

# Generate reports
report_lp -limit 0 -verbose -file rpt/report_lp.rpt
report_lp -limit 0 -verbose -severity {error warning} -file rpt/report_lp.summary
report_lp -limit 0 -severity {error warning} -list -only_waived -file rpt/report_lp.waived


## for SAM flow in netlist stage, abstract the module at last
if {$CHECK_STAGE=="netlist" && $SAM_FLOW == 1} {
    mark_lp_abstraction
    report_lp -verbose -include_compressed -file rpt/abs_report_lp.detailed.log
    # write_abstract_model -format text -app lp -file abs/${MODULE_NAME}_abs.v
    write_abstract_model -path rslt/$MODULE_NAME
}

# for restart_session -session rslt/lp
# bsub -Is vc_static_shell -gui -restart rslt/lp
# if {$SAM_FLOW == 0} {
#     puts "Saving whole session at [date]"
#    # checkpoint_session -full -session rslt/lp
# }
puts "Saving whole session at [date]"
checkpoint_session -full -session rslt/full/lp

if {$BATCH_MODE == 1} {
    quit
} else {
    view_activity
}
