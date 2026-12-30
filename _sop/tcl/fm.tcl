ude_init_fm

if { [info procs fmref_callback_post_init] != {} }  {
    puts "Call fmref_callback_post_init from $SOPFLOW_CALLBACK"
    fmref_callback_post_init
} else {
    puts "No fmref_callback_post_init defined, skip this callback"
}

if { [info procs fmimp_callback_post_init] != {} }  {
    puts "Call fmimp_callback_post_init from $SOPFLOW_CALLBACK"
    fmimp_callback_post_init
} else {
    puts "No fmimp_callback_post_init defined, skip this callback"
}



#################################################################################
# Read in the Reference Design as verilog/vhdl source code
#################################################################################
ude_read_ref
ude_setup_ref

if { [info procs fmref_callback_post_setup] != {} }  {
    puts "Call fmref_callback_post_setup from $SOPFLOW_CALLBACK"
    fmref_callback_post_setup
} else {
    puts "No fmref_callback_post_setup defined, skip this callback"
}


ude_read_imp
ude_setup_imp

if { [info procs fmimp_callback_post_setup] != {} }  {
    puts "Call fmimp_callback_post_setup from $SOPFLOW_CALLBACK"
    fmimp_callback_post_setup
} else {
    puts "No fmimp_callback_post_setup defined, skip this callback"
}

ude_post_setup_report



#################################################################################
# Match compare points and report unmatched points 
#################################################################################
if { [info procs fm_callback_pre_match] != {} }  {
    puts "Call fm_callback_pre_match from $SOPFLOW_CALLBACK"
    fm_callback_pre_match
} else {
    puts "No fm_callback_pre_match defined, skip this callback"
}

ude_check_status [match]
if { [info procs fmref_callback_post_match] != {} }  {
    puts "Call fmref_callback_post_match from $SOPFLOW_CALLBACK"
    fmref_callback_post_match
} else {
    puts "No fmref_callback_post_match defined, skip this callback"
}

if { [info procs fmimp_callback_post_match] != {} }  {
    puts "Call fmimp_callback_post_match from $SOPFLOW_CALLBACK"
    fmimp_callback_post_match
} else {
    puts "No fmimp_callback_post_match defined, skip this callback"
}

ude_post_match_report

#################################################################################
# Verify and Report
#
# If the verification is not successful, the session will be saved and reports
# will be generated to help debug the failed or inconclusive verification.
#################################################################################

ude_post_verify_report [verify]

exit
