puts "check_point is $CHECK_POINT"
puts "check_point is $CHECK_STAGE"
if {$CHECK_POINT == "design"} {
    restart_session -session rslt/Session_ReadDesign -file vc_lp.tcl
} elseif {$CHECK_POINT == "upf"} {
    restart_session -session rslt/Session_ReadUPF -file vc_lp.tcl
} else {
    puts "Error: INVALID CHECK_POINT"
    quit
}
