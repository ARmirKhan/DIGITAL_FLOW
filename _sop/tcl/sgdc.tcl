new_project $DESIGN -force

# methodology


# parameter & options
set_parameter hier_wild_card yes
set_parameter handle_large_bus yes

#set_option designread_enable_synthesis no
set_option designread_disable_flatten no
set_option top $DESIGN

set_option enableSV true
set_option dw yes
set_option mthresh 50000
set_option sgsyn_loop_limit 65536
set_option auto_save yes
set_option define_cell_sim_depth 20
set_option report_ip_waiver yes
set_option enableSV yes
set_option enableSV09 yes
# This rule is already covered by Lint STARC05-1.3.1.3
set_option ignorerules Reset_check10


if {$CDC_GOAL == "sdc"} {
  #set_parameter enable_generated_clocks yes
  #set_parameter sdc_generated_clocks yes
  set_option sdc2sgdc yes
  set_option sdc2sgdcfile $env(PROJECT_SRC)/cdc/cons/${DESIGN}_sdc2sgdc.sgdc
  #set_parameter sdc_domain_mode sta_compliant
  set_option sdc_generate_cfp yes
  #set_option mapVirtualClkByName yes
  #set_option mapPrefixList V_
}

if {$IS_GATELEVEL == 1} {
    set_option netlist true
  }


if {$INC_DIR != {}} {
  set_option incdir $INC_DIR
}

if {$MACRO != {}} {
  set_option define $MACRO
}


foreach gateslib $SG_GATESLIB_LIST {
   read_file -type gateslib $gateslib
}
# # read SGLIB
# foreach sglib $SGLIB_LIST {
#   if {[file exists $sglib]} {
#     read_file -type sglib $sglib
#   } else {
#     puts "Error: the required SGLIB $sglib is not found"
#     exit 1
#   }
# }

# read RTL
read_file -type verilog $RTL_LIST

if { $SUB_CDC_MODULE != {} } { 
    foreach m $SUB_CDC_MODULE {
        waive -ip $m
    }
}

# read SGDC
if {$CONS != {}} {
    foreach cons $CONS {
        if {[file exists $cons]} {
            read_file -type sgdc $cons
        } else {
            puts "Error: the required SGDC $cons is not found"
            exit 1
        }
    }
}

# compile
#compile_design -top $DESIGN

current_methodology $env(SPYGLASS_HOME)/GuideWare/latest/block/rtl_handoff

# goal
if {$CDC_GOAL == "static"} {
    current_goal Group_Run -top $DESIGN -goal cdc/cdc_verify
} else {
    current_goal Group_Run -top $DESIGN -goal {cdc/clock_reset_integrity cdc/cdc_verify}
}


# run goal
if {[file exists $env(PROJECT_SRC)/backend/cdc/common.swl]} {
    read_file -type waiver $env(PROJECT_SRC)/backend/cdc/common.swl
}

if {$WAIVER != {}} {
    foreach wav $WAIVER {
        read_file -type waiver $wav
    }
}
run_goal

save_project

close_project

exit
