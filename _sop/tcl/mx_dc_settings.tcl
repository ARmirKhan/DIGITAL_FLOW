if  {($::synopsys_program_name eq "dc_shell") || ($::synopsys_program_name eq "dcnxt_shell")} {
  # Change alib_library_analysis_path to a central cache of characterized libraries
  # to save runtime and disk space. Should be a central location for best results.
  set_app_var alib_library_analysis_path $::env(PROJECT_BUILD)/signoff/syn/syn_alib
  
  set_app_var synlib_wait_for_design_license "DesignWare"

  # Issue warning when latch is detected
  set_app_var hdlin_check_no_latch true

  # Report all types of info during elaborate
  set_app_var hdlin_reporting_level verbose
  
  # Allow PG pin
  set_app_var dc_allow_rtl_pg true


  # Add message ID for check_error
  lappend check_error_list CMD-005
  lappend check_error_list CMD-013
  lappend check_error_list CMD-036
  lappend check_error_list TRANS-4
  lappend check_error_list ELAB-405
  lappend check_error_list ELAB-369
  #lappend check_error_list ELAB-395
  lappend check_error_list UID-95
  lappend check_error_list LINT-6 
  lappend check_error_list LINT-5
#  lappend check_error_list LINT-28 LINT-2
#  lappend check_error_list LINT-58

  # shorted outputs
  # lappend check_error_list LINT-31

  # Nets connected to multiple pins on same cell
  # lappend check_error_list LINT-33
  # lappend check_error_list LINT-34

  lappend check_error_list LINT-4 LINT-53 LINT-54
  lappend check_error_list LINT-101

  # Eliminate assignment statements in the Verilog netlist.
  # tri-state nets are declared as "wire"
  set_app_var verilogout_no_tri "true"
  # insert extra logic to ensure that there're no feedthrough or
  # that there're no two outputs ports connected to the same net
  # set_fix_multiple_port_nets -all -buffer_constants
  
  # shorten uniqufied module name per Alchip's request
  set_app_var hdlin_shorten_long_module_name true

  # top level design written first
  set verilogout_higher_designs_first true
  
  # avoid auto binding for unused hier IOs (auto-binding for leaf cells is always on anyway)
  set_app_var bind_unused_hierarchical_pins false
  
  # allow to use one clock gate for different hier cells which affects 'compile' with '-gate_clock'
  set_app_var compile_clock_gating_through_hierarchy false

  # enable power compiler identify icg automatically
  set_app_var power_cg_auto_identify true
  
  # Enable the insertion of level-shifters on clock nets for a multivoltage flow
  set_app_var auto_insert_level_shifters_on_clocks all

  set_app_var compile_seqmap_identify_shift_registers false
  
  # control lenth of names
  set_app_var template_naming_style "%s_%p"
  set_app_var template_parameter_style "%s_%d"
  #set_app_var temp_separator_style "__"
  
  if {$::FAB_PROCESS == "UMC_40LP"} {
      define_name_rules verilog -max_length 256
      # define_name_rules verilog -remove_port_bus -remove_internal_net_bus

      # Specify max length of uniqified design name
      set_app_var hdlin_shorten_long_module_name true
      set hdlin_module_name_limit 256
  }


  # support large iteration in constant functions 
  set_app_var hdlin_while_loop_iterations 40960000

  # Do not write out net RC info into SDC
  set_app_var write_sdc_output_lumped_net_capacitance false
  set_app_var write_sdc_output_net_resistance false
  
  # Variables For Synopsys Test Compiler
  # Insert Zero for Dont_Care When Using Write_Test Command
  set_app_var write_test_input_dont_care_value 0
  
  set_app_var enable_recovery_removal_arcs true
  
  set_app_var high_fanout_net_threshold 1500
  # affects ungroup for clock gates inserted by Power Compiler]
  #set_app_var power_cg_flatten true
  
  set_app_var compile_seqmap_enable_output_inversion false

  # affect EDIF/LSI/TDL format output only
  #set write_name_nets_same_as_ports  "true"
  
  # To Ensure Case Insensitive Tool Compatibility
  #set link_force_case "case_insensitive"
  
  # ************************** #
  # Specify physical libraries #
  # ************************** #
  if { [shell_is_in_topographical_mode] && ($::SKIP_PHYSICAL_LIB != {1}) } { 
      # Enables parametric on-chip variation (POCV) timing analysis.
      set_app_var timing_pocvm_enable_analysis true

      # specify milkway design library
      set mw_design_library mwlib
  
      # Only create new milkyway design library if it doesn't already exist
      if {![file isdirectory $mw_design_library]} {
          extend_mw_layers
          create_mw_lib -technology $TECH_FILE \
              -mw_reference_library $mw_reference_library \
              $mw_design_library
       } else {
           # specify milkyway reference library if milkyway design library already exists
           set_mw_lib_reference $mw_design_library -mw_reference_library $mw_reference_library
      }
  
      # open an existing mw library (w/r for design library and ro for reference library)
      open_mw_lib $mw_design_library

      set_tlu_plus_files -max_tluplus $TLUPLUS_MAX_FILE -tech2itf_map $MAP_FILE
      check_tlu_plus_files

  }
  
  # check consistency between design library and physical library (especially for opening existing design library)
  #set_check_library_options -upf -mcm
  #check_library > rpt/mw_lib_check.rpt
  
  # Setup SAIF Name Mapping Database
  # Include an RTL SAIF for better power optimization and analysis.
  # saif_map should be issued prior to RTL elaboration to create a name mapping
  # database for better annotation.
  saif_map -start
  
  #set_app_var timing_enable_multiple_clocks_per_reg false
}
