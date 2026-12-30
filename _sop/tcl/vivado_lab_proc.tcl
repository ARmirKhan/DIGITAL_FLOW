proc prog_bit {bit_file} {
    global board_id

    open_hw
    connect_hw_server -host localhost -port 60001
    set hw_target [get_hw_targets *$board_id]
    if {$hw_target == {}} {
        puts "Error:Ruby board ID=$board_id is not connected."
        exit
    } else {
        current_hw_target $hw_target 
        set_property PARAM.FREQUENCY 15000000 $hw_target
        open_hw_target
        current_hw_device [lindex [get_hw_devices] 0]
        refresh_hw_device -update_hw_probes false [lindex [get_hw_devices] 0]
        set_property PROGRAM.FILE $bit_file [lindex [get_hw_devices] 0]
        program_hw_devices [lindex [get_hw_devices] 0]
        refresh_hw_device [lindex [get_hw_devices] 0]
        disconnect_hw_server
        close_hw
    }
}


proc prog_mcs {mcs_file} {
    global board_id

    open_hw
    connect_hw_server -host localhost -port 60001
    set hw_target [get_hw_targets *$board_id]
    if {$hw_target == {}} {
        puts "Error:Ruby board ID=$board_id is not connected."
        exit
    } else {
        current_hw_target $hw_target
        set_property PARAM.FREQUENCY 15000000 $hw_target
        open_hw_target
        current_hw_device [lindex [get_hw_devices] 0]
        refresh_hw_device -update_hw_probes false [lindex [get_hw_devices] 0]
        set cfgmem [create_hw_cfgmem -hw_device [lindex [get_hw_devices] 0] -mem_dev  [lindex [get_cfgmem_parts {mt28gu01gaax1e-bpi-x16}] 0]]
	puts $cfgmem

	set_property PROGRAM.ADDRESS_RANGE  {use_file} $cfgmem
	set_property PROGRAM.FILE {cmp.mcs} $cfgmem
	set_property PROGRAM.UNUSED_PIN_TERMINATION {pull-none} $cfgmem
	set_property PROGRAM.BPI_RS_PINS {none} $cfgmem
	set_property PROGRAM.BLANK_CHECK  1 $cfgmem
	set_property PROGRAM.ERASE  1 $cfgmem
	set_property PROGRAM.CFG_PROGRAM  1 $cfgmem
	set_property PROGRAM.VERIFY  1 $cfgmem

        program_hw_cfgmem -hw_cfgmem $cfgmem
        disconnect_hw_server
        close_hw
    }
}
