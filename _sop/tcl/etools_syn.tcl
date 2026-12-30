source etools_setup.tcl

create_project -dir $WORKDIR -name $MODULE_NAME
set_project -top_module $MODULE_NAME -flow chip -arch 16nm_dm -tech gp -ss_base 0v735ssn40 -handoff gates -ip_view global_placement -start_point rtl -tempdiode off -tempdiode_east off -jtag_mode off -jtag_trst_n 0 -jtag_tms 1 -jtag_tdi 1 -jtag_tck 1 -jtag_tdo_strength 08 -smu_vdd_hps 0.8 -smu_vdd_sdm 0.8 -smu_core 0.8 -xcvr_vdd 0.9 -xcvr_core 0.8 -por_enable off -infer_pads {}  -ibis_map_specific false

set_tools -syn dc -placer eplacer -timer primetime

set_tools_format -syn verilog -placer verilog -timer verilog

#set_synth_options -num_cpus 16 -adder_derating 2.0 -acell_area_factor 2.0
set_synth_options -num_cpus 16 -adder_derating 2.0 

foreach f $VLOG_LIST {
    add_file -type sverilog $f
}

foreach f $IHDR_LIST {
    add_file -type header $f
}

foreach d $IDIR_LIST {
    add_include $d
}

foreach f $SDC_LIST {
    add_file -type sdc $f
}

set_defines $MACRO_LIST

set_pnc 10000
select_device -device $EASIC_DEVICE -package $EASIC_PACKAGE
set_project -jtag_power 1.8 -edit
generate_project_script

save_project

run -compile

if {$ETOOLS_FULL_SYN != {}} {
    run -apply_sdc
    run -optimize
    run -finalize
    run -fitter
}

exit
