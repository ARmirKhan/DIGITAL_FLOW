source setup.tcl

open_checkpoint -verbose $top_syn_dcp

do_pre_operations imp

if {$::debug == {}} {
    do_imp
}
