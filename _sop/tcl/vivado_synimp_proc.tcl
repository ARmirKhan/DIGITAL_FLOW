set vivado_version [version -short]

proc do_pre_operations {stage} {
    global debug
    exec rm -f $stage.pass $stage.fail
    exec touch $stage.running
    if {$stage == "imp"} {
      if {$debug == 1} {
        create_debug_core u_ila_0 ila
      }
    }
}

proc do_syn {} {
    global top
    global part
    global incdir
    global macro
    global synth_design_opt
    global ooc_synth_design_opt
    

    do_pre_operations syn

    # Tuned for performance optimized, refer to UG901 Table 1-1
    eval synth_design -verbose -top $top -part $part $incdir $macro $synth_design_opt $ooc_synth_design_opt 

    do_post_operations syn
}

proc do_imp {} {
    global opt_design_opt
    global place_design_opt
    global phys_opt_design_opt
    global route_design_opt
    global iteration_cnt
    global incremental
    global top    

    eval opt_design -verbose $opt_design_opt

    do_post_operations opt_design

    if {$incremental != {}} {
        read_checkpoint -verbose -incremental $incremental
    }

    place_design -verbose 
    phys_opt_design -verbose
    route_design -verbose
    do_post_operations initial_imp
   
    puts "write_bitstream for $top..."
    write_bitstream -verbose -force ${top}_ini.bit
    
    puts "write_debug_probes for $top..."
    write_debug_probes -force -quiet -verbose ${top}_ini.ltx

    set_param place.skipUtilizationCheck 1 
    
    for {set i 0} {$i < $iteration_cnt} {incr i} {
        set violations [get_timing_paths -slack_lesser_than 0]
        if {[llength $violations] <= 0} {
            break
        }        
        eval phys_opt_design -verbose $phys_opt_design_opt
        eval place_design -verbose $place_design_opt
        eval phys_opt_design -verbose $phys_opt_design_opt
        eval route_design -verbose $route_design_opt
        report_timing_summary -delay_type min_max -report_unconstrained -check_timing_verbose -max_paths 10 -input_pins -file route_iter_${i}_timing_summary.rpt        
    }
    do_post_operations imp
}


proc do_post_operations {stage} {
    global top
    global vivado_version

    # Common operations
    puts "Create checkpoint $stage.dcp..."
    write_checkpoint -force $stage.dcp
    report_timing_summary -delay_type min_max -report_unconstrained -check_timing_verbose -max_paths 10 -input_pins -file ${stage}_timing_summary.rpt
    report_utilization -hierarchical -hierarchical_depth 15 -file ${stage}_utilization.rpt

    # Stage spcific operations
    if {$stage == "imp"} {
        puts "write_bitstream for $top..."
        write_bitstream -verbose -force $top.bit

        puts "write_debug_probes for $top..."
        write_debug_probes -force -quiet -verbose $top.ltx

        #if { $vivado_version >= 2014.4 }  {
        #    puts "write_cfgmem for $top..."
        #    write_cfgmem -verbose -force -format BIN -size 128 -interface BPIx16 -checksum -loadbit "up 0x0 $top.bit" -file $top.bin
        #    write_cfgmem -verbose -force -format MCS -size 128 -interface BPIx16 -checksum -loadbit "up 0x0 $top.bit" -file $top.mcs
        #}

        #report_route_status -file ${stage}_route_status.rpt
        #report_power -file ${stage}_power.rpt
        #report_drc -file ${stage}_post_route_drc.rpt
        #write_sdf -verbose -force -mode timesim $top.sdf
        # write_verilog -verbose -force -mode funcsim -include_xilinx_libs $top.netlist.v
        write_xdc -no_fixed_only -constraints valid -verbose -force ${top}_valid_constraints.xdc
        write_xdc -no_fixed_only -constraints invalid -verbose -force ${top}_bad_constraints.xdc
    }

    # Use file as status indication
    exec rm -f $stage.running
    if {$stage == "imp"} {
        set violations [get_timing_paths -slack_lesser_than 0]
        if {[llength $violations] <= 0} {
            exec touch $stage.pass
        } else {
            exec touch $stage.fail
        }
    } else {
        exec touch $stage.pass
    }
}
