proc ude_exit {} {
    exit 1
}

proc ude_check_status {status} {
    if {$status != 1} {
        ude_exit
    }
}


proc ude_read_ref {} {
    set_app_var search_path $::REF_SEARCH_PATH

    if {$::REF_MACRO != {}} {
        set macros [list -define $::REF_MACRO]
    } else {
        set macros ""
    }
    puts "ref macros: $macros"

    if {$::REF_PARAMETER != {} } {
        set param_value [join $::REF_PARAMETER ","]
        set parameters [list -parameter $param_value]
    } else {
        set parameters ""
    }

    if {$::REF_TYPE == "rtl" } {
        ude_check_status [eval read_sverilog -r  $macros [list $::REF_RTL]]
        ude_check_status [eval set_top r:/WORK/$::REF_MODULE $parameters]
    } elseif {$::REF_TYPE == "hrtl"} {
        ude_check_status [eval read_sverilog -r  $macros [list $::REF_HRTL] ]
        if {$::FM_USE_VG != {}} {
            if {$::REF_HSYNVG != {} } {
                ude_check_status [eval read_sverilog [list $::REF_HSYNVG] ]
            }
        } else {
            if {$::REF_HSYNDDC != {} } {
                ude_check_status [read_ddc -r "$::REF_HSYNDDC"]
            }
        }
        ude_check_status [eval set_top r:/WORK/$::REF_MODULE $parameters]
    } elseif {$::REF_TYPE == "synnl"} {
        if {$::FM_USE_VG != {} } {
            ude_check_status [read_sverilog -r "$::REF_SYNVG"]
        } else {
            ude_check_status [read_ddc -r "$::REF_SYNDDC"]
        }
        ude_check_status [set_top r:/WORK/$::REF_MODULE]
    } elseif {$::REF_TYPE == "prnl"} {
        ude_check_status [read_sverilog -r "$::REF_PRVG"]
        ude_check_status [set_top r:/WORK/$::REF_DESIGN]
    } else {
        puts "Error:Unsupported Ref read type: $::REF_TYPE"
        exit 1
    }
}

proc ude_setup_ref {} {
    foreach p [find_ports r:/WORK/$::REF_DESIGN/scan*] {
        set_constant $p 0 -type port
    }
}

proc ude_read_imp {} {
    set_app_var search_path $::IMP_SEARCH_PATH

    if {$::IMP_MACRO != {}} {
        set macros [list -define $::IMP_MACRO]
    } else {
        set macros ""
    }
    puts "imp macros: $macros"
    
    if {$::IMP_PARAMETER != {} } {
        set param_value [join $::IMP_PARAMETER ","]
        set parameters [list -parameter $param_value]
    } else {
        set parameters  ""
    }

    if {$::IMP_TYPE == "rtl" } {
        ude_check_status [eval read_sverilog -i  $macros [list $::IMP_RTL]]
        ude_check_status [eval set_top i:/WORK/$::IMP_MODULE $parameters]
    } elseif {$::IMP_TYPE == "hrtl"} {
        ude_check_status [eval read_sverilog -i  $macros [list $::IMP_HRTL] ]
        if {$::FM_USE_VG != {}} {
            if {$::IMP_HSYNVG != {} } {
                ude_check_status [eval read_sverilog [list $::IMP_HSYNVG] ]
            }
        } else {
            if {$::IMP_HSYNDDC != {} } {
                ude_check_status [read_ddc -i "$::IMP_HSYNDDC"]
            }
        }
        ude_check_status [eval set_top i:/WORK/$::IMP_MODULE $parameters]
    } elseif {$::IMP_TYPE == "synnl"} {
        if {$::FM_USE_VG != {} } {
            ude_check_status [read_sverilog -i "$::IMP_SYNVG"]
        } else {
            ude_check_status [read_ddc -i "$::IMP_SYNDDC"]
        }
        ude_check_status [eval set_top i:/WORK/$::IMP_DESIGN]
    } elseif {$::IMP_TYPE == "prnl"} {
        ude_check_status [read_sverilog -i "$::IMP_PRVG"]
        ude_check_status [set_top i:/WORK/$::IMP_DESIGN]
    } else {
        puts "Error:Unsupported Imp read type: $::IMP_TYPE"
        exit 1
    }
}


proc ude_setup_imp {} {
    foreach p [find_ports i:/WORK/$::IMP_DESIGN/scan*] {
        set_constant $p 0 -type port
    }
}


proc ude_post_setup_report {} {
    report_black_box > rpt/report_black_box.rpt
    report_setup_status > rpt/report_setup_status.rpt
    # save_session -replace  rslt/$::IMP_DESIGN.setup
}

proc ude_post_match_report {} {
    # save_session -replace  rslt/$::IMP_DESIGN.match
    report_unmatched_points > rpt/report_unmatched_points.rpt
    report_dont_match_points > rpt/report_dont_match_points.rpt
    report_dont_verify_points > rpt/report_dont_verify_points.rpt
    report_constants > rpt/report_constants.rpt
}

proc ude_post_verify_report {status} {
    printvar verification_set_undriven_signals

    if { !$status }  {  
        if {$::DEBUG_FV_ON_FAILURE != {} } {
            start_gui
        } else {
            save_session -replace rslt/$::IMP_DESIGN.fail
            report_failing_points > rpt/report_failing_points.rpt
            report_aborted > rpt/report_aborted_points.rpt
            analyze_points -all > rpt/analyze_points.rpt
            ude_exit
        }
    } else {
        exec touch rslt/compare_pass
        save_session -replace rslt/$::IMP_DESIGN.pass
    }

}

proc ude_init_fm {} {
    set_app_var sh_new_variable_message           "false"         ; # default = "true"
    set_app_var hdlin_auto_top                    "false"         ; # default = "false"
    set_app_var hdlin_unresolved_modules          "black_box"     ; # default = "error"
    set_app_var verification_failing_point_limit  300000          ; # default = 20
    # set verification_auto_loop_break "false"
    #set verification_verify_unread_compare_points  "true" ; # default = "false"
    #set verification_blackbox_match_mode  "Identity"      ; # default = "Any"
    #set verification_assume_reg_init "None" ; # default = "Auto"

    set hdlin_ignore_dc_script true

    # Unread pins can be ignored since unread pin cannot impact on the downstream logic cone. 
    set verification_verify_unread_tech_cell_pins false

    # Aviod very large setup value
    set timing_ideal_clock_use_zero_slew_for_constraint_arcs true


    set_app_var hdlin_while_loop_iterations 10240
    set_app_var hdlin_unresolved_modules "error"


    # control lenth of names
    set_app_var template_naming_style "%s__%p"
    set_app_var template_parameter_style "%s_%d"

    #source -echo -verbose ./rm_setup/dc_setup.tcl

    #################################################################################
    # Formality Verification Script for
    # Design Compiler Reference Methodology Script for Top-Down Flow
    # Script: fm.tcl
    # Version: J-2014.09-SP2 (January 12, 2015)
    # Copyright (C) 2007-2015 Synopsys, Inc. All rights reserved.
    #################################################################################

    #################################################################################
    # Synopsys Auto Setup Mode
    #################################################################################

    set_host_options -max_cores 8
    set_app_var synopsys_auto_setup true

    # Note: The Synopsys Auto Setup mode is less conservative than the Formality default 
    # mode, and is more likely to result in a successful verification out-of-the-box.
    #
    # Using the Setting this variable will change the default values of the variables 
    # listed here below. You may change any of these variables back to their default 
    # settings to be more conservative. Uncomment the appropriate lines below to revert 
    # back to their default settings:

    # set_app_var hdlin_ignore_parallel_case true
    # set_app_var hdlin_ignore_full_case true
    # set_app_var verification_verify_directly_undriven_output true
    # set_app_var hdlin_ignore_embedded_configuration false
    # set_app_var svf_ignore_unqualified_fsm_information true
    # set_app_var signature_analysis_allow_subset_match true

    # Other variables with changed default values are described in the next few sections.

    #################################################################################
    # Setup for handling undriven signals in the design
    #################################################################################

    # The Synopsys Auto Setup mode sets undriven signals in the reference design to
    # "0" or "BINARY" (as done by DC), and the undriven signals in the impl design are
    # forced to "BINARY".  This is done with the following setting:

    # set_app_var verification_set_undriven_signals synthesis
    set_app_var verification_set_undriven_signals BINARY


    #################################################################################
    # Setup for simulation/synthesis mismatch messaging
    #################################################################################

    # The Synopsys Auto Setup mode will produce warning messages, not error messages,
    # when Formality encounters potential differences between simulation and synthesis.
    # Uncomment the next line to revert back to the more conservative default setting:

    # remove_mismatch_message_filter -all

    #################################################################################
    # Setup for Clock-gating
    #################################################################################

    # The Synopsys Auto Setup mode, along with the SVF file, will appropriately set 
    # the clock-gating variable. Otherwise, the user will need to notify Formality 
    # of clock-gating by uncommenting the next line:

    # set_app_var verification_clock_gate_hold_mode any

    #################################################################################
    # Setup for instantiated DesignWare or function-inferred DesignWare components
    #################################################################################

    # The Synopsys Auto Setup mode, along with the SVF file, will automatically set 
    # the hdlin_dwroot variable to the top-level of the Design Compiler tree used for 
    # synthesis.  Otherwise, the user will need to set this variable if the design 
    # contains instantiated DW or function-inferred DW.

    # set_app_var hdlin_dwroot "" ;# Enter the pathname to the top-level of the DC tree

    #################################################################################
    # Setup for handling missing design modules
    #################################################################################

    # If the design has missing blocks or missing components in both the reference and 
    # implementation designs, uncomment the following variable so that Formality can 
    # complete linking each design:

    # set_app_var hdlin_unresolved_modules black_box


    if {$::REF_FM_TIMEOUT_LIMIT == {} } {
        set ::REF_FM_TIMEOUT_LIMIT 24
    }
    if {$::IMP_FM_TIMEOUT_LIMIT == {} } {
        set ::IMP_FM_TIMEOUT_LIMIT 24
    }

    if {$::REF_FM_TIMEOUT_LIMIT > $::IMP_FM_TIMEOUT_LIMIT} {
        set_app_var verification_timeout_limit $::REF_FM_TIMEOUT_LIMIT
    } else {
        set_app_var verification_timeout_limit $::IMP_FM_TIMEOUT_LIMIT
    }

    # Setup Formality for reading design
    define_design_lib -r -path work work

    # They have been initialized by makefile 
    read_db "$::target_library $::link_library $::symbol_library"

    if {$::SVF_LIST != {}} {
        if {$::IMP_TYPE == "synnl"} {
            set_svf "$::SVF_LIST"
        }
    } else {
        set verification_inversion_push true
    }

    set_app_var hdlin_interface_only "$::BLACK_BOX tsmc_ram_*"
}
