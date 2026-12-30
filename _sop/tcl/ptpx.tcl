#source ../../../../project/syn/tcl/ptpx.tcl
ude_init_ptpx

if { [info procs ptpx_callback_post_init_callback] != {} }  {
    puts "Call ptpx_callback_post_init_callback from $SOPFLOW_CALLBACK"
    ptpx_callback_post_init_callback
} else {
    puts "No ptpx_callback_post_init_callback defined, skip this callback"
}

if {$IS_ALCHIP_NL != {}} {
    ude_read_alchip_design
} else {
    ude_read_design
}

source -v -e $SDC_LIST

if { [info procs ptpx_callback_post_sdc] != {} }  {
    puts "Call ptpx_callback_post_sdc from $SOPFLOW_CALLBACK"
    ptpx_callback_post_sdc
} else {
    puts "No ptpx_callback_post_sdc defined, skip this callback"
}

ude_read_parastics

# ude_post_sdc_report

ude_read_fsdb

ude_analyze_power $GEN_FSDB

ude_post_analyze_report

quit
