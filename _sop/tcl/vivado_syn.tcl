source setup.tcl
create_project -in_memory
set_property PART $::part [current_project]
foreach f $::ihdr_list {
    puts "$f"
    read_verilog -sv -verbose $f
    set_property IS_GLOBAL_INCLUDE 1 [get_files $f]
}

foreach f $::phdr_list {
    puts "$f"
    read_verilog -sv -verbose $f
    set_property IS_GLOBAL_INCLUDE 1 [get_files $f]
}

foreach f $::stub_list {
    puts "$f"
    read_verilog -sv -verbose $f
}

foreach f $::edf_list {
    puts "$f"
    read_edif -verbose $f
}

foreach f $::rtl_list {
    puts "$f"
    read_verilog -sv -verbose $f
}

foreach f $::xci_list {
    puts "$f"
    read_ip -verbose $f
}

foreach f $::sub_dcp_list {
    puts "$f"
    read_checkpoint $f
}

foreach f $::xdc_list {
    puts "$f"
    if {$::is_top == {} } {
        read_xdc -verbose -mode out_of_context $f
        puts "read_xdc -verbose -mode out_of_context $f"
    } else {
        read_xdc -verbose $f
        puts "read_xdc -verbose $f"
    }
    
    set_property PROCESSING_ORDER LATE [get_files $f]
}

do_syn
