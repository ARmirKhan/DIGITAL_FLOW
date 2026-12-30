# cd c:/ruby

# Ruby board
set board_id 210203856569A 

source vivado_lab_proc.tcl

set all_files [glob *.bit *.mcs]
foreach f $all_files {puts "\t$f"}
puts -nonewline "\nEnter file name listed above: "
set name [gets stdin]
if {[file isfile $name]} {
    set extension [file extension $name]
    if { $extension == {.bit} } {
        prog_bit $name
    } elseif { $extension == {.mcs} } {
        prog_mcs $name
    } else {
        puts "Error:Un-supported extension: '$extension'"
    }
} else {
    puts "Error:'$name' doesn't exis."
}
exit 
