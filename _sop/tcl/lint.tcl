new_project $DESIGN -force

set_option enableSV true
set_option dw yes
set_option mthresh 65536
set_option sgsyn_loop_limit 65536
set_option report_ip_waiver yes
set_option define_cell_sim_depth 12
set_option enableSV09 yes
set_option overloadrules STARC05-1.3.1.3+severity=Error
set_option ignorerules WRN_69

set_option language_mode mixed
set_option allow_module_override yes
set_option designread_disable_flatten no
set_option enable_gateslib_autocompile yes 

set_option hdlin_translate_off_skip_text yes
set_parameter handle_equivalent_drivers yes


if {$INC_DIR != {} } {
  set_option incdir $INC_DIR
}

if {$MACRO != {} } {
  set_option define $MACRO
}

foreach gateslib $SG_GATESLIB_LIST {
   read_file -type gateslib $gateslib
}

# if {[llength $SGLIB_LIST] != 0 } {
#   foreach sglib $SGLIB_LIST {
#     if {[file exist $sglib]} {
#       read_file -type sglib $sglib
#     } else {
#       puts "Error: the required SGLIB $sglib is not found"
#       exit 1
#     }
#   }
# }

read_file -type verilog $RTL_LIST

#compile_design -top $DESIGN

if { $SUB_LINT_MODULE != {} } { 
    foreach m $SUB_LINT_MODULE {
        waive -ip $m
    }
}

if {$WAIVER != {}} {
    foreach w $WAIVER {
        read_file -type waiver $w
        # source $w
    }
}

current_methodology  $env(SPYGLASS_HOME)/GuideWare/latest/block/rtl_handoff

current_goal Group_Run -top $DESIGN -goal {lint/lint_rtl lint/design_audit}

#set_parameter new_flow_width "W164a, W164b, Av_width_mismatch_assign"
#check width mismatch between LSH and RSH
set_goal_option addrules { W164a W164b W164c }

#check truncation of bits in constant integer conversion
set_goal_option addrules { W163 }

#check truncation in constant conversion, without loss of data
set_goal_option addrules { W328 }

#check duplicate design unit
set_goal_option addrules { W546 }

set_parameter check_static_value yes

run_goal

save_project

close_project

exit
