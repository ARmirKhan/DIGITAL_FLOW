proc calc_path_delay {paths from to value hier check_hier} {
  global chan
  global violated_max_delay_paths
  global info_v

  if { $from == "" } {
    set from_str ""
  } else {
    set from_str "from $from"
  }

  if { $to == "" } {
    set to_str ""
  } else {
    set to_str "to $to"
  }

  if { $paths != "" } {
    foreach_in_collection path $paths {
      set startpoint [get_object_name [get_attribute $path startpoint]]
      set endpoint [get_object_name [get_attribute $path endpoint]]

      # check only unconstrained paths
      if { [string match ${hier}/* $startpoint] && [string match ${hier}/* $endpoint] && $check_hier } {
        if { [get_attribute $path slack] == "INFINITY" } {
          #set startpoint_clock_open_edge_value [get_attribute $path startpoint_clock_open_edge_value]
          #set startpoint_clock_latency [get_attribute $path startpoint_clock_latency]
          #if { $startpoint_clock_open_edge_value == "" } {
          #  set start $startpoint_clock_latency
          #} else {
          #  set start [expr $startpoint_clock_latency + $startpoint_clock_open_edge_value]
          #}
          set start [get_attribute $path startpoint_clock_latency]
          set end [get_attribute $path arrival]
          set path_delay [expr $end - $start]
          if { $path_delay > $value } {
            if { $info_v } {
              puts $chan "    Error: Path $from_str $to_str has delay ($path_delay) larger than expected ($value). Slack is [expr $value - $path_delay]."
            } else {
              puts $chan "Error: Path $from_str $to_str has delay ($path_delay) larger than expected ($value). Slack is [expr $value - $path_delay].\n"
            }
            append_to_collection violated_max_delay_paths $path
          } else {
            if { $info_v } {
              puts $chan "    Debug: Path $from_str $to_str has delay ($path_delay) no larger than expected ($value). Slack is [expr $value - $path_delay]."
            }
          }
        } else {
          if { $info_v } {
            puts $chan "    Debug: Path $from_str $to_str is constrained. Only unconstrained paths are needed for max delay check."
          }
        }
      } else {
        if { $info_v } {
          puts $chan "    Debug: Path $from_str $to_str is NOT within hierarchy $hier."
        }
      }
    }
  } else {
    if { $info_v } {
      puts $chan "    Debug: No path $from_str $to_str."
    }
  }
}

proc check_max_delay {from_obj to_obj value {from_is_cell 0} {to_is_cell 0} {check_hier 1}} {
  global chan
  global dsgn_hier
  global path_n
  global info_v

  set derate 1.5

  if { $info_v } {
    if { $from_obj == "" } {
      puts $chan "\n\n*** Checking paths to ${dsgn_hier}/${to_obj} ***"
    } elseif { $to_obj == "" } {
      puts $chan "\n\n*** Checking paths from ${dsgn_hier}/${from_obj} ***"
    } else {
      puts $chan "\n\n*** Checking paths from ${dsgn_hier}/${from_obj} to ${dsgn_hier}/${to_obj} ***"
    }
  }
  set from_coll {}
  set to_coll {}
  set from_is_clk 0
  set to_is_clk 0

  # from_obj is cell
  if { $from_is_cell } {
    set from_coll [get_cells ${dsgn_hier}/${from_obj}]
  # from_obj is pin
  } elseif { $from_obj != "" } {
    # find out the clocks' name of the CP which is in the fanout of the from clock pin
    foreach_in_collection pin [all_fanout -from ${dsgn_hier}/${from_obj} -flat] {
      set pin_name [get_object_name $pin]

      # pick out registers' CP among all the fanouts
      if { [string match ${dsgn_hier}/*/CP $pin_name] } {
        set from_coll [get_attribute $pin clocks]
        set from_is_clk 1
        break
      }
    }

    # if from_obj is not a clock pin
    if { [sizeof_collection $from_coll] == 0 } {
      set from_coll [get_pins ${dsgn_hier}/${from_obj}]
    }
  }

  # to_obj is cell
  if { $to_is_cell } {
    set to_coll [get_cells ${dsgn_hier}/${to_obj}]
  # to_obj is pin
  } elseif { $to_obj != "" } {
    # find out the clocks' name of the CP which is in the fanout of the to clock pin
    foreach_in_collection pin [all_fanout -from ${dsgn_hier}/${to_obj} -flat] {
      set pin_name [get_object_name $pin]

      # pick out registers' CP among all the fanouts
      if { [string match ${dsgn_hier}/*/CP $pin_name] } {
        set to_coll [get_attribute $pin clocks]
        set to_is_clk 1
        break
      }
    }

    # if to_obj is not a clock pin
    if { [sizeof_collection $to_coll] == 0 } {
      set to_coll [get_pins ${dsgn_hier}/${to_obj}]
    }
  }

  if { $from_is_clk && $to_is_clk } {
    foreach_in_collection from $from_coll {
      foreach_in_collection to $to_coll {
        if { $info_v } {
          puts $chan "\n  * Checking path from [get_object_name $from] to [get_object_name $to] *"
        }
        set paths [get_timing_paths -from $from -to $to -max_paths $path_n -slack_greater_than 0]
        #calc_path_delay $paths [get_object_name $from] [get_object_name $to] $value
        calc_path_delay $paths [get_object_name $from] [get_object_name $to] [expr [get_attribute $to period] * $derate] $dsgn_hier $check_hier
      }
    }
  } elseif { $from_is_clk } {
    if { $to_obj == "" } {
      foreach_in_collection from $from_coll {
        if { $info_v } {
          puts $chan "\n  * Checking path from [get_object_name $from] *"
        }
        set paths [get_timing_paths -from $from -max_paths $path_n -slack_greater_than 0]
        calc_path_delay $paths [get_object_name $from] "" $value $dsgn_hier $check_hier
      }
    } else {
      foreach_in_collection from $from_coll {
        if { $info_v } {
          puts $chan "\n  * Checking path from [get_object_name $from] to ${dsgn_hier}/${to_obj} *"
        }
        set paths [get_timing_paths -from $from -to $to_coll -max_paths $path_n -slack_greater_than 0]
        calc_path_delay $paths [get_object_name $from] ${dsgn_hier}/${to_obj} $value $dsgn_hier $check_hier
      }
    }
  } elseif { $to_is_clk } {
    if { $from_obj == "" } {
      foreach_in_collection to $to_coll {
        if { $info_v } {
          puts $chan "\n  * Checking path to [get_object_name $to] *"
        }
        set paths [get_timing_paths -to $to -max_paths $path_n -slack_greater_than 0]
        #calc_path_delay $paths "" [get_object_name $to] $value
        calc_path_delay $paths "" [get_object_name $to] [expr [get_attribute $to period] * $derate] $dsgn_hier $check_hier
      }
    } else {
      foreach_in_collection to $to_coll {
        if { $info_v } {
          puts $chan "\n  * Checking path from ${dsgn_hier}/${from_obj} to [get_object_name $to] *"
        }
        set paths [get_timing_paths -from $from_coll -to $to -max_paths $path_n -slack_greater_than 0]
        #calc_path_delay $paths ${dsgn_hier}/${from_obj} [get_object_name $to] $value
        calc_path_delay $paths ${dsgn_hier}/${from_obj} [get_object_name $to] [expr [get_attribute $to period] * $derate] $dsgn_hier $check_hier
      }
    }
  } else {
    if { $from_obj == "" } {
      if { $info_v } {
        puts $chan "\n  * Checking path to ${dsgn_hier}/${to_obj} *"
      }
      set paths [get_timing_paths -to $to_coll -max_paths $path_n -slack_greater_than 0]
      calc_path_delay $paths "" ${dsgn_hier}/${to_obj} $value $dsgn_hier $check_hier
    } elseif { $to_obj == "" } {
      if { $info_v } {
        puts $chan "\n  * Checking path from ${dsgn_hier}/${from_obj} *"
      }
      set paths [get_timing_paths -from $from_coll -max_paths $path_n -slack_greater_than 0]
      calc_path_delay $paths ${dsgn_hier}/${from_obj} "" $value $dsgn_hier $check_hier
    } else {
      if { $info_v } {
        puts $chan "\n  * Checking path from ${dsgn_hier}/${from_obj} to ${dsgn_hier}/${to_obj} *"
      }
      set paths [get_timing_paths -from $from_coll -to $to_coll -max_paths $path_n -slack_greater_than 0]
      calc_path_delay $paths ${dsgn_hier}/${from_obj} ${dsgn_hier}/${to_obj} $value $dsgn_hier $check_hier
    }
  }
}

set_app_var timing_report_unconstrained_paths true

global chan
global dsgn_hier
global path_n
global info_v
global violated_max_delay_paths
global file_start
set file_start 1

proc get_violated_max_delay_paths { {verbose 0} {path_num 1} } {
  global path_n
  global info_v
  global violated_max_delay_paths

  set info_v $verbose
  set path_n $path_num
  set violated_max_delay_paths {}

  do_check_max_delay
}

proc do_check_max_delay {} {
  global chan
  global dsgn_hier
  global file_start

  set chan [open ~/check_max_delay.rpt w+]

  for {set l 0} {$l < 2} {incr l} {
    set_case_analysis $l [get_pins x_blk_wk0/x_eth_wrap/x_xpcs_pma/x_xpcs/DWC_xpcs_csr_inst/csr_kr_reg/Q]
    set_case_analysis $l [get_pins x_blk_wk1/x_eth_wrap/x_xpcs_pma/x_xpcs/DWC_xpcs_csr_inst/csr_kr_reg/Q]
      
    for {set n 0} {$n < 2} {incr n} {
      if { $file_start } {
        puts $chan "********************"
        puts $chan "* ETH PHY $n KR = $l *"
        puts $chan "********************"
        set file_start 0
      } else {
        puts $chan "\n\n\n********************"
        puts $chan "* ETH PHY $n KR = $l *"
        puts $chan "********************"
      }

      set dsgn_hier x_blk_wk${n}/x_eth_wrap/x_xpcs_pma/x_xpcs
      
      check_max_delay clk_xsbi_tx_i xpcs_tx_clk_rdy_o 1.158 0
      check_max_delay clk_xgxs_tx_i xpcs_tx_clk_rdy_o 1.92 0
      check_max_delay clk_xsbi_tx_i xgxs_tx_invert_o 1.158 0
      check_max_delay clk_xgxs_tx_i xgxs_tx_invert_o 1.92 0
      check_max_delay clk_xsbi_tx_i xgxs_tx_data_en_o 1.158 0
      check_max_delay clk_xgxs_tx_i xgxs_tx_data_en_o 1.92 0
      check_max_delay clk_xsbi_tx_i rpcs_ktx_main_o 1.158 0
      check_max_delay clk_xgxs_tx_i rpcs_ktx_main_o 1.92 0
      check_max_delay clk_xsbi_tx_i rpcs_ktx_pre_o 1.158 0
      check_max_delay clk_xgxs_tx_i rpcs_ktx_pre_o 1.92 0
      check_max_delay clk_xsbi_tx_i rpcs_ktx_post_o 1.158 0
      check_max_delay clk_xgxs_tx_i rpcs_ktx_post_o 1.92 0
      check_max_delay xgxs_cr_data_i "" 2.4
      check_max_delay clk_eee_i clk_xgmii_tx_i 3.2
      check_max_delay clk_eee_i clk_xgmii_rx_i 3.2
      check_max_delay clk_xgmii_tx_i clk_eee_i 10
      check_max_delay clk_xgmii_rx_i clk_eee_i 10
      check_max_delay clk_eee_i clk_csr_i 4
      check_max_delay clk_csr_i clk_eee_i 10
      check_max_delay clk_eee_i clk_xgxs_tx_i 3.2
      check_max_delay clk_eee_i clk_xgxs_rx0_i 3.2
      check_max_delay clk_xgxs_rx0_i clk_eee_i 10
      check_max_delay clk_xgxs_tx_i clk_eee_i 10
      check_max_delay clk_eee_i clk_xgxs_rx1_i 3.2
      check_max_delay clk_eee_i clk_xgxs_rx2_i 3.2
      check_max_delay clk_eee_i clk_xgxs_rx3_i 3.2
      check_max_delay clk_xgxs_rx1_i clk_eee_i 10
      check_max_delay clk_xgxs_rx2_i clk_eee_i 10
      check_max_delay clk_xgxs_rx3_i clk_eee_i 10
      check_max_delay clk_eee_i clk_mii_tx_i 3.2
      check_max_delay clk_eee_i clk_mii_rx_i 3.2
      check_max_delay clk_mii_tx_i clk_eee_i 10
      check_max_delay clk_mii_rx_i clk_eee_i 10
      check_max_delay clk_eee_i clk_cko_alive_i 12.8
      check_max_delay clk_cko_alive_i clk_eee_i 10
      check_max_delay clk_eee_i clk_rpcs_tx_i 6.4
      check_max_delay clk_eee_i clk_rpcs_rx_i 6.4
      check_max_delay clk_rpcs_tx_i clk_eee_i 10
      check_max_delay clk_rpcs_rx_i clk_eee_i 10
      check_max_delay clk_eee_i clk_xpcs_tx_i 3.2
      check_max_delay clk_eee_i clk_xpcs_rx_i 3.2
      check_max_delay clk_xpcs_tx_i clk_eee_i 10
      check_max_delay clk_xpcs_rx_i clk_eee_i 10
      check_max_delay clk_eee_i clk_xsbi_tx_i 1.93
      check_max_delay clk_eee_i clk_xsbi_rx_i 1.93
      check_max_delay clk_xsbi_tx_i clk_eee_i 10
      check_max_delay clk_xsbi_rx_i clk_eee_i 10
      check_max_delay clk_xgxs_tx_i clk_xgxs_rx0_i 3.2
      check_max_delay clk_xgxs_tx_i clk_xgxs_rx1_i 3.2
      check_max_delay clk_xgxs_tx_i clk_xgxs_rx2_i 3.2
      check_max_delay clk_xgxs_tx_i clk_xgxs_rx3_i 3.2
      check_max_delay clk_rpcs_tx_i clk_rpcs_rx_i 6.4
      check_max_delay clk_xgxs_tx_i clk_csr_i 4
      check_max_delay clk_rpcs_tx_i clk_csr_i 4
      check_max_delay clk_xgxs_rx0_i clk_xgxs_tx_i 3.2
      check_max_delay clk_xgxs_rx0_i clk_xgxs_rx1_i 3.2
      check_max_delay clk_xgxs_rx0_i clk_xgxs_rx2_i 3.2
      check_max_delay clk_xgxs_rx0_i clk_xgxs_rx3_i 3.2
      check_max_delay clk_rpcs_rx_i clk_rpcs_tx_i 6.4
      check_max_delay clk_xgxs_rx0_i clk_csr_i 4
      check_max_delay clk_rpcs_rx_i clk_csr_i 4
      check_max_delay clk_xgxs_rx1_i clk_xgxs_tx_i 3.2
      check_max_delay clk_xgxs_rx1_i clk_xgxs_rx0_i 3.2
      check_max_delay clk_xgxs_rx1_i clk_xgxs_rx2_i 3.2
      check_max_delay clk_xgxs_rx1_i clk_xgxs_rx3_i 3.2
      check_max_delay clk_xgxs_rx1_i clk_csr_i 4
      check_max_delay clk_xgxs_rx2_i clk_xgxs_tx_i 3.2
      check_max_delay clk_xgxs_rx2_i clk_xgxs_rx0_i 3.2
      check_max_delay clk_xgxs_rx2_i clk_xgxs_rx1_i 3.2
      check_max_delay clk_xgxs_rx2_i clk_xgxs_rx3_i 3.2
      check_max_delay clk_xgxs_rx2_i clk_csr_i 4
      check_max_delay clk_xgxs_rx3_i clk_xgxs_tx_i 3.2
      check_max_delay clk_xgxs_rx3_i clk_xgxs_rx0_i 3.2
      check_max_delay clk_xgxs_rx3_i clk_xgxs_rx1_i 3.2
      check_max_delay clk_xgxs_rx3_i clk_xgxs_rx2_i 3.2
      check_max_delay clk_xgxs_rx3_i clk_csr_i 4
      check_max_delay clk_cko_alive_i clk_xgxs_tx_i 3.2
      check_max_delay clk_cko_alive_i clk_xgxs_rx0_i 3.2
      check_max_delay clk_cko_alive_i clk_xgxs_rx1_i 3.2
      check_max_delay clk_cko_alive_i clk_xgxs_rx2_i 3.2
      check_max_delay clk_cko_alive_i clk_xgxs_rx3_i 3.2
      check_max_delay clk_cko_alive_i clk_rpcs_tx_i 6.4
      check_max_delay clk_cko_alive_i clk_rpcs_rx_i 6.4
      check_max_delay clk_csr_i clk_xgxs_tx_i 3.2
      check_max_delay clk_csr_i clk_xgxs_rx0_i 3.2
      check_max_delay clk_csr_i clk_xgxs_rx1_i 3.2
      check_max_delay clk_csr_i clk_xgxs_rx2_i 3.2
      check_max_delay clk_csr_i clk_xgxs_rx3_i 3.2
      check_max_delay clk_csr_i clk_rpcs_tx_i 6.4
      check_max_delay clk_csr_i clk_rpcs_rx_i 6.4
      check_max_delay clk_csr_i clk_cko_alive_i 12.8
      check_max_delay clk_cko_alive_i clk_csr_i 4
      check_max_delay clk_csr_i clk_mii_tx_i 3.2
      check_max_delay clk_csr_i clk_mii_rx_i 3.2
      check_max_delay clk_xgmii_tx_i clk_xgxs_tx_i 3.2
      check_max_delay clk_xgxs_tx_i clk_xgmii_tx_i 3.2
      check_max_delay clk_xgmii_tx_i clk_csr_i 4
      check_max_delay clk_csr_i clk_xgmii_tx_i 3.2
      check_max_delay clk_xgmii_tx_i clk_rpcs_tx_i 6.4
      check_max_delay clk_rpcs_tx_i clk_xgmii_tx_i 3.2
      check_max_delay clk_xgmii_tx_i clk_csr_i 4
      check_max_delay clk_csr_i clk_xgmii_tx_i 3.2
      check_max_delay clk_xgxs_tx_i clk_xgxs_rx0_i 3.2
      check_max_delay clk_xgxs_rx0_i clk_xgxs_tx_i 3.2
      check_max_delay clk_xgmii_rx_i clk_xgxs_tx_i 3.2
      check_max_delay clk_xgxs_tx_i clk_xgmii_rx_i 3.2
      check_max_delay clk_xgmii_rx_i clk_csr_i 4
      check_max_delay clk_csr_i clk_xgmii_rx_i 3.2
      check_max_delay clk_rpcs_tx_i clk_rpcs_rx_i 6.4
      check_max_delay clk_rpcs_rx_i clk_rpcs_tx_i 6.4
      check_max_delay clk_xgmii_rx_i clk_rpcs_tx_i 6.4
      check_max_delay clk_rpcs_tx_i clk_xgmii_rx_i 3.2
      check_max_delay clk_xgmii_rx_i clk_csr_i 4
      check_max_delay clk_csr_i clk_xgmii_rx_i 3.2
      check_max_delay clk_xsbi_tx_i clk_rpcs_tx_i 6.4
      check_max_delay clk_rpcs_tx_i clk_xsbi_tx_i 1.93
      check_max_delay clk_xsbi_rx_i clk_rpcs_rx_i 6.4
      check_max_delay clk_rpcs_rx_i clk_xsbi_rx_i 1.93
      check_max_delay clk_csr_i clk_xsbi_tx_i 1.93
      check_max_delay clk_xsbi_tx_i clk_csr_i 4
      check_max_delay clk_csr_i clk_xsbi_rx_i 1.93
      check_max_delay clk_xsbi_rx_i clk_csr_i 4
      check_max_delay clk_xpcs_tx_i clk_xsbi_tx_i 1.93
      check_max_delay clk_csr_i clk_xpcs_tx_i 3.2
      check_max_delay clk_csr_i clk_xpcs_rx_i 3.2
      check_max_delay clk_xpcs_tx_i clk_csr_i 4
      check_max_delay clk_xpcs_rx_i clk_csr_i 4
      check_max_delay clk_xgmii_tx_i clk_xpcs_tx_i 3.2
      check_max_delay clk_xpcs_tx_i clk_xgmii_tx_i 3.2
      check_max_delay clk_xgmii_rx_i clk_xpcs_rx_i 3.2
      check_max_delay clk_xpcs_rx_i clk_xgmii_rx_i 3.2
      check_max_delay clk_csr_i clk_xsbi_tx_i 1.93
      check_max_delay clk_csr_i clk_xsbi_rx_i 1.93
      check_max_delay clk_cko_alive_i clk_xsbi_tx_i 1.93
      check_max_delay clk_cko_alive_i clk_xsbi_rx_i 1.93
      check_max_delay clk_cko_alive_i clk_mii_tx_i 3.2
      check_max_delay clk_cko_alive_i clk_mii_rx_i 3.2
      check_max_delay clk_cko_alive_i clk_xgmii_tx_i 3.2
      check_max_delay clk_cko_alive_i clk_xgmii_rx_i 3.2
    }
  }
  
  set dsgn_hier x_blk_pcie/x_phy_pcs_e12/u0_phy

  for {set n 0} {$n < 8} {incr n} {
    check_max_delay pcs/lane${n}/rx/estore/estore_data* pcs/lane${n}/rx/estore/gen3_skp_dup_s0_reg 0.5 1 1
    check_max_delay pcs/lane${n}/rx/estore/estore_data* pcs/lane${n}/rx/estore/com_dete_?_s1_reg 0.5 1 1
    check_max_delay pcs/lane${n}/rx/estore/estore_data* pcs/lane${n}/rx/estore/rd_data_?_s8_reg_?_ 0.5 1 1
    check_max_delay pcs/lane${n}/rx/estore/estore_data* pcs/lane${n}/rx/estore/rd_data_valid_a_reg 0.5 1 1
    check_max_delay pcs/lane${n}/rx/estore/estore_data* pcs/lane${n}/rx/estore/rd_data_valid_b_reg 0.5 1 1
    check_max_delay pcs/lane${n}/rx/estore/estore_data* pcs/lane${n}/rx/estore/skp_dup_a_s1_reg 0.5 1 1
    check_max_delay pcs/lane${n}/rx/estore/estore_data* pcs/lane${n}/rx/estore/skp_del_a_s1_reg 0.5 1 1
    check_max_delay pcs/lane${n}/rx/estore/estore_data* pcs/lane${n}/rx/estore/gen3_skp_add_s1_reg 0.5 1 1
    check_max_delay pcs/lane${n}/rx/estore/estore_data* pcs/lane${n}/rx/estore/gen3_skp_rem_s1_reg 0.5 1 1
    check_max_delay pcs/lane${n}/rx/estore/estore_data* pcs/lane${n}/rx/estore/rd_ptr_reg_?_ 0.5 1 1
  }
  
  for {set n 0} {$n < 2} {incr n} {
    set dsgn_hier x_blk_wk${n}/x_eth_wrap/x_sec_xgmac/x_xgmac
    
    check_max_delay clk_rx_312pt5_i clk_tx_312pt5_i 3.2
    check_max_delay clk_tx_312pt5_i clk_rx_312pt5_i 3.2
    check_max_delay clk_rx_312pt5_i clk_csr_i 6
    check_max_delay clk_csr_i clk_rx_312pt5_i 3.2
    check_max_delay clk_tx_312pt5_i clk_csr_i 6
    check_max_delay clk_csr_i clk_tx_312pt5_i 3.2
  }

  close $chan
}
