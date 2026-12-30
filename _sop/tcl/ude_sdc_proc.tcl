proc ude_get_freq_name {args} {
    parse_proc_arguments -args $args arg

    set freq $arg(-frequency)

    set idx [string first {.} $freq]
    set freq_name [string replace $freq $idx $idx p]
    return $freq_name
}
define_proc_attributes ude_get_freq_name \
    -info "Change a float frequency value to ASCII string, replace '.' with 'p'." \
    -define_args \
    {
        {-frequency "Float frequency value" frequency string required }
    }


proc ude_get_clock_name {args} {
    parse_proc_arguments -args $args arg

    set freq_name [ude_get_freq_name -frequency $arg(-frequency)]
    set clock_name CLK_${freq_name}M
    return $clock_name
}
define_proc_attributes ude_get_clock_name \
    -info "Create clock name from frequency value with 'CLK_123p4M' convention." \
    -define_args \
    {
        {-frequency "Float frequency value" frequency string required}
    }



proc ude_get_v_clock_name {args} {
    parse_proc_arguments -args $args arg
    
    set v_clock_name V_$arg(-clock_name)

    return $v_clock_name
}
define_proc_attributes ude_get_v_clock_name \
    -info "Create virtual clock name by adding 'V_' prefix on a clock name" \
    -define_args \
    {
        {-clock_name "Clock name" clock_name string required}
    }


proc define_clk_cons {args} {
    parse_proc_arguments -args $args arg

    set freq $arg(-frequency)
    if {[array name arg -exact -clock_name] == {}} {
        set clock_name [ude_get_clock_name -frequency $freq]
    } else {
        set clock_name $arg(-clock_name)
    }
    
    if {[array name ::FREQUENCY -exact $clock_name] != {} } {
        puts "define_clk_cons:clock '$clock_name' ($freq) has been defined"
    } else {
        puts "define_clk_cons:Define new clock $clock_name ($freq)"

        set ::FREQUENCY($clock_name) $freq
        set period [expr 1000.00/($freq * $::CLK_PERIOD_SCALING)]
        set ::PERIOD($clock_name) $period

        if {$::FAB_PROCESS == "UMC_40LP"} {
            array set cons_array [ude_umc_40lp_clock_cons $period [array get arg]]
        } else {
            array set cons_array [ude_default_clock_cons $period [array get arg]]
        }

        if {[array name arg -exact -setup_uncertainty] != {} } {
            if {$arg(-setup_uncertainty) != ""} {
                set ::SETUP_UCT($clock_name)       [expr $period * $arg(-setup_uncertainty)]
            } else {
                set ::SETUP_UCT($clock_name)       $cons_array(clk_setup_uct)
            }
        } else {
            set ::SETUP_UCT($clock_name)       $cons_array(clk_setup_uct)
        }

        if {[array name arg -exact -hold_uncertainty] != {} } {
            if {$arg(-hold_uncertainty) != ""} {
                set ::HOLD_UCT($clock_name)        [expr $period * $arg(-hold_uncertainty)]
            } else {
                set ::HOLD_UCT($clock_name)        $cons_array(clk_hold_uct)
            }
        } else {
            set ::HOLD_UCT($clock_name)        $cons_array(clk_hold_uct)
        }

        if {[array name arg -exact -input_delay_ratio] != {} } {
            if {$arg(-input_delay_ratio) != ""} {
                set ::INPUT_DLY($clock_name)       [expr $period * $arg(-input_delay_ratio)]
            } else {
                set ::INPUT_DLY($clock_name)       $cons_array(input_dly)
            }
        } else {
            set ::INPUT_DLY($clock_name)        $cons_array(input_dly)
        }

        if {[array name arg -exact -output_delay_ratio] != {} } {
            if {$arg(-output_delay_ratio) != ""} {
                set ::OUTPUT_DLY($clock_name)      [expr $period * $arg(-output_delay_ratio)]
            } else {
                set ::OUTPUT_DLY($clock_name)      $cons_array(output_dly)
            }
        } else {
            set ::OUTPUT_DLY($clock_name)        $cons_array(output_dly)
        }

        set ::SETUP_UCT_INTER($clock_name) $cons_array(inter_setup_uct)
        set ::HOLD_UCT_INTER($clock_name)  $cons_array(inter_hold_uct)
    }
    return $clock_name
}
define_proc_attributes define_clk_cons \
    -info "Define clock constraint and save it in a global array indexed by clock name" \
    -define_args {
        {-frequency "float frequency value" frequency string required} 
        {-clock_name "clock name, if nil, a name is genereated" clock_name string optional}
        {-setup_uncertainty "Clock setup uncertainty" setup_uncertainty string optional}
        {-hold_uncertainty "Clock hold uncertainty" hold_uncertainty string optional}
        {-input_delay_ratio "Global input delay ratio for the clock" input_delay_ratio string optional}
        {-output_delay_ratio "Global output delay ratio for the clock" output_delay_ratio string optional}
    }


proc ude_default_clock_cons {period arg} {
    if { $arg != {} } {
        array set override_arg $arg
        set freq $override_arg(-frequency)
    } else {
        set freq [expr 1000.000/$period]
    }

    array set result {}

    # Keep about 0.8ns allocated to input-to-reg path
    if {$freq <= 250} {
        # 4ns x 0.1 = 0.4ns 
        set clk_setup_uct      0.40
        set clk_hold_uct       0
        set input_delay_ratio  0.50
        set output_delay_ratio 0.50
    } elseif {$freq <= 500} {
        # 2ns x 0.15 = 0.3ns
        set clk_setup_uct      0.40
        set clk_hold_uct       0
        set input_delay_ratio  0.45
        set output_delay_ratio 0.45
        
    } else {
        # might need tuning
        set clk_setup_uct      0.2
        set clk_hold_uct       0
        set input_delay_ratio  0.3
        set output_delay_ratio 0.3
    }

    if { $arg != {} } {
      set keys [array names override_arg]

      foreach key $keys {
        if {$override_arg($key) != {}} {
          if {$key == "-setup_uncertainty"} {
              set clk_setup_uct $override_arg($key)
          }

          if {$key == "-hold_uncertainty"} {
              set clk_hold_uct $override_arg($key)
          }
          
          if {$key == "-input_delay_ratio"} {
              set input_delay_ratio $override_arg($key)
          }

          if {$key == "-output_delay_ratio"} {
              set output_delay_ratio $override_arg($key)
          }
        }
      }
    }
    
    # use percent*period only for synthesis
    # otherwise, set 50ps uncentainty
    if {[info exists ::synopsys_program_name]} {
      if {($::synopsys_program_name eq "dc_shell") || ($::IS_SYNVG == 1)} {
        set result(clk_setup_uct) [expr $period * $clk_setup_uct]
        set result(clk_hold_uct)  [expr $period * $clk_hold_uct]
        set result(inter_setup_uct)  [expr $period * $clk_setup_uct]
        set result(inter_hold_uct)  [expr $period * $clk_hold_uct]
      } else {
        set result(clk_setup_uct)   0.05
        set result(clk_hold_uct)    0.05
        set result(inter_setup_uct) 0.05
        set result(inter_hold_uct)  0.05
      }
    } else {
      set result(clk_setup_uct)   0.05
      set result(clk_hold_uct)    0.05
      set result(inter_setup_uct) 0.05
      set result(inter_hold_uct)  0.05
    }

    if {$period >= 20} {
        # 50MHz (20ns cycle)
        set result(input_dly)     10
        set result(output_dly)    10
    } else {
        set result(input_dly)       [expr $period * $input_delay_ratio]
        set result(output_dly)      [expr $period * $output_delay_ratio]
    }

    return [array get result]
}


proc ude_umc_40lp_clock_cons {period arg} {
    array set override_arg $arg

    array set result {}

    # UMC rule 15% uncertainty
    set clk_setup_uct      0.15
    set clk_hold_uct       0
    set input_delay_ratio  0.3
    set output_delay_ratio 0.3

    set pll_jitter 0.02

    set keys [array names override_arg]

    foreach key $keys {
      if {$override_arg($key) != {}} {
        if {$key == "-setup_uncertainty"} {
            set clk_setup_uct $override_arg($key)
        }

        if {$key == "-hold_uncertainty"} {
            set clk_hold_uct $override_arg($key)
        }
        
        if {$key == "-input_delay_ratio"} {
            set input_delay_ratio $override_arg($key)
        }

        if {$key == "-output_delay_ratio"} {
            set output_delay_ratio $override_arg($key)
        }
      }
    }
    
    set result(clk_setup_uct) [expr $period * $clk_setup_uct + $pll_jitter * 0.1]
    set result(clk_hold_uct)  [expr $period * $clk_hold_uct]
    set result(inter_setup_uct)  [expr $period * $clk_setup_uct  + $pll_jitter * 0.1]
    set result(inter_hold_uct)  [expr $period * $clk_hold_uct]

    if {$period >= 20} {
        # 50MHz (20ns cycle)
        set result(input_dly)     10
        set result(output_dly)    10
    } else {
        set result(input_dly)       [expr $period * $input_delay_ratio]
        set result(output_dly)      [expr $period * $output_delay_ratio]
    }

    return [array get result]
}


proc ude_set_clock {args} {
    parse_proc_arguments -args $args arg

    if {[array name arg -exact -setup_uncertainty] != {}} {
        set setup_uncertainty $arg(-setup_uncertainty)
    } else {
        set setup_uncertainty ""
    }

    if {[array name arg -exact -hold_uncertainty] != {}} {
        set hold_uncertainty $arg(-hold_uncertainty)
    } else {
        set hold_uncertainty ""
    }

    if {[array name arg -exact -input_delay_ratio] != {}} {
        set input_delay_ratio $arg(-input_delay_ratio)
    } else {
        set input_delay_ratio ""
    }

    if {[array name arg -exact -output_delay_ratio] != {}} {
        set output_delay_ratio $arg(-output_delay_ratio)
    } else {
        set output_delay_ratio ""
    }

    if { [array name arg -exact -clock_name] != {} } {
        set clock_name $arg(-clock_name)
        if {[array name ::PERIOD -exact $clock_name] == {}} {
            if {[array name arg -exact -frequency] == {} } {
                puts "ude_set_clock:Error:clock '$clock_name' doesn't exist, you must use -frequency to create one"
                exit 1
            } else {
                set freq $arg(-frequency)
                set clock_name [define_clk_cons -frequency $freq -clock_name $clock_name \
                                                -setup_uncertainty "$setup_uncertainty" \
                                                -hold_uncertainty "$hold_uncertainty" \
                                                -input_delay_ratio "$input_delay_ratio" \
                                                -output_delay_ratio "$output_delay_ratio"]
            }
            puts "ude_set_clock:Create new clock with name:$clock_name"
        } else {
            if { [array name arg -exact -frequency] != {} } {
                set freq $arg(-frequency)
                if {$::FREQUENCY($clock_name) != $freq} {
                    puts "ude_set_clock:Error:specified clock '$clock_name' ($freq) is different from that in ::FREQUENCY array: $::FREQUENCY($clock_name)"
                    exit 1
                }
            } else {
                set freq $::FREQUENCY($clock_name)
            }
            puts "ude_set_clock:Use existing clock:$clock_name"
        }
    } elseif { [array name arg -exact -frequency] != {} } {
        set freq $arg(-frequency)
        set clock_name [define_clk_cons -frequency $freq \
                                        -setup_uncertainty "$setup_uncertainty" \
                                        -hold_uncertainty "$hold_uncertainty" \
                                        -input_delay_ratio "$input_delay_ratio" \
                                        -output_delay_ratio "$output_delay_ratio" ]

        puts "ude_set_clock:Create new clock with automatic name:$clock_name"
    } else {
        puts "ude_set_clock:Error:Must provide at least one of two options: -frequency or -clock_name"
        exit 1
    }    
    
    set pin_name $arg(-pin)
    if {[get_clocks -quiet $clock_name] == ""} {
        puts "create_clock $clock_name" 
        if {[array name arg -exact -add] != {}} {
          create_clock -name $clock_name -period $::PERIOD($clock_name) $pin_name -add
        } else {
          create_clock -name $clock_name -period $::PERIOD($clock_name) $pin_name
        }
    } else {
        puts "ude_set_clock:$clock_name has already been created!!!"
    }

    if {[info exists ::synopsys_program_name]} {
      if {($::synopsys_program_name eq "dc_shell") || ($::IS_SYNVG == 1)} {
        set_clock_uncertainty -setup $::SETUP_UCT($clock_name) [get_clocks $clock_name]
        set_clock_uncertainty -hold  $::HOLD_UCT($clock_name) [get_clocks $clock_name]
        set_ideal_network $pin_name
      }
    }

    set vclock_name [ude_get_v_clock_name -clock_name $clock_name]

    if {[array name arg -exact -virtual] == {}} {
        set virtual ""
    } else {
        set virtual "yes"
    }
    
    if {$virtual != {}} {
        # create virtual clock for IO paths
        if {[array names ::V_CLOCK -exact $vclock_name]==""} {
            create_clock -name $vclock_name -period $::PERIOD($clock_name)
            if {[info exists ::synopsys_program_name]} {
              if {($::synopsys_program_name eq "dc_shell") || ($::IS_SYNVG == 1)} {
                set_clock_uncertainty -setup $::SETUP_UCT($clock_name) [get_clocks $vclock_name]
                set_clock_uncertainty -hold $::HOLD_UCT($clock_name) [get_clocks $vclock_name]
              }
            }
            array set ::V_CLOCK {$vclock_name 1}
        }

        if {[info exists ::synopsys_program_name]} {
          if {($::synopsys_program_name eq "dc_shell") || ($::IS_SYNVG == 1)} {
            # clk/vclk inter-clock uncertainty
            set_clock_uncertainty -from [get_clocks $clock_name] -to [get_clocks $vclock_name] \
                -setup $::SETUP_UCT_INTER($clock_name)
            set_clock_uncertainty -from [get_clocks $clock_name] -to [get_clocks $vclock_name] \
                -hold $::HOLD_UCT_INTER($clock_name)
            set_clock_uncertainty -from [get_clocks $vclock_name] -to [get_clocks $clock_name] \
                -setup $::SETUP_UCT_INTER($clock_name)
            set_clock_uncertainty -from [get_clocks $vclock_name] -to [get_clocks $clock_name] \
                -hold $::HOLD_UCT_INTER($clock_name)
          }
        }
    }
    return $clock_name
}
define_proc_attributes ude_set_clock \
    -info "Set clock on a design pin" \
    -define_args {
        {-frequency "float frequency value" frequency string optional}
        {-clock_name "clock name previously defined via define_clk_cons" clock_name string optional}
        {-pin "Design pin on which clock is set to" pin string required}
        {-virtual "Virtual clock flag" virtual string optional}
        {-setup_uncertainty "Clock setup uncertainty" setup_uncertainty string optional}
        {-hold_uncertainty "Clock hold uncertainty" hold_uncertainty string optional}
        {-input_delay_ratio "Global input delay ratio for the clock" input_delay_ratio string optional}
        {-output_delay_ratio "Global output delay ratio for the clock" output_delay_ratio string optional}        
        {-add "Add clock other than overwrite" add string optional}        
    }


proc ude_set_input_delay {args} {
    parse_proc_arguments -args $args arg

    if {[array name arg -exact -ratio] != {}} {
        set input_delay [expr $::PERIOD($arg(-clock_name)) * $arg(-ratio)]
    } elseif {[array name arg -exact -value] != {} } {
        set input_delay $arg(-value)
    } else {
        set input_delay $::INPUT_DLY($arg(-clock_name))
    }

    set vclk_name [ude_get_v_clock_name -clock_name $arg(-clock_name)]

    foreach_in_collection port $arg(-port_collection) {
        if {[array name arg -exact -virtual] != {}} {
          if {[array name arg -exact -add_delay] != {}} {
            set_input_delay $input_delay -clock $vclk_name $port -max -add_delay
            set_input_delay 0 -clock $vclk_name $port -min -add_delay
          } else {
            set_input_delay $input_delay -clock $vclk_name $port -max
            set_input_delay 0 -clock $vclk_name $port -min
          }
        } else {
          if {[array name arg -exact -add_delay] != {}} {
            set_input_delay $input_delay -clock $arg(-clock_name) $port -max -add_delay
            set_input_delay 0 -clock $arg(-clock_name) $port -min -add_delay
          } else {
            set_input_delay $input_delay -clock $arg(-clock_name) $port -max
            set_input_delay 0 -clock $arg(-clock_name) $port -min
          }
        }
    }
    return $input_delay
}
define_proc_attributes ude_set_input_delay \
    -info "Set input delay in a simple way" \
    -define_args {
        {-port_collection "input ports collection" collection string required}
        {-clock_name "Clock name to which input delay is set" clock_name string required}
        {-ratio "Input delay percentage to clock period" ratio string optional}
        {-value "Absolute input delay value" ratio string optional}
        {-add_delay "Add delay other than overwrite" add_delay string optional}
        {-virtual "If true, set input delay on virtual clock" virtual string optional} }



proc ude_set_output_delay {args} {
    parse_proc_arguments -args $args arg

    if {[array name arg -exact -ratio] != {}} {
        set output_delay [expr $::PERIOD($arg(-clock_name)) * $arg(-ratio)]
    } elseif {[array name arg -exact -value] != {} } {
        set output_delay $arg(-value)
    } else {
        set output_delay $::OUTPUT_DLY($arg(-clock_name))
    }
 
    if {[array name arg -exact -add_delay] != {}} {
      set add_delay "-add_delay"
    } else {
      set add_delay ""
    }

    set vclk_name [ude_get_v_clock_name -clock_name $arg(-clock_name)]

    foreach_in_collection port $arg(-port_collection) {
        if {[array name arg -exact -virtual] != {}} {
          if {[array name arg -exact -add_delay] != {}} {
            set_output_delay $output_delay -clock $vclk_name $port -max -add_delay
            set_output_delay 0 -clock $vclk_name $port -min -add_delay
          } else {
            set_output_delay $output_delay -clock $vclk_name $port -max
            set_output_delay 0 -clock $vclk_name $port -min
          }
        } else {
          if {[array name arg -exact -add_delay] != {}} {
            set_output_delay $output_delay -clock $arg(-clock_name) $port -max -add_delay
            set_output_delay 0 -clock $arg(-clock_name) $port -min -add_delay
          } else {
            set_output_delay $output_delay -clock $arg(-clock_name) $port -max
            set_output_delay 0 -clock $arg(-clock_name) $port -min
          }
        }
    }
    return $output_delay
}
define_proc_attributes ude_set_output_delay \
    -info "Set output delay in a simple way" \
    -define_args {
        {-port_collection "output ports collection" collection string required}
        {-clock_name "Clock name to which output delay is set" clock_name string required}
        {-ratio "Output delay percentage to clock period" ratio string optional}
        {-value "Absolute output delay value" ratio string optional}
        {-add_delay "Add delay other than overwrite" add_delay string optional}
        {-virtual "If true, set output delay on virtual clock" virtual string optional} }


proc ude_set_bus_skew {args} {
  parse_proc_arguments -args $args arg

  if {[array name arg -exact -skew] != {}} {
    set skew -$arg(-skew)
  } else {
    set skew -1.0
  }

  foreach_in_collection sig1 $arg(-bus) {
    foreach_in_collection sig2 $arg(-bus) {
      if {[compare_collections $sig1 $sig2]} {
        if {[array name arg -exact -clock] == {}} {
          set_data_check $skew -from $sig1 -to $sig2
        } else {
          set_data_check $skew -from $sig1 -to $sig2 -clock $arg(-clock)
        }
      }
    }
  }
}
define_proc_attributes ude_set_bus_skew \
    -info "Set output delay in a simple way" \
    -define_args {
        {-bus "Specify the bus signal list." bus list required}
        {-skew "Specify allowed skew value. Default is 1." skew float optional}
        {-clock "Specify clock object." clock string optional}
    }

proc syn_cfg {start_string project_src} {
  # set cfg_var ""
  # set syn_cfg_fh [open $project_src/scripts/syn/syn.cfg r]
  # set area_hit 0
  # while {[gets $syn_cfg_fh search_line] >= 0} {
  #   if {[string equal $search_line "#End"]} {
  #     set area_hit 0
  #   }
  #   if {$area_hit} {
  #     lappend cfg_var $search_line
  #   }
  #   if {[string equal $search_line $start_string]} {
  #     set area_hit 1
  #   }
  # }
  # close $syn_cfg_fh
  # return $cfg_var
    return {}
}

proc ude_set_shift_div_clk {args} {
  parse_proc_arguments -args $args arg

  if { [array name arg -exact -gen_clk_name] != {} } {
    set gen_clk_name $arg(-gen_clk_name)
  }

  if { [array name arg -exact -src_clk_pin] != {} } {
    set src_clk_pin $arg(-src_clk_pin)
  }

  if { [array name arg -exact -div] != {} } {
    set div $arg(-div)
  } else {
    set div 1
    exit 1
  }

  set edge_list [list 1 [expr 1+$div] [expr 1+$div*2]]

  if { [array name arg -exact -shift] != {} } {
    set shift $arg(-shift)

    if { [array name arg -exact -src_freq] != {} } {
      set src_freq $arg(-src_freq)
    }
  }

  set gen_period [expr 1000.000*$div/$src_freq]
  set shift_ns [expr $gen_period*$shift/360]
  set edge_shift_list [list $shift_ns $shift_ns $shift_ns]

  if { [array name arg -exact -gen_clk_pin] != {} } {
    set gen_clk_pin $arg(-gen_clk_pin)
  }

  create_generated_clock \
      -name $gen_clk_name \
      -source $src_clk_pin \
      -master_clock $arg(-src_clk_name) \
      -edges $edge_list \
      -edge_shift $edge_shift_list \
      $gen_clk_pin \
      -add
}
define_proc_attributes ude_set_shift_div_clk \
    -info "Create divided and phase-shifted clock" \
    -define_args \
    {
        {-src_clk_pin "Definition pin of the source clock." src_clk_pin string required}
        {-src_clk_name "Clock name of the master clock." src_clk_name string required}
        {-gen_clk_pin "Definition pin of the generated clock." src_clk_pin string required}
        {-gen_clk_name "Clock name of the generated clock." gen_clk_name string required}
        {-src_freq "Specifies the frequency in MHz of the source clock." src_freq float required}
        {-div "Specifies the frequency division factor. Default is 1." div int optional}
        {-shift "Specifies the phase to be shifted in degree." shift int required}
    }

proc ude_clock_cons {period arg} {
  array set result {}

  if {$::FAB_PROCESS == "UMC_40LP"} {
      array set result [ude_umc_40lp_clock_cons $period [array get arg]]
  } else {
      array set result [ude_default_clock_cons $period [array get arg]]
  }

  return [array get result]
}

proc ude_set_clock_uncertainty { } {
  set all_clks [all_clocks]
  
  report_clock $all_clks

  # apply default clock_cons to the clocks whose cons are not explicitly specified
  array set dummy_args {}
  
  foreach_in_collection clk $all_clks {
    set clk_name [get_object_name $clk]

    if { [array name ::PERIOD -exact $clk_name] == {} } {
      set period [get_attribute $clk period]

      if {$period != ""} {
        array set cons_array [ude_clock_cons $period [array get dummy_args]]

        set ::PERIOD($clk_name)          $period
        set ::SETUP_UCT($clk_name)       $cons_array(clk_setup_uct)
        set ::HOLD_UCT($clk_name)        $cons_array(clk_hold_uct)
        set ::SETUP_UCT_INTER($clk_name) $cons_array(inter_setup_uct)
        set ::HOLD_UCT_INTER($clk_name)  $cons_array(inter_hold_uct)

        # set default uncertainty for all clocks
        set_clock_uncertainty -setup $::SETUP_UCT($clk_name) $clk
        set_clock_uncertainty -hold  $::HOLD_UCT($clk_name) $clk
      }
    }
  }
  
  # set inter-clock uncertainty as per the faster clock within the same clock group
  foreach_in_collection clka $all_clks {
    set clka_name [get_object_name $clka]

    if { [array name ::PERIOD -exact $clka_name] != {} } {
      foreach_in_collection clkb [remove_from_collection $all_clks $clka] {
        set clkb_name [get_object_name $clkb]

        if { [array name ::PERIOD -exact $clkb_name] != {} } {
          if { $::PERIOD($clka_name) < $::PERIOD($clkb_name) } {
            set_clock_uncertainty -setup $::SETUP_UCT_INTER($clka_name) -from $clka -to $clkb
            set_clock_uncertainty -hold  $::HOLD_UCT_INTER($clka_name) -from $clka -to $clkb
          }
        }
      }
    }
  }
}

proc ude_set_clk_rst_ideal_network {} {
  if {[info exists ::synopsys_program_name]} {
    if {($::synopsys_program_name eq "dc_shell") || ($::IS_SYNVG == 1)} {
      # set_ideal_network on real clock sources
      foreach_in_collection clk [all_clocks] {
        if {[sizeof_collection [get_attribute -quiet $clk sources]] != 0} {
          set_ideal_network [get_attribute $clk sources]
        }
      }
 
      # set_ideal_network on ICG outputs
      foreach_in_collection cell [get_cells -quiet -hierarchical -filter "full_name =~ */*x_NSSS_DontTouch_CKLN"] {
        set_ideal_network [get_pins [get_object_name $cell]/Q]
      }

      # set_ideal_network on clk MUX outputs
      foreach_in_collection cell [get_cells -quiet -hierarchical -filter "full_name =~ */*x_NSSS_DontTouch_MUX"] {
        set_ideal_network [get_pins [get_object_name $cell]/Z]
      }

      # set_ideal_network on rst_synczr outputs
      foreach_in_collection cell [get_cells -quiet -hierarchical -filter "full_name =~ */x_wx_dff_rst_chain/dff_2__*_x_NSSS_DontTouch_DFF"] {
        set_ideal_network [get_pins [get_object_name $cell]/Q]
      }

      # set_ideal_network on clk_switch outputs
      foreach_in_collection cell [get_cells -quiet -hierarchical -filter "full_name =~ */x_clk_switch_clkor/*x_NSSS_DontTouch_OR2"] {
        set_ideal_network [get_pins [get_object_name $cell]/Z]
      }

      # set_ideal_network on rst_swctl outputs
      foreach_in_collection rst_swctl [get_cells -quiet x_blk_misc/x_rst_gen/* -filter "ref_name =~ *rst_swctl*"] {
        set_ideal_network [get_pins [get_object_name $rst_swctl]/sw_rst_n_reg/Q]
      }
    }
  }
}

proc ude_set_async_clock_false_path {args} {
  parse_proc_arguments -args $args arg

  if { [array name arg -exact -clka] != {} } {
    set clka $arg(-clka)
  }

  if { [array name arg -exact -clkb] != {} } {
    set clkb $arg(-clkb)
  }

  set_false_path -from $clka -to $clkb
  set_false_path -to $clka -from $clkb
}
define_proc_attributes ude_set_async_clock_false_path \
    -info "Set false path between async clock groups" \
    -define_args \
    {
        {-clka "Specify clock group a." clka string required}
        {-clkb "Specify clock group b." clkb string required}
    }

proc ude_set_clock_group {args} {
  parse_proc_arguments -args $args arg

  set grp_clk_str ""

  foreach grp $arg(-clk_grp_lst) {
    set grp_clk_str [concat $grp_clk_str "-group {[subst $[subst ::$grp]]}"]
  }

  set_clock_groups -async $grp_clk_str
}
define_proc_attributes ude_set_clock_group \
    -info "Set clock groups among specifies clock groups." \
    -define_args \
    {
        {-clk_grp_lst "Specify clock group list." clk_grp_lst string required}
    }

proc ude_set_clock_group_sanity_check {args} {
  parse_proc_arguments -args $args arg

  # get all defined clock names
  set all_clks {}

  foreach_in_collection clk [all_clocks] {
    lappend all_clks [get_object_name $clk]
  }

  # get all clock names listed in set_clock_group
  set grp_clk_num 0
  set grp_clks {}

  foreach grp $arg(-clk_grp_lst) {
    lappend grp_clks [subst $[subst ::$grp]]
    set grp_clk_num [expr $grp_clk_num + [llength [subst $[subst ::$grp]]]]

    # search each grp_clk in all_clks
    # delete it from all_clks after found
    foreach clk [subst $[subst ::$grp]] {
      set idx [lsearch -exact $all_clks $clk]

      if {$idx == -1} {
        puts "ude_set_clock_group_sanity_check--Error: clock $clk which is listed in set_clock_group is not defined yet!"
        exit 1
      } else {
        set all_clks [lremove all_clks $clk]
      }
    }
  }

  if {$grp_clk_num != [sizeof_collection [all_clocks]]} {
    puts "ude_set_clock_group_sanity_check--Error: the number of clocks listed in set_clock_group command doesn't include all the clocks!"
    puts "Missing clocks are: $all_clks"
    exit 1
  }
}
define_proc_attributes ude_set_clock_group_sanity_check \
    -info "Check set_clock_group sanity." \
    -define_args \
    {
        {-clk_grp_lst "Specify clock group list." clk_grp_lst string required}
    }

proc ude_set_feed_thru_max_delay {args} {
  parse_proc_arguments -args $args arg

  if { [array name arg -exact -max_delay] != {} } {
    set max_delay $arg(-max_delay)
  } else {
    set max_delay 0.2
  }

  foreach_in_collection clk [all_clocks] {
    set clk_name [get_object_name $clk]

    if {([sizeof_collection [all_inputs -clock $clk_name]] != 0) && \
        ([sizeof_collection [all_outputs -clock $clk_name]] != 0) && \
        ([string match *VCLK* $clk_name] ==0)} {
      set_max_delay \
        [expr $::INPUT_DLY($clk_name) + $::OUTPUT_DLY($clk_name) + $::SETUP_UCT($clk_name) + $max_delay] \
        -from [all_inputs -clock $clk_name] \
        -to [all_outputs -clock $clk_name]
    }
  }
}
define_proc_attributes ude_set_feed_thru_max_delay \
    -info "Set max delay for feed through paths." \
    -define_args \
    {
        {-max_delay "Specify max delay value. Default is 1." max_delay string optional}
    }

proc ude_set_afifo_ptr_skew {} {
  foreach ptr [list wgptr rgptr] {
    set prefix_list {}
  
    # get all afifo/${ptr} CDC_0/D pin
    set ${ptr}_d_pins [get_pins -quiet -hierarchical * -filter "full_name =~ *afifo*${ptr}_cdc_synczr*per_bit_loop*0*x_cdc_synczr_rst_1bit/x_wx_dff_rst_chain/dff_0*x_NSSS_DontTouch_DFF/D"]
    
    set ${ptr}_collect_idx 0
    
    foreach_in_collection d_pin [subst $[subst ${ptr}_d_pins]] {
      set d_pin_name [get_object_name $d_pin]
    
      # get afifo instance prefix
      set prefix_idx [expr [string first ${ptr}_cdc_synczr $d_pin_name 0] - 1]
      set prefix [string range $d_pin_name 0 $prefix_idx]
    
      # check if prefix already exists
      # if yes, append this d_pin to the matched collection
      # if no, create a new collection and add the prefix to the prefix search list
      set prefix_list_idx [lsearch $prefix_list $prefix]
    
      if { $prefix_list_idx == -1 } {
        lappend prefix_list $prefix
        set ${ptr}_collect_[subst $[subst ${ptr}_collect_idx]] {}
        append_to_collection ${ptr}_collect_[subst $[subst ${ptr}_collect_idx]] $d_pin
        incr ${ptr}_collect_idx
      } else {
        append_to_collection ${ptr}_collect_$prefix_list_idx $d_pin
      }
    }
  
    # select the smallest start clock period
    set ${ptr}_period_list {}
  
    for {set n 0} {$n < [subst $[subst ${ptr}_collect_idx]]} {incr n} {
      set clk_period 1000000
      set d_pin [index_collection [subst $[subst ${ptr}_collect_$n]] 0]
      set cp_pin [all_fanin -to $d_pin -startpoints_only -flat]
      set cp_clks [get_attribute $cp_pin clocks]
    
      foreach_in_collection clk $cp_clks {
        set clk_period_tmp [get_attribute $clk period]
        if { $clk_period_tmp < $clk_period } {
          set clk_period $clk_period_tmp
        }
      }
  
      lappend ${ptr}_period_list $clk_period
    }
  }
  
  foreach ptr [list wgptr rgptr] {
    # set data skew
    for {set n 0} {$n < [subst $[subst ${ptr}_collect_idx]]} {incr n} {
      ude_set_bus_skew \
        -bus [subst $[subst ${ptr}_collect_$n]] \
        -skew [lindex [subst $[subst ${ptr}_period_list]] $n]
    }
  }
}

proc ude_set_clk_switch_false_path {} {
  foreach_in_collection cell [get_cells -quiet -hierarchical -filter "ref_name =~ clk_switch"] {
    set cell_name [get_object_name $cell]

    set_false_path -to [get_pins $cell_name/clk_mux_cdc_synczr_0/per_bit_loop*0*x_cdc_synczr_rst_1bit/x_wx_dff_rst_chain/dff_0*x_NSSS_DontTouch_DFF/D]
    set_false_path -to [get_pins $cell_name/clk_mux_cdc_synczr_1/per_bit_loop*0*x_cdc_synczr_rst_1bit/x_wx_dff_rst_chain/dff_0*x_NSSS_DontTouch_DFF/D]
  }
}

proc ude_set_false_path_io_delay {args} {
  parse_proc_arguments -args $args arg

  create_clock -name UDE_DUMMY_VCLK -period 10 

  if { [array name arg -exact -inputs] != {} } {
    set_input_delay 0 -clock UDE_DUMMY_VCLK $arg(-inputs) -add
  }
  
  if { [array name arg -exact -outputs] != {} } {
    set_output_delay 0 -clock UDE_DUMMY_VCLK $arg(-outputs) -add
  }
  
  set_clock_group \
    -async \
    -name dummy_vclk_grp \
    -group UDE_DUMMY_VCLK
}
define_proc_attributes ude_set_false_path_io_delay \
    -info "Set dummy delay for false paths IO." \
    -define_args \
    {
        {-inputs "Specify false path inputs." inputs string optional}
        {-outputs "Specify false path outputs." outputs string optional}
    }

proc ude_set_ram_2p_dp_disable_timing {} {
  foreach_in_collection ram [get_cells -quiet -hierarchical -regexp $::MEM_NAME_PATTERN -filter "full_name =~ .*wrp_ram_2p.* || full_name =~ .*wrp_ram_dp.*"] {
    set ram_name [get_object_name $ram]
    if {[sizeof_collection [get_pins -quiet $ram_name/CLKW]] && [sizeof_collection [get_pins -quiet $ram_name/CLKR]]} {
      set_disable_timing [get_cells $ram_name] -from CLKW -to CLKR
      set_disable_timing [get_cells $ram_name] -from CLKR -to CLKW
    }
  }
}

proc ude_set_high_fanout_pin_ideal {args} {
  parse_proc_arguments -args $args arg

  if { [array name arg -exact -trans] != {} } {
    set trans $arg(-trans)
  } else {
    set trans 0.1
  }

  if {[info exists ::synopsys_program_name]} {
    if {($::synopsys_program_name eq "dc_shell") || ($::IS_SYNVG == 1)} {
      set_ideal_network [get_pins -hierarchical * -filter "actual_transition_min > $trans"]
    }
  }
}
define_proc_attributes ude_set_high_fanout_pin_ideal \
    -info "Set high fanout pin as ideal." \
    -define_args \
    {
        {-trans "Specify transition threshold. Default is 0.1." trans string optional}
    }
