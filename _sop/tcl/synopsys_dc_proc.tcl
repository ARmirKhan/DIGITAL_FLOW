proc ude_exit {} {
    if {$::NOT_EXIT == 1} {
        puts "\n== Above error will exit dc_shell in batch run =="
    } else {
        exit 1
    }
}

proc ude_set_syn_base {syn_base} {
    set ::SYN_BASE $syn_base
    set ::NOT_EXIT 1
}

proc lremove {lvar  var } {
    puts "Remove $var from list:$lvar"
    set idx [lsearch -exact $lvar $var]
    set result_list [lreplace $lvar $idx $idx]
}


proc report_passthru_paths { } {

    set collection_result_display_limit -1
    set my_outputs {}
    foreach_in_collection output_port [all_outputs] {
        set input_ports [filter_collection [all_fanin -flat -start -to $output_port] "@object_class == port"]
        if {[sizeof_collection $input_ports] != 0} {
            set my_outputs [add_to_collection $my_outputs $output_port]
            echo -n "output port: "
            echo -n [get_attribute $output_port name]
            echo " has paths from the folowing inputs:"
            query_object $input_ports
            echo ""
        }
    }
    if {[sizeof_collection $my_outputs] !=0} {
        echo "\n"
        echo "All outputs that have paths from inputs:"
        query_object $my_outputs
    } else {
        echo "\nNo paths found from inputs to outputs\n"
    }
    set collection_result_display_limit 100
}

proc ude_add_to_ideal_network {pins} {
    if { ! [info exists ::IDEAL_NETWORK_PINS] } {
        set ::IDEAL_NETWORK_PINS {} 
    }
    foreach p $pins {
        lappend ::IDEAL_NETWORK_PINS $p
    }        
}

proc ude_add_to_dont_touch {obj} {
    if { ! [info exists ::USER_DONT_TOUCH] } {
        set ::USER_DONT_TOUCH {} 
    }
    foreach p $obj {
        lappend ::USER_DONT_TOUCH $p
    }
}


proc ude_add_to_size_only {obj} {
    if { ! [info exists ::USER_SIZE_ONLY] } {
        set ::USER_SIZE_ONLY {} 
    }
    foreach p $obj {
        lappend ::USER_SIZE_ONLY $p
    }
}

proc ude_add_to_dont_merge {obj} {
    if { ! [info exists ::USER_DONT_MERGE] } {
        set ::USER_DONT_MERGE {} 
    }
    foreach p $obj {
        lappend ::USER_DONT_MERGE $p
    }
}


proc ude_auto_find_dont_merge {} {
    set dont_merge_cell {}

    set dont_merge_container {}
    # clock divider
    append_to_collection -unique dont_merge_container [get_cells -quiet .* -regexp -hierarchical -filter {ref_name =~ .*clk_divider.*} ]

    # reset synchronizer output
    append_to_collection -unique dont_merge_container [get_cells -quiet .* -regexp -hierarchical -filter {ref_name =~ .*sync_cell_rstn.*}]
    
    # manual DFF
    append_to_collection -unique dont_merge_container [get_cells -quiet .* -regexp -hierarchical -filter {ref_name =~ .*tvsystem_dff.*}]

    # syncell 
    append_to_collection -unique dont_merge_container [get_cells -quiet .* -regexp -hierarchical -filter {ref_name =~ .*tvsystem_syncdff.*}]

    foreach_in_collection x $dont_merge_container {
        current_instance $x 
        append_to_collection -unique  dont_merge_cell [get_cell -quiet -hierarchical -filter "is_hierarchical == false && is_sequential==true && ref_name =~ *SDFF*"]
        current_instance 
    }

    return $dont_merge_cell
}

proc ude_get_dont_merge_list {} {
    set auto_dont_merge [ude_auto_find_dont_merge]

    set fh [open rpt/check_user_dont_merge.rpt w]
    if {[info exists ::USER_DONT_MERGE]} {
        foreach p $::USER_DONT_MERGE {
            puts $fh "# $p"
            set x [get_cells -quiet $p]
            if { $x == {} } {
                puts $fh "Warning: No cell matched"
            } else {
                foreach_in_collection c $x {
                    set c_name [get_object_name $c]
                    puts $fh $c_name
                    redirect -append -tee -file $::local_dont_merge_list {echo $c_name}
                }
            }
            puts $fh "\n"
        }
    }
    close $fh

    foreach_in_collection p $auto_dont_merge {
        redirect -append -tee -file $::local_dont_merge_list {echo "[get_object_name $p]"}
    }
}

proc ude_get_glitch_free_mux_list {} {
    # clk_glitch_free_mux2_cpu.v
    # clk_glitch_free_mux2.v
    # clk_glitch_free_mux3.v
    # clk_glitch_free_mux4.v
    set fh [open $::local_clk_glitch_free_list w]
    foreach_in_collection c [get_cell -quiet * -hierarchical -filter "ref_name =~ *_clk_glitch_free_mux*"] {
        puts $fh [get_object_name $c]
    }
    close $fh
}

####TODO when tvsystem icg/divider/synccell release
proc ude_auto_set_ideal_network {} {
    set_app_var ::check_error_list [lremove "$::check_error_list" UID-95]

    set ideal_pins {}

    # icg
    set icg_cell [get_cells -quiet .* -regexp -hierarchical -filter  "full_name =~ .*x_tvsystem_manual_.*_cell_ckln.*"]
    foreach_in_collection x $icg_cell {
        append_to_collection -unique ideal_pins [get_pins [get_object_name $x]/ECK]
    }
    
   # clock divider
    set clk_divider_cell [get_cells -quiet .* -regexp -hierarchical -filter {ref_name =~ .*clk_divider.*} ]
    foreach_in_collection x $clk_divider_cell {
        set clk_div_pin [get_pins -of_objects $x -filter "name == clk_div"]
        append_to_collection -unique ideal_pins [get_pins -leaf -of_objects $clk_div_pin -filter "direction == out"]
    }

    # reset synchronizer output
    set sync_cell_rstn [get_cells -quiet .* -regexp -hierarchical -filter {ref_name =~ .*sync_cell_rstn.*}]
    foreach_in_collection x $sync_cell_rstn {
        set rstn_dst_pin [get_pins -of_objects $x -filter "name == rstn_dst"]
        append_to_collection -unique ideal_pins [get_pins -leaf -of_objects $rstn_dst_pin -filter "direction == out"]
    }

    
    lappend ::check_error_list UID-95

    return $ideal_pins
}

proc ude_set_ideal_network {} {
    # set ideal on all clock
    # set_ideal_network [all_fanout -flat -clock_tree]

    set auto_ideal_pins [ude_auto_set_ideal_network]

    exec rm -f $::local_set_ideal_network_tcl
    exec touch $::local_set_ideal_network_tcl
    if {[info exists ::IDEAL_NETWORK_PINS]} {
        foreach p $::IDEAL_NETWORK_PINS {
            set_ideal_network  $p 
            redirect -append -tee -file $::local_set_ideal_network_tcl {echo "set_ideal_network $p"}
        }
    }

    foreach_in_collection p $auto_ideal_pins {
        set_ideal_network  $p 
        redirect -append -tee -file $::local_set_ideal_network_tcl {echo "set_ideal_network [get_object_name $p]"}
    }


    report_ideal_network > rpt/report_ideal_network.rpt
}

proc ude_vendor_specific_constraint {} {
    if {$::FAB_PROCESS == "UMC_40LP"} {
        set_timing_derate 1.07 -data -late -cell_delay
        set_fix_multiple_port_nets -feedthroughs -outputs -buffer_constants [get_designs *]
    } elseif {$::FAB_PROCESS == "TSMCN5P"} {
        # set_app_var ::check_error_list [lremove "$::check_error_list" UID-109]
        
        # foreach_in_collection m [ude_get_all_mem_inst] {
        #     set_timing_derate -max -late 1.2 $m
        # }
        # set_timing_derate -max -late 1.05 [get_lib_cells tcb*/*]

        # lappend ::check_error_list UID-109
    }
}

proc ude_check_error {} {
    if {[check_error -verbose -reset]} {
        error_info

        puts "****************************************"
        puts " Exit due to check_error Fail"
        puts "****************************************"
        ude_exit
    }
}

proc ude_check_status {status} {
    if {$status == 0} {
        if {[check_error -verbose -reset]} {
            error_info
        }
        puts "****************************************"
        puts " Exit due to status checking Fail"
        puts "****************************************"
        ude_exit
    }
}

proc ude_check_floating_input {inst_name} {
    puts "Checking floating input on all instances of $inst_name"
    set floating_pins {}
    foreach c [get_attribute [get_cell -hierarchical $inst_name] full_name] {
        foreach_in_collection p [get_pins $c/* -filter "pin_direction == in || pin_direction == inout"] {
            puts "Checking pin [get_attribute $p full_name]"
            set remain [remove_from_collection [all_fanin -to $p -flat] [list $p ]]
            if { $remain == "" } {
                lappend floating_pins [get_attribute $p full_name]
            }
        }
    }

    if {[llength $floating_pins] != 0} {
        puts "Error:Design has floating input/inout pins: $floating_pins"
        ude_exit
    }
}


proc ude_check_floating_output {inst_name} {
    
    puts "Checking floating output on all instances of $inst_name"
    set floating_pins {}
    foreach c [get_attribute [get_cell -hierarchical $inst_name] full_name] {
        foreach_in_collection p [get_pins $c/* -filter "pin_direction == out"] {
            puts "Checking pin [get_attribute $p full_name]"
            set remain [remove_from_collection [all_fanout -from $p -flat] [list $p ]]
            if { $remain == "" } {
                lappend floating_pins [get_attribute $p full_name]
            }
        }
    }

    if {[llength $floating_pins] != 0} {
        puts "Error:Design has floating output pins: $floating_pins"
        ude_exit
    }
}

proc ude_read_ddc {syn_base mod type} {
    set ddc_file $syn_base/$mod/rslt/$mod.$type.ddc
    if { [info exists ::FM_DDC($mod)] } {
        read_ddc $::FM_DDC($mod)
    } elseif {[file exists $ddc_file]} {
        read_ddc $ddc_file
    } else {
        puts "Error:Can't read $ddc_file, consider set SYN_BASE"
        ude_exit
    }
}

proc ude_read_vg {syn_base mod} {
    if { [info exists ::FM_VG($mod)] } {
        read_verilog -netlist $::FM_VG($mod)
    } else {
        read_verilog -netlist $syn_base/$mod/rslt/$mod.mapped.vg
    }
}

proc ude_read_sub_design {{style "abstract_ddc"}} {
    set cwd [pwd]
    
    if {![info exists ::SYN_BASE]} {
        set ::SYN_BASE $cwd/..
    }
    puts "SYN_BASE is $::SYN_BASE"
    
    if {$style == "vg"} {
        foreach mod $::SUB_MODULES {
            ude_read_vg $::SYN_BASE $mod
        }
    } elseif {$style == "abstract_ddc" || $style == "full_ddc"} {
        if {$::ETM_SYN_FLOW != {}} {
            set sub_modules $::NON_ETM_SUB_MODULES
        } else {
            set sub_modules $::SUB_MODULES
        }

        if {$style == "abstract_ddc"} {
            set_top_implementation_options -block_references $sub_modules
        } 
        foreach submod $sub_modules {
            ude_read_ddc $::SYN_BASE $submod mapped
        }
    } elseif {$style == "unmap_ddc"} {
        foreach submod $::SUB_MODULES {
            ude_read_ddc $::SYN_BASE $submod unmap 
        }
    } else {
        puts "Unsupported subdesign read style: '$style'"
        ude_exit
    }

    foreach extsubmod $::EXTSUB_MODULES {
        if {$::EXTSUB_READ_STYLE($extsubmod) == "vg" || $style == "vg"} {
            ude_read_vg $::SYN_BASE $extsubmod
        } elseif {$::EXTSUB_READ_STYLE($extsubmod) == "full_ddc" || $style == "full_ddc"} {
            ude_read_ddc $::SYN_BASE $extsubmod mapped
        } elseif {$::EXTSUB_READ_STYLE($extsubmod) == "abstract_ddc"} {
            set_top_implementation_options -block_references $extsubmod
            ude_read_ddc $::SYN_BASE $extsubmod mapped
        }  elseif {$::EXTSUB_READ_STYLE($extsubmod) == "unmap_ddc"} {
            ude_read_ddc $::SYN_BASE $extsubmod unmap
        } else {
            puts "Unsupported subdesign read style on $extsubmod: '$::EXTSUB_READ_STYLE($extsubmod)'"
            ude_exit
        }            
    }
}

proc ude_read_design {{style "abstract_ddc"}} {
    if {$style == "unmap_ddc"} {
      ude_read_sub_design abstract_ddc
    } else {
      ude_read_sub_design $style
    }

    if {$style == "vg"} {
        puts "DESIGN_NAME: ${::DESIGN_NAME}"
        read_verilog -netlist $::SYN_BASE/$::DESIGN_NAME/rslt/$::DESIGN_NAME.mapped.vg
    } elseif {$style == "abstract_ddc" || $style == "full_ddc"} {
        ude_read_ddc $::SYN_BASE $::DESIGN_NAME mapped
    } elseif {$style == "unmap_ddc"} {
        ude_read_ddc $::SYN_BASE $::DEISGN_NAME unmap 
    } else {
        puts "Unsupported subdesign read style: '$style'"
        ude_exit
    }
}

proc ude_analyze {{subdesign_read_style "abstract_ddc"}} {
    ude_timestamp ude_analyze

    ude_read_sub_design $subdesign_read_style

    define_design_lib WORK -path work

    ude_multibit_infer
    ude_force_mux_infer
    ude_set_array_mux_percentage


    ude_check_status [analyze -format sverilog -define "$::MACRO" "$::RTL_LIST"]
}

proc ude_elaborate {} {
    set elaborate_opt {}
    if {$::PARAMVALUE != {} } {
        set comma_list [join [split $::PARAMVALUE " "] ","]
        set elaborate_opt "-parameters \"$comma_list\""
        puts $elaborate_opt
    }
    eval elaborate $::MODULE_NAME $elaborate_opt

    if {$::WRITE_VG_BEFORE_LINK != {} } {
        # create unmapped VG and DDC in case link leads to error
        ude_write_vg unmap
    }
}

proc ude_link {} {
    set mapped_cells [get_flat_cells -quiet -filter "is_mapped==true && ref_name!= **logic_1** && ref_name!= **logic_0**"]

    if {[sizeof_collection $mapped_cells]>0} {
        set_size_only $mapped_cells -all_instances

        puts "set_size_only for mapped_cells"
    }
    
    ude_check_status [link]

    #set ::DESIGN_NAME [get_object_name [current_design]]
    
    set_svf rslt/$::MODULE_NAME.svf
    
    set_app_var uniquify_naming_style "${::MODULE_NAME}__%s__%d"


    if {$::IS_TOP != {}} {
        uniquify
    } else {
        uniquify -force
    }

    ude_force_mux_mapping

    report_reference -hierarchy -nosplit > rpt/report_reference.unmap.rpt

    # Check to make sure that all the correct designs were linked
    # Pay special attention to the source location of your physical blocks
    ude_check_status [eval list_designs -show_file > rpt/list_designs.rpt]

    redirect -file rpt/report_multibit.unmap.rpt {report_multibit -hierarchical}

    foreach inst $::CHECK_FLOATING_INPUT {
        ude_check_floating_input $inst
    }

    foreach inst $::CHECK_FLOATING_OUTPUT {
        ude_check_floating_output $inst
    }

    change_names -rules verilog -hierarchy
  
}

proc ude_analyze_elaborate {{subdesign_read_style "abstract_ddc"}} {
    ude_timestamp ude_analyze_elaborate

    ude_read_sub_design $subdesign_read_style

    define_design_lib WORK -path work

    ude_multibit_infer
    ude_force_mux_infer
    ude_set_array_mux_percentage


    ude_check_status [analyze -format sverilog -define "$::MACRO" "$::RTL_LIST"]
    set elaborate_opt {}
    if {$::PARAMVALUE != {} } {
        set comma_list [join [split $::PARAMVALUE " "] ","]
        set elaborate_opt "-parameters \"$comma_list\""
        puts $elaborate_opt
    }
    ude_check_status [eval elaborate $::MODULE_NAME $elaborate_opt]

    if {$::WRITE_VG_BEFORE_LINK != {} } {
        # create unmapped VG and DDC in case link leads to error
        ude_write_vg unmap
    }
    ude_check_status [link]

    #set ::DESIGN_NAME [get_object_name [current_design]]
    
    set_svf rslt/$::MODULE_NAME.svf
    
    set_app_var uniquify_naming_style "${::MODULE_NAME}__%s__%d"


    if {$::IS_TOP != {}} {
        uniquify
    } else {
        uniquify -force
    }

    ude_force_mux_mapping

    report_reference -hierarchy -nosplit > rpt/report_reference.unmap.rpt

    # Check to make sure that all the correct designs were linked
    # Pay special attention to the source location of your physical blocks
    ude_check_status [eval list_designs -show_file > rpt/list_designs.rpt]

    redirect -file rpt/report_multibit.unmap.rpt {report_multibit -hierarchical}

    foreach inst $::CHECK_FLOATING_INPUT {
        ude_check_floating_input $inst
    }

    foreach inst $::CHECK_FLOATING_OUTPUT {
        ude_check_floating_output $inst
    }

    change_names -rules verilog -hierarchy
}

proc ude_multibit_infer {} {
    if {$::MULTIBIT != {}} {
        set_app_var hdlin_infer_multibit default_all
    }
}

proc ude_multibit_compile {} {
    if {$::MULTIBIT != {} } {
        set_multibit_options -mode timing_driven
    }
}


proc ude_force_mux_infer {} {
    if {$::FORCE_MUX_INFER != {}} {
        set_app_var hdlin_infer_mux all
        set_app_var hdlin_mux_size_only 4
    }
}

proc ude_set_array_mux_percentage {} {
    if {$::ARRAY_MUX_PERCENTAGE != {}} {
        set_app_var hdlin_mux_for_array_read_sparseness_limit $::ARRAY_MUX_PERCENTAGE
    } else {
        set_app_var hdlin_mux_for_array_read_sparseness_limit 90
    }
}


proc ude_force_mux_mapping {} {
    foreach i $::FORCE_MUX_MAPPING {
        foreach_in_collection m [get_cells -hier $i -filter "@ref_name =~ *MUX_OP*"] {
            echo "Force MUX_OP on [get_object_name $m]"
            set_size_only $m
        }
    }
}


proc ude_check_design_timing {stage} {
    if { ($::IS_TOP != {} || $::COMPILE_STYLE == "quick") && $stage != "mapped" } {
        ude_timestamp "link only ude_check_design_timing $stage"
    } else {
        # ude_timestamp "ude_check_design_timing $stage"
        # set pcmds {}
        # lappend pcmds "check_design > rpt/check_design.$stage.rpt"
        # lappend pcmds "check_timing > rpt/check_timing.$stage.rpt"
        
        # puts "parallel_execute $pcmds"
        # parallel_execute $pcmds

        ude_timestamp "check_design $stage"
        ude_check_status [eval check_design > rpt/check_design.$stage.rpt]

        ude_timestamp "check_timing $stage"
        ude_check_status [eval check_timing > rpt/check_timing.$stage.rpt]
    }
}

# Generate NAND2 area-equivalent gate counts with and without macros.
# Call after report_area_syn.rpt has been generated.
proc ude_report_gate_count {{lib_pattern "ln04lpp_sc_*_flk_lvt_*"}
                            {area_rpt rpt/report_area_syn.rpt}
                            {gate_rpt rpt/report_gate_count.rpt}} {
    set out [open $gate_rpt w]
    puts $out [string repeat = 78]
    puts $out " Gate Count Summary"
    puts $out [string repeat = 78]
    puts $out [format " %-32s : %s" "Source Area Report" $area_rpt]
    puts $out [format " %-32s : %s" "Library Selection Pattern" $lib_pattern]

    set failed [catch {
        # Select exactly one loaded FLK LVT target library, independent of PVT.
        set candidates {}
        foreach db [get_app_var target_library] {
            foreach_in_collection lib [get_libs -quiet ${db}:*] {
                set name [lindex [split [get_object_name $lib] :] end]
                if {[string match -nocase $lib_pattern $name]} {
                    lappend candidates [list $db $name]
                }
            }
        }
        set candidates [lsort -unique $candidates]
        if {[llength $candidates] != 1} {
            error "Expected one matching FLK LVT target library; found [llength $candidates]: $candidates"
        }
        lassign [lindex $candidates 0] ref_db ref_lib

        # Find the smallest ordinary two-input NAND cell by library area.
        set nand2_list {}
        foreach_in_collection c [get_lib_cells -quiet ${ref_db}:${ref_lib}/*] {
            set name [file tail [get_object_name $c]]
            if {![regexp -nocase {^(NAND2|ND2)_} $name]} { continue }
            set area [get_attribute $c area]
            if {![string is double -strict $area] || !($area > 0 && $area < Inf)} {
                error "Invalid NAND2 area: $name = $area"
            }
            lappend nand2_list [list $area $name]
        }
        if {[llength $nand2_list] == 0} { error "No NAND2 candidate in $ref_lib" }
        set nand2_list [lsort -real -index 0 [lsort -dictionary -index 1 $nand2_list]]
        lassign [lindex $nand2_list 0] ref_area ref_cell

        # Read only the logical-library summary of the existing area report.
        set in [open $area_rpt r]
        array set stat {}
        while {[gets $in line] >= 0} {
            if {[regexp {^\s*([^:]+):\s*(\S+)} $line -> key value]} {
                set stat([string trim $key]) $value
                if {[string trim $key] eq "Total cell area"} { break }
            }
        }
        close $in
        foreach key {"Design" "Number of cells" "Number of combinational cells" "Number of sequential cells" "Number of macros/black boxes" "Combinational area" "Noncombinational area" "Macro/Black Box area" "Total cell area"} {
            if {![info exists stat($key)]} { error "Missing report field: $key" }
        }
        foreach key {"Number of cells" "Number of combinational cells" "Number of sequential cells" "Number of macros/black boxes"} {
            if {![string is integer -strict $stat($key)] || $stat($key) < 0} {
                error "Invalid count: $key = $stat($key)"
            }
        }
        foreach key {"Combinational area" "Noncombinational area" "Macro/Black Box area" "Total cell area"} {
            if {![string is double -strict $stat($key)] || !($stat($key) >= 0 && $stat($key) < Inf)} {
                error "Invalid area: $key = $stat($key)"
            }
        }
        set std_count [expr {$stat(Number of combinational cells) + $stat(Number of sequential cells)}]
        set std_area  [expr {$stat(Combinational area) + $stat(Noncombinational area)}]
        set macro_area $stat(Macro/Black Box area)
        set total_area $stat(Total cell area)
        if {abs($total_area - $std_area - $macro_area) > max(0.00001, 1.0e-6 * $total_area)} {
            error "Area summary mismatch: total cell area differs from standard + macro area"
        }
        set logic_ge [expr {$std_area / $ref_area}]
        set macro_ge [expr {$macro_area / $ref_area}]
        set total_ge [expr {$total_area / $ref_area}]

        foreach {label value} [list \
            "Design" $stat(Design) \
            "Status" "OK" \
            "Reference DB" $ref_db \
            "Reference Library" $ref_lib \
            "Reference NAND2 Cell" $ref_cell \
            "Reference NAND2 Area" [format %.8f $ref_area] \
            "Total Cell Count (DC)" [set {stat(Number of cells)}] \
            "Combinational Cell Count" [set {stat(Number of combinational cells)}] \
            "Sequential Cell Count" [set {stat(Number of sequential cells)}] \
            "Standard Cell Count (est.)" $std_count \
            "Macro/Black Box Count" [set {stat(Number of macros/black boxes)}] \
            "Combinational Area" [format %.6f [set {stat(Combinational area)}]] \
            "Noncombinational Area" [format %.6f [set {stat(Noncombinational area)}]] \
            "Standard Cell Area" [format %.6f $std_area] \
            "Macro/Black Box Area" [format %.6f $macro_area] \
            "Total Cell Area" [format %.6f $total_area]] {
            puts $out [format " %-32s : %s" $label $value]
        }
        puts $out [string repeat - 78]
        puts $out [format " %-32s %20s %15s" "Gate Count Scope" "GE" "MGE"]
        foreach {label ge} [list "Logic Only (Excl. Harden)" $logic_ge \
                                 "Harden Only (Area Equivalent)" $macro_ge \
                                 "Total (Incl. Harden)" $total_ge] {
            puts $out [format " %-32s %20.0f %15.6f" $label $ge [expr {$ge / 1.0e6}]]
        }
        puts $out [string repeat - 78]
        puts $out " Note: Harden GE is area-equivalent only, not internal gate count."
        puts $out " Only macro/black-box area present in the logical report is counted."
        puts $out [string repeat - 78]
        puts $out [format " %-12s %-45s %s" "Area" "NAND2 Candidate" "Selected"]
        foreach item $nand2_list {
            lassign $item area name
            puts $out [format " %-12.8f %-45s %s" $area $name [expr {$name eq $ref_cell ? "YES" : ""}]]
        }
    } reason]

    if {$failed} {
        puts $out " Status                           : N/A"
        puts $out " Reason                           : $reason"
        puts "WARNING: Gate Count report unavailable: $reason"
    }
    puts $out [string repeat = 78]
    close $out
    return [expr {!$failed}]
}

proc ude_post_compile_report {} {
    if {$::COMPILE_STYLE == "quick" } {
        ude_timestamp "link only ude_post_compile_report"
    } else {
        ude_timestamp ude_post_compile_report

        set pcmds {}
        lappend pcmds "report_clock -nosplit > rpt/report_clock.rpt"
        lappend pcmds "report_clock_gating -gated -style -ungated -nosplit > rpt/report_clock_gating.rpt"
        lappend pcmds "report_qor > rpt/qor.rpt"
        lappend pcmds "report_net_fanout -threshold 40 -nosplit > rpt/high_fanout.rpt"
        lappend pcmds "report_multibit -hierarchical > rpt/report_multibit.mapped.rpt"
        lappend pcmds "report_area -physical -nosplit -hierarchy > rpt/report_area_syn.rpt"
        lappend pcmds "report_reference -hierarchy -nosplit > rpt/report_reference.mapped.rpt"
        cust_dff_summary rpt/report_dff.rpt
        
        puts "parallel_execute $pcmds"
        parallel_execute $pcmds

        # Generate NAND2 Equivalent Gate Count Report
        if {[catch {ude_report_gate_count} reason]} {
            puts "WARNING: Gate Count report failed: $reason"
        }

        # proc_qor > rpt/proc_qor.rpt

        # set total_leaf_cell [get_cells -hierarchical  -filter "ref_name != **logic_0** && ref_name != **logic_1** && is_hierarchical==false"]
        # set total_leaf_cell_cnt [sizeof_collection $total_leaf_cell]

        # report_power -scenarios [all_active_scenarios] -nosplit > rpt/${::MODULE_NAME}_power.rpt
        # report_power -nosplit > rpt/report_power.rpt

        redirect -file rpt/comb_paths.rpt { report_passthru_paths }
        redirect -tee -file rpt/voltage_group.rpt {report_threshold_voltage_group}

        # All registers will be refreshed in VG statistics
        ude_all_registers


        # ----------------------------------------
        # timing
        # ----------------------------------------
        exec mkdir -p rpt/timing
        set pcmds {}
        lappend pcmds "report_timing -derate -capacitance -transition_time -nets -attributes -max_paths 50 -nworst 2 > rpt/timing/overall.rpt"
        # report_timing -scenarios [all_active_scenarios] \
            #     -capacitance -transition_time -nets -attributes -nosplit \
            #     > rpt/${::MODULE_NAME}_timing.rpt

        if {$::SKIP_TIMING_GROUP_RPT != {} } {
            foreach_in_collection g [get_path_groups] {
                set g_name [get_object_name $g]
                puts "report_timing on $g_name"
                set file_name rpt/timing/[string map {* _ [ _ ] _} $g_name].rpt
                set path_name [join [lrange [split $file_name /] 0 end-1] /]
                exec mkdir -p $path_name
                #set file_name timing.[string map {* _ [ _ ] _} $g_name]
                lappend pcmds "report_timing -derate -capacitance -transition_time -nets -max_paths 1 -nworst 2 -group $g_name > $file_name"
            }
        }
        puts "parallel_execute $pcmds"
        parallel_execute $pcmds
    }

    # Write and close SVF file
    set_svf -off

    #write_milkyway -overwrite -output ${::MODULE_NAME}

}

proc ude_start_gui {} {
    # Use the following to generate and write out a congestion map from batch mode
    # This requires a GUI session to be temporarily opened and closed so a valid DISPLAY
    # must be set in your UNIX environment.

    gui_start

    # Create a layout window
    set MyLayout [gui_create_window -type LayoutWindow]

    # Build congestion map in case report_congestion was not previously run
    report_congestion -build_map

    # Display congestion map in layout window
    gui_show_map -map "Global Route Congestion" -show true

    # Zoom full to display complete floorplan
    gui_zoom -window [gui_get_current_window -view] -full

    # Write the congestion map out to an image file
    # You can specify the output image type with -format png | xpm | jpg | bmp

    # The following saves only the congestion map without the legends
    gui_write_window_image -format png -file rpt/congestion_map_wo_legends.png

    # The following saves the entire congestion map layout window with the legends
    gui_write_window_image -window ${MyLayout} -format png -file rpt/congestion_map.png

    gui_stop

}

set SUPPORTED_FAB {TSMCN06 TSMCN05 TSMC28HPC TSMC28HPC_PLUS SMIC40 UMC_40LP UMC55 INTEL_N5X SAMSUNG_SF4}

# hvt and rvt libs will be removed from the collection
set HVT_LIB {}
set RVT_LIB {}
set LVT_LIB {}
set SLVT_LIB {}
set ULVT_LIB {}

proc ude_check_fab_process {} {
    if { [lsearch $::SUPPORTED_FAB $::FAB_PROCESS] == -1 } {
        puts "Error: FAB process '$::FAB_PROCESS' is not supported"
        ude_exit
    }
}

# Apply synthesis-only clock uncertainty after reading SDC.
# Assumption: DC time unit is ns.
proc ude_set_clock_uncertainty_for_dc {} {
    set setup_ratio 0.20
    set hold_margin 0.02

    set all_clock [all_clocks]
    if {[sizeof_collection $all_clock] == 0} {
        puts "INFO: No clocks found."
        return
    }

    # Verify attribute availability before treating unset values as zero.
    set clock_attrs ""
    redirect -variable clock_attrs { list_attributes -application -class clock }
    foreach attr {period setup_uncertainty hold_uncertainty} {
        if {![regexp -- [format {\m%s\M} $attr] $clock_attrs]} {
            error "Clock attribute $attr is not available."
        }
    }

    foreach_in_collection c $all_clock {
        set cname  [get_object_name $c]
        set period [get_attribute -quiet $c period]

        if {![string is double -strict $period] ||
            !($period > 0.0 && $period < Inf)} {
            puts "WARNING: Skip $cname due to invalid period: $period"
            continue
        }

        # Read original scalar setup/hold uncertainty.
        foreach attr {setup_uncertainty hold_uncertainty} {
            set value [get_attribute -quiet $c $attr]
            if {$value eq ""} { set value 0.0 }
            if {![string is double -strict $value] || !($value > -Inf && $value < Inf)} {
                error "Invalid $attr for $cname: $value"
            }
            set orig($attr) $value
        }

        # 20% of actual clock period; do not relax original constraints.
        set setup [expr {$period * $setup_ratio}]
        set setup [expr {max($setup, $orig(setup_uncertainty))}]
        set hold  [expr {max($hold_margin, $orig(hold_uncertainty))}]

        if {$setup > $orig(setup_uncertainty)} {
            set_clock_uncertainty -setup $setup $c
        }
        if {$hold > $orig(hold_uncertainty)} {
            set_clock_uncertainty -hold $hold $c
        }

        puts [format "%-40s Period: %.4f ns  Setup: %.4f ns  Hold: %.4f ns" \
            $cname $period $setup $hold]
    }
}


proc ude_set_timing_derate {} {
    set_timing_derate -data -late 1.07
}

proc tongchips_set_abs_max_delay {{out_file rslt/set_abs_max_delay.tcl} {file_mode w}} {
    if {$out_file == "stdout"} {
        set file_handler stdout
    } else {
        if {$file_mode == "w" } {
            puts "tongchips_set_abs_max_delay overwrite to $out_file.prev"
            if {[file exists $out_file]==1} {
                file rename -force $out_file  $out_file.prev
            }
        } elseif {$file_mode == "a"} {
            puts "tongchips_set_abs_max_delay append to $out_file.prev"
        } else {
            puts "Error:unknown file_mode: $file_mode"
        }
        set file_handler [open $out_file $file_mode]
    }

    puts $file_handler "# Absolute set_max_delay"
    
    set all_cdc_cells [get_cells -quiet -hierarchical .* -filter "full_name =~ .*x_tongchips_manual_.*_cell_syncdff_.*"  -regexp]

    # reset synchronizer output
    set sync_cell_rstn [get_cells -quiet .* -regexp -hierarchical -filter {ref_name =~ .*sync_cell_rstn.*}]

    foreach_in_collection x $sync_cell_rstn {
        set sync_cell_rstn_name [get_object_name $x]
        set sync_libcell [get_cells -hierarchical -filter "full_name =~ $sync_cell_rstn_name/*syncdff_rst"]
		
		foreach_in_collection xx $sync_libcell {
			set all_cdc_cells [remove_from_collection $all_cdc_cells [get_object_name $xx]]
		}
		
        append_to_collection -unique sync_dff_rstn_pins [get_pins [get_object_name $sync_libcell]/R]
    }

    foreach_in_collection x $all_cdc_cells {
        puts $file_handler "set_max_delay 1 -to [get_object_name $x]/D -ignore_clock_latency"
        puts $file_handler "set_min_delay 0 -to [get_object_name $x]/D -ignore_clock_latency"
    }

    if {[info exists sync_dff_rstn_pins]}  {
        foreach_in_collection x $sync_dff_rstn_pins {
            puts $file_handler "set_max_delay 1 -to [get_object_name $x] -ignore_clock_latency"
            puts $file_handler "set_min_delay 0 -to [get_object_name $x] -ignore_clock_latency"
        }
    }

    close $file_handler
}



# input LIBCELL_PATTERN {.*x_tongchips_manual_cell.*}
# input DT_LIBCELL_PATTERN {.*\/u_trng\/.*}
# input EXTRA_SO_CELL_PATTERN { {full_name=~.*u_sec_apb_activeshield_cmp.* && is_hierarchical==false} }
# input EXTRA_DT_CELL_PATTERN {}
#
# output DONT_TOUCH_CELL
# output SIZE_ONLY_CELL
proc ude_set_dtso_cells {} {
    set ::SIZE_ONLY_CELL {}
    exec rm -f $::local_set_size_only_tcl
    exec touch $::local_set_size_only_tcl

    foreach p $::SO_CELL_PATTERN {
        set x [get_cell -quiet .* -hierarchical -regexp -filter "full_name =~ $p"]
        append_to_collection -unique ::SIZE_ONLY_CELL $x
    }

    foreach_in_collection c $::SIZE_ONLY_CELL {
        set c_name [get_object_name $c]
        set_size_only -all_instances $c
        redirect -append -tee -file $::local_set_size_only_tcl {echo "set_size_only -all_instances $c_name"}
    }
    if { [info exists ::USER_SIZE_ONLY] } {
        foreach p $::USER_SIZE_ONLY {
            set_size_only $p
            redirect -append -tee -file $::local_set_size_only_tcl  {echo "set_size_only $p"}
        }
    }


    set ::DONT_TOUCH_CELL {}
    exec rm -f $::local_set_dont_touch_tcl
    exec touch $::local_set_dont_touch_tcl

    foreach p $::DT_CELL_PATTERN {
        set x [get_cell -quiet .* -hierarchical -regexp -filter "full_name =~ $p"]
        append_to_collection -unique ::DONT_TOUCH_CELL $x
    } 

    foreach_in_collection c $::DONT_TOUCH_CELL {
        set c_name [get_object_name $c]
        set_dont_touch $c
        redirect -append -tee -file $::local_set_dont_touch_tcl {echo "set_dont_touch $c_name"} 
    }
    if { [info exists ::USER_DONT_TOUCH] } {
        foreach p $::USER_DONT_TOUCH {
            set_dont_touch $p
            redirect -append -tee -file $::local_set_dont_touch_tcl {echo "set_dont_touch $p"}
        }
    }

    set ::DONT_TOUCH_PIN {}
    foreach p $::DT_PIN_PATTERN {
        set x [get_pin -quiet .* -hierarchical -regexp -filter "full_name =~ $p"]
        append_to_collection -unique ::DONT_TOUCH_PIN $x
    } 

    foreach_in_collection c $::DONT_TOUCH_PIN {
        set c_name [get_object_name $c]
        set_dont_touch $c
        redirect -append -tee -file $::local_set_dont_touch_tcl {echo "set_dont_touch $c_name"} 
    }

    set ::DONT_TOUCH_NET {}
    foreach p $::DT_NET_PATTERN {
        set x [get_net -quiet .* -hierarchical -regexp -filter "full_name =~ $p"]
        append_to_collection -unique ::DONT_TOUCH_NET $x
    } 

    foreach_in_collection c $::DONT_TOUCH_NET {
        set c_name [get_object_name $c]
        set_dont_touch $c
        redirect -append -tee -file $::local_set_dont_touch_tcl {echo "set_dont_touch $c_name"} 
    }
}


proc ude_check_dont_touch {} {
    set dont_touch_lib_cell [get_cells .* -hier -regexp $::LIBCELL_PATTERN]
    foreach_in_collection c $dont_touch_lib_cell {
        if { [get_attribute $c dont_touch] != true &&
             [get_attribute $c size_only]  != true} {
            puts "--------------------------------------------------------------"
            puts "Error: [get_object_name $c] should be dont_touch or size_only"
            puts "--------------------------------------------------------------"
            ude_exit
        }
    }
}

proc ude_all_registers {} {
    set fh [open rpt/all_register.rpt w]
    
    set registers 0
    foreach_in_collection clk [get_clocks] {
        set clk_name [get_attribute $clk full_name]
        set clk_period [get_attribute $clk period]

        if {$clk_period != {} } {
            set clk_freq [expr 1/$clk_period*1000]
        } else {
            set clk_freq "N/A"
        }

        set rise_regs [all_register -rise_clock $clk]
        set rise_cnt  [sizeof_collection $rise_regs]
        set fall_regs [all_register -fall_clock $clk]
        set fall_cnt  [sizeof_collection $fall_regs]
        puts $fh "Count all register for $clk_name ($clk_freq):  rise: $rise_cnt   fall: $fall_cnt"

        foreach_in_collection i $rise_regs {
            puts $fh "rise: [get_object_name $i]"
        }
        foreach_in_collection i  $fall_regs {
            puts $fh "fall: [get_object_name $i]"
        }

        set registers [expr $registers + $rise_cnt + $fall_cnt]
    }

    set cell_cnt [sizeof_collection [get_cell -hierarchical -filter "is_hierarchical==false" ]]
    set net_cnt  [sizeof_collection [get_nets -hierarchical ]]
    
    puts $fh "\n# cells, nets, registers"
    puts $fh "$cell_cnt, $net_cnt, $registers"
    close $fh
}

proc ude_get_all_mem_inst {} {
    set all_mems [get_cell -quiet -hierarchical -regexp $::MEM_NAME_PATTERN]

    return $all_mems
}

proc ude_create_path_group {} {
    group_path -name input_to_reg    -from [all_inputs]
    group_path -name reg_to_output   -to [all_outputs]
    group_path -name input_to_output -from [all_inputs] -to [all_outputs]

    if {$::PATH_GROUP_PER_CLK != {} } {
        foreach_in_collection c [get_clocks] {
            puts "creating path group on clock: [get_object_name $c]"
            group_path -weight 10 -name [get_object_name $c] -to $c
        }
    }

    # Create path group for each memory
    # puts "creating path groups on all memory instances as below:"
    set all_mems [ude_get_all_mem_inst]
    puts [get_object_name $all_mems]
    #redirect -file rpt/memory_instance.rpt {puts "# All memory instances"}
    redirect -file rpt/memory_instance.rpt {puts ""}
    foreach_in_collection m $all_mems {
        set mem_name [get_object_name $m]
        set ref_name [get_attr $m ref_name]
        redirect -append -file rpt/memory_instance.rpt {puts "$ref_name $mem_name"}

        # set g_name TO_MEM_IN/$mem_name
        # set mem_in [get_pins $mem_name/* -filter "pin_direction == in"]
        # group_path -to $mem_in -name $g_name
        # puts "Create path group: $g_name"

        # set g_name FROM_MEM_OUT/$mem_name
        # set mem_out [get_pins $mem_name/* -filter "pin_direction == out"]
        # group_path -through $mem_out -name FROM_MEM_OUT/$mem_name
        # puts "Create path group: $g_name"
    }

    report_path_group > rpt/report_path_group.rpt
}

proc ude_set_default_threshold_voltage_groups {} {
    foreach p $::LIB_NAME_PATTERN {
        foreach_in_collection lib [get_libs -quiet .* -regexp -filter "name=~$p"] {
            set lname [get_object_name $lib]
            set grp ""

            # 注意匹配顺序:先匹配  ulvt/slvt,避免被  lvt 误匹配
            if {[regexp -nocase {ulvt} $lname]} {
                set grp ULVT
            } elseif {[regexp -nocase {slvt} $lname]} {
                set grp SLVT
            } elseif {[regexp -nocase {lvt} $lname]} {
                set grp LVT
            } elseif {[regexp -nocase {hvt} $lname]} {
                set grp HVT
            } elseif {[regexp -nocase {rvt} $lname]} {
                set grp RVT
            }

            if {$grp ne ""} {
                puts "Set default_threshold_voltage_group=$grp on library $lname"
                set_attribute $lib default_threshold_voltage_group $grp
            }
        }
    }
}

proc ude_limit_lvt_cells {} {
    ude_set_default_threshold_voltage_groups
    set all_libs {}
    foreach p $::LIB_NAME_PATTERN {
        append_to_collection -unique all_libs [get_libs .* -regexp -filter name=~$p]
    }

    # Get VT info from library's "default_threshold_voltage_group"
    # attribute.  If VT info name matches patterns, then it is added
    # into corresponding (LVT, SVT, or HVT) group

    # Use dict to colloect all vt_group_name with dedup. 
    foreach_in_collection x $all_libs {
        set vt_group_name [get_attribute $x default_threshold_voltage_group]
        foreach p $::HVT_LIB_PATTERN {
            if { [regexp $p $vt_group_name] } {
                dict append hvt_group $vt_group_name
            }
        }

        foreach p $::RVT_LIB_PATTERN {
            if { [regexp $p $vt_group_name] } {
                dict append rvt_group $vt_group_name
            }
        }
        
        foreach p $::LVT_LIB_PATTERN {
            if { [regexp $p $vt_group_name] } {
                dict append lvt_group $vt_group_name
            }
        }

        foreach p $::SLVT_LIB_PATTERN {
            if { [regexp $p $vt_group_name] } {
                dict append slvt_group $vt_group_name
            }
        }

        foreach p $::ULVT_LIB_PATTERN {
            if { [regexp $p $vt_group_name] } {
                dict append ulvt_group $vt_group_name
            }
        }
    }

    if {[info exists hvt_group]} {
        set all_vt_groups [dict keys $hvt_group]
        if {$::HVT_RATIO != {} } {
            set set_multi_vth_constraint_cmd "set_multi_vth_constraint -lvth_groups {$all_vt_groups} -lvth_percentage $::HVT_RATIO -type hard"
            puts $set_multi_vth_constraint_cmd
            eval $set_multi_vth_constraint_cmd
        }        
    }
        
    if {[info exists rvt_group]} {
        set all_vt_groups [dict keys $rvt_group]
        if {$::RVT_RATIO != {} } {
            set set_multi_vth_constraint_cmd "set_multi_vth_constraint -lvth_groups {$all_vt_groups} -lvth_percentage $::RVT_RATIO -type hard"
            puts $set_multi_vth_constraint_cmd
            eval $set_multi_vth_constraint_cmd
        }        
    }

    if {[info exists lvt_group]} {
        set all_vt_groups [dict keys $lvt_group]
        if {$::LVT_RATIO != {} } {
            set set_multi_vth_constraint_cmd "set_multi_vth_constraint -lvth_groups {$all_vt_groups} -lvth_percentage $::LVT_RATIO -type hard"
            puts $set_multi_vth_constraint_cmd
            eval $set_multi_vth_constraint_cmd
        }
    }

    if {[info exists slvt_group]} {
        set all_vt_groups [dict keys $slvt_group]
        if {$::SLVT_RATIO != {} } {
            set set_multi_vth_constraint_cmd "set_multi_vth_constraint -lvth_groups {$all_vt_groups} -lvth_percentage $::SLVT_RATIO -type hard"
            puts $set_multi_vth_constraint_cmd
            eval $set_multi_vth_constraint_cmd
        }
    }

    if {[info exists ulvt_group]} {
        set all_vt_groups [dict keys $ulvt_group]
        if {$::ULVT_RATIO != {} } {
            set set_multi_vth_constraint_cmd "set_multi_vth_constraint -lvth_groups {$all_vt_groups} -lvth_percentage $::ULVT_RATIO -type hard"
            puts $set_multi_vth_constraint_cmd
            eval $set_multi_vth_constraint_cmd
        }
    }
}

proc ude_compile {} {
    if { $::IS_TOP != {} || $::COMPILE_STYLE == "quick" } {
        # link only
        # set compile_cmd "compile -no_map -area_effort none -power_effort none"
        # set compile_cmd "compile -top"
        ude_timestamp "link only compile"
        return
    } else {
        ude_timestamp ude_compile
    }


    ude_multibit_compile

    if {$::OPERATION_CONDITION != {}} {
        set_operating_conditions $::OPERATION_CONDITION -analysis_type on_chip_variation
    }

    if {$::CRITICAL_RANGE != {}} {
        set_critical_range $::CRITICAL_RANGE [current_design]
    }


    if { [shell_is_dcnxt_shell] }  {
        set_app_var sdc_runtime_analysis_enable true
        # redirect SDC checking to stdout
        set_app_var sdc_runtime_analysis_log_file log/sdc_runtime_compile.log
    }


    # ude_check_dont_touch

    ude_create_path_group

    ude_vendor_specific_constraint

    # Avoid 'assign' statement in generated netlist
    # set_fix_multiple_port_nets -all -buffer_constants

    #report_scenarios > rpt/mcmm_scenario.rpt
    #check_scenarios -output rpt/mcmm_scenarios_check.rpt

    #################################################################################
    # Define Operating Voltages on Power Nets
    #################################################################################
    # Check and exit if any supply nets are missing a defined voltage.
    ## For MCMM, perform this check for each scenario.
    #set current_scenario_saved [current_scenario]
    #foreach scenario [all_active_scenarios]
    #foreach scenario [current_scenario] {
    #  current_scenario ${scenario}
    #  if {![check_mv_design -power_nets]} {
    #    puts "RM-Error: One or more supply nets are missing a defined voltage.  Use the set_voltage command to set the appropriate voltage upon the supply."
    #    puts "This script will now exit."
    #    ude_exit
    #  }
    #}
    #current_scenario ${current_scenario_saved}

    #################################################################################
    # Power Optimization Section
    #################################################################################

    #identify Power-Compiler inserted clock gating cell and report
    # set_clock_gating_style \
        # 	-minimum_bitwidth 3 \
        #         -positive_edge_logic integrated \
        #         -control_signal scan_enable \
        #         -setup 0.200 -hold 0.200 \
        #         -control_point before \
        #         -max_fanout 128


    # identify_clock_gating

    # identify user instantiated ICG cells for processing during scan insertion
    if {[info exists icg_pattern] && [string match ?* $icg_pattern]} {
        set usr_icg [get_cells -hier -filter "$icg_pattern"]
        if { [sizeof_collection $usr_icg] } {
            foreach_in_collection se_pin $usr_icg {
                set_dft_clock_gating_pin $se_pin -pin_name SE -control_signal scan_enable
            }
        }
    }

    # Include SAIF file, if possible, for power analysis.
    # Otherwise, the default toggle rate of 0.1 will be used for propagating
    # switching activity.
    # if { [file exist $::env(PROJECT_SRC)/syn/saif/${::MODULE_NAME}.saif] } {
    #     read_saif -auto_map_names -input $::env(PROJECT_SRC)/syn/saif/${::MODULE_NAME}.saif -verbose \
    #         -instance ${::MODULE_NAME}_test_top/dut
    # }

    # READ DEF in topographical mode if necessary
    if { [shell_is_in_topographical_mode] } {
        if { [info exists DCRM_DCT_DEF_INPUT_FILE] } {
            if { [file exist $DCRM_DCT_DEF_INPUT_FILE ] } {    
                puts "# INFO : Extract physical constraints from: $def_list"
                extract_physical_constraints $def_list
            } else {
                puts "# Error: Defined DCRM_DCT_DEF_INPUT_FILE= $DCRM_DCT_DEF_INPUT_FILE but no such file.." 
            } 
        } else { 
            puts "# WARNING: shell_is_in_topographical_mode but no DEF files are found or not defined..." 
        }
    } else { 
        puts "# WARNING: shell_is NOT in_topographical_mode. Skip DEF import..." 
    }

    #################################################################################
    # Apply Additional Optimization Constraints
    #################################################################################
    # Limit the maximum percentage of LVT cells
    ude_limit_lvt_cells

    set compile_cmd {}
    if {$::DC_KEEP_HIERARCHY != 0} {
        set no_autoungroup  "-no_autoungroup"
    } else {
        set no_autoungroup  ""
    }    
    
    if {$::COMPILE_STYLE == "compile"} {
        set compile_cmd "compile -gate_clock -scan"
    } elseif {$::COMPILE_STYLE == "compile_ultra"} {
        set compile_cmd "compile_ultra -gate_clock -scan $no_autoungroup"
    } elseif {$::COMPILE_STYLE == "compile_exploration"} {
        set compile_cmd "compile_exploration -gate_clock -scan $no_autoungroup"
    } elseif {$::COMPILE_STYLE == "compile_prefer_runtime"} {
        compile_prefer_runtime
        set compile_cmd "compile_ultra -gate_clock -scan $no_autoungroup"
    } else {
        # capture unknown compile style as error
        puts "Error:Unknown compile style: $::COMPILE_STYLE"
        ude_exit
    }
    
    # Synthesis engine information
    puts [string repeat "=" 78]
    puts " Synthesis Configuration"
    puts [string repeat "-" 78]
    puts " DC NXT Mode        : [shell_is_dcnxt_shell]"
    puts " Topographical Mode : [shell_is_in_topographical_mode]"
    puts " Configured Cores   : $::MAX_CORE"
    puts " Compile Style      : $::COMPILE_STYLE"
    puts " Compile Command    : $compile_cmd"
    puts [string repeat "=" 78]

    echo $compile_cmd
    if {$compile_cmd != {} } {
        ude_check_status [eval $compile_cmd]
    }

    change_names -rules verilog -hierarchy

    #  Reset path group to default to avoid extra group_path
    #  produced by write_sdc
    group_path -default
    write_sdc -nosplit rslt/${::DESIGN_NAME}.func.sdc

    # If SAIF is used, write out SAIF name mapping file for PrimeTime-PX
    saif_map -type ptpx -write_map rslt/${::DESIGN_NAME}.mapped.SAIF.namemap


    # Write out mapped top-level design
    if { $::IS_TOP == {} } {
        create_block_abstraction
    }
    
}

proc ude_write_vg {midfix} {
    puts "DESIGN_NAME = ${::DESIGN_NAME}"
    puts "MODULE_NAME = ${::MODULE_NAME}"
    
    write -format ddc      -hierarchy -output rslt/${::DESIGN_NAME}.$midfix.ddc
    write -format verilog  -hierarchy -output rslt/${::DESIGN_NAME}.$midfix.vg

    if {$::UPF_LIST != {} } {
        write_file -pg -format verilog -hierarchy -output rslt/${::MODULE_NAME}.$midfix.pg.vg
    }
}


proc ude_timestamp {msg} {
    puts "ude_timestamp: [date] $msg"
}

proc ude_select_library_cell {} {
    if {$::FAB_PROCESS== "TSMC28HPC"} {
        alchip_tsmc28hpc_dont_use
        if {$::USESYNCCELL != {} } {
            tsmc28hpc_only_use_sync_cell
        } else {
            tsmc28hpc_dont_use_sync_cell
        }
    } elseif {$::FAB_PROCESS == "SAMSUNG_SF4"} {
    } elseif {$::FAB_PROCESS == "TSMC28HPC_PLUS"} {
    } elseif {$::FAB_PROCESS == "SMIC40"} {
    } elseif {$::FAB_PROCESS == "UMC_40LP"} {
    } elseif {$::FAB_PROCESS == "TSMCN5P"} {
    } elseif {$::FAB_PROCESS == "TSMCN05"} {
        ude_select_library_cell_tsmcn05
    } elseif {$::FAB_PROCESS == "UMC55" } {
    } elseif {$::FAB_PROCESS == "SNPS_TS28" } {
        ude_select_library_cell_snpsts28
    } elseif {$::FAB_PROCESS == "SNPS_TS12"} {
        ude_select_library_cell_snpsts12
    } else {
        puts "Unknown fab process: $::FAB_PROCESS "
    }
}


proc ude_select_library_cell_tsmcn05 {} {
    set tsmcn05_dont_use_list {FR*ICG* SDFFY* *Q2W* *QN2W* *X20* *X24* *X28*
        *X32* *X40* *X48* *X56* *X64* *X80* *X96* *X112*
        *X128* *X160* *X192* *X224* *X256*
        NAND4_X1G_AH280PP57TEL_ECOLDRV
        NAND4_X2G_AH280PP57TEL_ECOHDRV
        AND4_X1G_AH210TEL_ECOLDRV
        NAND4_X1G_AH210TEL_ECOLDRV
        NAND4_X2G_AH210TEL_ECOHDRV
        NAND4_X1G_AH280PP57TEL_ECOLDRV
        NAND4_X2G_AH280PP57TEL_ECOHDRV
        NAND4_X1G_AH210TEL_ECOLDRV
        NAND4_X2G_AH210TEL_ECOHDRV CGENCON_X2N_AH210TLLL
        DFFRPQNA4W_X1N_AH210TULLL_H420NWOUT
        DFFRPQNA4W_X2N_AH210TULLL_H420NWOUT
        SDFFRPQNA4W_X1N_AH210TULLL_H420NWOUT
        SDFFRPQNA4W_X2N_AH210TULLL_H420NWOUT *ECO* DLY*
        ANT* TIE* SDHFF* EP* FILL* 
        GP* *TEL* *LVLD*
    }


    foreach p $tsmcn05_dont_use_list {
        set x [get_lib_cells -quiet */$p]
        if { $x != {} } {
            echo set_dont_use on [get_object_name $x]
            set_dont_use $x
        }
    }
}

proc ude_select_library_cell_snpsts28 {} {
    # dont_use for 12T cells
    set hs_dont_use_list { *_0P* *_1P* *_16* *_20* *_24* *_32* *_DEL* *_TIE* *_FD* *FSD* }

    # *FSDPQO_3/_4/_6/_8 , *FSDPRBQO_3/_4/_8, *FSDPQO_V2_3/_4/_6/_8 ,
    # **FSDPRBQO_V2_3/_4/_6/_8, *_F4_* cells are allowed during
    # *synthesis stage
    set hs_allowed_list {*FSDPQO_3 *FSDPQO_4 *FSDPQO_6 *FSDPQO_8 *FSDPRBQO_3 *FSDPRBQO_4 *FSDPRBQO_8 *FSDPQO_V2_3 *FSDPQO_V2_4 *FSDPQO_V2_6 *FSDPQO_V2_8 *FSDPRBQO_V2_3 *FSDPRBQO_V2_4 *FSDPRBQO_V2_6 *FSDPRBQO_V2_8 *_F4_*}

    if { [get_libs -quiet ts28nph*hs*] != {} } {
        puts "----------------------------------------"
        puts "12T lib dont_use list: $hs_dont_use_lib"
        foreach p $hs_dont_use_list {
            set x [get_lib_cells -quiet ts28nph*hs*/$p]
            if { $x != {} } {
                echo set_dont_use on [get_object_name $x]
                set_dont_use $x
            }
        }

        puts "----------------------------------------"
        puts "12T lib allowed list: $hs_allowed_list"
        foreach p $hs_allowed_list {
            set x [get_lib_cells -quiet ts28nph*hs*/$p]
            if {$x != {} } {
                echo remove_dont_use on [get_object_name $x]
                remove_attribute $x dont_use
            }
        }
    }
    

    # dont_use for 7T/9T
    set ud_hd_dont_use_list { *_0P* *_1P* *_16* *_20* *_24* *_32* *_DEL* *_TIE* *_FD* *FSD* *_D* *_V2* }

    # *FSDPQO_3/_4/_6/_8 , *FSDPRBQO_3/_4/_8, *FSDPQO_V2_3/_4/_6/_8 ,
    # **FSDPRBQO_V2_3/_4/_6/_8, *_F4_* are allowed synthesis and
    # *placement stage
    set ud_hd_allowed_list  {  *_FSDPQO_3 *_FSDPQO_4 *_FSDPQO_6 *_FSDPQO_8 *_FSDPRBQO_3 *_FSDPRBQO_4 *_FSDPRBQO_8 *_FSDPQO_V2_3 *_FSDPQO_V2_4 *_FSDPQO_V2_6 *_FSDPQO_V2_8 *_FSDPRBQO_V2_3 *_FSDPRBQO_V2_4 *_FSDPRBQO_V2_6 *_FSDPRBQO_V2_8 *_F4_* }


    foreach lib { ts28nph*hd* ts28nph*ud* } {
        if { [get_libs -quiet $lib] != {} } {
            puts "----------------------------------------"
            puts "$lib dont_use list: $ud_hd_dont_use_list"
            foreach p $ud_hd_dont_use_list {
                set x [get_lib_cells -quiet $lib/$p]
                if { $x != {} } {
                    echo set_dont_use on [get_object_name $x]
                    set_dont_use $x
                }
            }

            puts "----------------------------------------"
            puts "$lib allowed list: $ud_hd_allowed_list"
            foreach p $ud_hd_allowed_list {
                set x [get_lib_cells -quiet $lib/$p]
                if {$x != {} } {
                    echo remove_dont_use on [get_object_name $x]
                    remove_attribute $x dont_use
                }
            }
        }
    }
}



proc ude_select_library_cell_snpsts12 {} {
    echo "set_dont_use according to SNPS 12FFC rules"
    # Libcell dont_use
    set dont_use_list {}
    if { [get_libs -quiet *esh*] != {} } {
        append dont_use_list { ESB*_INV_1 ESB*_INV_2 ESB*_INV_SKF_2 ESB*_INV_SKR_2 \
                                   ESB*_INV_S_2 ESB*_ND2_1 ESB*_ND2_MM_1 ESB*_ND2_SKF_1 ESB*_ND2_SKR_1 ESB*_NR2_1 \
                                   ESB*_NR2_MM_1 ESB*_NR2_SKF_1 ESB*_NR2_SKR_1 }
    }    

    # out-of-box run dont_use
    append dont_use_list { *_0P* *_16 *_20 *_24 *_DEL* *_TIE* *ECO* *CK* *MM* *_S_* }


    # high performance run
    if { $::SNPS_TS12_HP_RUN != {} } {
        echo "set_dont_use according to SNPS 12FFC high-performance synthsize rules"
        set_dont_use [get_lib_cells -quiet */*FSD*]
        set_dont_use [get_lib_cells -quiet */*FD*]
        remove_attribute [get_lib_cells -quiet */*FSDPQO*] dont_use
        remove_attribute [get_lib_cells -quiet */*FSDPRBQO*] dont_use
        remove_attribute [get_lib_cells -quiet */*FSDPSBQO*] dont_use
        append dont_use_list { *FSDPH* *FSDP*QO_D* }
    } 
    
    foreach dont_use ${dont_use_list} {
        echo "[get_attribute [get_lib_cells -quiet */${dont_use}] full_name]"
        set_dont_use [get_lib_cells -quiet */${dont_use}]
    }

    # Set ESH library usage Limitation: below 15% according to 12FFC stdcell appnote
    # Only set limitation on *esh* libs in target_library
    echo "--------------------------------------------------"
    echo " Try to limit *esh* usage in target_library"

    # set ESH as default_threshold_voltage_group on *esh* libs
    set esh_libs {} 
    foreach x $::target_library {
        echo $x
        set y [get_libs -quiet $x:*]
        if { [string match *esh* [get_object_name $y] ] }  {
            append_to_collection esh_libs $y
            set_attribute $y default_threshold_voltage_group ESH
        }
    }

    if {$esh_libs != {} } {
        if { $::SNPS_TS12_ESH_RATIO != {}} {
            set esh_ratio $::SNPS_TS12_ESH_RATIO

            echo "Limit ESH to ${esh_ratio}% on: [get_object_name $esh_libs]"
            set_multi_vth_constraint -lvth_groups {ESH} -lvth_percentage $esh_ratio -type hard
        }        
    }
}


proc alchip_tsmc28hpc_dont_use {} {
    # This proc is expected to be called after
    # setting target_library and link_library

    # temporarily disable UID-109
    set_app_var ::check_error_list [lremove "$::check_error_list" UID-109]

    # Latch
    set_dont_use [get_lib_cell */LH*]
    set_dont_use [get_lib_cell */LN*]

    # Delay Cell
    set_dont_use [get_lib_cell */DEL*]

    # Clock Buffer
    set_dont_use [get_lib_cell */CK*]
    set_dont_use [get_lib_cell */DCCKB*]
    set_dont_use [get_lib_cell */DCCKN*]

    # Bus Holder
    set_dont_use [get_lib_cell */BHD*]
    set_dont_use [get_lib_cell */BUFT**]

    # Antenna Diode
    set_dont_use [get_lib_cell */ANTENNA*]

    # Tie-high / Tie-low cell
    set_dont_use [get_lib_cell */TIEH*]
    set_dont_use [get_lib_cell */TIEL*]

    #  Filler Cell for Core
    #set_dont_use [get_lib_cell */FILL*]
    set_dont_use [get_lib_cell */DF*]
    set_dont_use [get_lib_cell */EDF*]

    # Decoupling Cell Made of I/O Devices
    set_dont_use [get_lib_cell */OD*CAP*]

    # Decoupling Cell Made of Core Devices
    set_dont_use [get_lib_cell */DCAP*]

    # small cell
    set_dont_use [get_lib_cell */*D0*]

    # bigcell cell
    set_dont_use [get_lib_cell */*D24*]
    set_dont_use [get_lib_cell */*D32*]

    # ECO Cell
    set_dont_use [get_lib_cell */G*]
    set_dont_use [get_lib_cell */*DF*OPT*]

    set_dont_use [get_lib_cell */*D0BWP*]
    #set_dont_use [get_lib_cell */*D1BWP*]
    #set_dont_use [get_lib_cell */*D1P*BWP*]
    #set_dont_use [get_lib_cell */*D2P*BWP*]
    #set_dont_use [get_lib_cell */AOI*]
    #set_dont_use [get_lib_cell */IAO*]
    #set_dont_use [get_lib_cell */OR*]
    # set_dont_use [get_lib_cell */AO222D*BWP*]
    # set_dont_use [get_lib_cell */AO221D*BWP*]
    set_dont_use [get_lib_cell */AO211D*BWP*]
    # set_dont_use [get_lib_cell */RCI*]
    set_dont_use [get_lib_cell */*D2?BWP*]
    set_dont_use [get_lib_cells */DEL*BWP*]
    set_dont_use [get_lib_cells */CK*]
    set_dont_use [get_lib_cells */XNR*BWP* ]
    set_dont_use [get_lib_cells */FA1*BWP* ]
    set_dont_use [get_lib_cells */HA1*BWP* ]
    #set_dont_use [get_lib_cells */FCI*BWP* ]
    set_dont_use [get_lib_cells */XOR*BWP* ]
    #set_dont_use [get_lib_cells */HCOSCIN*BWP*]
    set_dont_use [get_lib_cells */LHCND*BWP*]
    #set_dont_use [get_lib_cells */BMLD*BWP*]
    set_dont_use [get_lib_cells */MOAI22D*BWP*]
    #set_dont_use [get_lib_cells */FCSICIND*BWP*]
    #set_dont_use [get_lib_cells */FICIND*BWP*]
    #set_dont_use [get_lib_cells */CMPE42D*BWP*]
    #set_dont_use [get_lib_cells */LHCSNDD*BWP*]
    #set_dont_use [get_lib_cells */LNCSNDD*BWP*]

    # set_dont_use [ get_lib_cells */AO221*BWP* ]
    set_dont_use [ get_lib_cells */MAOI222*BWP* ]
    set_dont_use [ get_lib_cells */MAOI22*BWP* ]
    set_dont_use [ get_lib_cells */MOAI22*BWP* ]
    # set_dont_use [ get_lib_cells */AO32*BWP* ]
    # set_dont_use [ get_lib_cells */AO222*BWP* ]
    # set_dont_use [ get_lib_cells */AO33*BWP* ]
    set_dont_use [ get_lib_cells */AOI222*BWP* ]
    # set_dont_use [ get_lib_cells */AOI222X*BWP* ]
    set_dont_use [ get_lib_cells */AOI33*BWP* ]
    # set_dont_use [ get_lib_cells */AOI33X*BWP* ]
    # set_dont_use [ get_lib_cells */OA222*BWP* ]
    # set_dont_use [ get_lib_cells */OA33*BWP* ]
    set_dont_use [ get_lib_cells */OAI222*BWP* ]
    # set_dont_use [ get_lib_cells */OAI222X*BWP* ]
    set_dont_use [ get_lib_cells */OAI33*BWP* ]
    # set_dont_use [ get_lib_cells */OAI33X*BWP* ]
    set_dont_use [ get_lib_cells */INR3*BWP* ]

    lappend ::check_error_list UID-109
}

proc tsmc28hpc_only_use_sync_cell {} {
    puts "Disable SDF cells in other lib, only use syn lib"
    set_dont_use [get_lib_cells */SDFCN*]
    set_dont_use [get_lib_cells */SDFCNQ*]
    set_dont_use [get_lib_cells */SDFCSN*]
    set_dont_use [get_lib_cells */SDFCSNQ*]
    set_dont_use [get_lib_cells */SDFD*]
    set_dont_use [get_lib_cells */SDFNCN*]
    set_dont_use [get_lib_cells */SDFNCSN*]
    set_dont_use [get_lib_cells */SDFN*]
    set_dont_use [get_lib_cells */SDFNSN*]
    set_dont_use [get_lib_cells */SDFQ*]
    set_dont_use [get_lib_cells */SDFQN*]
    set_dont_use [get_lib_cells */SDFSN*]
    set_dont_use [get_lib_cells */SDFSNQ*]
    
}

proc tsmc28hpc_dont_use_sync_cell {} {
    puts "Disable SDFSYN cells in syn lib"
    set_dont_use [get_lib_cells */SDFSYNCN*]
    set_dont_use [get_lib_cells */SDFSYNCNQ*]
    set_dont_use [get_lib_cells */SDFSYNCSN*]
    set_dont_use [get_lib_cells */SDFSYNCSNQ*]
    set_dont_use [get_lib_cells */SDFSYND*]
    set_dont_use [get_lib_cells */SDFSYNCN*]
    set_dont_use [get_lib_cells */SDFSYNCSN*]
    set_dont_use [get_lib_cells */SDFSYN*]
    set_dont_use [get_lib_cells */SDFSYNSN*]
    set_dont_use [get_lib_cells */SDFSYNQ*]
    set_dont_use [get_lib_cells */SDFSYNQN*]
    set_dont_use [get_lib_cells */SDFSYNSN*]
    set_dont_use [get_lib_cells */SDFSYNSNQ*]
    
}

proc ude_read_prvg {} {
    suppress_message VER-936
    
    foreach v $::VG_LIST {
        read_verilog -netlist $v
    }

    current_design $::MODULE_NAME
    link
}

proc ude_read_synvg {} {
    suppress_message VER-936
    
    foreach v $::SYNVG_LIST {
        read_verilog -netlist $v
    }

    current_design $::MODULE_NAME
    link
}

proc ude_read_alchip_design {top} {
    suppress_message VER-936
    
    foreach v $::VG_LIST {
        read_verilog -netlist $v
    }

    current_design $top
    link
}

proc ude_syneco_start {} {
    ude_read_design
}

proc ude_syneco_end {} {
    suppress_message ABS-351
    suppress_message OPT-170

    ude_check_error

    current_design $::MODULE_NAME
    create_block_abstraction

    write -format ddc     -hierarchy -output rslt/$::MODULE_NAME.eco.ddc
    write -format verilog -hierarchy -output rslt/$::MODULE_NAME.eco.vg
    exit
}

proc ude_preco_start {} {
    suppress_message VER-936
    read_verilog -netlist $::VG_LIST
    current_design $::MODULE_NAME
}

proc ude_preco_end {} {
    suppress_message ABS-351
    suppress_message OPT-170

    ude_check_error

    foreach mod $::SUB_MODULES {
        remove_design $mod
    }

    current_design $::MODULE_NAME
    write -format verilog -hierarchy -output rslt/$::MODULE_NAME.post_pr.vg
    exit
}

proc ude_collect_syn_callback {} {
    exec rm -f $::me_tcl_pre_analyze_tcl
    if {$::SOPFLOW_CALLBACK != {} } {
        foreach f $::SOPFLOW_CALLBACK {
            set sopflow_callback_path [string replace $f 0 [string length $::env(PROJECT_HOME)]]
            redirect -append $::me_tcl_pre_analyze_tcl {puts "# $sopflow_callback_path"}
            exec cat $f >> $::me_tcl_pre_analyze_tcl
            redirect -append $::me_tcl_pre_analyze_tcl {puts ""}
        }
    }

    if { [info procs dc_callback_pre_analyze] != {} } {
        puts "collect dc_callback_pre_analyze into $::me_tcl_pre_analyze_tcl"
        redirect -append $::me_tcl_pre_analyze_tcl {puts dc_callback_pre_analyze}
    }

    exec rm -f $::me_tcl_pre_compile_tcl
    exec touch $::me_tcl_pre_compile_tcl
    foreach p "dc_callback_post_analyze dc_callback_post_elaborate dc_callback_post_link" {
        if { [info procs $p] != {} }  {
            puts "collect $p into $::me_tcl_pre_compile_tcl"
            redirect -append $::me_tcl_pre_compile_tcl {puts $p}
        }
    }

    if {$::DC_SCRIPT_AFTER_LINK != {}} {
        puts "collect $::DC_SCRIPT_AFTER_LINK into $::me_tcl_pre_compile_tcl"
        redirect -append $::me_tcl_pre_compile_tcl {puts "# $::DC_SCRIPT_AFTER_LINK"}
        exec cat $::DC_SCRIPT_AFTER_LINK >> $::me_tcl_pre_compile_tcl
    }

    if { [info procs dc_callback_upf_set_voltage] != {} } {
        puts "collect dc_callback_upf_set_voltage into $::me_tcl_pre_compile_tcl"
        redirect -append $::me_tcl_pre_compile_tcl {puts dc_callback_upf_set_voltage}
    }

    foreach p "dc_callback_pre_compile dc_callback_extra_optimzation" {
        if { [info procs $p] != {} }  {
            puts "collect $p into $::me_tcl_pre_compile_tcl"
            redirect -append $::me_tcl_pre_compile_tcl {puts $p}
        }
    }

    if {$::DC_SCRIPT_PRE_COMPILE != {}} {
        puts "collect $::DC_SCRIPT_PRE_COMPILE into $::me_tcl_pre_compile_tcl"
        redirect -append $::me_tcl_pre_compile_tcl {puts "# $::DC_SCRIPT_PRE_COMPILE"}
        exec cat $::DC_SCRIPT_PRE_COMPILE >> $::me_tcl_pre_compile_tcl
    }
}

# proc ude_collect_syn_sdc {} {
#     exec cat rslt/$::MODULE_NAME.sdc.tcl rslt/$::MODULE_NAME.set_max_delay.hier.tcl > $::env(PROJECT_HOME)/backend/syn/$::MODULE_NAME/con/func_sdc/$::MODULE_NAME.func.sdc
# }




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




proc tongchips_set_afifo_max_delay {{out_file rslt/set_afifo_max_delay.tcl} {file_mode w} {out_file_sc rslt/set_afifo_special_check_list.tcl} {file_mode_sc w} {out_file_dm rslt/set_afifo_dont_merge_list.tcl} {file_mode_dm w}} {
    set_app_var ::check_error_list [lremove "$::check_error_list" UID-95]

    if {$out_file == "stdout"} {
        set file_handler stdout
    } else {
        if {$file_mode == "w" } {
            puts "tongchips_set_afifo_max_delay overwrite to $out_file.prev"
            if {[file exists $out_file]==1} {
                file rename -force $out_file  $out_file.prev
            }
        } elseif {$file_mode == "a"} {
            puts "tongchips_set_afifo_max_delay append to $out_file.prev"
        } else {
            puts "Error:unknown file_mode: $file_mode"
        }
        set file_handler [open $out_file $file_mode]
    }

    if {$out_file_sc == "stdout_sc"} {
        set file_handler_sc stdout_sc
    } else {
        if {$file_mode_sc == "w" } {
            puts "tongchips_set_afifo_max_delay overwrite to $out_file_sc.prev"
            if {[file exists $out_file_sc]==1} {
                file rename -force $out_file_sc  $out_file_sc.prev
            }
        } elseif {$file_mode_sc == "a"} {
            puts "tongchips_set_afifo_max_delay append to $out_file_sc.prev"
        } else {
            puts "Error:unknown file_mode_sc: $file_mode_sc"
        }
        set file_handler_sc [open $out_file_sc $file_mode_sc]
    }

    if {$out_file_dm == "stdout_dm"} {
        set file_handler_dm stdout_dm
    } else {
        if {$file_mode_dm == "w" } {
            puts "tongchips_set_afifo_max_delay overwrite to $out_file_dm.prev"
            if {[file exists $out_file_dm]==1} {
                file rename -force $out_file_dm  $out_file_dm.prev
            }
        } elseif {$file_mode_dm == "a"} {
            puts "tongchips_set_afifo_max_delay append to $out_file_dm.prev"
        } else {
            puts "Error:unknown file_mode_dm: $file_mode_dm"
        }
        set file_handler_dm [open $out_file_dm $file_mode_dm]
    }

    puts $file_handler    "################ afifo set_max_delay ################"
    puts $file_handler_sc "#LOG:################ afifo special check list ################"
    puts $file_handler_dm "################ afifo dont merge list ################"

    set afifo_cons ""
	set afifo_sc   ""
	set afifo_dm   ""
	set xxx_afifo_offset 0
    foreach_in_collection afifo_sdc_wrp_cell [get_cells -quiet -hier xxx_afifo_sdc_wrp] {
		# special check list for each afifo
    	set afifo_sc_wdata   ""
    	set afifo_sc_wrptr   ""
    	set afifo_sc_rdptr   ""
		set launch_clk_list  {}
		set capture_clk_list {}
		set afifo_dm_list   {}

		#used for timing relax
		set xxx_afifo_offset [expr $xxx_afifo_offset + 1 ]
		set xxx_afifo_offset_str xxx_afifo_offset_$xxx_afifo_offset
		set afifo_cons [format "${afifo_cons}#afifo $xxx_afifo_offset\n"]
		set afifo_cons [format "${afifo_cons}set $xxx_afifo_offset_str 0\n"]
		
		#evary afifo once
		set afifo_local_cnt 0

		set afifo_sdc_wrp_name [get_object_name $afifo_sdc_wrp_cell]

		foreach_in_collection afifo_wrptr_sync_cell [get_cells -quiet -hier dt_x_tongchips_manual_dt_cell_syncdff_rst -filter "full_name =~ ${afifo_sdc_wrp_name}*wgptr_cdc_synczr*"] {
    	        
    	        set afifo_wrptr_sync_cell_name [get_object_name $afifo_wrptr_sync_cell]
    	        
    	        set afifo_rdptr_sync_cell_name [string map {wgptr rgptr} $afifo_wrptr_sync_cell_name]
    	        
    	        #set afifo_sdc_wrp_name [regexp -inline {.*x_afifo_sdc_wrp} $afifo_wrptr_sync_cell_name]
    	        
    	        set afifo_data_mux $afifo_sdc_wrp_name/*mux_tree/*FIFO_MUX/*tongchips_mux/so_x_tongchips_manual_so_cell_mux
    	        
    	        if {$afifo_local_cnt eq "0"} {
    	            set afifo_local_cnt 1
    	            ##get launch clock
    	            set launch_clk_period 1000000000
    	            set launch_clk_name "none"
    	            foreach_in_collection launch_clk_collection [get_clocks [get_attribute  [get_pins $afifo_rdptr_sync_cell_name/CK] clocks]] {
    	                lappend launch_clk_list [get_object_name $launch_clk_collection]
						set launch_clk_period_collection [get_attribute $launch_clk_collection period]
    	                if { $launch_clk_period_collection < $launch_clk_period } {
    	                    set launch_clk_period $launch_clk_period_collection
    	                    set launch_clk_name [get_object_name $launch_clk_collection]
    	                }
    	                
    	            }
    	            ##get capture clock
    	            set capture_clk_period 1000000000
    	            set capture_clk_name "none"
    	            foreach_in_collection capture_clk_collection [get_clocks [get_attribute  [get_pins ${afifo_wrptr_sync_cell_name}/CK] clocks]] {
    	                lappend capture_clk_list [get_object_name $capture_clk_collection]
						set capture_clk_period_collection [get_attribute $capture_clk_collection period]
    	                if { $capture_clk_period_collection < $capture_clk_period } {
    	                    set capture_clk_period $capture_clk_period_collection
    	                    set capture_clk_name [get_object_name $capture_clk_collection]
    	                }
    	            }
    	            #set min_clk_period
    	            if { $launch_clk_period <=  $capture_clk_period } {
    	                set clk_min_period $launch_clk_period
    	            } else {
    	                set clk_min_period $capture_clk_period
    	            }
    	            
		        	#set data delay
    	            set data_delay [expr  ${capture_clk_period}*2]
					set delete_str_1_1 "mem_reg"
					set delete_str_1_2 "dout_reg"
					foreach_in_collection wdata_paths [get_timing_paths -from [get_clocks $launch_clk_name] -through [get_pins $afifo_data_mux/Y] -to [get_clocks $capture_clk_name] -max_paths 1000000 -nworst 1000000 -start_end_pair -slack_lesser_than 100] {
						set startpoint_dff [get_object_name [get_attribute $wdata_paths startpoint]]
						set endpoint_dff [get_object_name [get_attribute $wdata_paths endpoint]]
						if { [string first $delete_str_1_1 $startpoint_dff] != -1 } {
							if { [string first $delete_str_1_2 $endpoint_dff] != -1 } {
								#set max delay for all wdata(foreach_in_collection .... )
    	            			set afifo_cons [format "${afifo_cons}set_max_delay \[expr \$$xxx_afifo_offset_str + $data_delay\] -from \[get_pins $startpoint_dff\] -to \[get_pins $endpoint_dff\] -ignore_clock_latency\n"]
								set afifo_cons [format "${afifo_cons}set_min_delay \$$xxx_afifo_offset_str -from \[get_pins $startpoint_dff\] -to \[get_pins $endpoint_dff\] -ignore_clock_latency\n"]

								#set special check list for wdata
								set afifo_sc_wdata [format "${afifo_sc_wdata}-from \[get_pins $startpoint_dff\] "] 
								set afifo_sc_wdata [format "${afifo_sc_wdata}-to \[get_pins $endpoint_dff\]\n"]
								
								#set dont merge list for wdata
								foreach_in_collection startpoint_cell [get_cells -of_objects [get_pins $startpoint_dff]] {
									lappend afifo_dm_list [get_object_name $startpoint_cell]
								}
								foreach_in_collection endpoint_cell [get_cells -of_objects [get_pins $endpoint_dff]] {
									lappend afifo_dm_list [get_object_name $endpoint_cell]
								}
							}
						}
					} 
    	        }
    	        
    	        

				set wrptr_unique 0				
				foreach_in_collection wrptr_paths [get_timing_paths -from [get_clocks $launch_clk_name] -to [get_pins ${afifo_wrptr_sync_cell_name}/D]  -max_paths 1 -nworst 1 -start_end_pair -slack_lesser_than 100] {
					set wrptr_unique [expr $wrptr_unique + 1]
					if { $wrptr_unique == 1} {
						set startpoint_dff [get_object_name [get_attribute $wrptr_paths startpoint]]
						set endpoint_dff [get_object_name [get_attribute $wrptr_paths endpoint]]

    	        	#set max delay for wrptr
    	        	set afifo_cons [format "${afifo_cons}set_max_delay \[expr \$$xxx_afifo_offset_str + $clk_min_period\] -from \[get_pins $startpoint_dff\] -to \[get_pins $endpoint_dff\] -ignore_clock_latency\n"]
					set afifo_cons [format "${afifo_cons}set_min_delay \$$xxx_afifo_offset_str -from \[get_pins $startpoint_dff\] -to \[get_pins $endpoint_dff\] -ignore_clock_latency\n"]

  
						#set special check list for wrptr
						set afifo_sc_wrptr [format "${afifo_sc_wrptr}-from \[get_pins $startpoint_dff\] "] 
						set afifo_sc_wrptr [format "${afifo_sc_wrptr}-to \[get_pins $endpoint_dff\]\n"]
						#set dont merge list for wrptr
						foreach_in_collection startpoint_cell [get_cells -of_objects [get_pins $startpoint_dff]] {
							lappend afifo_dm_list [get_object_name $startpoint_cell]
						}
					}
				}

				set rdptr_unique 0				
				foreach_in_collection rdptr_paths [get_timing_paths -from [get_clocks $capture_clk_name] -to [get_pins ${afifo_rdptr_sync_cell_name}/D]  -max_paths 1 -nworst 1 -start_end_pair -slack_lesser_than 100] {
					set rdptr_unique [expr $rdptr_unique + 1]
					if { $rdptr_unique == 1} {
						set startpoint_dff [get_object_name [get_attribute $rdptr_paths startpoint]]
						set endpoint_dff [get_object_name [get_attribute $rdptr_paths endpoint]]

    	        	#set max delay for rdptr
    	        	set afifo_cons [format "${afifo_cons}set_max_delay \[expr \$$xxx_afifo_offset_str + $clk_min_period\] -from \[get_pins $startpoint_dff\] -to \[get_pins $endpoint_dff\] -ignore_clock_latency\n"]
					set afifo_cons [format "${afifo_cons}set_min_delay \$$xxx_afifo_offset_str -from \[get_pins $startpoint_dff\] -to \[get_pins $endpoint_dff\] -ignore_clock_latency\n"]


						#set special check list for rdptr
						set afifo_sc_rdptr [format "${afifo_sc_rdptr}-from \[get_pins $startpoint_dff\] "] 
						set afifo_sc_rdptr [format "${afifo_sc_rdptr}-to \[get_pins $endpoint_dff\]\n"]
						#set dont merge list for wrptr
						foreach_in_collection startpoint_cell [get_cells -of_objects [get_pins $startpoint_dff]] {
							lappend afifo_dm_list [get_object_name $startpoint_cell]
						}
					}
				}
		}
		
		#special check list format
		#wdata and wrptr skew check
		set afifo_sc [format "${afifo_sc}#SC_formula: SC_G1 - SC_G2 < [expr  ${capture_clk_period}*1.8]\n"]
		set afifo_sc [format "${afifo_sc}launch_clock   \[get_clocks $launch_clk_name\]\n"]
		set afifo_sc [format "${afifo_sc}capture_clock  \[get_clocks $capture_clk_name\]\n"]
		set afifo_sc [format "${afifo_sc}#SC_G1\n"]
		set afifo_sc [format "${afifo_sc}$afifo_sc_wdata"]
		set afifo_sc [format "${afifo_sc}#SC_G2\n"]
		set afifo_sc [format "${afifo_sc}$afifo_sc_wrptr"]
		set afifo_sc [format "${afifo_sc}#SC_G2_END\n"]

		#wrptr and wrptr skew check
		set afifo_sc [format "${afifo_sc}#SC_formula: SC_G1 - SC_G2 < [expr  ${clk_min_period}*0.9]\n"]
		set afifo_sc [format "${afifo_sc}launch_clock   \[get_clocks $launch_clk_name\]\n"]
		set afifo_sc [format "${afifo_sc}capture_clock  \[get_clocks $capture_clk_name\]\n"]
		set afifo_sc [format "${afifo_sc}#SC_G1\n"]
		set afifo_sc [format "${afifo_sc}$afifo_sc_wrptr"]
		set afifo_sc [format "${afifo_sc}#SC_G2\n"]
		set afifo_sc [format "${afifo_sc}$afifo_sc_wrptr"]
		set afifo_sc [format "${afifo_sc}#SC_G2_END\n"]

		#rdptr and rdptr skew check
		set afifo_sc [format "${afifo_sc}#SC_formula: SC_G1 - SC_G2 < [expr  ${clk_min_period}*0.9]\n"]
		set afifo_sc [format "${afifo_sc}launch_clock   \[get_clocks $capture_clk_name\]\n"]
		set afifo_sc [format "${afifo_sc}capture_clock  \[get_clocks $launch_clk_name\]\n"]
		set afifo_sc [format "${afifo_sc}#SC_G1\n"]
		set afifo_sc [format "${afifo_sc}$afifo_sc_rdptr"]
		set afifo_sc [format "${afifo_sc}#SC_G2\n"]
		set afifo_sc [format "${afifo_sc}$afifo_sc_rdptr"]
		set afifo_sc [format "${afifo_sc}#SC_G2_END\n"]
	
		#remove duplicate cells
		foreach unique_dm  [lsort -unique $afifo_dm_list] {
			set afifo_dm [format "${afifo_dm}$unique_dm\n"]
		}
    }

	
    puts $file_handler $afifo_cons
    close $file_handler
	puts $file_handler_sc $afifo_sc
    close $file_handler_sc
	puts $file_handler_dm $afifo_dm
	close $file_handler_dm
    lappend ::check_error_list UID-95
}

proc tongchips_set_value_deliver_max_delay {{out_file rslt/set_value_deliver_max_delay.tcl} {file_mode w} {out_file_sc rslt/set_value_deliver_special_check_list.tcl} {file_mode_sc w} {out_file_dm rslt/set_value_deliver_dont_merge_list.tcl} {file_mode_dm w}} {
    set_app_var ::check_error_list [lremove "$::check_error_list" UID-95]

    if {$out_file == "stdout"} {
        set file_handler stdout
    } else {
        if {$file_mode == "w" } {
            puts "tongchips_set_value_deliver_max_delay to $out_file.prev"
            if {[file exists $out_file]==1} {
                file rename -force $out_file  $out_file.prev
            }
        } elseif {$file_mode == "a"} {
            puts "tongchips_set_value_deliver_max_delay append to $out_file.prev"
        } else {
            puts "Error:unknown file_mode: $file_mode"
        }
        set file_handler [open $out_file $file_mode]
    }

    if {$out_file_sc == "stdout_sc"} {
        set file_handler_sc stdout_sc
    } else {
        if {$file_mode_sc == "w" } {
            puts "tongchips_set_value_deliver_max_delay overwrite to $out_file_sc.prev"
            if {[file exists $out_file_sc]==1} {
                file rename -force $out_file_sc  $out_file_sc.prev
            }
        } elseif {$file_mode_sc == "a"} {
            puts "tongchips_set_value_deliver_max_delay append to $out_file_sc.prev"
        } else {
            puts "Error:unknown file_mode_sc: $file_mode_sc"
        }
        set file_handler_sc [open $out_file_sc $file_mode_sc]
    }

    if {$out_file_dm == "stdout_dm"} {
        set file_handler_dm stdout_dm
    } else {
        if {$file_mode_dm == "w" } {
            puts "tongchips_set_value_deliver_max_delay overwrite to $out_file_dm.prev"
            if {[file exists $out_file_dm]==1} {
                file rename -force $out_file_dm  $out_file_dm.prev
            }
        } elseif {$file_mode_dm == "a"} {
            puts "tongchips_set_value_deliver_max_delay append to $out_file_dm.prev"
        } else {
            puts "Error:unknown file_mode_dm: $file_mode_dm"
        }
        set file_handler_dm [open $out_file_dm $file_mode_dm]
    }

    puts $file_handler "################ value_deliver set_max_delay ################"
    puts $file_handler_sc "#LOG:################ value_deliver special check list ################"
    puts $file_handler_dm "################ value_deliver dont merge list ################"

    set value_deliver_cons ""
	set xxx_value_deliver_offset 0
	set value_deliver_sc   ""
	set value_deliver_dm   ""
    foreach_in_collection value_deliver_sdc_wrp_cell [get_cells -quiet -hier xxx_value_deliver_sdc_wrp] {
		#used for timing relax
		set xxx_value_deliver_offset [expr $xxx_value_deliver_offset + 1 ]
		set xxx_value_deliver_offset_str xxx_value_deliver_offset_$xxx_value_deliver_offset
		set value_deliver_cons [format "${value_deliver_cons}#value_deliver $xxx_value_deliver_offset\n"]
		set value_deliver_cons [format "${value_deliver_cons}set $xxx_value_deliver_offset_str 0\n"]

		# special check list for each value_deliver
    	set value_deliver_sc_data   ""
    	set value_deliver_sc_a2b   ""
    	set value_deliver_sc_b2a   ""
		set launch_clk_list  {}
		set capture_clk_list {}
		set value_deliver_dm_list   {}
		
		
		set value_deliver_sdc_wrp_name [get_object_name $value_deliver_sdc_wrp_cell]
		#puts "\[log::\] xxx_value_deliver_sdc_wrp is $value_deliver_sdc_wrp_name"		


		foreach_in_collection value_deliver_a2b_sync_cell [get_cells -hier dt_x_tongchips_manual_dt_cell_syncdff_rst -filter "full_name =~ ${value_deliver_sdc_wrp_name}*a2b*"] {
    	        set value_deliver_a2b_sync_cell_name [get_object_name $value_deliver_a2b_sync_cell]
    	        set value_deliver_b2a_sync_cell_name [string map {a2b b2a} $value_deliver_a2b_sync_cell_name]
    	        set value_deliver_b2a_sync_cell_name [string map {pulse_deliver_1bit_state_b pulse_deliver_1bit_state_a} $value_deliver_b2a_sync_cell_name]
    	        #set value_deliver_sdc_wrp_name [regexp -inline {.*xxx_value_deliver_sdc_wrp} $value_deliver_a2b_sync_cell]
				#puts "\[log::\] value_deliver_a2b_sync_cell_name is $value_deliver_a2b_sync_cell_name"
				
    	        set value_deliver_data_buf $value_deliver_sdc_wrp_name/value_deliver_a/*xxx_value_deliver_buf/*tongchips_buf/so_x_tongchips_manual_so_cell_buf

    	        ##get launch clock
    	        set launch_clk_period 1000000000
    	        set launch_clk_name "none"
    	        foreach_in_collection launch_clk_collection [get_clocks [get_attribute  [get_pins ${value_deliver_b2a_sync_cell_name}/CK] clocks]] {
					lappend launch_clk_list [get_object_name $launch_clk_collection]
    	            set launch_clk_period_collection [get_attribute $launch_clk_collection period]
    	            if { $launch_clk_period_collection < $launch_clk_period } {
    	                set launch_clk_period $launch_clk_period_collection
    	                set launch_clk_name [get_object_name $launch_clk_collection]
    	            }
    	            
    	        }
				#puts "\[log::\] launch_clk_name is $launch_clk_name"
    	        ##get capture clock
    	        set capture_clk_period 1000000000
    	        set capture_clk_name "none"
    	        foreach_in_collection capture_clk_collection [get_clocks [get_attribute  [get_pins ${value_deliver_a2b_sync_cell_name}/CK] clocks]] {
					lappend capture_clk_list [get_object_name $capture_clk_collection]
    	            set capture_clk_period_collection [get_attribute $capture_clk_collection period]
    	            if { $capture_clk_period_collection < $capture_clk_period } {
    	                set capture_clk_period $capture_clk_period_collection
    	                set capture_clk_name [get_object_name $capture_clk_collection]
    	            }
    	        }
				#puts "\[log::\] capture_clk_name is $capture_clk_name"

    	        #set data max delay
				set delete_str_1_1 "value_in_ff_reg"
				set delete_str_1_2 "value_out_reg"
				foreach_in_collection wdata_paths [get_timing_paths -from [get_clocks $launch_clk_name] -through [get_pins ${value_deliver_data_buf}/Y] -to [get_clocks $capture_clk_name] -max_paths 1000000 -nworst 1000000 -start_end_pair -slack_lesser_than 100] {
					set startpoint_dff [get_object_name [get_attribute $wdata_paths startpoint]]
					set endpoint_dff [get_object_name [get_attribute $wdata_paths endpoint]]
					
					if { [string first $delete_str_1_1 $startpoint_dff] != -1 } {
						if { [string first $delete_str_1_2 $endpoint_dff] != -1 } {
							#set data max delay
							set value_deliver_cons [format "${value_deliver_cons}set_max_delay \[expr \$$xxx_value_deliver_offset_str + $capture_clk_period*2\] -from \[get_pins $startpoint_dff\] -to \[get_pins $endpoint_dff\] -ignore_clock_latency\n"]
							set value_deliver_cons [format "${value_deliver_cons}set_min_delay \$$xxx_value_deliver_offset_str -from \[get_pins $startpoint_dff\] -to \[get_pins $endpoint_dff\] -ignore_clock_latency\n"]
							
							#set special check list for wdata
							set value_deliver_sc_data [format "${value_deliver_sc_data}-from \[get_pins $startpoint_dff\] "] 
							set value_deliver_sc_data [format "${value_deliver_sc_data}-to \[get_pins $endpoint_dff\]\n"]
							
							#set dont merge list for wdata
							foreach_in_collection startpoint_cell [get_cells -of_objects [get_pins $startpoint_dff]] {
								lappend value_deliver_dm_list [get_object_name $startpoint_cell]
							}
							foreach_in_collection endpoint_cell [get_cells -of_objects [get_pins $endpoint_dff]] {
								lappend value_deliver_dm_list [get_object_name $endpoint_cell]
							}
						}
					}
				} 

    	        #set a2b sync cell max delay
				set wrptr_unique 0				
				foreach_in_collection wrptr_paths [get_timing_paths -from [get_clocks $launch_clk_name] -to [get_pins ${value_deliver_a2b_sync_cell_name}/D]  -max_paths 1 -nworst 1 -start_end_pair -slack_lesser_than 100] {
					set wrptr_unique [expr $wrptr_unique + 1]
					if { $wrptr_unique == 1} {
						set startpoint_dff [get_object_name [get_attribute $wrptr_paths startpoint]]
						set endpoint_dff [get_object_name [get_attribute $wrptr_paths endpoint]]

						#set a2b sync cell max delay
						set value_deliver_cons [format "${value_deliver_cons}set_max_delay \[expr \$$xxx_value_deliver_offset_str + $capture_clk_period*2\] -from \[get_pins $startpoint_dff\] -to \[get_pins $endpoint_dff\] -ignore_clock_latency\n"]
						set value_deliver_cons [format "${value_deliver_cons}set_min_delay \$$xxx_value_deliver_offset_str -from \[get_pins $startpoint_dff\] -to \[get_pins $endpoint_dff\] -ignore_clock_latency\n"]
  
						#set special check list for wrptr
						set value_deliver_sc_a2b [format "${value_deliver_sc_a2b}-from \[get_pins $startpoint_dff\] "] 
						set value_deliver_sc_a2b [format "${value_deliver_sc_a2b}-to \[get_pins $endpoint_dff\]\n"]
						#set dont merge list for wrptr
						foreach_in_collection startpoint_cell [get_cells -of_objects [get_pins $startpoint_dff]] {
							lappend value_deliver_dm_list [get_object_name $startpoint_cell]
						}
					}
				}

    	        #set b2a sync cell max delay
				set rdptr_unique 0				
				foreach_in_collection rdptr_paths [get_timing_paths -from [get_clocks $capture_clk_name] -to [get_pins ${value_deliver_b2a_sync_cell_name}/D]  -max_paths 1 -nworst 1 -start_end_pair -slack_lesser_than 100] {
					set rdptr_unique [expr $rdptr_unique + 1]
					if { $rdptr_unique == 1} {
						set startpoint_dff [get_object_name [get_attribute $rdptr_paths startpoint]]
						set endpoint_dff [get_object_name [get_attribute $rdptr_paths endpoint]]

						#set b2a sync cell max delay
						set value_deliver_cons [format "${value_deliver_cons}set_max_delay \[expr \$$xxx_value_deliver_offset_str + $launch_clk_period*2\] -from \[get_pins $startpoint_dff\] -to \[get_pins $endpoint_dff\] -ignore_clock_latency\n"]
						set value_deliver_cons [format "${value_deliver_cons}set_min_delay \$$xxx_value_deliver_offset_str -from \[get_pins $startpoint_dff\] -to \[get_pins $endpoint_dff\] -ignore_clock_latency\n"]

						#set special check list for rdptr(no sc for rdptr)
						#set value_deliver_sc_b2a [format "${value_deliver_sc_b2a}-from \[get_pins $startpoint_dff\]\n"] 
						#set value_deliver_sc_b2a [format "${value_deliver_sc_b2a}-to \[get_pins $endpoint_dff\]\n"]
						#set dont merge list for rdptr(no dm for rdptr)
						#foreach_in_collection startpoint_cell [get_cells -of_objects [get_pins $startpoint_dff]] {
						#	lappend value_deliver_dm_list [get_object_name $startpoint_cell]
						#}
					}
				}

		}

		#special check list format
		#wdata and a2b sync cell skew check
		set value_deliver_sc [format "${value_deliver_sc}#SC_formula: SC_G1 - SC_G2 < [expr  ${capture_clk_period}*1.8]\n"]
		set value_deliver_sc [format "${value_deliver_sc}launch_clock   \[get_clocks $launch_clk_name\]\n"]
		set value_deliver_sc [format "${value_deliver_sc}capture_clock  \[get_clocks $capture_clk_name\]\n"]
		set value_deliver_sc [format "${value_deliver_sc}#SC_G1\n"]
		set value_deliver_sc [format "${value_deliver_sc}$value_deliver_sc_data"]
		set value_deliver_sc [format "${value_deliver_sc}#SC_G2\n"]
		set value_deliver_sc [format "${value_deliver_sc}$value_deliver_sc_a2b"]
		set value_deliver_sc [format "${value_deliver_sc}#SC_G2_END\n"]

		#remove duplicate cells
		foreach unique_dm  [lsort -unique $value_deliver_dm_list] {
			set value_deliver_dm [format "${value_deliver_dm}$unique_dm\n"]
		}
    }

    puts $file_handler $value_deliver_cons
    close $file_handler
	puts $file_handler_sc $value_deliver_sc
    close $file_handler_sc
	puts $file_handler_dm $value_deliver_dm
	close $file_handler_dm
    lappend ::check_error_list UID-95
}

proc tongchips_set_value_deliver_1cycle_max_delay {{out_file rslt/set_value_deliver_1cycle_max_delay.tcl} {file_mode w} {out_file_sc rslt/set_value_deliver_1cycle_special_check_list.tcl} {file_mode_sc w} {out_file_dm rslt/set_value_deliver_1cycle_dont_merge_list.tcl} {file_mode_dm w}} {
    set_app_var ::check_error_list [lremove "$::check_error_list" UID-95]

    if {$out_file == "stdout"} {
        set file_handler stdout
    } else {
        if {$file_mode == "w" } {
            puts "tongchips_set_value_deliver_1cycle_max_delay overwrite to $out_file.prev"
            if {[file exists $out_file]==1} {
                file rename -force $out_file  $out_file.prev
            }
        } elseif {$file_mode == "a"} {
            puts "tongchips_set_value_deliver_1cycle_max_delay append to $out_file.prev"
        } else {
            puts "Error:unknown file_mode: $file_mode"
        }
        set file_handler [open $out_file $file_mode]
    }

    if {$out_file_sc == "stdout_sc"} {
        set file_handler_sc stdout_sc
    } else {
        if {$file_mode_sc == "w" } {
            puts "tongchips_set_value_deliver_1cycle_max_delay overwrite to $out_file_sc.prev"
            if {[file exists $out_file_sc]==1} {
                file rename -force $out_file_sc  $out_file_sc.prev
            }
        } elseif {$file_mode_sc == "a"} {
            puts "tongchips_set_value_deliver_1cycle_max_delay append to $out_file_sc.prev"
        } else {
            puts "Error:unknown file_mode_sc: $file_mode_sc"
        }
        set file_handler_sc [open $out_file_sc $file_mode_sc]
    }

    if {$out_file_dm == "stdout_dm"} {
        set file_handler_dm stdout_dm
    } else {
        if {$file_mode_dm == "w" } {
            puts "tongchips_set_value_deliver_1cycle_max_delay overwrite to $out_file_dm.prev"
            if {[file exists $out_file_dm]==1} {
                file rename -force $out_file_dm  $out_file_dm.prev
            }
        } elseif {$file_mode_dm == "a"} {
            puts "tongchips_set_value_deliver_1cycle_max_delay append to $out_file_dm.prev"
        } else {
            puts "Error:unknown file_mode_dm: $file_mode_dm"
        }
        set file_handler_dm [open $out_file_dm $file_mode_dm]
    }

    puts $file_handler "################ value_deliver_1cycle set_max_delay ################"
    puts $file_handler_sc "#LOG:################ value_deliver_1cycle special check list ################"
    puts $file_handler_dm "################ value_deliver_1cycle dont merge list ################"

    set value_deliver_1cycle_cons ""
	set xxx_value_deliver_1cycle_offset 0
	set value_deliver_1cycle_sc   ""
	set value_deliver_1cycle_dm   ""
    foreach_in_collection value_deliver_1cycle_sdc_wrp_cell [get_cells -quiet -hier xxx_value_deliver_1cycle_sdc_wrp] {
		#used for timing relax
		set xxx_value_deliver_1cycle_offset [expr $xxx_value_deliver_1cycle_offset + 1 ]
		set xxx_value_deliver_1cycle_offset_str xxx_value_deliver_1cycle_offset_$xxx_value_deliver_1cycle_offset
		set value_deliver_1cycle_cons [format "${value_deliver_1cycle_cons}#value_deliver_1cycle $xxx_value_deliver_1cycle_offset\n"]
		set value_deliver_1cycle_cons [format "${value_deliver_1cycle_cons}set $xxx_value_deliver_1cycle_offset_str 0\n"]

		# special check list for each value_deliver_1cycle
    	set value_deliver_1cycle_sc_data   ""
    	set value_deliver_1cycle_sc_a2b   ""
    	set value_deliver_1cycle_sc_b2a   ""
		set launch_clk_list  {}
		set capture_clk_list {}
		set value_deliver_1cycle_dm_list   {}

		set value_deliver_1cycle_sdc_wrp_name [get_object_name $value_deliver_1cycle_sdc_wrp_cell]


		foreach_in_collection value_deliver_1cycle_a2b_sync_cell [get_cells -hier dt_x_tongchips_manual_dt_cell_syncdff_rst -filter "full_name =~ ${value_deliver_1cycle_sdc_wrp_name}*a2b*"] {
    	        set value_deliver_1cycle_a2b_sync_cell_name [get_object_name $value_deliver_1cycle_a2b_sync_cell]
    	        set value_deliver_1cycle_b2a_sync_cell_name [string map {a2b b2a} $value_deliver_1cycle_a2b_sync_cell_name]
    	        set value_deliver_1cycle_b2a_sync_cell_name [string map {pulse_deliver_1bit_state_b pulse_deliver_1bit_state_a} $value_deliver_1cycle_b2a_sync_cell_name]
     	        #set value_deliver_1cycle_sdc_wrp_name [regexp -inline {.*xxx_value_deliver_1cycle_sdc_wrp} $value_deliver_1cycle_a2b_sync_cell]
    	        set value_deliver_1cycle_data_buf $value_deliver_1cycle_sdc_wrp_name/value_deliver_a/*xxx_value_deliver_buf/*tongchips_buf/so_x_tongchips_manual_so_cell_buf

    	        ##get launch clock
    	        set launch_clk_period 1000000000
    	        set launch_clk_name "none"
    	        foreach_in_collection launch_clk_collection [get_clocks [get_attribute  [get_pins ${value_deliver_1cycle_b2a_sync_cell_name}/CK] clocks]] {
					lappend launch_clk_list [get_object_name $launch_clk_collection]
    	            set launch_clk_period_collection [get_attribute $launch_clk_collection period]
    	            if { $launch_clk_period_collection < $launch_clk_period } {
    	                set launch_clk_period $launch_clk_period_collection
    	                set launch_clk_name [get_object_name $launch_clk_collection]
    	            }
    	            
    	        }
    	        ##get capture clock
    	        set capture_clk_period 1000000000
    	        set capture_clk_name "none"
    	        foreach_in_collection capture_clk_collection [get_clocks [get_attribute  [get_pins ${value_deliver_1cycle_a2b_sync_cell_name}/CK] clocks]] {
					lappend capture_clk_list [get_object_name $capture_clk_collection]
    	            set capture_clk_period_collection [get_attribute $capture_clk_collection period]
    	            if { $capture_clk_period_collection < $capture_clk_period } {
    	                set capture_clk_period $capture_clk_period_collection
    	                set capture_clk_name [get_object_name $capture_clk_collection]
    	            }
    	        }

    	        #set data max delay
				set delete_str_1_1 "value_in_ff_reg"
				set delete_str_1_2 "value_out_reg"
				foreach_in_collection wdata_paths [get_timing_paths -from [get_clocks $launch_clk_name] -through [get_pins ${value_deliver_1cycle_data_buf}/Y] -to [get_clocks $capture_clk_name] -max_paths 1000000 -nworst 1000000 -start_end_pair -slack_lesser_than 100] {
					set startpoint_dff [get_object_name [get_attribute $wdata_paths startpoint]]
					set endpoint_dff [get_object_name [get_attribute $wdata_paths endpoint]]

					if { [string first $delete_str_1_1 $startpoint_dff] != -1 } {
						if { [string first $delete_str_1_2 $endpoint_dff] != -1 } {
							#set data max delay
							set value_deliver_1cycle_cons [format "${value_deliver_1cycle_cons}set_max_delay \[expr \$$xxx_value_deliver_1cycle_offset_str + $capture_clk_period*2\] -from \[get_pins $startpoint_dff\] -to \[get_pins $endpoint_dff\] -ignore_clock_latency\n"]
							set value_deliver_1cycle_cons [format "${value_deliver_1cycle_cons}set_min_delay \$$xxx_value_deliver_1cycle_offset_str -from \[get_pins $startpoint_dff\] -to \[get_pins $endpoint_dff\] -ignore_clock_latency\n"]
							
							#set special check list for wdata
							set value_deliver_1cycle_sc_data [format "${value_deliver_1cycle_sc_data}-from \[get_pins $startpoint_dff\] "] 
							set value_deliver_1cycle_sc_data [format "${value_deliver_1cycle_sc_data}-to \[get_pins $endpoint_dff\]\n"]
							
							#set dont merge list for wdata
							foreach_in_collection startpoint_cell [get_cells -of_objects [get_pins $startpoint_dff]] {
								lappend value_deliver_1cycle_dm_list [get_object_name $startpoint_cell]
							}
							foreach_in_collection endpoint_cell [get_cells -of_objects [get_pins $endpoint_dff]] {
								lappend value_deliver_1cycle_dm_list [get_object_name $endpoint_cell]
							}
						}
					}
				} 

    	        #set a2b sync cell max delay
				set wrptr_unique 0				
				foreach_in_collection wrptr_paths [get_timing_paths -from [get_clocks $launch_clk_name] -to [get_pins ${value_deliver_1cycle_a2b_sync_cell_name}/D]  -max_paths 1 -nworst 1 -start_end_pair -slack_lesser_than 100] {
					set wrptr_unique [expr $wrptr_unique + 1]
					if { $wrptr_unique == 1} {
						set startpoint_dff [get_object_name [get_attribute $wrptr_paths startpoint]]
						set endpoint_dff [get_object_name [get_attribute $wrptr_paths endpoint]]

						#set a2b sync cell max delay
						set value_deliver_1cycle_cons [format "${value_deliver_1cycle_cons}set_max_delay \[expr \$$xxx_value_deliver_1cycle_offset_str + $capture_clk_period*2\] -from \[get_pins $startpoint_dff\] -to \[get_pins $endpoint_dff\] -ignore_clock_latency\n"]
						set value_deliver_1cycle_cons [format "${value_deliver_1cycle_cons}set_min_delay \$$xxx_value_deliver_1cycle_offset_str -from \[get_pins $startpoint_dff\] -to \[get_pins $endpoint_dff\] -ignore_clock_latency\n"]
  
						#set special check list for wrptr
						set value_deliver_1cycle_sc_a2b [format "${value_deliver_1cycle_sc_a2b}-from \[get_pins $startpoint_dff\] "] 
						set value_deliver_1cycle_sc_a2b [format "${value_deliver_1cycle_sc_a2b}-to \[get_pins $endpoint_dff\]\n"]
						#set dont merge list for wrptr
						foreach_in_collection startpoint_cell [get_cells -of_objects [get_pins $startpoint_dff]] {
							lappend value_deliver_1cycle_dm_list [get_object_name $startpoint_cell]
						}
					}
				}

    	        #set b2a sync cell max delay
				set rdptr_unique 0				
				foreach_in_collection rdptr_paths [get_timing_paths -from [get_clocks $capture_clk_name] -to [get_pins ${value_deliver_1cycle_b2a_sync_cell_name}/D]  -max_paths 1 -nworst 1 -start_end_pair -slack_lesser_than 100] {
					set rdptr_unique [expr $rdptr_unique + 1]
					if { $rdptr_unique == 1} {
						set startpoint_dff [get_object_name [get_attribute $rdptr_paths startpoint]]
						set endpoint_dff [get_object_name [get_attribute $rdptr_paths endpoint]]

						#set b2a sync cell max delay
						set value_deliver_1cycle_cons [format "${value_deliver_1cycle_cons}set_max_delay \[expr \$$xxx_value_deliver_1cycle_offset_str + $launch_clk_period*2\] -from \[get_pins $startpoint_dff\] -to \[get_pins $endpoint_dff\] -ignore_clock_latency\n"]
						set value_deliver_1cycle_cons [format "${value_deliver_1cycle_cons}set_min_delay \$$xxx_value_deliver_1cycle_offset_str -from \[get_pins $startpoint_dff\] -to \[get_pins $endpoint_dff\] -ignore_clock_latency\n"]

						#set special check list for rdptr(no sc for rdptr)
						#set value_deliver_1cycle_sc_b2a [format "${value_deliver_1cycle_sc_b2a}-from \[get_pins $startpoint_dff\]\n"] 
						#set value_deliver_1cycle_sc_b2a [format "${value_deliver_1cycle_sc_b2a}-to \[get_pins $endpoint_dff\]\n"]
						#set dont merge list for rdptr(no sc for rdptr)
						#foreach_in_collection startpoint_cell [get_cells -of_objects [get_pins $startpoint_dff]] {
						#	lappend value_deliver_1cycle_dm_list [get_object_name $startpoint_cell]
						#}
					}
				}

		}

		#special check list format
		#wdata and a2b sync cell skew check
		set value_deliver_1cycle_sc [format "${value_deliver_1cycle_sc}#SC_formula: SC_G1 - SC_G2 < [expr  ${capture_clk_period}*1.8]\n"]
		set value_deliver_1cycle_sc [format "${value_deliver_1cycle_sc}launch_clock   \[get_clocks $launch_clk_name\]\n"]
		set value_deliver_1cycle_sc [format "${value_deliver_1cycle_sc}capture_clock  \[get_clocks $capture_clk_name\]\n"]
		set value_deliver_1cycle_sc [format "${value_deliver_1cycle_sc}#SC_G1\n"]
		set value_deliver_1cycle_sc [format "${value_deliver_1cycle_sc}$value_deliver_1cycle_sc_data"]
		set value_deliver_1cycle_sc [format "${value_deliver_1cycle_sc}#SC_G2\n"]
		set value_deliver_1cycle_sc [format "${value_deliver_1cycle_sc}$value_deliver_1cycle_sc_a2b"]
		set value_deliver_1cycle_sc [format "${value_deliver_1cycle_sc}#SC_G2_END\n"]

		#remove duplicate cells
		foreach unique_dm  [lsort -unique $value_deliver_1cycle_dm_list] {
			set value_deliver_1cycle_dm [format "${value_deliver_1cycle_dm}$unique_dm\n"]
		}
    }

    puts $file_handler $value_deliver_1cycle_cons
    close $file_handler
	puts $file_handler_sc $value_deliver_1cycle_sc
    close $file_handler_sc
	puts $file_handler_dm $value_deliver_1cycle_dm
	close $file_handler_dm
    lappend ::check_error_list UID-95
}

proc ude_dc_set_pin_name {} {
    #TSMC Style
    set_pin_name_synonym CP clocked_on
    set_pin_name_synonym CPN clocked_on
    set_pin_name_synonym E enable

    #ARM Style
    set_pin_name_synonym CK clocked_on
    set_pin_name_synonym CKN clocked_on
    set_pin_name_synonym G enable

    set_pin_name_synonym CDN clear
    set_pin_name_synonym SDN preset

    set_pin_name_synonym D next_state

    report_pin_name_synonym
}

proc cust_log { level msg } {
    set date [cust_clock format [cust_clock seconds] -format "%m-%d %H:%M:%S"]
    # CMD, INFO, WARN, ERROR, FATAL
    puts [format "%%%-5s \[%s\]: %s" [string toupper $level] $date $msg]
}

proc cust_info { msg } {
    cust_log info $msg
}

proc cust_warn { msg } {
    cust_log warn $msg
}

proc cust_error { msg } {
    cust_log error $msg
}

proc cust_split_port_bus_str {line} {
    if { [regexp {(input|output|inout)\s+\[\s*(\d+)\s*:\s*(\d+)\s*\]\s+(\S.*);\s*} $line match dir msb lsb port] } {
        set bus 1
        set x "bus $dir $msb $lsb $port"
    } elseif { [regexp {(input|output|inout)\s+(\S.*);\s*} $line match dir port ] } {
        set bus 0
        set msb 0
        set lsb 0
    } else {
        set bus "na"
        set dir "na"
        set msb "na"
        set lsb "na"
        set port "na"
    }

    set x [list $port $dir $bus $msb $lsb ]

    return $x

}

proc cust_gen_stub_lib {vlog out_lib design} {

    if { ![file exist $vlog] } {
        puts "$vlog doesn't exist"
    }

    if { [regexp {\.v\.gz$} $vlog] } {
        set zipped 1
    } elseif {[regexp {\.v$} $vlog] } {
        set zipped 0
    } else {
        puts "only support .v | .v.gz " 
    }

    set ifile [open $vlog r]

    if { $zipped } {
        puts "unzip $vlog"
        zlib push gunzip $ifile
    }

    set line1 ""
    set idx 1
    set flg 0
    while { [gets $ifile line] != -1 } {
        if { [regexp // $line] } {continue }
        set line1 "$line1 $line"
        if { [regexp endmodule $line1] } {
            set flg 0
        }
        if { [regexp {module\s+(\S+)\s*\(}  $line1 match module_name]} {
            if { $module_name == $design } { set flg 1 }
        }
        if { [regexp {;} $line1] } {  
            #puts $line1
            if { $flg } {
                set newline($idx) "$line1"
                incr idx
                #puts "#########            $line1"
            }
            set line1 ""
        } 

    }

    close $ifile


    #puts "xxx"




    set xdict [dict create]

    set idx 0

    foreach {xx yy} [array get newline] {
        #puts "$xx $yy"
        lassign [cust_split_port_bus_str $yy] port dir bus msb lsb
    
        if { $bus == "na" } {continue}
        #puts "$bus $dir $port $msb $lsb"
        set nport [split [string map {" " ""} $port] ,]
        #puts $nport
    
        foreach eport $nport {
            dict set xdict $eport bus $bus
            dict set xdict $eport dir $dir
            dict set xdict $eport msb $msb
            dict set xdict $eport lsb $lsb
            dict set xdict $eport wid [expr $msb - $lsb + 1]
            dict set xdict $eport idx $idx
            incr idx
        }
    
    }
    
    
    set head_str "\n"
    set head_str "${head_str}library( \"${design}.abstract\") \{\n"
    set head_str "${head_str}  date : \"[exec date]\" ;\n"
    set head_str "${head_str}  voltage_unit : \"1V\" ;\n"
    set head_str "${head_str}  current_unit : \"1mA\" ;\n"
    set head_str "${head_str}  time_unit : \"1ns\" ;\n"
    set head_str "${head_str}  capacitive_load_unit (1.000000, pf);\n"
    set head_str "${head_str}  pulling_resistance_unit : \"1kohm\";\n"
    set head_str "${head_str}  slew_derate_from_library : 0.7500 ;\n"
    set head_str "${head_str}  slew_lower_threshold_pct_rise : 20.0000 ;\n"
    set head_str "${head_str}  slew_lower_threshold_pct_fall : 20.0000 ;\n"
    set head_str "${head_str}  slew_upper_threshold_pct_rise : 80.0000 ;\n"
    set head_str "${head_str}  slew_upper_threshold_pct_fall : 80.0000 ;\n"
    set head_str "${head_str}  input_threshold_pct_rise : 50.0000 ;\n"
    set head_str "${head_str}  input_threshold_pct_fall : 50.0000 ;\n"
    set head_str "${head_str}  output_threshold_pct_rise : 50.0000 ;\n"
    set head_str "${head_str}  output_threshold_pct_fall : 50.0000 ;\n"

    set bus_str "\n"


    foreach eport [dict key $xdict] {
        set bus [dict get $xdict $eport bus]
        set idx [dict get $xdict $eport idx]
        set dir [dict get $xdict $eport dir]
        set msb [dict get $xdict $eport msb]
        set lsb [dict get $xdict $eport lsb]
        set wid [dict get $xdict $eport wid]
        if { $bus } {
            set bus_str "${bus_str}type ( BUS${wid}_type${idx} ) \{\n"
            set bus_str "${bus_str}    base_type : array ;\n"
            set bus_str "${bus_str}    data_type : bit ;\n"
            set bus_str "${bus_str}    bit_width : $wid ;\n"
            set bus_str "${bus_str}    bit_from : $msb ;\n"
            set bus_str "${bus_str}    bit_to : $lsb ;\n"
            set bus_str "${bus_str}    downto : true ;\n"
            set bus_str "${bus_str}\}\n"
        }
    }


    set cell_str "\n"
    set cell_str "${cell_str}cell ( ${design} ) \{\n"
    set cell_str "${cell_str}    dont_use : true ; \n"
    set cell_str "${cell_str}    dont_touch : true ; \n"
    set cell_str "${cell_str}    is_macro_cell : true; \n"
    set cell_str "${cell_str} \n"



    

    set pin_str "\n"

    foreach eport [dict key $xdict] {
        set bus [dict get $xdict $eport bus]
        set idx [dict get $xdict $eport idx]
        set dir [dict get $xdict $eport dir]
        set msb [dict get $xdict $eport msb]
        set lsb [dict get $xdict $eport lsb]
        set wid [dict get $xdict $eport wid]
        if { $bus } {
            set pin_str "${pin_str}bus( ${eport} ) \{\n"
            set pin_str "${pin_str}    bus_type : BUS${wid}_type${idx};\n"
            set pin_str "${pin_str}    direction : $dir ;\n"
            set pin_str "${pin_str}\n"
            for { set i $lsb } { $i <= $msb } { incr i } {
                set pin_str "${pin_str}pin ( \"${eport}\[$i\]\" ) \{\n"
                set pin_str "${pin_str}    direction : $dir ;\n"
                set pin_str "${pin_str}    max_transition : 0.194667 ;\n"
                set pin_str "${pin_str}    capacitance : 0.056278 ;\n"
                set pin_str "${pin_str}\} /* end of pin ${eport}\[$i\] */\n"
                set pin_str "${pin_str}\n"
            }
            set pin_str "${pin_str}\} /* end of bus ${eport} */\n"
            set pin_str "${pin_str}\n\n"
        } else {
            if { 1 } {
                set pin_str "${pin_str}pin ( \"${eport}\" ) \{\n"
                set pin_str "${pin_str}    direction : $dir ;\n"
                set pin_str "${pin_str}    max_transition : 0.194667 ;\n"
                set pin_str "${pin_str}    capacitance : 0.056278 ;\n"
                set pin_str "${pin_str}\} /* end of pin ${eport} */\n"
                set pin_str "${pin_str}\n"
            }
        }
    }


    set end_str "\n\} /* end of cell */\n\} /* end of library */\n"
    #puts "$head_str $bus_str $cell_str ${pin_str} ${end_str}"
    
    set ofile [open $out_lib w]
    puts $ofile "$head_str $bus_str $cell_str ${pin_str} ${end_str}"
    close $ofile
}

proc gen_stub_db {vlog out_lib design out_db} {
    #read_verilog $stub_vlog
    #analyze -format sverilog {$stub_vlog}
    write -format verilog -output $vlog
    cust_gen_stub_lib $vlog $out_lib $design
    if {[catch {exec which lc_shell} lc_path]} {
        cust_error "can't find lc_shell path, skip gen .db"
    } else {
        #set env(SYNOPSYS_LC_ROOT) [regsub {/bin/lc_shell} $lc_path {}]
        set f [open lib2db.stub.tcl w]
        puts $f "read_lib ${out_lib}"
        puts $f "current_lib $design"
        puts $f "write_lib \[get_attribute \[get_libs *\] name\] -output ${out_db}"
        puts $f "exit"
        close $f
        exec lc_shell -f lib2db.stub.tcl
        #exec rm lc_shell_command.log lib2db.stub.tcl 
    }
}


#----------------------------------------------------------------------------------------
proc cust_dff_summary { ofile } {




    #set all_dff1 [filter_collection [all_registers ] "!is_memory_cell"]
    #set all_dff [get_cells -quiet -of [get_pins -of $all_dff1 -filter "is_async_pin"]]
    set all_dff [filter_collection [all_registers -edge_triggered ] "!is_memory_cell"]
    
    if { [sizeof $all_dff] > 0 } {

        puts "1"
        set rst_set_pins [get_pins -quiet -of $all_dff  -filter "(is_clear_pin || is_preset_pin)"]
        puts "2"
        set all_rst_set_dff [get_cells -quiet -of $rst_set_pins]
        puts "3"
        # check the dff without reset/set
        set all_no_rst_dff [remove_from_collection $all_dff $all_rst_set_dff]
        puts "4"


        set all_rst_dff [get_cells -quiet -of [get_pins -quiet -of $all_rst_set_dff  -filter "is_clear_pin" ]]
        puts "5"
        set all_set_dff [get_cells -quiet -of [get_pins -quiet -of $all_rst_set_dff  -filter "is_preset_pin"]]
        puts "6"

        set all_both_rst_set_dff [get_cells -quiet -of [get_pins -quiet -of $all_rst_dff -filter "is_preset_pin"]]
        puts "7"

        set all_rst_only_dff [remove_from_collection $all_rst_dff $all_both_rst_set_dff]
        puts "8"
        set all_set_only_dff [remove_from_collection $all_set_dff $all_both_rst_set_dff]
        puts "9"


        # check fall_edge_triggered_dff
        set fall_edge_triggerde_clk_pins [get_pins -quiet -of $all_dff -filter "is_fall_edge_triggered_clock_pin"]
        set fall_edge_triggered_dff [get_cells -quiet -of $fall_edge_triggerde_clk_pins]
        puts "A"

    } else {
        set all_no_rst_dff ""
        set all_rst_only_dff ""
        set all_set_only_dff ""
        set all_both_rst_set_dff ""
        set fall_edge_triggered_dff ""
    }





    set fl1 [open $ofile w]

    puts $fl1 "#### all_no_rst_dff ([sizeof $all_no_rst_dff])"
    foreach_in_collection ele $all_no_rst_dff {
        puts $fl1 [get_object_name $ele]
    }
    puts $fl1 "\n\n"

    puts $fl1 "#### all_both_rst_set_dff ([sizeof $all_both_rst_set_dff])"
    foreach_in_collection ele $all_both_rst_set_dff {
        puts $fl1 [get_object_name $ele]
    }
    puts $fl1 "\n\n"

    puts $fl1 "####all_rst_only_dff  ([sizeof $all_rst_only_dff])"
    foreach_in_collection ele $all_rst_only_dff {
        puts $fl1 [get_object_name $ele]
    }
    puts $fl1 "\n\n"

    puts $fl1 "####all_set_only_dff  ([sizeof $all_set_only_dff])"
    foreach_in_collection ele $all_set_only_dff {
        puts $fl1 [get_object_name $ele]
    }
    puts $fl1 "\n\n"


    puts $fl1 "#### fall_edge_triggered_dff ([sizeof $fall_edge_triggered_dff])"
    foreach_in_collection ele $fall_edge_triggered_dff {
        puts $fl1 [get_object_name $ele]
    }
    puts $fl1 "\n\n"

    close $fl1

}
