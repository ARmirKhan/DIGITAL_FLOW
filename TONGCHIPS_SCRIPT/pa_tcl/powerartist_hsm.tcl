##########################
##### Select simulation steps ########
##########################
set ELABORATE 0
set CGR	      0
set VECTOR    1
set AVERAGE   0
set TIMEBASE  0
set REDUCE    0

##########################
##### Design Data ########
##########################
#SMCP top
set design_top         hsm_top_wrap 
set design_list        ../hsm_top_wrap_vcs_filelist_for_syn
#set waveform_file      ../test.fsdb
set waveform_file      /scratch/iod/vast/stable/debox/tyler.xu/fsdb/hsm.vcd
set waveform_top       tb_top.u_dut.x_hsm_top_wrap

#average timebase
#set pa_start_time            0ns
#set pa_finish_time           64000ns
#set activity_interval_size   25ns
#set activity_interval_num    2560
#set timebase_interval_cycles 10     

set pa_start_time            800000ns
set pa_finish_time           900000ns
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
/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts3n7lvta16384x39m16bzo_5e847624_0_0/CCS/ts3n7lvta16384x39m16bzo_5e847624_0_0_tt_0p750v_85c_typical.lib
/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts1n7mbsvtb8192x39m8qwbzhodxcpl/CCS/ts1n7mbsvtb8192x39m8qwbzhodxcpl_tt_0p750v_0p750v_85c_typical.lib
/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts5n7svta256x39m2wbzhocp/CCS/ts5n7svta256x39m2wbzhocp_tt_0p750v_85c_typical.lib
/foundry/TSMC6nm/SRAM_FLOW/SRAM_PDK_GEN/IOD/VAST_V1P1/ts6n7svtb96x266m1wbzhocp/CCS/ts6n7svtb96x266m1wbzhocp_tt_0p750v_85c_typical.lib
}
set macro_libraries {
    /project/iod/vast/de/workspace/tyler.xu/pa/hsm/import/comcell/design/rtl/rtl/MISC/pll_wrapper/lib/PLLTS6FFFRACG4.stub.lib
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
SetClockGatingStyle -clock_cell_attribute latch_posedge_precontrol -min_bit_width 4 -max_bit_width 32 -gating_cells {tcbn06_bwph240l11p57cpd_base_ulvttt_0p75v_85c_typical_ccs:CKLNQD4BWP240H11P57CPDULVT}
SetClockBuffer -type root   -name $root_clock_buffer -library tcbn06_bwph240l11p57cpd_base_ulvttt_0p75v_85c_typical_ccs -fanout 4
SetClockBuffer -type branch -name $bran_clock_buffer -library tcbn06_bwph240l11p57cpd_base_ulvttt_0p75v_85c_typical_ccs -fanout 4
SetClockBuffer -type leaf   -name $leaf_clock_buffer -library tcbn06_bwph240l11p57cpd_base_ulvttt_0p75v_85c_typical_ccs -fanout 4
set primary_clock $design_top.clk_hsm_main
#foreach input_clock $clock_list {
#    SetClockNet -name $design_top.$input_clock -mode infer -gate_clock true -topology tree
#}



SetClockNet -name $design_top.clk_hsm_main -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.bisr_clk -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.clk_hsm_efusec_as -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.smcp__hsm__jtag_efusec_tck -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.smcp__hsm__jtag_cpu_tck -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.hsm_vclk_async -mode infer -gate_clock true -topology tree
SetClockNet -name $design_top.hsm_vclk_trng -mode infer -gate_clock true -topology tree





## Set Buffer Tree Data##
set root_highfan_buffer BUFFD8BWP240H11P57CPDLVT
set bran_highfan_buffer BUFFD8BWP240H11P57CPDLVT
set leaf_highfan_buffer BUFFD8BWP240H11P57CPDULVT
SetBuffer -type root   -name $root_highfan_buffer -library tcbn06_bwph240l11p57cpd_base_lvttt_0p75v_85c_typical_ccs -fanout 32
SetBuffer -type branch -name $bran_highfan_buffer -library tcbn06_bwph240l11p57cpd_base_lvttt_0p75v_85c_typical_ccs -fanout 32
SetBuffer -type leaf   -name $leaf_highfan_buffer -library tcbn06_bwph240l11p57cpd_base_ulvttt_0p75v_85c_typical_ccs -fanout 32


#pa_set fsdb_reader_method npi
#setenv LD_LIBRARY_PATH /tools/synopsys/vcs/W-2024.09-SP1/vcfca/linux64/vcst/lib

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
