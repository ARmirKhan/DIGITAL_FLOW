proc trans_max_delay {from_obj to_obj value} {
  global chan
  global dsgn_hier
  global file_start

  set from_coll {}
  set to_coll {}

  # find out the clocks' name of the CP which is in the fanout of the from clock pin
  foreach_in_collection pin [all_fanout -from ${dsgn_hier}/${from_obj} -flat] {
    set pin_name [get_object_name $pin]

    # pick out registers' CP among all the fanouts
    if { [string match ${dsgn_hier}/*/CP $pin_name] } {
      set from_coll [get_attribute $pin clocks]
      break
    }
  }

    # find out the clocks' name of the CP which is in the fanout of the to clock pin
  foreach_in_collection pin [all_fanout -from ${dsgn_hier}/${to_obj} -flat] {
    set pin_name [get_object_name $pin]

    # pick out registers' CP among all the fanouts
    if { [string match ${dsgn_hier}/*/CP $pin_name] } {
      set to_coll [get_attribute $pin clocks]
      break
    }
  }

  ## find out the fastest clock in to_coll as max delay value
  #set smallest_to_period 100000

  #foreach_in_collection to $to_coll {
  #  set period [get_attribute $to period]

  #  if { $period < $smallest_to_period } {
  #    set smallest_to_period $period
  #  }
  #}

  puts $chan "\n# set_max_delay -from ${dsgn_hier}/${from_obj} -to ${dsgn_hier}/${to_obj}"

  foreach_in_collection from $from_coll {
    foreach_in_collection to $to_coll {
      #puts $chan "set_max_delay -from \[get_clocks [get_object_name $from]\] -to \[get_clocks [get_object_name $to]\] $smallest_to_period"
      puts $chan "set_max_delay -from \[get_clocks [get_object_name $from]\] -to \[get_clocks [get_object_name $to]\] [get_attribute $to period]"
      #set_max_delay -from $from -to $to $value
    }
  }
}

set_app_var timing_report_unconstrained_paths true

global chan
global dsgn_hier

set chan [open ~/translated_max_delay.tcl.bak w+]

for {set n 0} {$n < 2} {incr n} {
  set dsgn_hier x_blk_wk${n}/x_eth_wrap/x_xpcs_pma/x_xpcs
  
  trans_max_delay clk_eee_i clk_xgmii_tx_i 3.2
  trans_max_delay clk_eee_i clk_xgmii_rx_i 3.2
  trans_max_delay clk_xgmii_tx_i clk_eee_i 10
  trans_max_delay clk_xgmii_rx_i clk_eee_i 10
  trans_max_delay clk_eee_i clk_csr_i 4
  trans_max_delay clk_csr_i clk_eee_i 10
  trans_max_delay clk_eee_i clk_xgxs_tx_i 3.2
  trans_max_delay clk_eee_i clk_xgxs_rx0_i 3.2
  trans_max_delay clk_xgxs_rx0_i clk_eee_i 10
  trans_max_delay clk_xgxs_tx_i clk_eee_i 10
  trans_max_delay clk_eee_i clk_xgxs_rx1_i 3.2
  trans_max_delay clk_eee_i clk_xgxs_rx2_i 3.2
  trans_max_delay clk_eee_i clk_xgxs_rx3_i 3.2
  trans_max_delay clk_xgxs_rx1_i clk_eee_i 10
  trans_max_delay clk_xgxs_rx2_i clk_eee_i 10
  trans_max_delay clk_xgxs_rx3_i clk_eee_i 10
  trans_max_delay clk_eee_i clk_mii_tx_i 3.2
  trans_max_delay clk_eee_i clk_mii_rx_i 3.2
  trans_max_delay clk_mii_tx_i clk_eee_i 10
  trans_max_delay clk_mii_rx_i clk_eee_i 10
  trans_max_delay clk_eee_i clk_cko_alive_i 12.8
  trans_max_delay clk_cko_alive_i clk_eee_i 10
  trans_max_delay clk_eee_i clk_rpcs_tx_i 6.4
  trans_max_delay clk_eee_i clk_rpcs_rx_i 6.4
  trans_max_delay clk_rpcs_tx_i clk_eee_i 10
  trans_max_delay clk_rpcs_rx_i clk_eee_i 10
  trans_max_delay clk_eee_i clk_xpcs_tx_i 3.2
  trans_max_delay clk_eee_i clk_xpcs_rx_i 3.2
  trans_max_delay clk_xpcs_tx_i clk_eee_i 10
  trans_max_delay clk_xpcs_rx_i clk_eee_i 10
  trans_max_delay clk_eee_i clk_xsbi_tx_i 1.93
  trans_max_delay clk_eee_i clk_xsbi_rx_i 1.93
  trans_max_delay clk_xsbi_tx_i clk_eee_i 10
  trans_max_delay clk_xsbi_rx_i clk_eee_i 10
  trans_max_delay clk_xgxs_tx_i clk_xgxs_rx0_i 3.2
  trans_max_delay clk_xgxs_tx_i clk_xgxs_rx1_i 3.2
  trans_max_delay clk_xgxs_tx_i clk_xgxs_rx2_i 3.2
  trans_max_delay clk_xgxs_tx_i clk_xgxs_rx3_i 3.2
  trans_max_delay clk_rpcs_tx_i clk_rpcs_rx_i 6.4
  trans_max_delay clk_xgxs_tx_i clk_csr_i 4
  trans_max_delay clk_rpcs_tx_i clk_csr_i 4
  trans_max_delay clk_xgxs_rx0_i clk_xgxs_tx_i 3.2
  trans_max_delay clk_xgxs_rx0_i clk_xgxs_rx1_i 3.2
  trans_max_delay clk_xgxs_rx0_i clk_xgxs_rx2_i 3.2
  trans_max_delay clk_xgxs_rx0_i clk_xgxs_rx3_i 3.2
  trans_max_delay clk_rpcs_rx_i clk_rpcs_tx_i 6.4
  trans_max_delay clk_xgxs_rx0_i clk_csr_i 4
  trans_max_delay clk_rpcs_rx_i clk_csr_i 4
  trans_max_delay clk_xgxs_rx1_i clk_xgxs_tx_i 3.2
  trans_max_delay clk_xgxs_rx1_i clk_xgxs_rx0_i 3.2
  trans_max_delay clk_xgxs_rx1_i clk_xgxs_rx2_i 3.2
  trans_max_delay clk_xgxs_rx1_i clk_xgxs_rx3_i 3.2
  trans_max_delay clk_xgxs_rx1_i clk_csr_i 4
  trans_max_delay clk_xgxs_rx2_i clk_xgxs_tx_i 3.2
  trans_max_delay clk_xgxs_rx2_i clk_xgxs_rx0_i 3.2
  trans_max_delay clk_xgxs_rx2_i clk_xgxs_rx1_i 3.2
  trans_max_delay clk_xgxs_rx2_i clk_xgxs_rx3_i 3.2
  trans_max_delay clk_xgxs_rx2_i clk_csr_i 4
  trans_max_delay clk_xgxs_rx3_i clk_xgxs_tx_i 3.2
  trans_max_delay clk_xgxs_rx3_i clk_xgxs_rx0_i 3.2
  trans_max_delay clk_xgxs_rx3_i clk_xgxs_rx1_i 3.2
  trans_max_delay clk_xgxs_rx3_i clk_xgxs_rx2_i 3.2
  trans_max_delay clk_xgxs_rx3_i clk_csr_i 4
  trans_max_delay clk_cko_alive_i clk_xgxs_tx_i 3.2
  trans_max_delay clk_cko_alive_i clk_xgxs_rx0_i 3.2
  trans_max_delay clk_cko_alive_i clk_xgxs_rx1_i 3.2
  trans_max_delay clk_cko_alive_i clk_xgxs_rx2_i 3.2
  trans_max_delay clk_cko_alive_i clk_xgxs_rx3_i 3.2
  trans_max_delay clk_cko_alive_i clk_rpcs_tx_i 6.4
  trans_max_delay clk_cko_alive_i clk_rpcs_rx_i 6.4
  trans_max_delay clk_csr_i clk_xgxs_tx_i 3.2
  trans_max_delay clk_csr_i clk_xgxs_rx0_i 3.2
  trans_max_delay clk_csr_i clk_xgxs_rx1_i 3.2
  trans_max_delay clk_csr_i clk_xgxs_rx2_i 3.2
  trans_max_delay clk_csr_i clk_xgxs_rx3_i 3.2
  trans_max_delay clk_csr_i clk_rpcs_tx_i 6.4
  trans_max_delay clk_csr_i clk_rpcs_rx_i 6.4
  trans_max_delay clk_csr_i clk_cko_alive_i 12.8
  trans_max_delay clk_cko_alive_i clk_csr_i 4
  trans_max_delay clk_csr_i clk_mii_tx_i 3.2
  trans_max_delay clk_csr_i clk_mii_rx_i 3.2
  trans_max_delay clk_xgmii_tx_i clk_xgxs_tx_i 3.2
  trans_max_delay clk_xgxs_tx_i clk_xgmii_tx_i 3.2
  trans_max_delay clk_xgmii_tx_i clk_csr_i 4
  trans_max_delay clk_csr_i clk_xgmii_tx_i 3.2
  trans_max_delay clk_xgmii_tx_i clk_rpcs_tx_i 6.4
  trans_max_delay clk_rpcs_tx_i clk_xgmii_tx_i 3.2
  trans_max_delay clk_xgmii_tx_i clk_csr_i 4
  trans_max_delay clk_csr_i clk_xgmii_tx_i 3.2
  trans_max_delay clk_xgxs_tx_i clk_xgxs_rx0_i 3.2
  trans_max_delay clk_xgxs_rx0_i clk_xgxs_tx_i 3.2
  trans_max_delay clk_xgmii_rx_i clk_xgxs_tx_i 3.2
  trans_max_delay clk_xgxs_tx_i clk_xgmii_rx_i 3.2
  trans_max_delay clk_xgmii_rx_i clk_csr_i 4
  trans_max_delay clk_csr_i clk_xgmii_rx_i 3.2
  trans_max_delay clk_rpcs_tx_i clk_rpcs_rx_i 6.4
  trans_max_delay clk_rpcs_rx_i clk_rpcs_tx_i 6.4
  trans_max_delay clk_xgmii_rx_i clk_rpcs_tx_i 6.4
  trans_max_delay clk_rpcs_tx_i clk_xgmii_rx_i 3.2
  trans_max_delay clk_xgmii_rx_i clk_csr_i 4
  trans_max_delay clk_csr_i clk_xgmii_rx_i 3.2
  trans_max_delay clk_xsbi_tx_i clk_rpcs_tx_i 6.4
  trans_max_delay clk_rpcs_tx_i clk_xsbi_tx_i 1.93
  trans_max_delay clk_xsbi_rx_i clk_rpcs_rx_i 6.4
  trans_max_delay clk_rpcs_rx_i clk_xsbi_rx_i 1.93
  trans_max_delay clk_csr_i clk_xsbi_tx_i 1.93
  trans_max_delay clk_xsbi_tx_i clk_csr_i 4
  trans_max_delay clk_csr_i clk_xsbi_rx_i 1.93
  trans_max_delay clk_xsbi_rx_i clk_csr_i 4
  trans_max_delay clk_xpcs_tx_i clk_xsbi_tx_i 1.93
  trans_max_delay clk_csr_i clk_xpcs_tx_i 3.2
  trans_max_delay clk_csr_i clk_xpcs_rx_i 3.2
  trans_max_delay clk_xpcs_tx_i clk_csr_i 4
  trans_max_delay clk_xpcs_rx_i clk_csr_i 4
  trans_max_delay clk_xgmii_tx_i clk_xpcs_tx_i 3.2
  trans_max_delay clk_xpcs_tx_i clk_xgmii_tx_i 3.2
  trans_max_delay clk_xgmii_rx_i clk_xpcs_rx_i 3.2
  trans_max_delay clk_xpcs_rx_i clk_xgmii_rx_i 3.2
  trans_max_delay clk_csr_i clk_xsbi_tx_i 1.93
  trans_max_delay clk_csr_i clk_xsbi_rx_i 1.93
  trans_max_delay clk_cko_alive_i clk_xsbi_tx_i 1.93
  trans_max_delay clk_cko_alive_i clk_xsbi_rx_i 1.93
  trans_max_delay clk_cko_alive_i clk_mii_tx_i 3.2
  trans_max_delay clk_cko_alive_i clk_mii_rx_i 3.2
  trans_max_delay clk_cko_alive_i clk_xgmii_tx_i 3.2
  trans_max_delay clk_cko_alive_i clk_xgmii_rx_i 3.2
}

for {set n 0} {$n < 2} {incr n} {
  set dsgn_hier x_blk_wk${n}/x_eth_wrap/x_sec_xgmac/x_xgmac
  
  trans_max_delay clk_rx_312pt5_i clk_tx_312pt5_i 3.2
  trans_max_delay clk_tx_312pt5_i clk_rx_312pt5_i 3.2
  trans_max_delay clk_rx_312pt5_i clk_csr_i 6
  trans_max_delay clk_csr_i clk_rx_312pt5_i 3.2
  trans_max_delay clk_tx_312pt5_i clk_csr_i 6
  trans_max_delay clk_csr_i clk_tx_312pt5_i 3.2
}

#
set dsgn_hier x_blk_pcie/x_phy_pcs_e12/u0_phy

for {set n 0} {$n < 8} {incr n} {
  append_to_collection pcie_pcs_bus [get_pins ${dsgn_hier}/pcs/lane${n}/rx/estore/gen3_skp_dup_s0*_reg*/D]
  append_to_collection pcie_pcs_bus [get_pins ${dsgn_hier}/pcs/lane${n}/rx/estore/com_dete_*_s1*_reg*/D]
  append_to_collection pcie_pcs_bus [get_pins ${dsgn_hier}/pcs/lane${n}/rx/estore/rd_data_*_s8*_reg*/D]
  append_to_collection pcie_pcs_bus [get_pins ${dsgn_hier}/pcs/lane${n}/rx/estore/rd_data_valid_a_reg*/D]
  append_to_collection pcie_pcs_bus [get_pins ${dsgn_hier}/pcs/lane${n}/rx/estore/rd_data_valid_b_reg*/D]
  append_to_collection pcie_pcs_bus [get_pins ${dsgn_hier}/pcs/lane${n}/rx/estore/skp_dup_a_s1*_reg*/D]
  append_to_collection pcie_pcs_bus [get_pins ${dsgn_hier}/pcs/lane${n}/rx/estore/skp_del_a_s1*_reg*/D]
  append_to_collection pcie_pcs_bus [get_pins ${dsgn_hier}/pcs/lane${n}/rx/estore/gen3_skp_add_s1*_reg*/D]
  append_to_collection pcie_pcs_bus [get_pins ${dsgn_hier}/pcs/lane${n}/rx/estore/gen3_skp_rem_s1*_reg*/D]
  append_to_collection pcie_pcs_bus [get_pins ${dsgn_hier}/pcs/lane${n}/rx/estore/rd_ptr_reg*/D]
#  check_max_delay pcs/lane${n}/rx/estore/estore_data* pcs/lane${n}/rx/estore/gen3_skp_dup_s0* 0.5 1 1
#  check_max_delay pcs/lane${n}/rx/estore/estore_data* pcs/lane${n}/rx/estore/com_dete_*_s1* 0.5 1 1
#  check_max_delay pcs/lane${n}/rx/estore/estore_data* pcs/lane${n}/rx/estore/rd_data_*_s8* 0.5 1 1
#  check_max_delay pcs/lane${n}/rx/estore/estore_data* pcs/lane${n}/rx/estore/rd_data_valid_a_reg 0.5 1 1
#  check_max_delay pcs/lane${n}/rx/estore/estore_data* pcs/lane${n}/rx/estore/rd_data_valid_b_reg 0.5 1 1
#  check_max_delay pcs/lane${n}/rx/estore/estore_data* pcs/lane${n}/rx/estore/skp_dup_a_s1* 0.5 1 1
#  check_max_delay pcs/lane${n}/rx/estore/estore_data* pcs/lane${n}/rx/estore/skp_del_a_s1* 0.5 1 1
#  check_max_delay pcs/lane${n}/rx/estore/estore_data* pcs/lane${n}/rx/estore/gen3_skp_add_s1* 0.5 1 1
#  check_max_delay pcs/lane${n}/rx/estore/estore_data* pcs/lane${n}/rx/estore/gen3_skp_rem_s1* 0.5 1 1
#  check_max_delay pcs/lane${n}/rx/estore/estore_data* pcs/lane${n}/rx/estore/rd_ptr_reg* 0.5 1 1
#  check_max_delay pcs/lane${n}/rx/estore/estore_data* pcs/lane${n}/rx/lane_rx_status* 0.5 1 1
}

proc set_d_pin_skew {bus val} {
  global chan

  foreach_in_collection sig1 $bus {
    foreach_in_collection sig2 $bus {
      if {[compare_collections $sig1 $sig2]} {
        puts $chan "set_data_check -setup [expr 0 - $val] -from [get_object_name $sig1] -to [get_object_name $sig2]"
        #set_data_check -setup [expr 0 - $val] -from $sig1 -to $sig2
      }
    }
  }
}

#set_d_pin_skew $pcie_pcs_bus 2

close $chan
