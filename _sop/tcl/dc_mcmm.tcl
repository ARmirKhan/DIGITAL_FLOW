# It is recommended to use a minimum set of worst case setup scenarios
# and a worst case leakage scenario in Design Compiler.

#################################################################################
# Additional Notes
#################################################################################
#
# In MCMM, good leakage and dynamic power optimization results can be obtained by
# using a worst case leakage scenario along with scenario-independent clock gating
# (compile_ultra -gate_clock)
#
# A recommended scenario naming convention (used by Lynx) is the following:
#
# <MM_TYPE>.<OC_TYPE>.<RC_TYPE>
#
# MM_TYPE - Label that identifies the operating mode or set of timing constraints
#           Example values: mode_norm, mode_slow, mode_test
#
# OC_TYPE - Label that identifies the library operating conditions or PVT corner
#           Example values: OC_WC, OC_BC, OC_TYP, OC_LEAK, OC_TEMPINV
#
# RC_TYPE - Label that identifies an extraction corner (TLUPlus files)
#           Example values: RC_MAX_1, RC_MIN_1, RC_TYP
#################################################################################

#################################################################################
# Worst Case Setup M40C Scenario
#################################################################################
set scenario mode_func.OC_SETUP_M40.RC_MAX_1
set tlu_file 0

if {[info exists tlplus_max_file] && [info exists tlplus_min_file] && [info exists tlplus_map_file] && ![string equal $tlplus_map_file ""] && ![string equal $tlplus_min_file ""] && ![string equal $tlplus_max_file ""]} {
  set tlu_file 1
} 

create_scenario ${scenario}

set_operating_conditions ssg0p72v0p72vm40c -analysis_type on_chip_variation

if {$tlu_file} {
set_tlu_plus_files -max_tluplus $tlplus_max_file -min_tluplus $tlplus_min_file \
-tech2itf_map $tlplus_map_file

check_tlu_plus_files
}
# Set options for worst case setup scenario
# Setup option is true and leakage is false by default
# We'd better not eliminate hold option in order not to affect other tools
# set_scenario_options -setup true -hold false -leakage_power false

report_scenario_options

#################################################################################
# Worst Case Setup 125C Scenario
#################################################################################
set scenario mode_func.OC_SETUP_125.RC_MAX_1

create_scenario ${scenario}

set_operating_conditions ssg0p81v0p81v125c -analysis_type on_chip_variation

if {$tlu_file} {
set_tlu_plus_files -max_tluplus $tlplus_max_file -min_tluplus $tlplus_min_file \
-tech2itf_map $tlplus_map_file

check_tlu_plus_files
}
# Set options for worst case setup scenario
# Setup option is true and leakage is false by default
# We'd better not eliminate hold option in order not to affect other tools
# set_scenario_options -setup true -hold false -leakage_power false

report_scenario_options

#################################################################################
# Worst Case Leakage Scenario
#################################################################################
set scenario mode_func.OC_LEAK.RC_MAX_1

create_scenario ${scenario}

set_operating_conditions ffg0p99v0p99v125c -analysis_type on_chip_variation

if {$tlu_file} {
  set_tlu_plus_files -max_tluplus $tlplus_max_file -min_tluplus $tlplus_min_file \
-tech2itf_map $tlplus_map_file

  check_tlu_plus_files
}
# Set options for worst case setup scenario
# We'd better not eliminate hold option in order not to affect other tools
set_scenario_options -setup false -leakage_power true

report_scenario_options

set_preferred_scenario mode_func.OC_SETUP_125.RC_MAX_1
