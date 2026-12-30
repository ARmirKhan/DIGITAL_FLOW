proc check_sync_clk {clk_list} {
  global $clk_list
  global rpt
  set err 0

  global all_sync_clks

  foreach clk1 [subst $[subst $clk_list]] {
    if {[lsearch -exact $all_sync_clks $clk1] == -1} {
      lappend all_sync_clks $clk1
    }

    foreach clk2 [subst $[subst $clk_list]] {
      # let 'get_timing_report' searches only for both constrained paths
      set_app_var timing_report_unconstrained_paths false
      set num_cons_paths [sizeof_collection [get_timing_paths -from [get_clocks $clk1] -to [get_clocks $clk2]]]

      # let 'get_timing_report' searches for both constrained/unconstrained paths
      set_app_var timing_report_unconstrained_paths true
      set num_cons_uncons_paths [sizeof_collection [get_timing_paths -from [get_clocks $clk1] -to [get_clocks $clk2]]]

      if {($num_cons_uncons_paths != 0) && ($num_cons_paths == 0)} {
        set chan [open $rpt {CREAT WRONLY APPEND}]
        puts $chan "***********************************************************"
        puts $chan " Unconstraint path found between sync clocks $clk1 and $clk2"
        puts $chan "***********************************************************"
        close $chan
        report_timing -from [get_clocks $clk1] -to [get_clocks $clk2] >> $rpt
        puts "***********************************************************"
        puts " Unconstraint path found between sync clocks $clk1 and $clk2"
        puts "***********************************************************"
        set err [expr $err || 1]
      } else {
        set chan [open $rpt {CREAT WRONLY APPEND}]
        puts $chan "***********************************************************"
        puts $chan " Constraint path found between sync clocks $clk1 and $clk2"
        puts $chan "***********************************************************"
        close $chan
        puts "***********************************************************"
        puts " Constraint path found between sync clocks $clk1 and $clk2"
        puts "***********************************************************"
      }
    }
  }
  return $err
}

proc add_to_clk_list_array {clk_list} {
  global clk_list_array
  set idx [llength $clk_list_array]
  global clk_list_$idx
  lappend clk_list_array clk_list_$idx
  set clk_list_$idx $clk_list
}

proc chk_clk_relation {} {
  global clk_list_array
  set err 0

  global all_sync_clks

  global rpt
  set chan [open $rpt {CREAT WRONLY APPEND}]

  foreach clk_lst $clk_list_array {
    set err_tmp [check_sync_clk $clk_lst]
    set err [expr $err || $err_tmp]
  }

  if {$err} {
    puts $chan "************************************************"
    puts $chan " clock relationship check FAILED!!! "
    puts $chan " Number of sync clocks been checked: [llength $all_sync_clks] "
    puts $chan "************************************************"
    puts "************************************************"
    puts " clock relationship check FAILED!!! "
    puts " Number of sync clocks been checked: [llength $all_sync_clks] "
    puts "************************************************"
  } else {
    puts $chan "************************************************"
    puts $chan " clock relationship check PASSED "
    puts $chan " Number of sync clocks been checked: [llength $all_sync_clks] "
    puts $chan "************************************************"
    puts "************************************************"
    puts " clock relationship check PASSED "
    puts " Number of sync clocks been checked: [llength $all_sync_clks] "
    puts "************************************************"
  }

  close $chan
}

global clk_list_array
set clk_list_array {}

global rpt
set rpt "/home/xinxu/clock_relation_check.rpt"
exec rm -f $rpt

global all_sync_clks
set all_sync_clks {}

set_app_var enable_page_mode false

# eth_phy clocks
foreach i [list 0 1] {
  add_to_clk_list_array [list eth_phy${i}_ref_ana_clk_i \
                              eth_phy${i}_ref_dig_fr_div2_clk \
                        ]

  add_to_clk_list_array [list CLK_MD${i} \
                              CLK_PLL_125M \
                        ]

  add_to_clk_list_array [list eth_phy${i}_ref_ana_clk_i \
                              eth_phy${i}_ref_raw_clk \
                              x_blk_wk${i}/x_eth_wrap/x_xpcs_pma/x_e12mp_phy/pma/ref_dig_clk_i \
                        ]

  add_to_clk_list_array [list eth_phy${i}_mplla_ana_div16p5_clk_i \
                              x_blk_wk${i}/x_eth_wrap/x_xpcs_pma/x_e12mp_phy/pma/mplla_div33_clk_i \
                              x_blk_wk${i}/x_eth_wrap/x_xpcs_pma/x_e12mp_phy/pma/mplla_div66_clk_i \
                        ]

  add_to_clk_list_array [list eth_phy${i}_mplla_ana_div16p5_clk_i \
                              clk_lan${i}_kr_10g_156p25m \
                        ]

  foreach j [list a b] {
    add_to_clk_list_array [list eth_phy${i}_mpll${j}_ana_word_clk_i \
                                x_blk_wk${i}/x_eth_wrap/x_xpcs_pma/x_e12mp_phy/pma/mpll${j}_dword_clk_i \
                                x_blk_wk${i}/x_eth_wrap/x_xpcs_pma/x_e12mp_phy/pma/mpll${j}_qword_clk_i \
                                x_blk_wk${i}/x_eth_wrap/x_xpcs_pma/x_e12mp_phy/pma/mpll${j}_oword_clk_i \
                                eth_phy${i}_mac_tx_clk_nkr_10g_312p5m_from_mpll${j} \
                                clk_lan${i}_nkr_10g_156p25m_from_mpll${j} \
                          ]

    add_to_clk_list_array [list eth_phy${i}_mpll${j}_ana_word_clk_i \
                                x_blk_wk${i}/x_eth_wrap/x_xpcs_pma/x_e12mp_phy/pma/mpll${j}_dword_clk_i \
                                x_blk_wk${i}/x_eth_wrap/x_xpcs_pma/x_e12mp_phy/pma/mpll${j}_qword_clk_i \
                                x_blk_wk${i}/x_eth_wrap/x_xpcs_pma/x_e12mp_phy/pma/mpll${j}_oword_clk_i \
                                eth_phy${i}_mac_tx_clk_nkr_1g_125m_from_mpll${j} \
                                clk_lan${i}_nkr_1g_62p5m_from_mpll${j} \
                          ]

    add_to_clk_list_array [list eth_phy${i}_mpll${j}_ana_word_clk_i \
                                x_blk_wk${i}/x_eth_wrap/x_xpcs_pma/x_e12mp_phy/pma/mpll${j}_dword_clk_i \
                                x_blk_wk${i}/x_eth_wrap/x_xpcs_pma/x_e12mp_phy/pma/mpll${j}_qword_clk_i \
                                x_blk_wk${i}/x_eth_wrap/x_xpcs_pma/x_e12mp_phy/pma/mpll${j}_oword_clk_i \
                                eth_phy${i}_mac_tx_clk_nkr_1g_12p5m_from_mpll${j} \
                                clk_lan${i}_nkr_1g_6p25m_from_mpll${j} \
                          ]

    add_to_clk_list_array [list eth_phy${i}_mpll${j}_ana_word_clk_i \
                                x_blk_wk${i}/x_eth_wrap/x_xpcs_pma/x_e12mp_phy/pma/mpll${j}_dword_clk_i \
                                x_blk_wk${i}/x_eth_wrap/x_xpcs_pma/x_e12mp_phy/pma/mpll${j}_qword_clk_i \
                                x_blk_wk${i}/x_eth_wrap/x_xpcs_pma/x_e12mp_phy/pma/mpll${j}_oword_clk_i \
                                eth_phy${i}_mac_tx_clk_nkr_1g_1p25m_from_mpll${j} \
                                clk_lan${i}_nkr_1g_0p625m_from_mpll${j} \
                          ]
  }

  add_to_clk_list_array [list eth_phy${i}_rx0_ana_word_iclk_i_515p625m \
                              eth_phy${i}_rx0_ana_dword_iclk_i_515p625m \
                              eth_phy${i}_rx0_asic_wclk_515p625m \
                        ]

  add_to_clk_list_array [list eth_phy${i}_rx0_ana_word_iclk_i_515p625m \
                              eth_phy${i}_rx0_ana_dword_iclk_i_515p625m \
                              eth_phy${i}_rx0_asic_dwclk_515p625m \
                        ]

  add_to_clk_list_array [list eth_phy${i}_rx0_ana_word_iclk_i_312p5m \
                              eth_phy${i}_rx0_ana_dword_iclk_i_312p5m \
                              eth_phy${i}_rx0_asic_wclk_312p5m \
                        ]

  add_to_clk_list_array [list eth_phy${i}_rx0_ana_word_iclk_i_312p5m \
                              eth_phy${i}_rx0_ana_dword_iclk_i_312p5m \
                              eth_phy${i}_rx0_asic_dwclk_312p5m \
                              eth_phy${i}_mac_rx_clk_nkr_10g_312p5m \
                        ]

  add_to_clk_list_array [list eth_phy${i}_rx0_ana_word_iclk_i_125m \
                              eth_phy${i}_rx0_ana_dword_iclk_i_125m \
                              eth_phy${i}_rx0_asic_wclk_125m \
                        ]

  add_to_clk_list_array [list eth_phy${i}_rx0_ana_word_iclk_i_125m \
                              eth_phy${i}_rx0_ana_dword_iclk_i_125m \
                              eth_phy${i}_rx0_asic_dwclk_125m \
                              eth_phy${i}_mac_rx_clk_nkr_1g_125m \
                        ]

  add_to_clk_list_array [list eth_phy${i}_rx0_ana_word_iclk_i_125m \
                              eth_phy${i}_rx0_ana_dword_iclk_i_125m \
                              eth_phy${i}_rx0_asic_dwclk_125m \
                              eth_phy${i}_mac_rx_clk_nkr_1g_12p5m \
                        ]

  add_to_clk_list_array [list eth_phy${i}_rx0_ana_word_iclk_i_125m \
                              eth_phy${i}_rx0_ana_dword_iclk_i_125m \
                              eth_phy${i}_rx0_asic_dwclk_125m \
                              eth_phy${i}_mac_rx_clk_nkr_1g_1p25m \
                        ]

  for {set j 1} {$j < 4} {incr j} {
    add_to_clk_list_array [list eth_phy${i}_rx${j}_ana_word_iclk_i_515p625m \
                                eth_phy${i}_rx${j}_ana_dword_iclk_i_515p625m \
                                x_blk_wk${i}/x_eth_wrap/x_xpcs_pma/x_e12mp_phy/pma/rx${j}_asic_wclk \
                          ]

    add_to_clk_list_array [list eth_phy${i}_rx${j}_ana_word_iclk_i_515p625m \
                                eth_phy${i}_rx${j}_ana_dword_iclk_i_515p625m \
                                x_blk_wk${i}/x_eth_wrap/x_xpcs_pma/x_e12mp_phy/pma/rx${j}_asic_dwclk \
                          ]

  }

  add_to_clk_list_array [list eth_phy${i}_rx0_ana_div16p5_clk \
                              eth_phy${i}_rx0_ana_div33_clk \
                        ]
}

# pcie_phy clocks
add_to_clk_list_array [list pcie_phy0_mplla_ana_word_clk_i \
                            pcie_pipe0_clk250_from_mplla \
                            pcie_pipe0_clk125_from_mplla \
                            pcie_pipe0_clk62p5_from_mplla \
                            pclk_250_from_mplla \
                            coreclk_250_from_mplla \
                      ]

add_to_clk_list_array [list pcie_phy0_mplla_ana_word_clk_i \
                            pcie_pipe0_clk250_from_mplla \
                            pcie_pipe0_clk125_from_mplla \
                            pcie_pipe0_clk62p5_from_mplla \
                            pclk_125_from_mplla \
                            coreclk_125_from_mplla \
                      ]

add_to_clk_list_array [list pcie_phy0_mplla_ana_word_clk_i \
                            pcie_pipe0_clk250_from_mplla \
                            pcie_pipe0_clk125_from_mplla \
                            pcie_pipe0_clk62p5_from_mplla \
                            pclk_62p5_from_mplla \
                            coreclk_62p5_from_mplla \
                      ]

add_to_clk_list_array [list pcie_phy0_mpllb_ana_word_clk_i \
                            pcie_pipe0_clk250_from_mpllb \
                            pcie_pipe0_clk125_from_mpllb \
                            pcie_pipe0_clk62p5_from_mpllb \
                            pclk_250_from_mpllb \
                            coreclk_250_from_mpllb \
                      ]

add_to_clk_list_array [list pcie_phy0_mpllb_ana_word_clk_i \
                            pcie_pipe0_clk250_from_mpllb \
                            pcie_pipe0_clk125_from_mpllb \
                            pcie_pipe0_clk62p5_from_mpllb \
                            pclk_125_from_mpllb \
                            coreclk_125_from_mpllb \
                      ]

add_to_clk_list_array [list pcie_phy0_mpllb_ana_word_clk_i \
                            pcie_pipe0_clk250_from_mpllb \
                            pcie_pipe0_clk125_from_mpllb \
                            pcie_pipe0_clk62p5_from_mpllb \
                            pclk_62p5_from_mpllb \
                            coreclk_62p5_from_mpllb \
                      ]
 
add_to_clk_list_array [list x_blk_pcie/x_phy_pcs_e12/u0_phy/phy0/pma/ref_dig_clk_i \
                            pclk_100_from_ref \
                            coreclk_100_from_ref \
                      ]

for {set i 0} {$i < 8} {incr i} {
  set j [expr $i / 4]
  set k [expr $i % 4]

  add_to_clk_list_array [list pcie_phy_rx${i}_ana_word_iclk_i \
                              pcie_phy_rx${i}_ana_dword_iclk_i \
                              x_blk_pcie/x_phy_pcs_e12/u0_phy/phy${j}/pma/rx${k}_asic_wclk \
                        ]

  add_to_clk_list_array [list pcie_phy_rx${i}_ana_word_iclk_i \
                              pcie_phy_rx${i}_ana_dword_iclk_i \
                              x_blk_pcie/x_phy_pcs_e12/u0_phy/phy${j}/pma/rx${k}_asic_dwclk \
                        ]
}

# clk_gen clocks
add_to_clk_list_array [list CLK_PLL_250M \
                            CLK_SPI \
                      ]

add_to_clk_list_array [list CLK_RMII_50M \
                            CLK_RMII_25M \
                      ]

add_to_clk_list_array [list CLK_MNG_250M \
                            CLK_MNG_MD \
                      ]

add_to_clk_list_array [list CLK_PLL_2000M \
                            CLK_PLL_500M \
                      ]

add_to_clk_list_array [list CLK_PLL_500M \
                            CLK_PLL_250M \
                      ]

add_to_clk_list_array [list CLK_PLL_500M \
                            CLK_PLL_125M \
                      ]

add_to_clk_list_array [list CLK_PLL_500M \
                            CLK_PLL_25M \
                      ]

chk_clk_relation
