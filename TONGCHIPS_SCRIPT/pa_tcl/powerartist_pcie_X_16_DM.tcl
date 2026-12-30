##########################
##### Select simulation steps ########
##########################
set ELABORATE 0
set CGR	      1
set VECTOR    0
set AVERAGE   0
set TIMEBASE  0
set REDUCE    0

##########################
##### Design Data ########
##########################
set design_top         X_16_DM_ide_wrap
set design_list        /project/iod/vast/de/workspace/tyler.xu/pa/pcie_snps/pcie/design/filelist/X_16_DM_ide_wrap_vcs_filelist_for_syn
set waveform_file      ./test_00.fsdb
set waveform_top       tb_top.dm_dut

#set sdc_file
#set upf_file
#set spef_file                       # used for gate-level designs that are placed and routed

set pa_start_time            1000ns
set pa_finish_time           151000ns
set activity_start_time      92400ns
set activity_interval_size   25ns
set activity_interval_num    40
set timebase_interval_cycles 10


##########################
##### Library Data #######
##########################
set std_libraries {
    /foundry/TSMC6nm/STD_CELL/release/tcbn06_bwph240l11p57cpd_base_ulvt_100a/0F45001_20210318/TSMCHOME/digital/Front_End/timing_power_noise/CCS/tcbn06_bwph240l11p57cpd_base_ulvt_100a/tcbn06_bwph240l11p57cpd_base_ulvttt_0p75v_85c_typical_ccs.lib.gz
    /foundry/TSMC6nm/STD_CELL/release/tcbn06_bwph240l11p57cpd_base_lvt_100a/0F45001_20210318/TSMCHOME/digital/Front_End/timing_power_noise/CCS/tcbn06_bwph240l11p57cpd_base_lvt_100a/tcbn06_bwph240l11p57cpd_base_lvttt_0p75v_85c_typical_ccs.lib.gz
    /foundry/TSMC6nm/STD_CELL/release/tcbn06_bwph240l11p57cpd_base_svt_100a/0F45001_20210318/TSMCHOME/digital/Front_End/timing_power_noise/CCS/tcbn06_bwph240l11p57cpd_base_svt_100a/tcbn06_bwph240l11p57cpd_base_svttt_0p75v_85c_typical_ccs.lib.gz
}
set mem_libraries {
        /foundry/TSMC6nm/TSMC7nm/release/mem/tef07f128x32hd18_phrm_130a/0L39003_20210302/TSMCHOME/efuse/Front_End/timing_power_noise/NLDM/tef07f128x32hd18_phrm_120c/tef07f128x32hd18_phrm_120c_ssgnp0p675v1p620vm40c.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta1024x72m4fwbzhocp/CCS/ts6n7ulvta1024x72m4fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta512x72m4fwbzhocp/CCS/ts6n7ulvta512x72m4fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta1024x10m4fwbzhocp/CCS/ts6n7ulvta1024x10m4fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta512x10m4fwbzhocp/CCS/ts6n7ulvta512x10m4fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta64x144m2fwbzhocp/CCS/ts6n7ulvta64x144m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta64x49m2fwbzhocp/CCS/ts6n7ulvta64x49m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta32x288m1fwbzhocp/CCS/ts6n7ulvta32x288m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta32x236m1fwbzhocp/CCS/ts6n7ulvta32x236m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta256x72m4fwbzhocp/CCS/ts6n7ulvta256x72m4fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta1024x11m4fwbzhocp/CCS/ts6n7ulvta1024x11m4fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta256x11m4fwbzhocp/CCS/ts6n7ulvta256x11m4fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta128x288m1fwbzhocp/CCS/ts6n7ulvta128x288m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta128x286m1fwbzhocp/CCS/ts6n7ulvta128x286m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta64x115m2fwbzhocp/CCS/ts6n7ulvta64x115m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta40x144m1fwbzhocp/CCS/ts6n7ulvta40x144m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta64x127m2fwbzhocp/CCS/ts6n7ulvta64x127m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7lvta32x64m1fwbzhocp/CCS/ts6n7lvta32x64m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7lvta128x128m1fwbzhocp/CCS/ts6n7lvta128x128m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7lvta128x96m1fwbzhocp/CCS/ts6n7lvta128x96m1fwbzhocp_tt_0p750v_85c_typical.lib
        /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7lvta256x90m1fwbzhocp/CCS/ts6n7lvta256x90m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta512x144m2fwbzhocp/CCS/ts6n7ulvta512x144m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7lvta1024x17m4fwbzhocp/CCS/ts6n7lvta1024x17m4fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta256x144m2fwbzhocp/CCS/ts6n7ulvta256x144m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta256x71m2fwbzhocp/CCS/ts6n7ulvta256x71m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7lvta256x152m1fwbzhocp/CCS/ts6n7lvta256x152m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7lvta64x152m1fwbzhocp/CCS/ts6n7lvta64x152m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta512x143m2fwbzhocp/CCS/ts6n7ulvta512x143m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta280x143m2fwbzhocp/CCS/ts6n7ulvta280x143m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta512x8m2fwbzhocp/CCS/ts6n7ulvta512x8m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta280x8m2fwbzhocp/CCS/ts6n7ulvta280x8m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta256x264m1fwbzhocp/CCS/ts6n7ulvta256x264m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta200x264m1fwbzhocp/CCS/ts6n7ulvta200x264m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts1n7sblvta496x168m2wbzhocp/CCS/ts1n7sblvta496x168m2wbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7lvta512x15m2fwbzhocp/CCS/ts6n7lvta512x15m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta32x50m1fwbzhocp/CCS/ts6n7ulvta32x50m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta32x96m1fwbzhocp/CCS/ts6n7ulvta32x96m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta512x15m2fwbzhocp/CCS/ts6n7ulvta512x15m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta256x15m2fwbzhocp/CCS/ts6n7ulvta256x15m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta40x288m1fwbzhocp/CCS/ts6n7ulvta40x288m1fwbzhocp_tt_0p750v_85c_typical.lib
        /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta32x272m1fwbzhocp/CCS/ts6n7ulvta32x272m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta256x288m1fwbzhocp/CCS/ts6n7ulvta256x288m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7lvta1024x16m4fwbzhocp/CCS/ts6n7lvta1024x16m4fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta256x81m2fwbzhocp/CCS/ts6n7ulvta256x81m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta288x144m2fwbzhocp/CCS/ts6n7ulvta288x144m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta288x8m2fwbzhocp/CCS/ts6n7ulvta288x8m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta216x143m2fwbzhocp/CCS/ts6n7ulvta216x143m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta216x8m2fwbzhocp/CCS/ts6n7ulvta216x8m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta72x264m1fwbzhocp/CCS/ts6n7ulvta72x264m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts1n7hssvta448x144m2wbzhocp/CCS/ts1n7hssvta448x144m2wbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts1n7hssvta448x29m2wbzhocp/CCS/ts1n7hssvta448x29m2wbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta32x70m1fwbzhocp/CCS/ts6n7ulvta32x70m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta32x120m1fwbzhocp/CCS/ts6n7ulvta32x120m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta640x72m4fwbzhocp/CCS/ts6n7ulvta640x72m4fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta640x23m4fwbzhocp/CCS/ts6n7ulvta640x23m4fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta64x17m2fwbzhocp/CCS/ts6n7ulvta64x17m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta64x288m1fwbzhocp/CCS/ts6n7ulvta64x288m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta64x266m1fwbzhocp/CCS/ts6n7ulvta64x266m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta64x139m2fwbzhocp/CCS/ts6n7ulvta64x139m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta512x87m2fwbzhocp/CCS/ts6n7ulvta512x87m2fwbzhocp_tt_0p750v_85c_typical.lib
        /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7lvta256x87m2fwbzhocp/CCS/ts6n7lvta256x87m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts1n7uhdulvta260x288m1wbzhocp/CCS/ts1n7uhdulvta260x288m1wbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta256x282m1fwbzhocp/CCS/ts6n7ulvta256x282m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7lvta32x176m1fwbzhocp/CCS/ts6n7lvta32x176m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta256x270m1fwbzhocp/CCS/ts6n7ulvta256x270m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7lvta32x238m1fwbzhocp/CCS/ts6n7lvta32x238m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts5n7svta160x64m2wbzhocp/CCS/ts5n7svta160x64m2wbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts1n7sblvta1024x131m4wbzhocp/CCS/ts1n7sblvta1024x131m4wbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta256x98m1fwbzhocp/CCS/ts6n7ulvta256x98m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta144x284m1fwbzhocp/CCS/ts6n7ulvta144x284m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta144x16m1fwbzhocp/CCS/ts6n7ulvta144x16m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7lvta1024x15m4fwbzhocp/CCS/ts6n7lvta1024x15m4fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta384x144m2fwbzhocp/CCS/ts6n7ulvta384x144m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta384x21m2fwbzhocp/CCS/ts6n7ulvta384x21m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta512x143m2swbzhocp/CCS/ts6n7ulvta512x143m2swbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta200x143m2swbzhocp/CCS/ts6n7ulvta200x143m2swbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta512x8m2swbzhocp/CCS/ts6n7ulvta512x8m2swbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta200x8m2swbzhocp/CCS/ts6n7ulvta200x8m2swbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta256x274m1fwbzhocp/CCS/ts6n7ulvta256x274m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta200x274m1fwbzhocp/CCS/ts6n7ulvta200x274m1fwbzhocp_tt_0p750v_85c_typical.lib
        /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts1n7hssvta432x144m2wbzhocp/CCS/ts1n7hssvta432x144m2wbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts1n7hssvta432x39m2wbzhocp/CCS/ts1n7hssvta432x39m2wbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta32x52m1fwbzhocp/CCS/ts6n7ulvta32x52m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta64x103m2fwbzhocp/CCS/ts6n7ulvta64x103m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta512x23m2fwbzhocp/CCS/ts6n7ulvta512x23m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta256x23m2fwbzhocp/CCS/ts6n7ulvta256x23m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta128x284m1fwbzhocp/CCS/ts6n7ulvta128x284m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta128x16m1fwbzhocp/CCS/ts6n7ulvta128x16m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta64x113m2fwbzhocp/CCS/ts6n7ulvta64x113m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts7n7svta8x64m1wbzhocp/CCS/ts7n7svta8x64m1wbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts5n7lvta256x131m2wbzhocp/CCS/ts5n7lvta256x131m2wbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta256x87m2fwbzhocp/CCS/ts6n7ulvta256x87m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta336x144m2fwbzhocp/CCS/ts6n7ulvta336x144m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta336x21m2fwbzhocp/CCS/ts6n7ulvta336x21m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta136x143m2fwbzhocp/CCS/ts6n7ulvta136x143m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta136x8m2fwbzhocp/CCS/ts6n7ulvta136x8m2fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta256x266m1fwbzhocp/CCS/ts6n7ulvta256x266m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta200x266m1fwbzhocp/CCS/ts6n7ulvta200x266m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta40x280m1fwbzhocp/CCS/ts6n7ulvta40x280m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7ulvta40x16m1fwbzhocp/CCS/ts6n7ulvta40x16m1fwbzhocp_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts3n7lvta16384x16m16bzo_fc97997a_0_0/CCS/ts3n7lvta16384x16m16bzo_fc97997a_0_0_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts3n7lvta16384x16m16bzo_fc97997a_0_1/CCS/ts3n7lvta16384x16m16bzo_fc97997a_0_1_tt_0p750v_85c_typical.lib
	/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts1n7sblvtb2048x22m8wbzhodxcpl/CCS/ts1n7sblvtb2048x22m8wbzhodxcpl_tt_0p750v_0p750v_85c_typical.lib
}
set macro_libraries {
	/tools/IP/snps/dw_home/phy/synopsys/dwc_pcie5phy_tsmc6ff_x4ns/2.01a/pma/timing/15M_1X_h_1Xa_v_1Ya_h_5Y_vhvhv_2Yy2Yx2R/lib/dwc_pcie5_pma_x4_ns_tt0p9v25c_0p75v_typical.lib.gz
	/foundry/TSMC6nm/TSMC7nm/release/mem/tef07f128x32hd18_phrm_130a/0L39003_20210302/TSMCHOME/efuse/Front_End/timing_power_noise/NLDM/tef07f128x32hd18_phrm_120c/tef07f128x32hd18_phrm_120c_tt0p750v1p800v85c.lib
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


pa_set wireload_library tcbn06_bwph240l11p57cpd_base_lvttt_0p75v_85c_typical_ccs

SetVoltageThreshold -group ULVT -pattern {*CPDULVT}
SetVoltageThreshold -group LVT  -pattern {*CPDLVT}
SetVoltageThreshold -group SVT  -pattern {*CPDSVT}
SetVT -mode percentage -instance {*} -vt_group {ULVT:5 LVT:95 SVT:0}


##########################
pa_set top                  $design_top
pa_set activity_file        $waveform_file
pa_set top_instance         $waveform_top
pa_set verilog_startup_file $design_list
#pa_set sdc_in_file          $sdc_file
#pa_set upf_in_file          $upf_file
#pa_set spef_in_file         $spef_file

##########################
### Elaborate Design #####
##########################
pa_set system_verilog_2009 true
pa_set elaborate_auto_black_box true
pa_set scenario_file $design_top.scn
pa_set elaborate_relax_syntax_check true
##########################
#### Vector Analysis #####
##########################
DefineGroup group_top $design_top
pa_set activity_waveform_group_list { group_top }
pa_set activity_waveform_graph_type frequency_per_interval
pa_set activity_waveform_interval_size $activity_interval_size
pa_set activity_waveform_number_of_intervals $activity_interval_num
pa_set activity_waveform_start_time $activity_start_time
##########################
#### Power Analysis  #####
##########################
## Trace Clock Tree ##
set root_clock_buffer   CKBD10BWP240H11P57CPDULVT 
set bran_clock_buffer   CKBD10BWP240H11P57CPDULVT
set leaf_clock_buffer   CKBD10BWP240H11P57CPDULVT

SetClockGatingStyle -clock_cell_attribute latch_posedge_precontrol -min_bit_width 4 -max_bit_width 32 -gating_cells {tcbn06_bwph240l11p57cpd_base_ulvttt_0p75v_85c_typical_ccs:CKLNQD4BWP240H11P57CPDULVT}

#SetClockGatingStyle -clock_cell_attribute latch_posedge_precontrol

SetClockBuffer -type root   -name $root_clock_buffer -library tcbn06_bwph240l11p57cpd_base_ulvttt_0p75v_85c_typical_ccs -fanout 4
SetClockBuffer -type branch -name $bran_clock_buffer -library tcbn06_bwph240l11p57cpd_base_ulvttt_0p75v_85c_typical_ccs -fanout 4
SetClockBuffer -type leaf   -name $leaf_clock_buffer -library tcbn06_bwph240l11p57cpd_base_ulvttt_0p75v_85c_typical_ccs -fanout 4



#set primary_clock $design_top.u_control_fabric.pcie_clk_1p2g

#SetClockNet -name $design_top.pcie_scan_2g_clk -mode infer -gate_clock true  -topology tree
#SetClockNet -name $design_top.bisr_clk -mode infer -gate_clock true  -topology tree
#SetClockNet -name $design_top.pcie_crg_refclk_in -mode infer -gate_clock true  -topology tree
#SetClockNet -name $design_top.u_control_fabric.pcie_clk_1p2g -mode infer -gate_clock true  -topology tree
#SetClockNet -name $design_top.u_sub_crg.pcie0_1p2g_clk_g -mode infer -gate_clock true  -topology tree
#SetClockNet -name $design_top.u_sub_crg.pcie1_1p2g_clk_g -mode infer -gate_clock true  -topology tree
#SetClockNet -name $design_top.u_sub_crg.pcie2_1p2g_clk_g -mode infer -gate_clock true  -topology tree
#SetClockNet -name $design_top.u_sub_crg.pcie3_1p2g_clk_g -mode infer -gate_clock true  -topology tree
#SetClockNet -name $design_top.u_sub_crg.pcie_iommu_bus_clk_g -mode infer -gate_clock true  -topology tree
#SetClockNet -name $design_top.u_sub_crg.pcie_cbus_clk_g -mode infer -gate_clock true  -topology tree
#SetClockNet -name $design_top.u_sub_crg.pcie_aplic_clk_g -mode infer -gate_clock true  -topology tree
#SetClockNet -name $design_top.u_sub_crg.phy_cr_clk_g -mode infer -gate_clock true  -topology tree
#SetClockNet -name $design_top.u_sub_crg.pcie_aux_clk_g -mode infer -gate_clock true  -topology tree
#SetClockNet -name $design_top.u_sub_crg.pcie_aux_clk_g -mode infer -gate_clock true  -topology tree
#SetClockNet -name $design_top.u_sub_crg.pcie_ide_clk_g -mode infer -gate_clock true  -topology tree
#set primary_clock $design_top.clk_1p2g 
#
#SetClockNet -name $design_top.clk_1p2g 		-mode infer -gate_clock true  -topology tree
#SetClockNet -name $design_top.auxclk_10m	-mode infer -gate_clock true  -topology tree
#SetClockNet -name $design_top.max_pclk		-mode infer -gate_clock true  -topology tree
#SetClockNet -name $design_top.o_pclk		-mode infer -gate_clock true  -topology tree
#SetClockNet -name $design_top.pipe_rx_clk	-mode infer -gate_clock true  -topology tree
#SetClockNet -name $design_top.test_coreclk	-mode infer -gate_clock true  -topology tree
#SetClockNet -name $design_top.bisr_clk		-mode infer -gate_clock true  -topology tree

set primary_clock $design_top.cxl_ide_conf_pclk_in

SetClockNet -name $design_top.test_clock -mode infer -gate_clock true  -topology tree
SetClockNet -name $design_top.bisr_clk -mode infer -gate_clock true  -topology tree
SetClockNet -name $design_top.cxl_ide_conf_pclk_in -mode infer -gate_clock true  -topology tree
SetClockNet -name $design_top.cxl_cm_ide_tx_clk_in -mode infer -gate_clock true  -topology tree
SetClockNet -name $design_top.cxl_cm_ide_rx_clk_in -mode infer -gate_clock true  -topology tree
SetClockNet -name $design_top.cxl_cm_ide_aes_hcfg_pclk_in -mode infer -gate_clock true  -topology tree
SetClockNet -name $design_top.cxl_cm_ide_cfg_caps_clk_in -mode infer -gate_clock true  -topology tree
SetClockNet -name $design_top.cxl_io_ide_clk -mode infer -gate_clock true  -topology tree
SetClockNet -name $design_top.cxl_io_ide_cfg_caps_clk_in -mode infer -gate_clock true  -topology tree
SetClockNet -name $design_top.cxl_io_ide_aes_hcfg_pclk_in -mode infer -gate_clock true  -topology tree





#set input_clocks {
#    refclk
#}
## Set Buffer Tree Data##
set root_highfan_buffer BUFFD8BWP240H11P57CPDLVT
set bran_highfan_buffer BUFFD8BWP240H11P57CPDLVT
set leaf_highfan_buffer BUFFD8BWP240H11P57CPDULVT
SetBuffer -type root   -name $root_highfan_buffer -library tcbn06_bwph240l11p57cpd_base_lvttt_0p75v_85c_typical_ccs -fanout 32
SetBuffer -type branch -name $bran_highfan_buffer -library tcbn06_bwph240l11p57cpd_base_lvttt_0p75v_85c_typical_ccs -fanout 32
SetBuffer -type leaf   -name $leaf_highfan_buffer -library tcbn06_bwph240l11p57cpd_base_ulvttt_0p75v_85c_typical_ccs -fanout 32




## Set Glitch ##
pa_set enhanced_glitch_analysis       true
pa_set enhanced_glitch_max_activity   4.0
pa_set enhanced_glitch_toggle_scaling 0.25






##foreach input_clock $input_clocks {
##    SetClockNet -name $design_top.$input_clock -mode infer
##}
pa_set max_clock_depth 1000
## Common Settings for Power Analysis ##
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


if { $ELABORATE==1 } {
    pa_set elaborate_log $design_top.Elaborate.log
    pa_set power_db_name $design_top.Elaborate.pdb
    Elaborate
}

if { $CGR==1 } {
    AnalyzeStaticEfficiency \
        -scenario_file ./${design_top}.scn \
        -power_db_name ./${design_top}_static.pdb \
        -static_efficiency_log ./${design_top}_static_analysis.log

    openPDB ./${design_top}_static.pdb
    source /tools/ansys/PowerArtist_linux-x86_64_rhel7_2025R1.3/utils/atcl/atcl_generate_static_efficiency_report.tcl
    atcl_generate_static_efficiency_report \
        -out ./${design_top}_static_cgr.rpt -detailed
    closePDB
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
