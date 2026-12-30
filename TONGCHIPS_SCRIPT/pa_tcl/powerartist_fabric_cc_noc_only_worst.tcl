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
set design_top         cc_noc
set design_list        fabric_vcs_filelist_for_syn_all
#set waveform_file      test_000.saif
set saif_file      test_000.saif
set waveform_top       fabric_subsys_tb_top.u_fabric_unit.x_fabric.x_cc_noc





#set sdc_file
#set upf_file
#set spef_file                       # used for gate-level designs that are placed and routed

set pa_start_time            27500ns
set pa_finish_time           28000ns
set activity_start_time      25000ns
set activity_interval_size   25ns
set activity_interval_num    200
set timebase_interval_cycles 10


##########################
##### Library Data #######
##########################
set std_libraries {
    /foundry/TSMC6nm/STD_CELL/release/tcbn06_bwph240l11p57cpd_base_ulvt_100a/0F45001_20210318/TSMCHOME/digital/Front_End/timing_power_noise/CCS/tcbn06_bwph240l11p57cpd_base_ulvt_100a/tcbn06_bwph240l11p57cpd_base_ulvtffgnp_0p935v_125c_cbest_CCbest_T_ccs.lib.gz
    /foundry/TSMC6nm/STD_CELL/release/tcbn06_bwph240l11p57cpd_base_lvt_100a/0F45001_20210318/TSMCHOME/digital/Front_End/timing_power_noise/CCS/tcbn06_bwph240l11p57cpd_base_lvt_100a/tcbn06_bwph240l11p57cpd_base_lvtffgnp_0p935v_125c_cbest_CCbest_T_ccs.lib.gz
    /foundry/TSMC6nm/STD_CELL/release/tcbn06_bwph240l11p57cpd_base_svt_100a/0F45001_20210318/TSMCHOME/digital/Front_End/timing_power_noise/CCS/tcbn06_bwph240l11p57cpd_base_svt_100a/tcbn06_bwph240l11p57cpd_base_svtffgnp_0p935v_125c_cbest_CCbest_T_ccs.lib.gz
}
set mem_libraries {
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts6n7lvta256x144m2fwbzhocp/CCS/ts6n7lvta256x144m2fwbzhocp_ffgnp_0p935v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts6n7lvta256x17m2fwbzhocp/CCS/ts6n7lvta256x17m2fwbzhocp_ffgnp_0p935v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts6n7lvta128x162m1fwbzhocp/CCS/ts6n7lvta128x162m1fwbzhocp_ffgnp_0p935v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts6n7lvta128x142m1fwbzhocp/CCS/ts6n7lvta128x142m1fwbzhocp_ffgnp_0p935v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hslvta64x144m2wbzhocp/CCS/ts1n7hslvta64x144m2wbzhocp_ffgnp_0p935v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hslvta64x100m2wbzhocp/CCS/ts1n7hslvta64x100m2wbzhocp_ffgnp_0p935v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts6n7lvta64x137m2fwbzhocp/CCS/ts6n7lvta64x137m2fwbzhocp_ffgnp_0p935v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hslvta256x144m2wbzhocp/CCS/ts1n7hslvta256x144m2wbzhocp_ffgnp_0p935v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hslvta256x128m2wbzhocp/CCS/ts1n7hslvta256x128m2wbzhocp_ffgnp_0p935v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hslvta512x144m2wbzhocp/CCS/ts1n7hslvta512x144m2wbzhocp_ffgnp_0p935v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hslvta512x123m2wbzhocp/CCS/ts1n7hslvta512x123m2wbzhocp_ffgnp_0p935v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hsulvta1024x46m4wbzhocp/CCS/ts1n7hsulvta1024x46m4wbzhocp_ffgnp_0p935v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hslvta64x11m2wbzhocp/CCS/ts1n7hslvta64x11m2wbzhocp_ffgnp_0p935v_125c_cbest_ccbest.lib
    /foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P0/ts1n7hslvta1024x72m4wbzhocp/CCS/ts1n7hslvta1024x72m4wbzhocp_ffgnp_0p935v_125c_cbest_ccbest.lib
}
set macro_libraries {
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


pa_set wireload_library tcbn06_bwph240l11p57cpd_base_lvtffgnp_0p935v_125c_cbest_CCbest_T_ccs

SetVoltageThreshold -group ULVT -pattern {*CPDULVT}
SetVoltageThreshold -group LVT  -pattern {*CPDLVT}
SetVoltageThreshold -group SVT  -pattern {*CPDSVT}
SetVT -mode percentage -instance {*} -vt_group {ULVT:10 LVT:90 SVT:0}


##########################
pa_set top                  $design_top
#pa_set activity_file        $waveform_file
pa_set saif_file 	    $saif_file
pa_set top_instance         $waveform_top
pa_set verilog_startup_file $design_list
#pa_set sdc_in_file          $sdc_file
#pa_set upf_in_file          $upf_file
#pa_set spef_in_file         $spef_file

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
pa_set activity_waveform_start_time $activity_start_time
##########################
#### Power Analysis  #####
##########################
## Trace Clock Tree ##
set root_clock_buffer   CKBD10BWP240H11P57CPDULVT 
set bran_clock_buffer   CKBD10BWP240H11P57CPDULVT
set leaf_clock_buffer   CKBD10BWP240H11P57CPDULVT

SetClockGatingStyle -clock_cell_attribute latch_posedge_precontrol -min_bit_width 4 -max_bit_width 32 -gating_cells {tcbn06_bwph240l11p57cpd_base_ulvtffgnp_0p935v_125c_cbest_CCbest_T_ccs:CKLNQD4BWP240H11P57CPDULVT}

#SetClockGatingStyle -clock_cell_attribute latch_posedge_precontrol

SetClockBuffer -type root   -name $root_clock_buffer -library tcbn06_bwph240l11p57cpd_base_ulvtffgnp_0p935v_125c_cbest_CCbest_T_ccs -fanout 4
SetClockBuffer -type branch -name $bran_clock_buffer -library tcbn06_bwph240l11p57cpd_base_ulvtffgnp_0p935v_125c_cbest_CCbest_T_ccs -fanout 4
SetClockBuffer -type leaf   -name $leaf_clock_buffer -library tcbn06_bwph240l11p57cpd_base_ulvtffgnp_0p935v_125c_cbest_CCbest_T_ccs -fanout 4


#set primary_clock $design_top.x_cc_noc_crg.cc_noc_clk_1p6g

#SetClockNet -name $design_top.x_ncnoc_pcie_crg.clk_ncnoc0_pcie_1p2g -mode infer -gate_clock true  -topology tree
#SetClockNet -name $design_top.x_ncnoc_pcie_crg.clk_ncnoc1_pcie_1p2g -mode infer -gate_clock true  -topology tree
#SetClockNet -name $design_top.x_cc_noc_crg.cc_noc_clk_1p6g        -mode infer -gate_clock true  -topology tree
#SetClockNet -name $design_top.x_cc_noc_crg.cc_noc_clk_200m        -mode infer -gate_clock true  -topology tree
#SetClockNet -name $design_top.x_cc_noc_crg.clk_ref                -mode infer -gate_clock true  -topology tree

set primary_clock cc_noc.clk_cc_noc_1p6g

#SetClockNet -name $design_top.x_ncnoc_pcie_crg.clk_ncnoc0_pcie_1p2g -mode infer -gate_clock true  -topology tree
#SetClockNet -name $design_top.x_ncnoc_pcie_crg.clk_ncnoc1_pcie_1p2g -mode infer -gate_clock true  -topology tree
#SetClockNet -name $design_top.x_cc_noc_crg.cc_noc_clk_1p6g        -mode infer -gate_clock true  -topology tree
#SetClockNet -name $design_top.x_cc_noc_crg.cc_noc_clk_200m        -mode infer -gate_clock true  -topology tree
#SetClockNet -name $design_top.x_cc_noc_crg.clk_ref                -mode infer -gate_clock true  -topology tree
    
SetClockNet -name cc_noc.clk_cc_noc_200m -mode infer -gate_clock true  -topology tree
SetClockNet -name cc_noc.clk_cc_noc_1p6g -mode infer -gate_clock true  -topology tree







#set input_clocks {
#    refclk
#}
## Set Buffer Tree Data##
set root_highfan_buffer BUFFD8BWP240H11P57CPDLVT
set bran_highfan_buffer BUFFD8BWP240H11P57CPDLVT
set leaf_highfan_buffer BUFFD8BWP240H11P57CPDULVT
SetBuffer -type root   -name $root_highfan_buffer -library tcbn06_bwph240l11p57cpd_base_lvtffgnp_0p935v_125c_cbest_CCbest_T_ccs -fanout 32
SetBuffer -type branch -name $bran_highfan_buffer -library tcbn06_bwph240l11p57cpd_base_lvtffgnp_0p935v_125c_cbest_CCbest_T_ccs -fanout 32
SetBuffer -type leaf   -name $leaf_highfan_buffer -library tcbn06_bwph240l11p57cpd_base_ulvtffgnp_0p935v_125c_cbest_CCbest_T_ccs -fanout 32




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
#pa_set gaf_file $design_top.gaf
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

#pa_ser CalculatePower -analysis_type average \
#  		      -saif_file test_000.saif \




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
