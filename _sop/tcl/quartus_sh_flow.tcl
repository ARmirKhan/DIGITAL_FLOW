source setup.tcl

project_new  -revision $REVISION $MODULE_NAME -overwrite

set_global_assignment -name FAMILY $FAMILY
set_global_assignment -name DEVICE $DEVICE

# set_global_assignment -name ALLOW_RAM_RETIMING ON
# set_global_assignment -name ALLOW_DSP_RETIMING ON
# set_global_assignment -name ALLOW_REGISTER_RETIMING ON
set_global_assignment -name OPTIMIZATION_MODE $QUARTUS_OPT_MODE


foreach d $SEARCH_PATH {
    puts "set_global_assignment -name SEARCH_PATH $d"
    set_global_assignment -name SEARCH_PATH $d
}

foreach m $MACRO {
    set formated_macro [regsub {=} $m { }]
    puts "set_global_assignment -name VERILOG_MACRO $m"
    set_global_assignment -name VERILOG_MACRO $m
}

foreach f $RTL_LIST {
    puts "set_global_assignment -name SYSTEMVERILOG_FILE $f"
    set_global_assignment -name SYSTEMVERILOG_FILE $f
}

foreach f $MIF {
    puts "set_global_assignment -name MIF_FILE $f"
    set_global_assignment -name MIF_FILE $f
}

foreach f $XDC {
    puts "set_global_assignment -name SDC_FILE $f"
    set_global_assignment -name SDC_FILE $f
}

if {$VIRUTAL_PIN == 1} {
    puts "set_instance_assignment -name VIRTUAL_PIN ON -to *"
    set_instance_assignment -name VIRTUAL_PIN ON -to *
}

export_assignments


project_close
