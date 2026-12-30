proc get_hier_name {cell} {
 set full_name [get_attribute $cell full_name]

 set name [get_attribute $cell name]

 if {[string length $full_name] > [string length $name]} {
   set hier_name [string range $full_name 0 [expr [string length $full_name] - [string length $name] - 2]]
 } else {
   set hier_name ""
 }

 return $hier_name
}

proc proc_path_groups_mapped {{in_slack 0} {path_number 200000}} {
    if { $in_slack >= 1 && $path_number == 200000} {
      echo "-- Warning: only one positive param here, will pass to path_number, if it is intended for slack, please pass both slack/path_number to this command"
      set path_number $in_slack
      set in_slack 0
    }

    set out_file_name autopathgroups_mapped.tcl
    if {[catch {open ${out_file_name} w } out_tcl] } {
	puts stderr " Cannot open file ${out_file_name} for writing : $out_tcl] " 
	return -1
    }

    set all_regs_data [all_registers -data]

    echo "-- Working on finding failing hierarchies for the registers!! .."

    foreach_in_collection register_data_pin $all_regs_data {
      set slack [get_attribute $register_data_pin max_slack]
      if {$slack < $in_slack && $slack != ""} {
        set hier_name [get_hier_name [get_cells -of $register_data_pin]]

        if {$hier_name == ""} {
          set hier_name top_level_design
        }

        # find out the WNS for each hier
        if {[info exists fail_design($hier_name)] && $slack < $fail_design($hier_name)} {
           set fail_design($hier_name) $slack
        } elseif {![info exists fail_design($hier_name)]} {
           set fail_design($hier_name) $slack
        } else {
          continue
        }

        if { $hier_name != "top_level_design" } {
          set design_name [get_attribute $hier_name ref_name]
        }
      }
    }

    echo "###--I-- These are the hierarchies which are failing timing..." 

    if {[array size fail_design] >= 1} {
      set counter 1

      foreach design [array name fail_design] {
        lappend fail_design_comb "$design $fail_design($design)"
      }

      set tmp_list [lsort -index 1 -real $fail_design_comb]

      set list_length [llength $tmp_list]

      while {$counter <= $list_length && $counter <= $path_number} {
        set design [lindex [lindex $tmp_list [expr $counter - 1]] 0]

        set slack  [lindex [lindex $tmp_list [expr $counter - 1]] 1]

        if {$design == "top_level_design"} {
          group_path -name hier_pg_$counter -to [get_cells * -filter {is_hierarchical==false && is_sequential==true}]
          echo "group_path -name hier_pg_$counter -to \[get_cells * -filter {is_hierarchical==false && is_sequential==true}\]" 
          puts $out_tcl "group_path -name hier_pg_$counter -to \[get_cells * -filter {is_hierarchical==false && is_sequential==true}\]"
        } else {
          group_path -name hier_pg_$counter -to [get_cells $design/* -filter {is_hierarchical==false && is_sequential==true}]
          echo "group_path -name hier_pg_$counter -to \[get_cells $design\/\* -filter {is_hierarchical==false && is_sequential==true}\]"
          puts $out_tcl "group_path -name hier_pg_$counter -to \[get_cells $design\/\* -filter {is_hierarchical==false && is_sequential==true}\]"
        }

        incr counter
      }
  }

  close $out_tcl
}	

proc proc_remove_path_groups {} {
  set path_group_list [get_object_name [get_path_group -filter "full_name =~ hier_pg_*"]]
  echo $path_group_list
  
  foreach path_group_name $path_group_list {
    echo $path_group_name
    remove_path_group $path_group_name
  }
}

