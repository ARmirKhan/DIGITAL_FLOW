proc lremove {lvar  var } {
    puts "Remove $var from list:$lvar"
    set idx [lsearch -exact $lvar $var]
    set result_list [lreplace $lvar $idx $idx]
}

proc ude_exit {} {
    print_message_info -ids *
    if {$::PT_EXIT_ON_ERROR == {1}} {
        exit 1
    } else {
        puts "\n Above error will exit pt_shell in batch run."
    }
}

proc ude_add_to_ideal_network {pins} {
}

proc ude_check_error {} {
    set error_count [get_message_info -error_count]
    # Unable to resolve reference
    set error_count [expr $error_count + [get_message_info -occurrences LNK-005]]
    # Creating black box
    set error_count [expr $error_count + [get_message_info -occurrences LNK-043]]

    if {$error_count > 1} {
        puts "****************************************"
        puts " Exit due to check_error Fail"
        puts "****************************************"
        ude_exit
    }
}

proc ude_check_status {status} {
    if {$status == 0} {
        puts "****************************************"
        puts " Exit due to status checking Fail"
        puts "****************************************"
        ude_exit
    }

    ude_check_error
}

proc ude_init_ptpx {} {
    puts "set_app_var power_analysis_mode $::ANALYSIS_MODE"
    set_app_var power_analysis_mode $::ANALYSIS_MODE
    puts "set_app_var power_enable_analysis true"
    set_app_var power_enable_analysis true
}

proc ude_read_design {} {
    suppress_message VER-936
    
    if {$::IS_SYNVG == 1} {
        puts "Read SYNVG List"
        foreach f $::SYNVG_LIST {
            puts "read_verilog $f"
            read_verilog $f
        }
    } else {
        puts "Read PR List"
        foreach f $::PRVG_LIST {
            puts "read_verilog $f"
            read_verilog $f
        }
    }

    puts "current_design $::MODULE_NAME"
    if {![link_design $::MODULE_NAME]} {
        puts "Error:link_design failed"
        ude_exit
    }
    
    current_design $::MODULE_NAME
}

proc ude_read_parastics {} {
    if {$::PARASTIC != {}} {
        puts "read_parasitics \"$::PARASTIC\""
        read_parasitics "$::PARASTIC"
    }

    puts "set_operating_conditions -analysis_type on_chip_variation"
    set_operating_conditions -analysis_type on_chip_variation

}

proc ude_post_sdc_report {} {
    puts "check_timing > rpt/check_timing.rpt"
    check_timing > rpt/check_timing.rpt
    puts "report_timing > rpt/report_timing.rpt"
    report_timing > rpt/report_timing.rpt
}



proc ude_read_fsdb {} {
    puts "fsdb=$::FSDB time_window=$::TIME_WINDOW strip_path=$::STRIP_PATH"
    if {$::FSDB != {} && $::TIME_WINDOW != {} && $::STRIP_PATH != {}} {
        puts "read_vcd -time \"$::TIME_WINDOW\" $::FSDB -strip_path $::STRIP_PATH"
        read_vcd -time "$::TIME_WINDOW" $::FSDB -strip_path $::STRIP_PATH
    }
}


proc ude_analyze_power {{gen_fsdb {}}} {
    check_power
    if {$gen_fsdb != {}} {
      puts "set_power_analysis_options -waveform_format fsdb \
            -waveform_output rslt/$::MODULE_NAME.analyze"
      set_power_analysis_options -waveform_format fsdb \
            -waveform_output rslt/$::MODULE_NAME.analyze
    }
    puts "update_power"
    update_power
    puts "save_session rslt/$::MODULE_NAME.ptpx"
    save_session rslt/$::MODULE_NAME.ptpx
}

proc ude_post_analyze_report {} {
    redirect -file rpt/report_power_3.rpt {
        report_power -hierarchy -levels 3 -sort_by total_power
    }

    redirect -file rpt/report_power_2.rpt {
        report_power -hierarchy -levels 2 -sort_by total_power
    }
    
    redirect -file rpt/report_power_1.rpt {
        report_power -hierarchy -levels 1 -sort_by total_power
    }

    redirect -tee rpt/report_power.rpt {
        report_power
    }
}


# ==================================================
#  procs got from synopsys
# ==================================================
# report_clock_crossings.tcl - report clock-crossing path groups using check_timing information
#
# v1.0  11/08/2008  chrispy@synopsys.com
#  initial release
# v1.1  03/27/2009  chrispy@synopsys.com
#  added -include_unconstrained

proc report_clock_crossings {args} {
 set results(-include_unconstrained) 0
 parse_proc_arguments -args $args results

 redirect -variable rpt {check_timing -override_defaults clock_crossing -verbose}
 echo "remove_path_group \[get_path_groups -quiet {*_to__*}\]"
 if {[regexp -- {--------\n(.*)\n\ncheck_timing succeeded} $rpt dummy list]} {
   foreach line [split $list "\n"] {
  regexp {^([^ ]+) +(.+?)$} $line dummy from_clock to_clocks
   regsub -all -- {[,#]} $to_clocks {} to_clocks
   foreach to_clock $to_clocks {
    if {[regexp {^(.*)\*$} $to_clock dummy to_clock]} {
     if {$results(-include_unconstrained)} {
      echo "group_path -from \[get_clocks $from_clock\] -to \[get_clocks $to_clock\] -name \"${from_clock}__unconstrained_to__${to_clock}\" ;# unconstrained"
     }
    } else {
     # if regexp failed, it left to_clock alone
     echo "group_path -from \[get_clocks $from_clock\] -to \[get_clocks $to_clock\] -name \"${from_clock}__to__${to_clock}\""
    }
   }
  }
 } else {
  error "could not obtain clock crossings through 'check_timing -override_defaults {clock_crossing}'"
 }
}

define_proc_attributes report_clock_crossings \
  -info "create path group commands for clock crossings" \
  -define_args \
  {
    { -include_unconstrained "include unconstrained/asynchronous crossings" {} boolean optional }
  }


proc ude_get_last_point_arrival {paths} {
    foreach_in_collection p $paths {
        set points [get_attribute $p points]
        set pt [index_collection $points [expr [sizeof_collection $points] -1]]
        set last_arrival [get_attribute $pt arrival]
        puts "[get_object_name [get_attribute $p endpoint]] $last_arrival"                                                                                                            
    }
}

proc alchip_pt_setup {} {
    ########################################################################
    # VARIABLES
    #
    set read_parasitics_load_locations  true
    set report_default_significant_digits 3
    set timing_disable_clock_gating_checks false
    set case_analysis_sequential_propagation never
    set timing_report_unconstrained_paths true
    set timing_non_unate_clock_compatibility true
    set timing_enable_max_capacitance_set_case_analysis true
    set timing_early_launch_at_borrowing_latches false
    set timing_crpr_threshold_ps 1
    set timing_crpr_remove_clock_to_data_crp true
    ## testing
    set timing_edge_specific_source_latency true

    set sh_new_variable_message "false" ; # default = "true"
    set timing_input_port_default_clock false
    set case_analysis_propagate_through_icg "true"
    set timing_remove_clock_reconvergence_pessimism  "true"
    set timing_clock_reconvergence_pessimism normal
    set power_enable_analysis true
    set si_enable_analysis true
    set si_xtalk_exit_on_max_iteration_count 2
    set si_xtalk_exit_on_max_iteration_count_incr 2

    # set_host_option -max 8
    #set_program_options -enable_eco
}

proc alchip_netlist_setup {} {
    set_disable_timing -from NSLEEPIN1 -to NSLEEPOUT1 [get_cells -hier -filter "ref_name =~ HDRDID*"]
    set_disable_timing -from NSLEEPIN2 -to NSLEEPOUT2 [get_cells -hier -filter "ref_name =~ HDRDID*"]
    set_disable_timing -from ISO -to Z [get_cells -hier -filter "ref_name =~ ISO*"]
}

proc ude_read_alchip_design {} {
    alchip_pt_setup
    ude_read_design
    alchip_netlist_setup
    set_mode -type cell NORMAL {
        x_blk_wk1/x_eth_wrap/x_xpcs_pma/x_e12mp_phy/pma
        x_blk_wk0/x_eth_wrap/x_xpcs_pma/x_e12mp_phy/pma
        x_blk_pcie/x_phy_pcs_e12/u0_phy/phy1/pma
        x_blk_pcie/x_phy_pcs_e12/u0_phy/phy0/pma
    }
}

proc ude_read_sdf_file {sdf_file} {
    read_sdf $sdf_file
}

proc ude_create_session_for_sdf {sdf_file} {
    set names [file split $sdf_file]
    set corner_name [lindex $names [expr [llength $names]-1]]
    set corner_name [file rootname $corner_name]
    set corner_name [file extension $corner_name]
    set corner_name [string range $corner_name 1 end]

    puts "Working on $sdf_file"
    ude_read_sdf_file $sdf_file

    puts "update_timing"
    update_timing

    puts "save_session rslt/$corner_name"
    save_session rslt/$corner_name
    
    puts "remove_annotated_delay"
    remove_annotated_delay
}


proc ude_show_lib_arcs {arcs} {
    foreach_in_collection arc $arcs {
        set fpin [get_attribute $arc from_lib_pin]
        set fpin_name [get_attribute $fpin base_name]

        set tpin [get_attribute $arc to_lib_pin]
        set tpin_name [get_attribute $tpin base_name]

        set sense [get_attribute $arc sense]
        puts "$fpin_name -> $tpin_name $sense"
    }
    
}

proc ude_show_cell_arcs {arcs} {
    foreach_in_collection arc $arcs {
        set fpin [get_attribute $arc from_pin]
        set fpin_name [get_attribute $fpin full_name]
        
        set tpin [get_attribute $arc to_pin]
        set tpin_name [get_attribute $tpin full_name]

        set rise [get_attribute $arc delay_max_rise]
        set fall [get_attribute $arc delay_max_fall]

        puts "$fpin_name -> $tpin_name\trise:$rise fall:$fall"
    }
}

proc ude_load_dc_ideal_network {} {
    #set_ideal_network [all_fanout -flat -clock_tree]

    source -e -v $::DC_IDEAL_NETS_LIST
}

proc ude_report_all_memory {} {
    set mems [get_cells * -quiet -hierarchical -filter "@is_memory_cell == true"]
    foreach_in_coll mem $mems {
        set full_name [get_attr [get_cells $mem] full_name]
        set ref_name  [get_attr [get_cells $mem] ref_name]
        echo "$full_name $ref_name" >> rpt/all_memory_instances.rpt
    }
}

proc report_clock_hierarchy {args} {
    # Got from Solvnet
    # report_clock_hierarchy.tcl - show parent/generated clock relationships (requires D-2009.12 or later)
    regexp {^.-(....\...)} $::sh_product_version dummy v  ;# not really a float but it gets the job done...
    if {$v < 2009.12} {
        echo "Error: This procedure requires D-2009.12 or later."
        return 0
    }

    set results(clock) {}
    parse_proc_arguments -args $args results

    if {$results(clock) eq {}} {
        # default to all physical clocks which are not children of other clocks
        set clocks [sort_collection [get_clocks * -filter {defined(sources) && undefined(master_clock)}] full_name]
    } else {
        set clocks [get_clocks $results(clock)]
        if {[sizeof_collection $clocks] != 1} {
            echo "Error: only a single parent clock can be specified."
            return 0
        }
    }

    # push seed clocks onto the stack at level 0
    set stack {}
    foreach_in_collection clock $clocks {
        lappend stack [list $clock 0]
    }

    # pull clocks off stack and process until stack is empty
    while {$stack ne {}} {
        foreach {clock level} [lindex $stack 0] {}
        set stack [lrange $stack 1 end]
        set clockname [get_object_name $clock]
        if {[info exists visited($clockname)]} {continue}

        echo "[string repeat {| } [expr {$level-1}]][expr {$level > 0 ? {+-} : {}}]$clockname"
        set visited($clockname) {}

        # if this clock is the parent of generated clocks, insert them directly at the front of the stack (one level deeper)
        # so they are processed next
        #
        # note we push them onto the front of the stack in *reverse* name order so that we proceed to process them in
        # the correct order after pushing them
        foreach_in_collection gclock [sort_collection -descending [get_attribute -quiet $clock generated_clocks] full_name] {
            set stack [linsert $stack 0 [list $gclock [expr $level+1]]]
        }
    }
}
define_proc_attributes report_clock_hierarchy \
    -info {show parent/generated clock relationships} \
    -define_args \
    {
        { clock "restrict reporting to this parent clock" "clock" string optional }
    }

proc check_generated_master_clk {} {
    set aa [get_object_name [get_generated_clocks ]]
    set file1 [open rpt/check_generated_clock_no_master_clock.rpt w]
    set file2 [open rpt/clock_define_point_master_generated.rpt w]

    foreach a $aa {
        set mc [get_object_name [get_attribute [get_clock $a] master_clock]]
        if {$mc == ""} {
            puts $file1 "Error : clock $a has no master clock" 
        } else {
            puts $file1 "clock $a master clock is $mc"
        }

        set sc [get_object_name [get_attribute [get_clock $a] sources ]]
        puts $file2 "generated clock define point: $sc"
        puts $file2 "------------------------------------------------------------------------------------------"
        set scp [get_attribute [get_attribute [get_clock $a] sources ] is_port]
        if {$scp == "false"} {
            set point_clocks [get_object_name [get_attribute [get_pins $sc] clocks]]
            set point_clk_num [sizeof_collection [get_attribute [get_pins $sc] clocks]]
            puts $file2 "point_clk_num is $point_clk_num"
            foreach clk $point_clocks {
                set clk_type [get_attribute [get_clock $clk] is_generated]
                if {$clk_type == "true"} {
                    puts $file2 "generated clock : $clk"
                } elseif {$clk_type == "false"} {
                    puts $file2 "master clock : $clk"
                }
            }
        } else {
            set point_clocks [get_object_name [get_attribute [get_ports $sc] clocks]]
            set point_clk_num [sizeof_collection [get_attribute [get_ports $sc] clocks]]
            puts $file2 "point_clk_num is $point_clk_num"
            foreach clk $point_clocks {
                set clk_type [get_attribute [get_clock $clk] is_generated]
                if {$clk_type == "true"} {
                    puts $file2 "generated clock : $clk"
                } elseif {$clk_type == "false"} {
                    puts $file2 "master clock : $clk"
                }
            }
        }
        puts $file2 "------------------------------------------------------------------------------------------"
        puts $file2 "------------------------------------------------------------------------------------------"
    }
    close $file1    
    close $file2
}

proc ude_disbale_all_armrf2p_timing_check {} {
    set disable_mem_timing_tcl rpt/disable_armrf2p_timing_check.tcl
    exec rm -rf $disable_mem_timing_tcl

#    set fh [open rpt/disable_armrf2p_timing_check.tcl w]
    set cell_collection_mem2pcr [get_cells -quiet -hierarchical .* -regexp -filter {full_name =~ .*row_inst.*armts05_rf2phs_.*cr.*}]
    foreach_in_collection cell $cell_collection_mem2pcr {
        set cell_name [get_object_name $cell]
        set CLKA_PIN [get_pins $cell_name/CLKA]
        set CLKB_PIN [get_pins $cell_name/CLKB]
        if {[sizeof_collection [get_pins -quiet $cell_name/CLKA]] > 0 && [sizeof_collection [get_pins -quiet $cell_name/CLKB]] > 0} {
            set_disable_timing $cell_name -from CLKA -to CLKB
            set_disable_timing $cell_name -from CLKB -to CLKA
            redirect -tee $disable_mem_timing_tcl -append {
                echo "set_disable_timing $cell_name -from CLKB -to CLKA"
            }
            redirect -tee $disable_mem_timing_tcl -append {
                echo "set_disable_timing $cell_name -from CLKA -to CLKB"
            }
#            puts $fh "set_disable_timing $cell_name -from CLKB -to CLKA"
#            puts $fh "set_disable_timing $cell_name -from CLKA -to CLKB"
        } else {
        echo "$cell_name"}  }
}
