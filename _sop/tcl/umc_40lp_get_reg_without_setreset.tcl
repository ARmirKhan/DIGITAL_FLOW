set reg_list [filter_collection [all_registers] "ref_name =~ Q*"]
set reg_result {}
set pin_result {}
foreach_in_collection r $reg_list {
    set sig [sizeof_collection [get_pins -quiet "[get_object_name $r]/RB [get_object_name $r]/SB"]]
    if {$sig == 0} {
        set reg_result [add_to_collection $reg_result $r]
        set pin_result [add_to_collection $pin_result [get_pins -of_object $r -filter "pin_direction == out"]]
    }
}
