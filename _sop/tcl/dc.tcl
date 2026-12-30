ude_check_fab_process

if {$DC_CALLBACK != {} } {
    puts "Call ude_callback_pre_analyze from $DC_CALLBACK"
    ude_callback_pre_analyze
}

ude_check_error
ude_analyze_elaborate $SUBDESIGN_READ_STYLE

# unmapped vg will of course contain unmapped components
# VO-12 should be disabled temporarily
suppress_message VO-12 
ude_write_vg unmap
unsuppress_message VO-12


if {$DC_CALLBACK != {}} {
    puts "Call ude_callback_post_analyze from $DC_CALLBACK"
    ude_callback_post_analyze
}



ude_set_dont_touch

ude_check_error


if {$IS_TOP != {} || $COMPILE_STYLE == "quick"} {
    puts "SDC is not source for top and wrapper modules"
} else {
    # $SDC_TCL might use some global variables without $:: qualifier
    puts "Working dir: [pwd]"
    puts "SDC file: $SDC_TCL"
    source -v -e $SDC_TCL

    ude_vendor_specific_constraint
    ude_check_error
}

# ude_check_design_timing unmap

ude_select_library_cell
    
if {$DC_CALLBACK != {} } {
    puts "Call ude_callback_pre_compile from $DC_CALLBACK"
    ude_callback_pre_compile
}

ude_check_error
ude_compile



if {$DC_CALLBACK != {} } {
    puts "Call ude_callback_post_compile from $DC_CALLBACK"
    ude_callback_post_compile

}

ude_write_vg mapped


ude_check_error
#ude_check_design_timing mapped

ude_post_compile_report

exit 
