# ==================================================
# Common procs
# ==================================================
proc view {args} {
    redirect tmpfile1212 {uplevel $args}
    # Without redirect, exec echos the PID of the new process to the screen
    redirect /dev/null {exec $::env(SIGNOFF_FLOW)/bin/view.tk tmpfile1212 "$args" &}
}

# ************************************ #
# extract tech specific configurations #
# ************************************ #

set search_path [concat . \
                     $::env(DC_HOME)/libraries/syn \
                     $::env(DC_HOME)/dw/syn_ver \
                     $::env(DC_HOME)/dw/sim_ver \
                     $search_path]

# Synthetic library is DesignWare Foundation or standard
set synthetic_library [list dw_foundation.sldb]

switch -glob -- $synopsys_program_name {
    icc_* {
    }

    dc_* {
        set_app_var link_library [concat * $target_library $link_library $synthetic_library]
        set_host_options -max_cores $::MAX_CORE
    }

    fm_* {
        echo "Executing FM specific commands..."
        
        set fm_default $::env(FM_HOME)
        set hdlin_dwroot $::env(DC_HOME)

        if {  $synopsys_root != $fm_default } {
            echo "********************************************************************"
            echo "Warning ! Using a synopsys version other than the project default"
            echo [concat {		Selected version :} $synopsys_root]
            echo [concat {		Project default  :} $fm_default]
            echo "This will result in the tools using synthetic libraries from the"
            echo "selected version rather than the default version"
            echo "********************************************************************"
        }
    }

    pt_* {

        echo "Executing PT specific commands..."
        set link_library [concat * $target_library $link_library $synthetic_library]

        set pt_default /tools/synopsys/prime/$::env(PT_VERSION)
        if {  $synopsys_root != $pt_default } {
            echo "********************************************************************"
            echo "Warning ! Using a synopsys version other than the project default"
            echo [concat {		Selected version :} $synopsys_root]
            echo [concat {		Project default  :} $pt_default]
            echo "This will result in the tools using synthetic libraries from the"
            echo "selected version rather than the default version"
            echo "********************************************************************"
        }

	set sh_enable_line_editing true
        set sh_enable_page_mode true

	set timing_input_port_default_clock false
	set report_default_significant_digits 4

	alias rs restore_session
	alias rtt "report_timing -to"

        set_app_var link_library [concat * $target_library $link_library $synthetic_library]
    }

    default { echo "Not running a known tool, no specific commands executed..." }

}
