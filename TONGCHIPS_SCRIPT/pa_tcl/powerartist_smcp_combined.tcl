##########################
##### Select simulation steps ########
##########################
set ELABORATE 1
set VECTOR    1
set AVERAGE   1
set TIMEBASE  0
set REDUCE    0

##########################
##### Design Data ########
##########################
#SMCP top
set design_top         SMCP_system_wrapper 
set design_list        SMCP_system_wrapper_vcs_filelist_for_syn
set waveform_file      test.fsdb
set waveform_top       tb_top.u_dut.x_smcp_system_wrapper


#set pa_start_time            1000ns
#set pa_finish_time           64000ns
#set activity_interval_size   25ns
#set activity_interval_num    2520
#set timebase_interval_cycles 10     

set pa_start_time            44000ns
set pa_finish_time           45000ns
set activity_interval_size   25ns
set activity_interval_num    40
set timebase_interval_cycles 10     

#set pa_start_time            25000ns
#set pa_finish_time           40000ns
#set activity_interval_size   25ns
#set activity_interval_num    600
#set timebase_interval_cycles 10     


##########################
##### Library Data #######
##########################
#
if {[llength $argv] > 0} {
    set arg [lindex $argv 0]
    if {$arg == "scen=tp"} {
set std_libraries {
    /foundry/TSMC6nm/STD_CELL/release/tcbn06_bwph240l11p57cpd_base_ulvt_100a/0F45001_20210318/TSMCHOME/digital/Front_End/timing_power_noise/CCS/tcbn06_bwph240l11p57cpd_base_ulvt_100a/tcbn06_bwph240l11p57cpd_base_ulvttt_0p75v_85c_typical_ccs.lib.gz
    /foundry/TSMC6nm/STD_CELL/release/tcbn06_bwph240l11p57cpd_base_lvt_100a/0F45001_20210318/TSMCHOME/digital/Front_End/timing_power_noise/CCS/tcbn06_bwph240l11p57cpd_base_lvt_100a/tcbn06_bwph240l11p57cpd_base_lvttt_0p75v_85c_typical_ccs.lib.gz
    /foundry/TSMC6nm/STD_CELL/release/tcbn06_bwph240l11p57cpd_base_svt_100a/0F45001_20210318/TSMCHOME/digital/Front_End/timing_power_noise/CCS/tcbn06_bwph240l11p57cpd_base_svt_100a/tcbn06_bwph240l11p57cpd_base_svttt_0p75v_85c_typical_ccs.lib.gz
}
set mem_libraries {
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7sbsvtb2048x64m8wbzhodxcpl/CCS/ts1n7sbsvtb2048x64m8wbzhodxcpl_tt_0p750v_0p750v_85c_typical.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7sbsvtb1024x64m4wbzhodxcpl/CCS/ts1n7sbsvtb1024x64m4wbzhodxcpl_tt_0p750v_0p750v_85c_typical.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts3n7lvta8192x32m16bzo_acb7feb9_0_0/CCS/ts3n7lvta8192x32m16bzo_acb7feb9_0_0_tt_0p750v_85c_typical.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7sbsvtb512x32m4wbzhodxcpl/CCS/ts1n7sbsvtb512x32m4wbzhodxcpl_tt_0p750v_0p750v_85c_typical.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts7n7svta64x32m1wbzhocp/CCS/ts7n7svta64x32m1wbzhocp_tt_0p750v_85c_typical.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hslvta1024x72m4wbzhocp/CCS/ts1n7hslvta1024x72m4wbzhocp_tt_0p750v_85c_typical.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hslvta1024x39m4wbzhocp/CCS/ts1n7hslvta1024x39m4wbzhocp_tt_0p750v_85c_typical.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7sblvta1024x16m4wbzhocp/CCS/ts1n7sblvta1024x16m4wbzhocp_tt_0p750v_85c_typical.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts5n7lvta512x44m4wbzhocp/CCS/ts5n7lvta512x44m4wbzhocp_tt_0p750v_85c_typical.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts5n7lvta512x46m4wbzhocp/CCS/ts5n7lvta512x46m4wbzhocp_tt_0p750v_85c_typical.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts5n7lvta256x51m2wbzhocp/CCS/ts5n7lvta256x51m2wbzhocp_tt_0p750v_85c_typical.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts5n7lvta256x57m2wbzhocp/CCS/ts5n7lvta256x57m2wbzhocp_tt_0p750v_85c_typical.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts7n7lvta32x140m1wbzhocp/CCS/ts7n7lvta32x140m1wbzhocp_tt_0p750v_85c_typical.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hsulvta1024x72m4wbzhocp/CCS/ts1n7hsulvta1024x72m4wbzhocp_tt_0p750v_85c_typical.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hsulvta1024x39m4wbzhocp/CCS/ts1n7hsulvta1024x39m4wbzhocp_tt_0p750v_85c_typical.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hsulvta1024x16m4wbzhocp/CCS/ts1n7hsulvta1024x16m4wbzhocp_tt_0p750v_85c_typical.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hsulvta512x45m2wbzhocp/CCS/ts1n7hsulvta512x45m2wbzhocp_tt_0p750v_85c_typical.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hsulvta512x46m2wbzhocp/CCS/ts1n7hsulvta512x46m2wbzhocp_tt_0p750v_85c_typical.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hsulvta512x43m2wbzhocp/CCS/ts1n7hsulvta512x43m2wbzhocp_tt_0p750v_85c_typical.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hsulvta512x15m2wbzhocp/CCS/ts1n7hsulvta512x15m2wbzhocp_tt_0p750v_85c_typical.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hslvta256x51m2wbzhocp/CCS/ts1n7hslvta256x51m2wbzhocp_tt_0p750v_85c_typical.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hslvta256x57m2wbzhocp/CCS/ts1n7hslvta256x57m2wbzhocp_tt_0p750v_85c_typical.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hslvta64x140m2wbzhocp/CCS/ts1n7hslvta64x140m2wbzhocp_tt_0p750v_85c_typical.lib
}
set macro_libraries {
    /foundry/TSMC6nm/TSMC7nm/release/mem/tef07f128x32hd18_phrm_130a/0L39003_20210302/TSMCHOME/efuse/Front_End/timing_power_noise/NLDM/tef07f128x32hd18_phrm_120c/tef07f128x32hd18_phrm_120c_tt0p750v1p800v85c.lib
}
    } elseif {$arg == "scen=wst"} {        
set std_libraries {
    /foundry/TSMC6nm/STD_CELL/release/tcbn06_bwph240l11p57cpd_base_ulvt_100a/0F45001_20210318/TSMCHOME/digital/Front_End/timing_power_noise/CCS/tcbn06_bwph240l11p57cpd_base_ulvt_100a/tcbn06_bwph240l11p57cpd_base_ulvtffgnp_0p825v_125c_cbest_CCbest_T_ccs.lib.gz
    /foundry/TSMC6nm/STD_CELL/release/tcbn06_bwph240l11p57cpd_base_lvt_100a/0F45001_20210318/TSMCHOME/digital/Front_End/timing_power_noise/CCS/tcbn06_bwph240l11p57cpd_base_lvt_100a/tcbn06_bwph240l11p57cpd_base_lvtffgnp_0p825v_125c_cbest_CCbest_T_ccs.lib.gz
    /foundry/TSMC6nm/STD_CELL/release/tcbn06_bwph240l11p57cpd_base_svt_100a/0F45001_20210318/TSMCHOME/digital/Front_End/timing_power_noise/CCS/tcbn06_bwph240l11p57cpd_base_svt_100a/tcbn06_bwph240l11p57cpd_base_svtffgnp_0p825v_125c_cbest_CCbest_T_ccs.lib.gz
}
set mem_libraries {
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7sbsvtb2048x64m8wbzhodxcpl/CCS/ts1n7sbsvtb2048x64m8wbzhodxcpl_ffgnp_0p825v_0p825v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7sbsvtb1024x64m4wbzhodxcpl/CCS/ts1n7sbsvtb1024x64m4wbzhodxcpl_ffgnp_0p825v_0p825v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts3n7lvta8192x32m16bzo_acb7feb9_0_0/CCS/ts3n7lvta8192x32m16bzo_acb7feb9_0_0_ffgnp_0p825v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7sbsvtb512x32m4wbzhodxcpl/CCS/ts1n7sbsvtb512x32m4wbzhodxcpl_ffgnp_0p825v_0p825v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts7n7svta64x32m1wbzhocp/CCS/ts7n7svta64x32m1wbzhocp_ffgnp_0p825v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hslvta1024x72m4wbzhocp/CCS/ts1n7hslvta1024x72m4wbzhocp_ffgnp_0p825v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hslvta1024x39m4wbzhocp/CCS/ts1n7hslvta1024x39m4wbzhocp_ffgnp_0p825v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7sblvta1024x16m4wbzhocp/CCS/ts1n7sblvta1024x16m4wbzhocp_ffgnp_0p825v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts5n7lvta512x44m4wbzhocp/CCS/ts5n7lvta512x44m4wbzhocp_ffgnp_0p825v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts5n7lvta512x46m4wbzhocp/CCS/ts5n7lvta512x46m4wbzhocp_ffgnp_0p825v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts5n7lvta256x51m2wbzhocp/CCS/ts5n7lvta256x51m2wbzhocp_ffgnp_0p825v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts5n7lvta256x57m2wbzhocp/CCS/ts5n7lvta256x57m2wbzhocp_ffgnp_0p825v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts7n7lvta32x140m1wbzhocp/CCS/ts7n7lvta32x140m1wbzhocp_ffgnp_0p825v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hsulvta1024x72m4wbzhocp/CCS/ts1n7hsulvta1024x72m4wbzhocp_ffgnp_0p825v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hsulvta1024x39m4wbzhocp/CCS/ts1n7hsulvta1024x39m4wbzhocp_ffgnp_0p825v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hsulvta1024x16m4wbzhocp/CCS/ts1n7hsulvta1024x16m4wbzhocp_ffgnp_0p825v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hsulvta512x45m2wbzhocp/CCS/ts1n7hsulvta512x45m2wbzhocp_ffgnp_0p825v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hsulvta512x46m2wbzhocp/CCS/ts1n7hsulvta512x46m2wbzhocp_ffgnp_0p825v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hsulvta512x43m2wbzhocp/CCS/ts1n7hsulvta512x43m2wbzhocp_ffgnp_0p825v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hsulvta512x15m2wbzhocp/CCS/ts1n7hsulvta512x15m2wbzhocp_ffgnp_0p825v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hslvta256x51m2wbzhocp/CCS/ts1n7hslvta256x51m2wbzhocp_ffgnp_0p825v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hslvta256x57m2wbzhocp/CCS/ts1n7hslvta256x57m2wbzhocp_ffgnp_0p825v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hslvta64x140m2wbzhocp/CCS/ts1n7hslvta64x140m2wbzhocp_ffgnp_0p825v_125c_cbest_ccbest.lib
}
set macro_libraries {
    /foundry/TSMC6nm/TSMC7nm/release/mem/tef07f128x32hd18_phrm_130a/0L39003_20210302/TSMCHOME/efuse/Front_End/timing_power_noise/NLDM/tef07f128x32hd18_phrm_120c/tef07f128x32hd18_phrm_120c_ffgnp0p825v1p980v125c.lib
}
    } else {
        puts "Illegal scenario! Use scen=tp or scen=wst"
        exit 1
    }
} else {
    puts "No scenario specified! Use scen=tp or scen=wst"
    exit 1
}


foreach std_library   $std_libraries {
    ReadLibrary -name $std_library
}
foreach mem_library   $mem_libraries {
    ReadLibrary -name $mem_library
}
foreach macro_library $macro_libraries {
    ReadLibrary -name $macro_library
}



if {[llength $argv] > 0} {
    set arg [lindex $argv 0]
    if {$arg == "scen=tp"} {
        pa_set wireload_library tcbn06_bwph240l11p57cpd_base_lvttt_0p75v_85c_typical_ccs
    } elseif {$arg == "scen=wst"} {
        pa_set wireload_library tcbn06_bwph240l11p57cpd_base_lvtffgnp_0p825v_125c_cbest_CCbest_T_ccs
    } else {
        puts "Illegal scenario! Use scen=tp or scen=wst"
        exit 1
    }
} else {
    puts "No scenario specified! Use scen=tp or scen=wst"
    exit 1
}

SetVoltageThreshold -group ULVT -pattern {*CPDULVT}
SetVoltageThreshold -group LVT  -pattern {*CPDLVT}
SetVoltageThreshold -group SVT  -pattern {*CPDSVT}
SetVT -mode percentage -instance {*} -vt_group {ULVT:5 LVT:95 SVT:0}

set clock_list {
    $design_top.clk_smcp_scp_bus
    $design_top.clk_smcp_plic_event_800m_sync
    $design_top.clk_smcp_plic_fatal_800m_sync
    $design_top.clk_smcp_nc_noc_800m_sync
    $design_top.clk_smcp_scp_trace_800m_sync
    $design_top.clk_smcp_scp_ctm_800m_sync
    $design_top.clk_smcp_sram_scp_600m
    $design_top.clk_smcp_sram_mcp_600m_sync
    $design_top.clk_smcp_spinlock_600m_sync
    $design_top.clk_smcp_spi0_600m_sync
    $design_top.clk_smcp_spi1_600m_sync
    $design_top.clk_smcp_dma_600m_sync
    $design_top.clk_smcp_bridge1_mcp_i3c_m_core_clk_600m_sync
    $design_top.clk_smcp_bridge1_scp_i3c0_m_core_clk_600m_sync
    $design_top.clk_smcp_bridge1_scp_i3c1_m_core_clk_600m_sync
    $design_top.clk_smcp_bridge1_scp_i3c2_m_core_clk_600m_sync
    $design_top.clk_smcp_bridge1_scp_i3c3_m_core_clk_600m_sync
    $design_top.clk_smcp_bridge1_scp_i3c4_m_core_clk_600m_sync
    $design_top.clk_smcp_bridge1_scp_i3c5_m_core_clk_600m_sync
    $design_top.clk_smcp_bridge1_scp_i3c6_m_core_clk_600m_sync
    $design_top.clk_smcp_bridge1_scp_i3c7_m_core_clk_600m_sync
    $design_top.clk_smcp_bridge_r_i3c_m_core_clk_600m_sync
    $design_top.clk_smcp_bridge1_mcp_uart2_pclk_300m_sync
    $design_top.clk_smcp_bridge0_scp_cmu_pclk_300m_sync
    $design_top.clk_smcp_bridge0_scp_rmu_pclk_300m_sync
    $design_top.clk_smcp_bridge0_scp_muxpin_pclk_300m_sync
    $design_top.clk_smcp_bridge0_scp_uart_pclk_300m_sync
    $design_top.clk_smcp_bridge1_scp_i2c0_m_pclk_300m_sync
    $design_top.clk_smcp_bridge1_scp_i2c1_m_pclk_300m_sync
    $design_top.clk_smcp_bridge1_scp_i2c2_m_pclk_300m_sync
    $design_top.clk_smcp_bridge1_scp_i2c3_m_pclk_300m_sync
    $design_top.clk_smcp_bridge1_scp_i2c4_m_pclk_300m_sync
    $design_top.clk_smcp_bridge1_scp_i2c5_m_pclk_300m_sync
    $design_top.clk_smcp_bridge1_scp_i2c6_m_pclk_300m_sync
    $design_top.clk_smcp_bridge1_scp_i2c7_m_pclk_300m_sync
    $design_top.clk_smcp_bridge1_scp_i3c0_m_pclk_300m_sync
    $design_top.clk_smcp_bridge0_scp_300m_sync
    $design_top.clk_smcp_bridge1_scp_300m_sync
    $design_top.clk_smcp_bridge1_scp_i3c1_m_pclk_300m_sync
    $design_top.clk_smcp_bridge2_scp_300m_sync
    $design_top.clk_smcp_bridge_r_300m_sync
    $design_top.clk_smcp_bridge1_scp_i3c2_m_pclk_300m_sync
    $design_top.clk_smcp_bridge1_scp_i3c3_m_pclk_300m_sync
    $design_top.clk_smcp_bridge1_scp_i3c4_m_pclk_300m_sync
    $design_top.clk_smcp_bridge0_mcp_uart_pclk_300m_sync
    $design_top.clk_smcp_bridge1_scp_i3c5_m_pclk_300m_sync
    $design_top.clk_smcp_bridge0_mcp_gpio_pclk_300m_sync
    $design_top.clk_smcp_bridge1_mcp_i2c_m_pclk_300m_sync
    $design_top.clk_smcp_bridge1_scp_i3c6_m_pclk_300m_sync
    $design_top.clk_smcp_bridge1_mcp_i2c_s_pclk_300m_sync
    $design_top.clk_smcp_bridge1_mcp_i3c_m_pclk_300m_sync
    $design_top.clk_smcp_bridge1_scp_i3c7_m_pclk_300m_sync
    $design_top.clk_smcp_bridge0_mcp_300m_sync
    $design_top.clk_smcp_bridge1_mcp_300m_sync
    $design_top.clk_smcp_bridge2_scp_pmbus0_pclk_300m_sync
    $design_top.clk_smcp_bridge2_scp_pmbus1_pclk_300m_sync
    $design_top.clk_smcp_bridge2_scp_pmbus2_pclk_300m_sync
    $design_top.clk_smcp_bridge2_scp_pmbus3_pclk_300m_sync
    $design_top.clk_smcp_bridge2_scp_pmbus4_pclk_300m_sync
    $design_top.clk_smcp_bridge2_scp_pmbus5_pclk_300m_sync
    $design_top.clk_smcp_bridge2_scp_pwm_pclk_300m_sync
    $design_top.clk_smcp_bridge2_scp_timer_global_pclk_300m_sync
    $design_top.clk_smcp_bridge2_scp_gpio0_pclk_300m_sync
    $design_top.clk_smcp_bridge2_scp_gpio1_pclk_300m_sync
    $design_top.clk_smcp_bridge_r_i2c_m_pclk_300m_sync
    $design_top.clk_smcp_bridge_r_i2c_s_pclk_300m_sync
    $design_top.clk_smcp_bridge_r_i3c_m_pclk_300m_sync
    $design_top.clk_smcp_bridge1_mcp_i3c_s_pclk_300m_sync
    $design_top.clk_smcp_bridge1_mcp_smbus_m_pclk_300m_sync
    $design_top.clk_smcp_bridge_r_i3c_s_pclk_300m_sync
    $design_top.clk_smcp_bridge_r_timer_pclk_300m_sync
    $design_top.clk_smcp_bridge1_mcp_smbus_s_pclk_300m_sync
    $design_top.clk_smcp_bridge_r_uart0_pclk_300m_sync
    $design_top.clk_smcp_bridge_r_uart1_pclk_300m_sync
    $design_top.clk_smcp_bridge_r_uart2_pclk_300m_sync
    $design_top.clk_smcp_bridge_r_uart3_pclk_300m_sync
    $design_top.clk_smcp_bridge1_mcp_uart0_pclk_300m_sync
    $design_top.clk_smcp_bridge1_mcp_uart1_pclk_300m_sync
    $design_top.refclk_occ
    $design_top.clk_smcp_rom_scp_500m_sync
    $design_top.clk_smcp_scp_core_1p6g
    $design_top.clk_smcp_bridge2_scp_iopmp_jtag_pclk_300m_sync
    $design_top.clk_smcp_bridge2_scp_timer_global_500m_sync
    $design_top.SMCP_SCP_system_0.U_SCP_cluster_top.u_cc_top.u_cc.clk_tmr
    $design_top.SMCP_SUB_CRG_0.clk_smcp_bridge0_scp_300m
    $design_top.SMCP_SUB_CRG_0.clk_smcp_bridge1_scp_300m
    $design_top.SMCP_SUB_CRG_0.clk_smcp_bridge2_scp_300m
    $design_top.clk_smcp_bridge0_scp_sys_cfg_pclk_300m_sync
}

##########################
pa_set top                  $design_top
pa_set activity_file        $waveform_file
pa_set top_instance         $waveform_top
pa_set verilog_startup_file $design_list

##########################
### Elaborate Design #####
##########################
pa_set system_verilog true
pa_set elaborate_auto_black_box true
pa_set scenario_file $design_top.scn

##########################
#### Vector Analysis #####
##########################
DefineGroup group_top $design_top
pa_set activity_waveform_group_list { group_top }
pa_set activity_waveform_graph_type frequency_per_interval
pa_set activity_waveform_interval_size $activity_interval_size
pa_set activity_waveform_number_of_intervals $activity_interval_num
pa_set activity_waveform_start_time $pa_start_time

##########################
#### Power Analysis  #####
##########################
## Set Clock Tree ##
set root_clock_buffer   CKBD10BWP240H11P57CPDULVT 
set bran_clock_buffer   CKBD10BWP240H11P57CPDULVT
set leaf_clock_buffer   CKBD10BWP240H11P57CPDULVT

if {[llength $argv] > 0} {
    set arg [lindex $argv 0]
    if {$arg == "scen=tp"} {
        SetClockGatingStyle -clock_cell_attribute latch_posedge_precontrol -min_bit_width 4 -max_bit_width 32 -gating_cells {tcbn06_bwph240l11p57cpd_base_ulvttt_0p75v_85c_typical_ccs:CKLNQD4BWP240H11P57CPDULVT}
	SetClockBuffer -type root   -name $root_clock_buffer -library tcbn06_bwph240l11p57cpd_base_ulvttt_0p75v_85c_typical_ccs -fanout 4
	SetClockBuffer -type branch -name $bran_clock_buffer -library tcbn06_bwph240l11p57cpd_base_ulvttt_0p75v_85c_typical_ccs -fanout 4
	SetClockBuffer -type leaf   -name $leaf_clock_buffer -library tcbn06_bwph240l11p57cpd_base_ulvttt_0p75v_85c_typical_ccs -fanout 4
    } elseif {$arg == "scen=wst"} {
        SetClockGatingStyle -clock_cell_attribute latch_posedge_precontrol -min_bit_width 4 -max_bit_width 32 -gating_cells {tcbn06_bwph240l11p57cpd_base_ulvtffgnp_0p825v_125c_cbest_CCbest_T_ccs:CKLNQD4BWP240H11P57CPDULVT}
	SetClockBuffer -type root   -name $root_clock_buffer -library tcbn06_bwph240l11p57cpd_base_ulvtffgnp_0p825v_125c_cbest_CCbest_T_ccs -fanout 4
	SetClockBuffer -type branch -name $bran_clock_buffer -library tcbn06_bwph240l11p57cpd_base_ulvtffgnp_0p825v_125c_cbest_CCbest_T_ccs -fanout 4
	SetClockBuffer -type leaf   -name $leaf_clock_buffer -library tcbn06_bwph240l11p57cpd_base_ulvtffgnp_0p825v_125c_cbest_CCbest_T_ccs -fanout 4
    } else {
        puts "Illegal scenario! Use scen=tp or scen=wst"
        exit 1
    }
} else {
    puts "No scenario specified! Use scen=tp or scen=wst"
    exit 1
}

set primary_clock $design_top.clk_smcp_scp_core_1p6g
#foreach input_clock $clock_list {
#    SetClockNet -name $design_top.$input_clock -mode infer -gate_clock true -topology tree
#}



SetClockNet -name $design_top.clk_smcp_scp_bus -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_plic_event_800m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_plic_fatal_800m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_nc_noc_800m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_scp_trace_800m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_scp_ctm_800m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_sram_scp_600m -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_sram_mcp_600m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_spinlock_600m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_spi0_600m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_spi1_600m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_dma_600m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_mcp_i3c_m_core_clk_600m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_scp_i3c0_m_core_clk_600m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_scp_i3c1_m_core_clk_600m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_scp_i3c2_m_core_clk_600m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_scp_i3c3_m_core_clk_600m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_scp_i3c4_m_core_clk_600m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_scp_i3c5_m_core_clk_600m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_scp_i3c6_m_core_clk_600m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_scp_i3c7_m_core_clk_600m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge_r_i3c_m_core_clk_600m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_mcp_uart2_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge0_scp_cmu_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge0_scp_rmu_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge0_scp_muxpin_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge0_scp_uart_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_scp_i2c0_m_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_scp_i2c1_m_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_scp_i2c2_m_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_scp_i2c3_m_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_scp_i2c4_m_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_scp_i2c5_m_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_scp_i2c6_m_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_scp_i2c7_m_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_scp_i3c0_m_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge0_scp_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_scp_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_scp_i3c1_m_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge2_scp_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge_r_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_scp_i3c2_m_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_scp_i3c3_m_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_scp_i3c4_m_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge0_mcp_uart_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_scp_i3c5_m_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge0_mcp_gpio_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_mcp_i2c_m_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_scp_i3c6_m_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_mcp_i2c_s_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_mcp_i3c_m_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_scp_i3c7_m_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge0_mcp_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_mcp_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge2_scp_pmbus0_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge2_scp_pmbus1_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge2_scp_pmbus2_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge2_scp_pmbus3_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge2_scp_pmbus4_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge2_scp_pmbus5_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge2_scp_pwm_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge2_scp_timer_global_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge2_scp_gpio0_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge2_scp_gpio1_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge_r_i2c_m_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge_r_i2c_s_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge_r_i3c_m_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_mcp_i3c_s_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_mcp_smbus_m_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge_r_i3c_s_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge_r_timer_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_mcp_smbus_s_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge_r_uart0_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge_r_uart1_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge_r_uart2_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge_r_uart3_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_mcp_uart0_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge1_mcp_uart1_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.refclk_occ -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_rom_scp_500m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_scp_core_1p6g -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge2_scp_iopmp_jtag_pclk_300m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge2_scp_timer_global_500m_sync -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.SMCP_SCP_system_0.U_SCP_cluster_top.u_cc_top.u_cc.clk_tmr -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.SMCP_SUB_CRG_0.clk_smcp_bridge0_scp_300m -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.SMCP_SUB_CRG_0.clk_smcp_bridge1_scp_300m -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.SMCP_SUB_CRG_0.clk_smcp_bridge2_scp_300m -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_smcp_bridge0_scp_sys_cfg_pclk_300m_sync -mode infer -gate_clock true -topology tree










## Set Buffer Tree Data##
set root_highfan_buffer BUFFD8BWP240H11P57CPDLVT
set bran_highfan_buffer BUFFD8BWP240H11P57CPDLVT
set leaf_highfan_buffer BUFFD8BWP240H11P57CPDULVT


if {[llength $argv] > 0} {
    set arg [lindex $argv 0]
    if {$arg == "scen=tp"} {
	SetBuffer -type root   -name $root_highfan_buffer -library tcbn06_bwph240l11p57cpd_base_lvttt_0p75v_85c_typical_ccs -fanout 32
	SetBuffer -type branch -name $bran_highfan_buffer -library tcbn06_bwph240l11p57cpd_base_lvttt_0p75v_85c_typical_ccs -fanout 32
	SetBuffer -type leaf   -name $leaf_highfan_buffer -library tcbn06_bwph240l11p57cpd_base_ulvttt_0p75v_85c_typical_ccs -fanout 32
    } elseif {$arg == "scen=wst"} {
        SetBuffer -type root   -name $root_highfan_buffer -library tcbn06_bwph240l11p57cpd_base_lvtffgnp_0p825v_125c_cbest_CCbest_T_ccs -fanout 32
	SetBuffer -type branch -name $bran_highfan_buffer -library tcbn06_bwph240l11p57cpd_base_lvtffgnp_0p825v_125c_cbest_CCbest_T_ccs -fanout 32
	SetBuffer -type leaf   -name $leaf_highfan_buffer -library tcbn06_bwph240l11p57cpd_base_ulvtffgnp_0p825v_125c_cbest_CCbest_T_ccs -fanout 32

    } else {
        puts "Illegal scenario! Use scen=tp or scen=wst"
        exit 1
    }
} else {
    puts "No scenario specified! Use scen=tp or scen=wst"
    exit 1
}


## Set Glitch ##
## FIXME
pa_set enhanced_glitch_analysis       true
pa_set enhanced_glitch_max_activity   4.0
pa_set enhanced_glitch_toggle_scaling 0.25 

## Common Settings for Power Analysis ##
#FIXME
pa_set max_clock_depth 1000
pa_set finish_time $pa_finish_time
pa_set start_time  $pa_start_time
pa_set save_clock_trees_netlist true
pa_set use_existing_gaf true
pa_set gaf_file $design_top.gaf
pa_set compress_gaf true

####Read SPEF file####
#ReadParasitics -path $design_top -file $spef_file

## Average Power Analysis Settings ##
pa_set default_transition_time 50e-12
pa_set default_clock_transition_time 30e-12
pa_set default_output_load 40e-15
pa_set average_report_options agip
pa_set average_write_power_db true
pa_set detailed_vertical_report true
pa_set vertical_report_instances $design_top

## Time-based Power Analysis Settings ##
pa_set reference_clock $primary_clock
pa_set num_clock_cycles $timebase_interval_cycles
pa_set active_edge positive
pa_set time_based_write_power_db true

## Start to run ##
if { $ELABORATE==1 } {
    pa_set elaborate_log $design_top.Elaborate.log
    pa_set power_db_name $design_top.Elaborate.pdb
    Elaborate
}

if { $VECTOR==1 } {
    pa_set fsdb_output_file $design_top.activity.fsdb
    pa_set ptcl_output_file $design_top.activity.ptcl
    pa_set activity_waveform_log $design_top.Activity.log
    GenerateActivityWaveforms
}

if { $AVERAGE==1 } {
    pa_set analysis_type average
    pa_set power_db_name $design_top.AveragePower.pdb
    pa_set average_report_file $design_top.AveragePower.rpt
    pa_set average_write_power_db true
    pa_set calculate_log $design_top.AveragePower.log
    CalculatePower
}

if { $TIMEBASE==1 } {
    pa_set analysis_type time_based
    pa_set fsdb_output_file $design_top.timebase.fsdb
    pa_set ptcl_output_file $design_top.TimeBasedPower.ptcl
    pa_set power_db_name $design_top.TimeBasePower.pdb
    pa_set time_based_report_file $design_top.TimeBasedPower.rpt
    pa_set time_based_write_power_db true
    pa_set calculate_log $design_top.TimeBasePower.log
    CalculatePower
}

if { $REDUCE==1 } {
    pa_set reduction_report_file $design_top.Reduce.srpt
    pa_set reduction_overwrite_power_db true
    pa_set power_db_name $design_top.Reduce.pdb
    pa_set reduction_log $design_top.Reduce.log
    ReducePower
}

exit
