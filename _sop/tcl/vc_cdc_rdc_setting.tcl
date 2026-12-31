define_name_rules standard_names -allowed "A-Za-z0-9_" \
	-first_restricted {_} \
	-replacement_char {_} \
	-last_restricted {_} \
	-type cell

# change BUS name to "%s_%d"
# define_name_rules reg_names_2 -type cell -map {{"\]\[", "_"}}
# define_name_rules reg_names_1 -type cell -map {{"\[", "_"}}
# define_name_rules reg_names_2a -type cell -map {{"\]", "_"}}
# define_name_rules reg_names_3 -type cell -map {{"\.", "_"}}

# puts "change name: _2/_1"
# change_names -rules {reg_names_2 } -hierarchy
# change_names -rules {reg_names_1 } -hierarchy
# get_resource_cost

# puts "change name: 2a"
# change_names -rules {reg_names_2a } -hierarchy
# get_resource_cost

# puts "change name: _3"
# change_names -rules {reg_names_3 } -hierarchy

# puts "change name: standard_name"
# get_resource_cost
# change_names -rules {standard_names} -hierarchy
# get_resource_cost

redirect -f rpt/report_name_rules.rpt {report_name_rules}
redirect -f rpt/report_names.rpt {report_names -rules {standard_names} -hierarchy}
change_names -rules {standard_names} -hierarchy

#CDC specific configurations
configure_cdc_nff_sync -skip_sync 
#configure_cdc_nff_sync -uds_modules {tongchips_syncdff2_rst}
#configure_cdc_nff_sync -uds_modules {tongchips_syncdff3_rst}
#configure_cdc_nff_sync -uds_modules {tongchips_syncdff4_rst} 
#configure_cdc_nff_sync -uds_modules {tongchips_syncdff2_set}
#configure_cdc_nff_sync -uds_modules {tongchips_syncdff3_set}
#configure_cdc_nff_sync -uds_modules {tongchips_syncdff4_set} 
#configure_cdc_data_sync -skip_autoqual
#configure_cdc_nff_sync -ignore_multi_domain_sources yes
#configure_cdc_nff_sync -allow_combo_logic yes
#configure_cdc_asyncrst_nff_sync -allowed_modules {rst_synczr} -depth 1
#configure_cdc_asyncrst_nff_sync -allowed_modules {sync_cell_rstn} -depth 1
#configure_cdc_asyncrst_nff_sync -allowed_modules {sync_cell_rstn_div} -depth 1
#configure_cdc_asyncrst_nff_sync -allowed_modules {tongchips_rst_sync_2} -depth 1
#configure_cdc_asyncrst_nff_sync -allowed_modules {tongchips_rst_sync_3} -depth 1
#configure_cdc_asyncrst_nff_sync -allowed_modules {tongchips_rst_sync_4} -depth 1
#configure_cdc_asyncrst_nff_sync -allowed_modules {gic700_reset_sync_wrap_64_bypass_cc} -depth 1
#configure_cdc_asyncrst_nff_sync -allowed_modules {tongchips_rst_sync_div} -depth 1
#configure_cdc_asyncrst_nff_sync -allowed_modules {tongchips_rst_sync_3_div} -depth 1
#configure_cdc_asyncrst_nff_sync -allowed_modules {rst_pipe} -depth 1
#configure_cdc_asyncrst_nff_sync -allowed_modules {dwc_pcie5_phy_x4_ns_pcs_raw_gen_rst_sync} -depth 1
#configure_cdc_asyncrst_nff_sync -allowed_modules {dwc_pcie5_upcs_x4_ns_pipe_gen_rst_sync} -depth 1
#configure_cdc_asyncrst_nff_sync -allowed_modules {DWC_pcie_clkrst_sync_reset} -depth 1

##configure_cdc_nff_sync -uds_modules {tccell_tpsync_bit} 
##configure_cdc_nff_sync -uds_modules {tccell_tpsync_bit_norst} 
##configure_cdc_nff_sync -uds_modules {tccell_tpsync_bit_srst} 
##configure_cdc_nff_sync -uds_modules {tccell_tpsync_dftrst} compared to tccell_tpsync, dftrst has scan select mode and rst
##configure_cdc_nff_sync -uds_modules {tccell_tpsync_kernel}  
##configure_cdc_nff_sync -uds_modules {tccell_tpsync_norst_kernel} 
#configure_cdc_nff_sync -uds_modules {tccell_tpsync_srst_kernel}

#configure_cdc_nff_sync -uds_modules {tccell_dbsync_bit_cken}
#configure_cdc_nff_sync -uds_modules {tccell_dbsync_cken_kernel}
configure_cdc_nff_sync -uds_modules {tccell_dbsync_cken}
#configure_cdc_nff_sync -uds_modules {tccell_dbsync_dffrst}
#configure_cdc_nff_sync -uds_modules {tccell_dbsync_kernel}
#configure_cdc_nff_sync -uds_modules {tccell_dbsync_norst_kernel}
configure_cdc_nff_sync -uds_modules {tccell_dbsync_norst}
configure_cdc_nff_sync -uds_modules {tccell_dbsync}

#configure_cdc_nff_sync -uds_modules {tccell_multsync_kernel}
#configure_cdc_nff_sync -uds_modules {tccell_multsync_norst_kernel}
configure_cdc_nff_sync -uds_modules {tccell_multsync_norst}
configure_cdc_nff_sync -uds_modules {tccell_multsync}

#configure_cdc_asyncrst_nff_sync -uds_modules {tccell_rst}

#configure_cdc_nff_sync -uds_modules {tccell_tpsync_dffrst}
#configure_cdc_nff_sync -uds_modules {tccell_tpsync_kernel}
#configure_cdc_nff_sync -uds_modules {tccell_tpsync_norst_kernel}
configure_cdc_nff_sync -uds_modules {tccell_tpsync_norst}
#configure_cdc_nff_sync -uds_modules {tccell_tpsync_srst_kernel}
configure_cdc_nff_sync -uds_modules {tccell_tpsync_srst}
configure_cdc_nff_sync -uds_modules {tccell_tpsync}


#config RDC sync cell
#set_rdc_synchronizer -sync_cell  {tccell_dbsync tccell_multsync tccell_tpsync_norst tccell_tpsync tccell_dbsync_cken  tccell_dbsync_norst tccell_multsync_norst tccell_tpsync_srst}
configure_cdc_asyncrst_nff_sync -uds_modules {tccell_dbsync tccell_multsync tccell_tpsync_norst tccell_tpsync tccell_dbsync_cken  tccell_dbsync_norst tccell_multsync_norst tccell_tpsync_srst}


#special setting
#configure_cdc_nff_sync -skip_sync, when add -skip_sync, 2 ff not treat as sync cell and CDC_UNSYNC_NOSCHEME will be reported
#no skip
#configure_cdc_nff_sync -depth 2
#skip
#configure_cdc_nff_sync -skip_sync

#configure_cdc_data_sync -skip_autoqual 
#configure_cdc_nff_sync -ignore_multi_domain_sources yes
#configure_cdc_nff_sync -allow_combo_logic yes


# new add search **.cdc.tcl
# 2025/10/16 Tyler.Xu
#proc find_files {dir pattern} {
#    set result {}
#
#    # search files in the current directory
#    set files [glob -nocomplain -types f [file join $dir $pattern]]
#    foreach f $files {
#        lappend result $f
#    }
#
#    # search in subdirectories
#    set subdirs [glob -nocomplain -types d [file join $dir *]]
#    foreach sub $subdirs {
#        set tail [file tail $sub]
#        if {$tail eq "." || $tail eq ".."} continue
#        set sub_result [find_files $sub $pattern]
#        foreach f $sub_result {
#            lappend result $f
#        }
#    }
#    return $result
#}
#
## ==============================
## main process
## ==============================
## get the curent dir
#set script_dir [file dirname [file normalize [info script]]]
#
## Step back from /flow/_sop/tcl -> /flow/_sop
#set flow_dir [file dirname $script_dir]              ;# .../flow/_sop/tcl -> .../flow/_sop
#set module_dir [file dirname $flow_dir]              ;# .../flow step back from /flow/_sop -> /flow
#set module_dir [file dirname $module_dir]            ;# .../smcp,ddr,fabric  Step back from /flow -> module root (e.g., smcp / ddr)
#
## Define the target design/con directory in the module
#set con_dir [file join $module_dir design/cdc_rdc]
#
#puts "CDC/RDC setting: con_dir = $con_dir"
#
## search for *.cdc.tcl and *.rdc.tcl files
#set matched_files {}
#lappend matched_files {*}[find_files $con_dir "*.cdc.tcl"]
#lappend matched_files {*}[find_files $con_dir "*.rdc.tcl"]
#
## load
#if {[llength $matched_files] > 0} {
#    foreach f $matched_files {
#        puts "Loading config: $f"
#        source $f
#    }
#} else {
#    puts "WARNING: No CDC/RDC config found under $con_dir"
#}
